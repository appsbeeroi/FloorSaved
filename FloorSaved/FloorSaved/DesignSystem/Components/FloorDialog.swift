import SwiftUI

struct FloorDialog: Identifiable {
    let id = UUID()
    var art: ImageResource = .ornament
    var title: String
    var message: String
    var confirmTitle: String
    var confirmTone: ActionTone = .primary
    var confirmSound: SoundEffect? = .tap
    var cancelTitle: String? = "Not now"
    var onConfirm: () -> Void = {}
}

extension View {
    func floorDialog(_ dialog: Binding<FloorDialog?>) -> some View {
        modifier(FloorDialogPresenter(dialog: dialog))
    }
}

private struct FloorDialogPresenter: ViewModifier {
    @Binding var dialog: FloorDialog?

    @State private var presented: FloorDialog?
    @State private var confirmed: FloorDialog?

    func body(content: Content) -> some View {
        content
            .onChange(of: dialog?.id) { _, _ in
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    presented = dialog
                }
            }
            .fullScreenCover(item: $presented, onDismiss: runConfirmed) { item in
                FloorDialogCard(dialog: item) { didConfirm in
                    if didConfirm {
                        confirmed = item
                    }
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        dialog = nil
                    }
                }
                .presentationBackground(.clear)
            }
    }

    private func runConfirmed() {
        let action = confirmed?.onConfirm
        confirmed = nil
        action?()
    }
}

private struct FloorDialogCard: View {
    let dialog: FloorDialog
    let onFinish: (Bool) -> Void

    @State private var isShown = false
    @State private var isFloating = false

    var body: some View {
        ZStack {
            dimmer
            card
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                isShown = true
            }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                isFloating = true
            }
        }
    }

    private var dimmer: some View {
        Color.black
            .opacity(isShown ? 0.6 : 0)
            .ignoresSafeArea()
            .onTapGesture {
                if dialog.cancelTitle != nil {
                    close(confirmed: false)
                }
            }
    }

    private var card: some View {
        VStack(spacing: 0) {
            art
            texts
            actions
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 22)
        .background {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(LinearGradient(colors: [.surfaceRaised, .surface], startPoint: .top, endPoint: .bottom))
                .overlay {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [.white.opacity(0.28), .white.opacity(0.04)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                }
                .padding(.top, 48)
                .shadow(color: .black.opacity(0.4), radius: 30, y: 20)
        }
        .padding(.horizontal, 28)
        .scaleEffect(isShown ? 1 : 0.86)
        .offset(y: isShown ? 0 : 40)
        .opacity(isShown ? 1 : 0)
    }

    private var art: some View {
        Image(dialog.art)
            .resizable()
            .scaledToFit()
            .frame(height: 96)
            .offset(y: isFloating ? -4 : 4)
            .padding(.bottom, 14)
            .accessibilityHidden(true)
    }

    private var texts: some View {
        VStack(spacing: 10) {
            Text(dialog.title)
                .font(FloorFont.title(22))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(dialog.message)
                .font(FloorFont.regular(15))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 22)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            FloorActionButton(title: dialog.confirmTitle, tone: dialog.confirmTone, sound: dialog.confirmSound) {
                close(confirmed: true)
            }
            if let cancel = dialog.cancelTitle {
                Button {
                    SoundPlayer.shared.play(.tap)
                    close(confirmed: false)
                } label: {
                    Text(cancel)
                        .font(FloorFont.strong(15))
                        .foregroundStyle(Color.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    private func close(confirmed: Bool) {
        withAnimation(.easeIn(duration: 0.18)) {
            isShown = false
        }
        Task {
            try? await Task.sleep(for: .milliseconds(190))
            onFinish(confirmed)
        }
    }
}
