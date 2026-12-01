import SwiftUI

struct ScreenHeader<Accessory: View>: View {
    let eyebrow: String
    let title: String
    @ViewBuilder var accessory: () -> Accessory

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                titles
                accessory()
            }
            garland
        }
        .padding(.top, 16)
        .padding(.horizontal, 20)
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(title: eyebrow)
            Text(title)
                .font(FloorFont.title(30))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var garland: some View {
        Image(.garlandLights)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .padding(.horizontal, -8)
            .accessibilityHidden(true)
    }
}

extension ScreenHeader where Accessory == EmptyView {
    init(eyebrow: String, title: String) {
        self.init(eyebrow: eyebrow, title: title) { EmptyView() }
    }
}

struct SheetHeader: View {
    let title: String
    var subtitle: String?
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if let subtitle {
                    SectionLabel(title: subtitle)
                }
                Text(title)
                    .font(FloorFont.title(24))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconCircleButton(systemImage: "xmark", action: onClose)
        }
        .padding(.top, 16)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

struct IconCircleButton: View {
    let systemImage: String
    var tint: Color = .textPrimary
    var isHighlighted = false
    var sound: SoundEffect? = .tap
    let action: () -> Void

    var body: some View {
        Button {
            if let sound {
                SoundPlayer.shared.play(sound)
            }
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isHighlighted ? Color.textPrimary : tint)
                .frame(width: 44, height: 44)
                .background {
                    Circle()
                        .fill(isHighlighted
                              ? AnyShapeStyle(LinearGradient(colors: [.berry, .grape], startPoint: .topLeading, endPoint: .bottomTrailing))
                              : AnyShapeStyle(Color.surfaceRaised.opacity(0.85)))
                }
                .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
        }
        .buttonStyle(PressableStyle(pressedScale: 0.9))
    }
}
