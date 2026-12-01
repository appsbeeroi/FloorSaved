import SwiftUI

@Observable
final class MainTabsViewModel {
    private(set) var selected: MainTab = .ticket
    private(set) var arrivalTab: MainTab?
    private(set) var isTravelling = false

    @ObservationIgnored private var arrivalTask: Task<Void, Never>?

    let tabs = MainTab.allCases

    func select(_ tab: MainTab) {
        guard tab != selected else { return }
        SoundPlayer.shared.play(.tabSwitch)
        withAnimation(.spring(response: 0.62, dampingFraction: 0.84)) {
            selected = tab
            isTravelling = true
            arrivalTab = tab
        }
        arrivalTask?.cancel()
        arrivalTask = Task {
            try? await Task.sleep(for: .milliseconds(420))
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                isTravelling = false
            }
            try? await Task.sleep(for: .milliseconds(520))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                arrivalTab = nil
            }
        }
    }

    func isSelected(_ tab: MainTab) -> Bool {
        tab == selected
    }

    func offset(for tab: MainTab, height: CGFloat) -> CGFloat {
        CGFloat(tab.rawValue - selected.rawValue) * (height + 28)
    }

    func scale(for tab: MainTab) -> CGFloat {
        if tab == selected {
            return isTravelling ? 0.92 : 1
        }
        return 0.86
    }

    func cornerRadius(for tab: MainTab) -> CGFloat {
        tab == selected && !isTravelling ? 0 : 44
    }
}
