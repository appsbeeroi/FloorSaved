import SwiftUI

struct EmptyStateBlock<Actions: View>: View {
    let art: ImageResource
    let title: String
    let message: String
    @ViewBuilder var actions: () -> Actions

    @State private var isFloating = false

    var body: some View {
        VStack(spacing: 18) {
            illustration
            texts
            actions()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity)
        .glassPanel(cornerRadius: 30)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                isFloating = true
            }
        }
    }

    private var illustration: some View {
        Image(art)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 240)
            .offset(y: isFloating ? -5 : 5)
            .accessibilityHidden(true)
    }

    private var texts: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(FloorFont.title(22))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(FloorFont.regular(15))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
