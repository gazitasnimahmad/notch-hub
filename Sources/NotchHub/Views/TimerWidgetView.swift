import SwiftUI

struct TimerWidgetView: View {
    @ObservedObject var timer: PomodoroTimer
    private let presets = [5, 15, 25, 45]

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: timer.progress)
                    .stroke(NotchWidget.timer.accentColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.3), value: timer.progress)
                Text(timer.displayString)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
            .frame(width: 68, height: 68)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 5) {
                    ForEach(presets, id: \.self) { minutes in
                        Button("\(minutes)m") {
                            timer.setPreset(minutes: minutes)
                        }
                        .buttonStyle(PresetButtonStyle())
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        timer.toggle()
                    } label: {
                        Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                            .frame(width: 30, height: 24)
                    }
                    .buttonStyle(PresetButtonStyle(prominent: true))

                    Button {
                        timer.reset()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .frame(width: 30, height: 24)
                    }
                    .buttonStyle(PresetButtonStyle())
                }
            }
            Spacer()
        }
    }
}

private struct PresetButtonStyle: ButtonStyle {
    var prominent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .fill(prominent ? NotchWidget.timer.accentColor.opacity(configuration.isPressed ? 0.7 : 1) : Color.white.opacity(configuration.isPressed ? 0.22 : 0.12))
            )
    }
}
