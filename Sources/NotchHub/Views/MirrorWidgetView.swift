import SwiftUI

struct MirrorWidgetView: View {
    @StateObject private var camera = CameraController()

    var body: some View {
        Group {
            if camera.isAuthorized {
                CameraPreviewView(session: camera.session)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(NotchWidget.mirror.accentColor.opacity(0.6), lineWidth: 1.5)
                    )
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.white.opacity(0.4))
                    Text(camera.errorMessage ?? "Requesting camera access…")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 260)
                    if camera.errorMessage != nil {
                        Button("Open Settings") {
                            camera.openPrivacySettings()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 7).fill(Color.white.opacity(0.14)))
                        .foregroundStyle(.white)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
    }
}
