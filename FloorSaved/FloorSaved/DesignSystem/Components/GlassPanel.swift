import SwiftUI

struct GlassPanel: ViewModifier {
    var cornerRadius: CGFloat = 26
    var tint: Color = .surface

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(tint.opacity(0.82))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.22), .hairline.opacity(0.5), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
            }
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = 26, tint: Color = .surface) -> some View {
        modifier(GlassPanel(cornerRadius: cornerRadius, tint: tint))
    }
}
