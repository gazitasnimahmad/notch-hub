import AppKit
import SwiftUI

@MainActor
final class NotchWindowController {
    private var panel: NotchPanel!
    private let viewModel: NotchViewModel

    init(viewModel: NotchViewModel) {
        self.viewModel = viewModel
        setUp()
    }

    private func targetScreen() -> NSScreen {
        // Prefer the built-in display that actually reports a notch cutout;
        // fall back to the main screen if none is found (e.g. external monitor only).
        NSScreen.screens.first(where: { $0.auxiliaryTopLeftArea != nil }) ?? NSScreen.main ?? NSScreen.screens[0]
    }

    private func setUp() {
        let screen = targetScreen()
        if screen.safeAreaInsets.top > 0 {
            viewModel.notchHeight = screen.safeAreaInsets.top
        }
        let width = viewModel.expandedSize.width
        let height = viewModel.expandedSize.height
        let originX = screen.frame.midX - width / 2
        let originY = screen.frame.maxY - height
        let frame = NSRect(x: originX, y: originY, width: width, height: height)

        panel = NotchPanel(contentRect: frame)

        let rootView = NotchView(viewModel: viewModel)
        let hosting = ClickThroughHostingView(rootView: rootView)
        hosting.visibleSizeProvider = { [weak viewModel] in
            viewModel?.currentSize ?? .zero
        }
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        hosting.autoresizingMask = [.width, .height]

        panel.contentView = hosting
        panel.orderFrontRegardless()
    }

    func repositionForScreenChange() {
        let screen = targetScreen()
        let width = viewModel.expandedSize.width
        let height = viewModel.expandedSize.height
        let originX = screen.frame.midX - width / 2
        let originY = screen.frame.maxY - height
        panel.setFrame(NSRect(x: originX, y: originY, width: width, height: height), display: true)
    }
}
