import SwiftUI

struct ClipboardWidgetView: View {
    @ObservedObject var controller: ClipboardController

    var body: some View {
        if controller.items.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "doc.on.clipboard")
                    .font(.system(size: 20))
                    .foregroundStyle(.white.opacity(0.35))
                Text("Copy some text to see it here")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(controller.items, id: \.self) { item in
                        Button {
                            controller.copy(item)
                        } label: {
                            HStack {
                                Text(item)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.9))
                                    .lineLimit(1)
                                Spacer()
                                if controller.justCopied == item {
                                    Text("Copied")
                                        .font(.system(size: 9, weight: .medium))
                                        .foregroundStyle(NotchWidget.clipboard.accentColor)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.08)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
