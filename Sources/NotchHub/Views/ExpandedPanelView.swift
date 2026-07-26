import SwiftUI

struct ExpandedPanelView: View {
    @ObservedObject var viewModel: NotchViewModel

    var body: some View {
        VStack(spacing: 0) {
            WidgetTabBar(viewModel: viewModel)
                .padding(.top, max(8, viewModel.notchHeight + 4))
                .padding(.horizontal, 12)

            Divider()
                .overlay(Color.white.opacity(0.08))
                .padding(.top, 6)

            ZStack {
                switch viewModel.selectedWidget {
                case .music:
                    MusicPlayerView()
                case .timer:
                    TimerWidgetView(timer: viewModel.pomodoroTimer)
                case .mirror:
                    MirrorWidgetView()
                case .system:
                    SystemHUDView()
                case .clipboard:
                    ClipboardWidgetView(controller: viewModel.clipboardController)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity.combined(with: .scale(scale: 0.97)))
            .animation(.easeInOut(duration: 0.18), value: viewModel.selectedWidget)
        }
    }
}

struct WidgetTabBar: View {
    @ObservedObject var viewModel: NotchViewModel
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(NotchWidget.allCases) { widget in
                Button {
                    viewModel.select(widget)
                } label: {
                    Image(systemName: widget.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(viewModel.selectedWidget == widget ? widget.accentColor : .white.opacity(0.45))
                        .frame(width: 30, height: 22)
                        .background {
                            if viewModel.selectedWidget == widget {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(widget.accentColor.opacity(0.2))
                                    .matchedGeometryEffect(id: "tab", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }
}
