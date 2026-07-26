import SwiftUI

struct SystemHUDView: View {
    @StateObject private var info = SystemInfoProvider()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 20) {
                Label {
                    Text("\(info.batteryPercent)%")
                } icon: {
                    Image(systemName: batteryIcon)
                        .foregroundStyle(batteryColor)
                }

                Label {
                    Text(info.wifiOn ? (info.wifiName ?? "Wi-Fi On") : "Wi-Fi Off")
                        .lineLimit(1)
                } icon: {
                    Image(systemName: info.wifiOn ? "wifi" : "wifi.slash")
                        .foregroundStyle(info.wifiOn ? NotchWidget.mirror.accentColor : .white.opacity(0.4))
                }
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white.opacity(0.85))

            HStack(spacing: 10) {
                Image(systemName: volumeIcon)
                    .foregroundStyle(NotchWidget.system.accentColor)
                    .frame(width: 16)
                Slider(value: $info.volume, in: 0...100)
                    .tint(NotchWidget.system.accentColor)
                Text("\(Int(info.volume))")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 22, alignment: .trailing)
            }

            HStack(spacing: 10) {
                Image(systemName: "sun.max.fill")
                    .foregroundStyle(NotchWidget.timer.accentColor)
                    .frame(width: 16)
                Button { info.nudgeBrightness(up: false) } label: {
                    Image(systemName: "minus")
                        .frame(width: 22, height: 20)
                }
                .buttonStyle(HUDStepperStyle())

                Button { info.nudgeBrightness(up: true) } label: {
                    Image(systemName: "plus")
                        .frame(width: 22, height: 20)
                }
                .buttonStyle(HUDStepperStyle())

                Spacer()

                Button { info.toggleAppearance() } label: {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 32, height: 26)
                }
                .buttonStyle(HUDStepperStyle())
            }

            HStack(spacing: 8) {
                QuickActionButton(systemName: "lock.fill", label: "Lock") {
                    info.lockScreen()
                }
                QuickActionButton(systemName: "moon.fill", label: "Sleep") {
                    info.sleepDisplay()
                }
                QuickActionButton(
                    systemName: "cup.and.saucer.fill",
                    label: "Awake",
                    isActive: info.isCaffeinated,
                    accent: NotchWidget.timer.accentColor
                ) {
                    info.toggleCaffeinate()
                }
                Spacer()
            }
        }
        .foregroundStyle(.white)
    }

    private var batteryIcon: String {
        if isCharging { return "battery.100.bolt" }
        switch info.batteryPercent {
        case ..<20: return "battery.25"
        case ..<60: return "battery.50"
        case ..<90: return "battery.75"
        default: return "battery.100"
        }
    }

    private var isCharging: Bool { info.isCharging }

    private var batteryColor: Color {
        if info.isCharging { return .green }
        return info.batteryPercent < 20 ? .red : NotchWidget.system.accentColor
    }

    private var volumeIcon: String {
        switch info.volume {
        case 0: return "speaker.slash.fill"
        case ..<34: return "speaker.wave.1.fill"
        case ..<67: return "speaker.wave.2.fill"
        default: return "speaker.wave.3.fill"
        }
    }
}

private struct QuickActionButton: View {
    let systemName: String
    let label: String
    var isActive: Bool = false
    var accent: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isActive ? accent : .white.opacity(0.8))
                .frame(width: 40, height: 26)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(isActive ? accent.opacity(0.2) : Color.white.opacity(0.1))
                )
        }
        .buttonStyle(.plain)
        .help(label)
    }
}

private struct HUDStepperStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.24 : 0.12))
            )
    }
}
