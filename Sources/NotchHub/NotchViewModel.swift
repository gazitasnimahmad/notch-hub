import SwiftUI
import Combine

enum NotchWidget: String, CaseIterable, Identifiable {
    case music = "Music"
    case timer = "Timer"
    case mirror = "Mirror"
    case system = "System"
    case clipboard = "Clipboard"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .music: return "music.note"
        case .timer: return "timer"
        case .mirror: return "camera.fill"
        case .system: return "gauge.with.dots.needle.50percent"
        case .clipboard: return "doc.on.clipboard.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .music: return Color(red: 1.0, green: 0.28, blue: 0.53) // hot pink
        case .timer: return Color(red: 1.0, green: 0.58, blue: 0.16) // amber
        case .mirror: return Color(red: 0.36, green: 0.62, blue: 1.0) // sky blue
        case .system: return Color(red: 0.32, green: 0.86, blue: 0.72) // mint
        case .clipboard: return Color(red: 0.68, green: 0.48, blue: 1.0) // violet
        }
    }
}

@MainActor
final class NotchViewModel: ObservableObject {
    @Published var isExpanded: Bool = false
    @Published var selectedWidget: NotchWidget = .music
    /// Height of the physical notch cutout on the target display, so expanded
    /// content can clear it instead of rendering (invisibly) behind it.
    @Published var notchHeight: CGFloat = 32

    // Owned here (not by the widget views) so state survives collapse/expand,
    // since the widget views themselves are torn down whenever the panel collapses.
    let pomodoroTimer = PomodoroTimer()
    let clipboardController = ClipboardController()

    let collapsedSize = CGSize(width: 190, height: 30)
    // Expanded panel size
    let expandedSize = CGSize(width: 330, height: 250)

    var currentSize: CGSize {
        isExpanded ? expandedSize : collapsedSize
    }

    private var collapseWorkItem: DispatchWorkItem?

    func hoverEntered() {
        collapseWorkItem?.cancel()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
            isExpanded = true
        }
    }

    func hoverExited() {
        collapseWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                self?.isExpanded = false
            }
        }
        collapseWorkItem = work
        // Small grace period so moving between the pill and the panel content doesn't flicker-collapse.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }

    func select(_ widget: NotchWidget) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedWidget = widget
        }
    }
}
