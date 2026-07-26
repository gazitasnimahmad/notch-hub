import SwiftUI

/// The idle, collapsed state: a small pill flush with the notch, with a gentle
/// "breathing" equalizer animation so the app reads as alive without being loud.
struct PillView: View {
    @State private var animate = false

    var body: some View {
        HStack(spacing: 6) {
            EqualizerBars(animate: animate)
                .frame(width: 14, height: 12)
            Text("NotchHub")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { animate = true }
    }
}

private struct EqualizerBars: View {
    let animate: Bool
    private let bars = 3

    private let gradient = LinearGradient(
        colors: [Color(red: 0.32, green: 0.86, blue: 0.72), Color(red: 0.36, green: 0.62, blue: 1.0)],
        startPoint: .bottom,
        endPoint: .top
    )

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<bars, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(gradient)
                    .frame(width: 2.5)
                    .frame(height: animate ? heights[i] : 3)
                    .animation(
                        .easeInOut(duration: 0.5)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.15),
                        value: animate
                    )
            }
        }
    }

    private var heights: [CGFloat] { [10, 6, 12] }
}
