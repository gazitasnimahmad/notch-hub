import SwiftUI
import AppKit

let canvasWidth: CGFloat = 660
let canvasHeight: CGFloat = 420

@ViewBuilder
func bar(_ height: CGFloat) -> some View {
    RoundedRectangle(cornerRadius: 1.5)
        .fill(
            LinearGradient(
                colors: [Color(red: 0.32, green: 0.86, blue: 0.72), Color(red: 0.36, green: 0.62, blue: 1.0)],
                startPoint: .bottom, endPoint: .top
            )
        )
        .frame(width: 4, height: height)
}

@MainActor
func makeBackground() -> NSImage {
    let view = ZStack {
        LinearGradient(
            colors: [Color(red: 0.10, green: 0.08, blue: 0.15), Color(red: 0.02, green: 0.02, blue: 0.05)],
            startPoint: .top, endPoint: .bottom
        )

        VStack(spacing: 10) {
            HStack(spacing: 3) {
                bar(14)
                bar(9)
                bar(18)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.black))
            .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))

            Text("NotchHub")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Music · Timer · Mirror · System · Clipboard — behind your notch")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

        Image(systemName: "arrow.right")
            .font(.system(size: 32, weight: .light))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color(red: 0.32, green: 0.86, blue: 0.72), Color(red: 0.36, green: 0.62, blue: 1.0)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .padding(.bottom, 55)

        VStack {
            Spacer()
            Text("First launch: right-click → Open (unsigned build)")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(.bottom, 16)
    }
    .frame(width: canvasWidth, height: canvasHeight)

    let renderer = ImageRenderer(content: view)
    renderer.scale = 1
    return renderer.nsImage ?? NSImage(size: NSSize(width: canvasWidth, height: canvasHeight))
}

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "background.png"
let image = MainActor.assumeIsolated { makeBackground() }

guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Failed to render background PNG")
}

try png.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath)")
