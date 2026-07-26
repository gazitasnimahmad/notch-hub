import Foundation
import Combine
import UserNotifications

@MainActor
final class PomodoroTimer: ObservableObject {
    @Published private(set) var remaining: TimeInterval = 25 * 60
    @Published private(set) var duration: TimeInterval = 25 * 60
    @Published private(set) var isRunning = false

    private var ticker: Timer?

    var progress: Double {
        guard duration > 0 else { return 0 }
        return 1 - (remaining / duration)
    }

    var displayString: String {
        let total = max(0, Int(remaining.rounded()))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    func setPreset(minutes: Int) {
        pause()
        duration = TimeInterval(minutes * 60)
        remaining = duration
    }

    func toggle() {
        isRunning ? pause() : start()
    }

    func start() {
        guard remaining > 0 else { return }
        isRunning = true
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    func pause() {
        isRunning = false
        ticker?.invalidate()
        ticker = nil
    }

    func reset() {
        pause()
        remaining = duration
    }

    private func tick() {
        guard remaining > 0 else {
            finish()
            return
        }
        remaining -= 1
        if remaining <= 0 {
            finish()
        }
    }

    private func finish() {
        pause()
        remaining = 0
        let content = UNMutableNotificationContent()
        content.title = "Time's up"
        content.body = "Your NotchHub timer finished."
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
