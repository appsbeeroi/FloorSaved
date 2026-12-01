import SwiftUI

struct MainTabsView: View {
    @State private var viewModel = MainTabsViewModel()

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(viewModel.tabs) { tab in
                    floor(for: tab, height: proxy.size.height)
                }
            }
        }
        .overlay(alignment: .top) {
            arrivalBoard
        }
        .overlay(alignment: .bottom) {
            tabBar
        }
        .background(Color.backdrop.ignoresSafeArea())
    }

    private func floor(for tab: MainTab, height: CGFloat) -> some View {
        let isSelected = viewModel.isSelected(tab)
        return screen(for: tab)
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 84)
            }
            .floorBackdrop(.screen)
            .mask {
                RoundedRectangle(cornerRadius: viewModel.cornerRadius(for: tab), style: .continuous)
                    .ignoresSafeArea()
            }
            .scaleEffect(viewModel.scale(for: tab))
            .offset(y: viewModel.offset(for: tab, height: height))
            .allowsHitTesting(isSelected)
            .accessibilityHidden(!isSelected)
            .zIndex(isSelected ? 1 : 0)
    }

    @ViewBuilder
    private func screen(for tab: MainTab) -> some View {
        switch tab {
        case .ticket:
            TicketView()
        case .walk:
            WalkView(onOpenTicket: { viewModel.select(.ticket) })
        case .garages:
            GaragesView()
        case .cleared:
            ClearedView(onParkAgain: { viewModel.select(.ticket) })
        }
    }

    @ViewBuilder
    private var arrivalBoard: some View {
        if let tab = viewModel.arrivalTab {
            HStack(spacing: 10) {
                Circle()
                    .fill(tab.glow)
                    .frame(width: 8, height: 8)
                    .shadow(color: tab.glow, radius: 6)
                Text(tab.levelMark)
                    .font(FloorFont.display(16))
                    .foregroundStyle(Color.gold)
                Text(tab.title.uppercased())
                    .font(FloorFont.strong(12))
                    .tracking(2)
                    .foregroundStyle(Color.textPrimary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Capsule().fill(Color.surface.opacity(0.95)))
            .overlay(Capsule().strokeBorder(tab.glow.opacity(0.5), lineWidth: 1))
            .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
            .padding(.top, 6)
            .transition(.move(edge: .top).combined(with: .opacity))
            .allowsHitTesting(false)
        }
    }

    private var tabBar: some View {
        FloorTabBar(tabs: viewModel.tabs, selected: viewModel.selected) { tab in
            viewModel.select(tab)
        }
        .padding(.bottom, 4)
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
