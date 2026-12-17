import SwiftUI

struct LaunchView: View {
    @State private var viewModel = LaunchViewModel()
    @Environment(\.bayTight) private var tight

    var body: some View {
        ZStack {
            switch viewModel.lane {
            case .page:
                BayReader(glass: viewModel.glass)
            case .preparing:
                if !viewModel.holding {
                    loading
                        .transition(.opacity.combined(with: .scale(scale: 1.06)))
                }
            case .native:
                native
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            if viewModel.holding {
                loading
                    .transition(.opacity)
            }
        }
        .background(Color.backdrop.ignoresSafeArea())
        .animation(.spring(response: 0.7, dampingFraction: 0.86), value: viewModel.lane)
        .animation(.spring(response: 0.7, dampingFraction: 0.86), value: viewModel.holding)
        .animation(.easeInOut(duration: 0.6), value: viewModel.stage)
        .task {
            await viewModel.start()
        }
    }

    @ViewBuilder
    private var native: some View {
        switch viewModel.stage {
        case .loading, .onboarding:
            OnboardingView(onFinish: viewModel.finishOnboarding)
        case .main:
            MainTabsView()
        }
    }

    private var loading: some View {
        VStack(spacing: 0) {
            wordmark
                .padding(.top, tight ? 36 : 72)
            progress
                .padding(.top, tight ? 20 : 36)
            Spacer(minLength: 24)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .floorBackdrop(.launch)
    }

    private var wordmark: some View {
        VStack(spacing: 14) {
            VStack(spacing: -6) {
                Text("Floor")
                    .font(FloorFont.display(tight ? 40 : 52))
                    .foregroundStyle(Color.textPrimary)
                Text("Saved")
                    .font(FloorFont.display(tight ? 40 : 52))
                    .foregroundStyle(LinearGradient(colors: [.goldLight, .gold], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .gold.opacity(0.5), radius: 18)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(viewModel.appName)

            Text(viewModel.tagline)
                .font(FloorFont.emphasis(16))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .scaleEffect(viewModel.isRevealed ? 1 : 0.85)
        .opacity(viewModel.isRevealed ? 1 : 0)
        .offset(y: viewModel.isRevealed ? 0 : 24)
    }

    private var progress: some View {
        VStack(spacing: 14) {
            bulbs
            Capsule()
                .fill(Color.hairline.opacity(0.6))
                .frame(width: 160, height: 4)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Color.gold)
                        .frame(width: 160 * viewModel.progress, height: 4)
                }
            Text(viewModel.status)
                .font(FloorFont.strong(13))
                .tracking(1.2)
                .foregroundStyle(Color.textSecondary)
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.25), value: viewModel.status)
        }
        .opacity(viewModel.isRevealed ? 1 : 0)
    }

    private var bulbs: some View {
        HStack(spacing: tight ? 12 : 18) {
            ForEach(viewModel.bulbColors.indices, id: \.self) { index in
                bulb(color: viewModel.bulbColors[index], isLit: index < viewModel.litBulbs)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, tight ? 12 : 20)
        .background {
            Capsule()
                .fill(Color.surface.opacity(0.55))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
        }
        .overlay {
            Capsule()
                .fill(Color.textPrimary.opacity(0.25))
                .frame(height: 1)
                .padding(.horizontal, 24)
                .allowsHitTesting(false)
        }
    }

    private func bulb(color: Color, isLit: Bool) -> some View {
        Capsule()
            .fill(isLit ? color : Color.hairline)
            .frame(width: 11, height: 15)
            .overlay(alignment: .topLeading) {
                Circle()
                    .fill(Color.white.opacity(isLit ? 0.8 : 0.15))
                    .frame(width: 3.5, height: 3.5)
                    .offset(x: 2, y: 3)
            }
            .shadow(color: isLit ? color.opacity(0.9) : .clear, radius: 8)
            .scaleEffect(isLit ? 1.12 : 0.9)
    }
}
