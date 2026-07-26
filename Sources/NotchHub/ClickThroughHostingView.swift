import AppKit
import SwiftUI

/// A hosting view that only accepts mouse events inside a rounded-rect region
/// matching the currently visible pill/panel shape. Everywhere else, hit-testing
/// returns nil so clicks and hover pass straight through to whatever is behind
/// the window (desktop, other app windows, menu bar extras, etc).
final class ClickThroughHostingView<Content: View>: NSHostingView<Content> {
    /// Called on every hit-test to get the current size of the visible shape
    /// (centered horizontally, anchored to the top edge of the window).
    var visibleSizeProvider: (() -> CGSize)?

    override func hitTest(_ point: NSPoint) -> NSView? {
        let bounds = self.bounds
        let visibleSize = visibleSizeProvider?() ?? .zero
        let visibleRect = CGRect(
            x: (bounds.width - visibleSize.width) / 2,
            y: bounds.height - visibleSize.height,
            width: visibleSize.width,
            height: visibleSize.height
        )
        guard visibleRect.contains(point) else { return nil }
        return super.hitTest(point)
    }
}
