import SwiftUI

struct NotchView: View {
    @ObservedObject var viewModel: NotchViewModel

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                background
                glow
                content
            }
            .frame(width: viewModel.currentSize.width, height: viewModel.currentSize.height)
            .clipShape(shape)
            .overlay(shape.stroke(Color.white.opacity(0.16), lineWidth: 1))
            .shadow(color: .black.opacity(viewModel.isExpanded ? 0.45 : 0), radius: 24, y: 14)
            .onHover { hovering in
                if hovering {
                    viewModel.hoverEntered()
                } else {
                    viewModel.hoverExited()
                }
            }

            Spacer(minLength: 0)
        }
        .frame(width: viewModel.expandedSize.width, height: viewModel.expandedSize.height, alignment: .top)
    }

    private var background: some View {
        LinearGradient(
            colors: [Color(red: 0.09, green: 0.07, blue: 0.13), Color(red: 0.02, green: 0.02, blue: 0.04)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    @ViewBuilder
    private var glow: some View {
        if viewModel.isExpanded {
            Circle()
                .fill(viewModel.selectedWidget.accentColor)
                .frame(width: 170, height: 170)
                .blur(radius: 50)
                .opacity(0.28)
                .offset(x: -70, y: -30)
                .animation(.easeInOut(duration: 0.35), value: viewModel.selectedWidget)
        }
    }

    private var shape: UnevenRoundedRectangle {
        let radius: CGFloat = viewModel.isExpanded ? 24 : 14
        return UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: radius,
            bottomTrailingRadius: radius,
            topTrailingRadius: 0
        )
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isExpanded {
            ExpandedPanelView(viewModel: viewModel)
                .transition(.opacity)
        } else {
            PillView()
                .transition(.opacity)
        }
    }
}
