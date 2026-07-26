import AppKit

@MainActor
final class ClipboardController: ObservableObject {
    @Published private(set) var items: [String] = []
    @Published var justCopied: String?

    private var lastChangeCount = NSPasteboard.general.changeCount
    private var pollTimer: Timer?
    private let maxItems = 8

    init() {
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.poll() }
        }
    }

    private func poll() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        guard let string = pasteboard.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !string.isEmpty else { return }
        items.removeAll { $0 == string }
        items.insert(string, at: 0)
        if items.count > maxItems {
            items.removeLast(items.count - maxItems)
        }
    }

    func copy(_ item: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item, forType: .string)
        lastChangeCount = pasteboard.changeCount

        justCopied = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            if self?.justCopied == item {
                self?.justCopied = nil
            }
        }
    }

    func clear() {
        items.removeAll()
    }
}
