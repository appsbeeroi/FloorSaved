import SwiftUI

struct SwatchPicker: View {
    let title: String
    @Binding var selection: PillarColor?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            caption
            swatches
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.surfaceRaised.opacity(0.6))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1))
        }
    }

    private var caption: some View {
        HStack(spacing: 8) {
            Text(title.uppercased())
                .font(FloorFont.strong(11))
                .tracking(1.6)
                .foregroundStyle(Color.textTertiary)
            Spacer(minLength: 8)
            Text(selection?.title ?? "None")
                .font(FloorFont.strong(13))
                .foregroundStyle(selection?.swatch ?? Color.textTertiary)
                .contentTransition(.opacity)
        }
    }

    private var swatches: some View {
        FlowLayout(spacing: 10) {
            noneSwatch
            ForEach(PillarColor.allCases) { color in
                swatch(color)
            }
        }
    }

    private var noneSwatch: some View {
        Button {
            SoundPlayer.shared.play(.tap)
            selection = nil
        } label: {
            Circle()
                .strokeBorder(Color.textTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                .frame(width: 34, height: 34)
                .overlay(Image(systemName: "slash.circle").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.textTertiary))
                .padding(3)
                .overlay(ring(isOn: selection == nil, color: .textSecondary))
        }
        .buttonStyle(PressableStyle(pressedScale: 0.88))
        .accessibilityLabel("No color")
    }

    private func swatch(_ color: PillarColor) -> some View {
        Button {
            SoundPlayer.shared.play(.tap)
            selection = color
        } label: {
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.7), color.swatch, color.swatch.opacity(0.85)], center: UnitPoint(x: 0.32, y: 0.28), startRadius: 0, endRadius: 22))
                .frame(width: 34, height: 34)
                .padding(3)
                .overlay(ring(isOn: selection == color, color: color.swatch))
        }
        .buttonStyle(PressableStyle(pressedScale: 0.88))
        .accessibilityLabel(color.title)
    }

    private func ring(isOn: Bool, color: Color) -> some View {
        Circle()
            .strokeBorder(color, lineWidth: 2)
            .opacity(isOn ? 1 : 0)
            .scaleEffect(isOn ? 1 : 0.7)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isOn)
    }
}
