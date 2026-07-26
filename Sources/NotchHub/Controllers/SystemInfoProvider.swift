import AppKit
import Combine
import CoreWLAN
import IOKit.ps

// Well-known NX system-defined key codes for brightness, from
// <IOKit/hidsystem/ev_keymap.h> (no public Swift module for that header).
private let NX_KEYTYPE_BRIGHTNESS_UP: Int32 = 2
private let NX_KEYTYPE_BRIGHTNESS_DOWN: Int32 = 3

@MainActor
final class SystemInfoProvider: ObservableObject {
    @Published private(set) var batteryPercent: Int = 100
    @Published private(set) var isCharging: Bool = false
    @Published private(set) var wifiName: String?
    @Published private(set) var wifiOn: Bool = false
    @Published var volume: Double = 50 {
        didSet {
            guard !suppressVolumeWrite, oldValue != volume else { return }
            setSystemVolume(Int(volume))
        }
    }

    private var suppressVolumeWrite = false
    private var pollTimer: Timer?

    init() {
        refresh()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func refresh() {
        refreshBattery()
        refreshWifi()
        refreshVolume()
    }

    private func refreshBattery() {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              let first = sources.first,
              let description = IOPSGetPowerSourceDescription(snapshot, first)?.takeUnretainedValue() as? [String: Any]
        else { return }

        let capacity = description[kIOPSCurrentCapacityKey] as? Int ?? batteryPercent
        let maxCapacity = description[kIOPSMaxCapacityKey] as? Int ?? 100
        batteryPercent = maxCapacity > 0 ? Int((Double(capacity) / Double(maxCapacity)) * 100) : capacity
        isCharging = (description[kIOPSPowerSourceStateKey] as? String) == kIOPSACPowerValue
    }

    private func refreshWifi() {
        guard let interface = CWWiFiClient.shared().interface() else {
            wifiOn = false
            wifiName = nil
            return
        }
        wifiOn = interface.powerOn()
        wifiName = interface.ssid()
    }

    private func refreshVolume() {
        guard let script = NSAppleScript(source: "output volume of (get volume settings)") else { return }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        guard error == nil else { return }
        suppressVolumeWrite = true
        volume = Double(result.int32Value)
        suppressVolumeWrite = false
    }

    private func setSystemVolume(_ value: Int) {
        NSAppleScript(source: "set volume output volume \(value)")?.executeAndReturnError(nil)
    }

    func nudgeBrightness(up: Bool) {
        postBrightnessKey(up: up)
    }

    func toggleAppearance() {
        let source = "tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode"
        NSAppleScript(source: source)?.executeAndReturnError(nil)
    }

    // The old CGSession -suspend helper is gone on recent macOS versions, so
    // locking now works by simulating the standard Lock Screen shortcut
    // (Control-Command-Q) via System Events. That requires NotchHub to be
    // granted Accessibility access once in System Settings.
    func lockScreen() {
        let source = """
        tell application "System Events"
            keystroke "q" using {control down, command down}
        end tell
        """
        NSAppleScript(source: source)?.executeAndReturnError(nil)
    }

    func sleepDisplay() {
        run("/usr/bin/pmset", args: ["displaysleepnow"])
    }

    @Published private(set) var isCaffeinated = false
    private var caffeinateProcess: Process?

    func toggleCaffeinate() {
        if let process = caffeinateProcess, process.isRunning {
            process.terminate()
            caffeinateProcess = nil
            isCaffeinated = false
        } else {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
            process.arguments = ["-d", "-i"]
            try? process.run()
            caffeinateProcess = process
            isCaffeinated = true
        }
    }

    private func run(_ path: String, args: [String]) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = args
        try? process.run()
    }

    private func postBrightnessKey(up: Bool) {
        let keyCode = up ? NX_KEYTYPE_BRIGHTNESS_UP : NX_KEYTYPE_BRIGHTNESS_DOWN

        func post(down: Bool) {
            let flags: NSEvent.ModifierFlags = down ? NSEvent.ModifierFlags(rawValue: 0xa00) : NSEvent.ModifierFlags(rawValue: 0xb00)
            let data1 = Int((Int(keyCode) << 16) | (down ? 0xa00 : 0xb00))
            guard let event = NSEvent.otherEvent(
                with: .systemDefined,
                location: .zero,
                modifierFlags: flags,
                timestamp: 0,
                windowNumber: 0,
                context: nil,
                subtype: 8,
                data1: data1,
                data2: -1
            ), let cgEvent = event.cgEvent else { return }
            cgEvent.post(tap: .cghidEventTap)
        }

        post(down: true)
        post(down: false)
    }
}
