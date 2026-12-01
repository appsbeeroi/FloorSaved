import SwiftUI

enum ActionTone {
    case primary
    case secondary
    case success
    case danger
}

struct FloorActionButton: View {
    let title: String
    var systemImage: String?
    var tone: ActionTone = .primary
    var sound: SoundEffect? = .tap
    var isEnabled = true
    let action: () -> Void

    @State private var taps = 0

    var body: some View {
        Button {
            taps += 1
            if let sound {
                SoundPlayer.shared.play(sound)
            }
            action()
        } label: {
            label
        }
        .buttonStyle(PressableStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .sensoryFeedback(.impact(weight: .light), trigger: taps)
    }

    private var label: some View {
        HStack(spacing: 10) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .bold))
            }
            Text(title)
                .font(FloorFont.strong(16))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(foreground)
        .frame(maxWidth: .infinity, minHeight: 56)
        .padding(.horizontal, 22)
        .padding(.vertical, 4)
        .background(background)
    }

    private var foreground: Color {
        switch tone {
        case .primary: .textPrimary
        case .secondary: .textPrimary
        case .success: .backdrop
        case .danger: .berry
        }
    }

    @ViewBuilder
    private var background: some View {
        let shape = TicketShape(cornerRadius: 18, notchRadius: 6)
        switch tone {
        case .primary:
            shape
                .fill(LinearGradient(colors: [.berry, .grape], startPoint: .leading, endPoint: .trailing))
                .overlay(shape.stroke(Color.white.opacity(0.28), lineWidth: 1))
                .shadow(color: .berry.opacity(0.45), radius: 16, y: 8)
        case .secondary:
            shape
                .fill(Color.surfaceRaised.opacity(0.85))
                .overlay(shape.stroke(Color.hairline, lineWidth: 1))
        case .success:
            shape
                .fill(LinearGradient(colors: [.spearmint, .frost], startPoint: .leading, endPoint: .trailing))
                .overlay(shape.stroke(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: .spearmint.opacity(0.4), radius: 16, y: 8)
        case .danger:
            shape
                .fill(Color.berryDeep.opacity(0.18))
                .overlay(shape.stroke(Color.berry.opacity(0.7), lineWidth: 1))
        }
    }
}
