import AVFoundation
import AppKit

@MainActor
final class CameraController: ObservableObject {
    @Published var isAuthorized = false
    @Published var errorMessage: String?

    let session = AVCaptureSession()
    private var isConfigured = false

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
            configureIfNeeded()
            beginSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    self?.isAuthorized = granted
                    if granted {
                        self?.configureIfNeeded()
                        self?.beginSession()
                    } else {
                        self?.errorMessage = "Camera access denied."
                    }
                }
            }
        default:
            isAuthorized = false
            errorMessage = "Camera access is off for NotchHub. Enable it in System Settings > Privacy & Security > Camera."
        }
    }

    func stop() {
        let session = session
        guard session.isRunning else { return }
        Task.detached(priority: .userInitiated) {
            session.stopRunning()
        }
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true
        session.beginConfiguration()
        session.sessionPreset = .medium
        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                ?? AVCaptureDevice.default(for: .video),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            errorMessage = "No camera found."
            return
        }
        session.addInput(input)
        session.commitConfiguration()
    }

    private func beginSession() {
        let session = session
        guard !session.isRunning else { return }
        Task.detached(priority: .userInitiated) {
            session.startRunning()
        }
    }

    func openPrivacySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
            NSWorkspace.shared.open(url)
        }
    }
}
