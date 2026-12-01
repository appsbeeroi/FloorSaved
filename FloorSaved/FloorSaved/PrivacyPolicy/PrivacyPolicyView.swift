import SwiftUI

struct PrivacyPolicyView: View {
    @State private var viewModel = PrivacyPolicyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            progressLine
            page
            toolbar
        }
        .floorBackdrop(.sheet)
        .onAppear(perform: viewModel.load)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel(title: viewModel.host, tint: .frost)
                Text(viewModel.title)
                    .font(FloorFont.title(24))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconCircleButton(systemImage: "xmark") {
                dismiss()
            }
            .accessibilityLabel("Close")
        }
        .padding(.top, 16)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    private var progressLine: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.hairline.opacity(0.6))
                Capsule()
                    .fill(LinearGradient(colors: [.berry, .grape, .frost], startPoint: .leading, endPoint: .trailing))
                    .frame(width: proxy.size.width * viewModel.progress)
                    .shadow(color: .berry.opacity(0.6), radius: 4)
            }
        }
        .frame(height: 3)
        .padding(.horizontal, 20)
        .opacity(viewModel.showsProgress ? 1 : 0)
    }

    private var page: some View {
        ZStack {
            PolicyWebView(webView: viewModel.webView)
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .opacity(viewModel.failureMessage == nil ? 1 : 0)
            if let message = viewModel.failureMessage {
                failure(message)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.textPrimary)
                .opacity(viewModel.failureMessage == nil ? 1 : 0)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
    }

    private func failure(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(.ornament)
                .resizable()
                .scaledToFit()
                .frame(width: 72)
                .accessibilityHidden(true)
            Text(message)
                .font(FloorFont.body(16))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            FloorActionButton(title: "Try again", systemImage: "arrow.clockwise") {
                viewModel.reload()
            }
            .frame(maxWidth: 240)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .glassPanel(cornerRadius: 26)
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            toolbarButton("chevron.left", label: "Back", isEnabled: viewModel.canGoBack, action: viewModel.goBack)
            toolbarButton("chevron.right", label: "Forward", isEnabled: viewModel.canGoForward, action: viewModel.goForward)
            Spacer(minLength: 0)
            toolbarButton("arrow.clockwise", label: "Reload", isEnabled: true, action: viewModel.reload)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.surface.opacity(0.92)))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private func toolbarButton(_ systemImage: String, label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        IconCircleButton(systemImage: systemImage, tint: isEnabled ? .textPrimary : .textTertiary, action: action)
            .disabled(!isEnabled)
            .opacity(isEnabled ? 1 : 0.45)
            .accessibilityLabel(label)
    }
}
