import SwiftUI

struct MusicPlayerView: View {
    @StateObject private var controller = NowPlayingScriptController()
    @State private var dragFraction: CGFloat?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                artworkView
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 1) {
                    Text(controller.nowPlaying.hasContent ? controller.nowPlaying.title : "Nothing Playing")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(controller.nowPlaying.hasContent ? controller.nowPlaying.artist : "Play something in Music or Spotify")
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }
                Spacer()
            }

            if controller.nowPlaying.canSeek {
                VStack(spacing: 2) {
                    GeometryReader { proxy in
                        let width = proxy.size.width
                        let fraction = dragFraction ?? progressFraction
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.18))
                                .frame(height: 5)
                            Capsule()
                                .fill(NotchWidget.music.accentColor)
                                .frame(width: max(6, width * fraction), height: 5)
                            Circle()
                                .fill(NotchWidget.music.accentColor)
                                .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1))
                                .frame(width: 14, height: 14)
                                .offset(x: width * fraction - 7)
                                .shadow(color: .black.opacity(0.4), radius: 2)
                        }
                        .frame(maxHeight: .infinity, alignment: .center)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    dragFraction = min(max(value.location.x / width, 0), 1)
                                }
                                .onEnded { value in
                                    let fraction = min(max(value.location.x / width, 0), 1)
                                    controller.seek(toSeconds: fraction * controller.nowPlaying.duration)
                                    dragFraction = nil
                                }
                        )
                    }
                    .frame(height: 22)

                    HStack {
                        Text(timeString(controller.nowPlaying.elapsed))
                        Spacer()
                        Text(timeString(controller.nowPlaying.duration))
                    }
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.45))
                }
            }

            HStack(spacing: 12) {
                Button { controller.seek(bySeconds: -10) } label: {
                    Image(systemName: "gobackward.10")
                }
                .foregroundStyle(.white.opacity(controller.nowPlaying.canSeek ? 1 : 0.3))
                .disabled(!controller.nowPlaying.canSeek)

                Button { controller.send(.previousTrack) } label: {
                    Image(systemName: "backward.fill")
                }
                .foregroundStyle(.white)

                Button { controller.send(.togglePlayPause) } label: {
                    Image(systemName: controller.nowPlaying.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 14))
                }
                .foregroundStyle(NotchWidget.music.accentColor)

                Button { controller.send(.nextTrack) } label: {
                    Image(systemName: "forward.fill")
                }
                .foregroundStyle(.white)

                Button { controller.seek(bySeconds: 10) } label: {
                    Image(systemName: "goforward.10")
                }
                .foregroundStyle(.white.opacity(controller.nowPlaying.canSeek ? 1 : 0.3))
                .disabled(!controller.nowPlaying.canSeek)

                Spacer()
            }
            .font(.system(size: 11))
            .buttonStyle(.plain)
        }
        .onAppear { controller.refresh() }
    }

    private var progressFraction: CGFloat {
        guard controller.nowPlaying.duration > 0 else { return 0 }
        return CGFloat(controller.nowPlaying.elapsed / controller.nowPlaying.duration)
    }

    private func timeString(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    @ViewBuilder
    private var artworkView: some View {
        if let artwork = controller.artwork {
            Image(nsImage: artwork)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(NotchWidget.music.accentColor.opacity(0.18))
                .overlay {
                    Image(systemName: "music.note")
                        .foregroundStyle(NotchWidget.music.accentColor)
                        .font(.system(size: 14))
                }
        }
    }
}
