import AppKit

// MediaRemote (the private framework most "now playing" utilities rely on)
// is blocked outright on this machine's macOS build (calls return
// "Operation not permitted" — Apple locked this down for third-party apps).
// AppleScript automation against Music/Spotify/VLC directly is the reliable
// alternative for a personal, non-sandboxed build — the first call prompts
// for one-time Automation permission per app. Browser-based playback (a
// YouTube tab, Spotify Web, etc.) has no equivalent system-wide hook
// available to a locally-built app, so it isn't supported.

enum PlaybackCommand {
    case togglePlayPause
    case nextTrack
    case previousTrack
}

struct NowPlayingInfo: Equatable {
    var title: String = ""
    var artist: String = ""
    var isPlaying: Bool = false
    var elapsed: Double = 0
    var duration: Double = 0

    var hasContent: Bool { !title.isEmpty }
    var canSeek: Bool { duration > 0 }
}

private enum MusicSourceKind {
    case music
    case spotify
    case vlc
}

private struct MusicSource {
    let bundleID: String
    let appName: String
    let kind: MusicSourceKind
}

@MainActor
final class NowPlayingScriptController: ObservableObject {
    @Published private(set) var nowPlaying = NowPlayingInfo()
    @Published private(set) var artwork: NSImage?

    private let sources = [
        MusicSource(bundleID: "com.apple.Music", appName: "Music", kind: .music),
        MusicSource(bundleID: "com.spotify.client", appName: "Spotify", kind: .spotify),
        MusicSource(bundleID: "org.videolan.vlc", appName: "VLC", kind: .vlc)
    ]
    private var pollTimer: Timer?
    private var lastArtworkKey: String?

    init() {
        refresh()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func refresh() {
        for source in sources where isRunning(source.bundleID) {
            if let info = query(source) {
                nowPlaying = info
                updateArtworkIfNeeded(for: source, info: info)
                return
            }
        }
        nowPlaying = NowPlayingInfo()
        artwork = nil
        lastArtworkKey = nil
    }

    func send(_ command: PlaybackCommand) {
        guard let source = activeSource() else { return }
        let action: String
        switch (source.kind, command) {
        case (.music, .togglePlayPause), (.spotify, .togglePlayPause): action = "playpause"
        case (.music, .nextTrack), (.spotify, .nextTrack): action = "next track"
        case (.music, .previousTrack), (.spotify, .previousTrack): action = "previous track"
        case (.vlc, .togglePlayPause): action = "play"
        case (.vlc, .nextTrack): action = "next"
        case (.vlc, .previousTrack): action = "previous"
        }
        NSAppleScript(source: "tell application \"\(source.appName)\" to \(action)")?.executeAndReturnError(nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.refresh()
        }
    }

    /// Nudges playback position by the given number of seconds (negative rewinds).
    func seek(bySeconds delta: Double) {
        seek(toSeconds: nowPlaying.elapsed + delta)
    }

    /// Jumps to an absolute position in the current track (used by the scrub bar).
    func seek(toSeconds seconds: Double) {
        guard let source = activeSource(), nowPlaying.canSeek else { return }
        let target = min(max(seconds, 0), nowPlaying.duration)
        let action: String
        switch source.kind {
        case .music, .spotify: action = "set player position to \(target)"
        case .vlc: action = "set current time to \(Int(target))"
        }
        NSAppleScript(source: "tell application \"\(source.appName)\" to \(action)")?.executeAndReturnError(nil)
        nowPlaying.elapsed = target
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.refresh()
        }
    }

    private func activeSource() -> MusicSource? {
        sources.first { isRunning($0.bundleID) }
    }

    private func isRunning(_ bundleID: String) -> Bool {
        NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleID }
    }

    private func query(_ source: MusicSource) -> NowPlayingInfo? {
        switch source.kind {
        case .music: return queryMusicOrSpotify(appName: source.appName, durationInMilliseconds: false)
        case .spotify: return queryMusicOrSpotify(appName: source.appName, durationInMilliseconds: true)
        case .vlc: return queryVLC()
        }
    }

    private func queryVLC() -> NowPlayingInfo? {
        let source = """
        tell application "VLC"
            if playing then
                return (name of current item) & "\u{1}" & "VLC" & "\u{1}" & "true"
            else
                return ""
            end if
        end tell
        """
        guard let script = NSAppleScript(source: source) else { return nil }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        guard error == nil, let value = result.stringValue, !value.isEmpty else { return nil }
        let parts = value.components(separatedBy: "\u{1}")
        guard parts.count == 3 else { return nil }
        var info = NowPlayingInfo()
        info.title = parts[0]
        info.artist = parts[1]
        info.isPlaying = parts[2] == "true"
        return info
    }

    private func queryMusicOrSpotify(appName: String, durationInMilliseconds: Bool) -> NowPlayingInfo? {
        let durationExpr = durationInMilliseconds ? "(duration of current track) / 1000" : "(duration of current track)"
        let source = """
        tell application "\(appName)"
            if player state is playing or player state is paused then
                set trackName to name of current track
                set trackArtist to artist of current track
                set playingFlag to (player state is playing)
                set elapsedTime to player position
                set totalTime to \(durationExpr)
                return trackName & "\u{1}" & trackArtist & "\u{1}" & (playingFlag as string) & "\u{1}" & (elapsedTime as string) & "\u{1}" & (totalTime as string)
            else
                return ""
            end if
        end tell
        """
        guard let script = NSAppleScript(source: source) else { return nil }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        guard error == nil, let value = result.stringValue, !value.isEmpty else { return nil }
        let parts = value.components(separatedBy: "\u{1}")
        guard parts.count == 5 else { return nil }
        var info = NowPlayingInfo()
        info.title = parts[0]
        info.artist = parts[1]
        info.isPlaying = parts[2] == "true"
        info.elapsed = Double(parts[3]) ?? 0
        info.duration = Double(parts[4]) ?? 0
        return info
    }

    private func updateArtworkIfNeeded(for source: MusicSource, info: NowPlayingInfo) {
        let key = "\(source.appName)|\(info.title)|\(info.artist)"
        guard key != lastArtworkKey else { return }
        lastArtworkKey = key
        artwork = nil

        switch source.kind {
        case .spotify: fetchSpotifyArtwork()
        case .music: fetchAppleMusicArtwork()
        case .vlc: break
        }
    }

    private func fetchSpotifyArtwork() {
        Task.detached { [weak self] in
            guard let script = NSAppleScript(source: "tell application \"Spotify\" to artwork url of current track") else { return }
            var error: NSDictionary?
            let result = script.executeAndReturnError(&error)
            guard error == nil, let urlString = result.stringValue, let url = URL(string: urlString) else { return }
            guard let (data, _) = try? await URLSession.shared.data(from: url), let image = NSImage(data: data) else { return }
            await MainActor.run { self?.artwork = image }
        }
    }

    private func fetchAppleMusicArtwork() {
        Task.detached { [weak self] in
            guard let script = NSAppleScript(source: "tell application \"Music\" to get data of artwork 1 of current track") else { return }
            var error: NSDictionary?
            let result = script.executeAndReturnError(&error)
            guard error == nil else { return }
            let data = result.data
            guard !data.isEmpty, let image = NSImage(data: data) else { return }
            await MainActor.run { self?.artwork = image }
        }
    }
}
