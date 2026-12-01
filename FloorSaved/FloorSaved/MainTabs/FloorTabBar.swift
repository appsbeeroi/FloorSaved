import SwiftUI

struct FloorTabBar: View {
    let tabs: [MainTab]
    let selected: MainTab
    let onSelect: (MainTab) -> Void

    @Namespace private var highlight

    var body: some View {
        HStack(spacing: 4) {
            ForEach(tabs) { tab in
                item(tab)
            }
        }
        .padding(6)
        .background(panel)
        .padding(.horizontal, 16)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var panel: some View {
        Capsule()
            .fill(Color.surface.opacity(0.96))
            .overlay {
                Capsule()
                    .strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.25), .white.opacity(0.04)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.5), radius: 24, y: 12)
    }

    private func item(_ tab: MainTab) -> some View {
        let isOn = tab == selected
        return Button {
            onSelect(tab)
        } label: {
            HStack(spacing: 8) {
                Image(isOn ? tab.selectedIcon : tab.icon)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 26, height: 26)
                if isOn {
                    Text(tab.title)
                        .font(FloorFont.strong(14))
                        .fixedSize()
                        .transition(.opacity.combined(with: .scale(scale: 0.6, anchor: .leading)))
                }
            }
            .foregroundStyle(isOn ? Color.textPrimary : Color.textTertiary)
            .padding(.horizontal, isOn ? 16 : 0)
            .frame(minWidth: 50, maxWidth: isOn ? .infinity : 50, minHeight: 52)
            .background {
                if isOn {
                    selectedPill(tab)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle(pressedScale: 0.9))
        .layoutPriority(isOn ? 1 : 0)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func selectedPill(_ tab: MainTab) -> some View {
        TicketShape(cornerRadius: 22, notchRadius: 5)
            .fill(LinearGradient(colors: [.berry, .grape], startPoint: .leading, endPoint: .trailing))
            .overlay(TicketShape(cornerRadius: 22, notchRadius: 5).stroke(Color.white.opacity(0.3), lineWidth: 1))
            .overlay(alignment: .top) {
                Circle()
                    .fill(tab.glow)
                    .frame(width: 6, height: 6)
                    .shadow(color: tab.glow, radius: 6)
                    .offset(y: -10)
            }
            .shadow(color: .berry.opacity(0.45), radius: 12, y: 6)
            .matchedGeometryEffect(id: "highlight", in: highlight)
    }
}
