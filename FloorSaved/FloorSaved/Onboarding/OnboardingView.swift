import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    init(onFinish: @escaping () -> Void) {
        _viewModel = State(initialValue: OnboardingViewModel(onFinish: onFinish))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            pages
            footer
        }
        .background(glow)
        .floorBackdrop(.sheet)
    }

    private var header: some View {
        HStack(spacing: 16) {
            progress
            Spacer(minLength: 8)
            if !viewModel.isLastPage {
                skip
            }
        }
        .frame(minHeight: 44)
        .padding(.top, 16)
        .padding(.horizontal, 20)
        .animation(.easeInOut(duration: 0.25), value: viewModel.isLastPage)
    }

    private var progress: some View {
        HStack(spacing: 6) {
            ForEach(viewModel.pages) { page in
                Capsule()
                    .fill(page.id == viewModel.index
                          ? AnyShapeStyle(LinearGradient(colors: [.berry, .gold], startPoint: .leading, endPoint: .trailing))
                          : AnyShapeStyle(page.id < viewModel.index ? Color.textSecondary : Color.hairline))
                    .frame(width: page.id == viewModel.index ? 34 : 10, height: 10)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.index)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(viewModel.index + 1) of \(viewModel.pages.count)")
    }

    private var skip: some View {
        Button {
            SoundPlayer.shared.play(.tap)
            viewModel.finish()
        } label: {
            Text("Skip")
                .font(FloorFont.strong(15))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.surfaceRaised.opacity(0.7)))
        }
        .buttonStyle(PressableStyle())
    }

    private var pages: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(viewModel.pages) { page in
                    pageContent(page)
                        .containerRelativeFrame(.horizontal)
                        .id(page.id)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $viewModel.currentPage)
        .scrollIndicators(.hidden)
    }

    private func pageContent(_ page: OnboardingPage) -> some View {
        ScrollView {
            VStack(spacing: 26) {
                artwork(page)
                texts(page)
            }
            .padding(.horizontal, 28)
            .padding(.top, 24)
            .padding(.bottom, 12)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private func artwork(_ page: OnboardingPage) -> some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [page.glow.opacity(0.45), .clear], center: .center, startRadius: 10, endRadius: 170))
                .frame(width: 320, height: 320)
            Circle()
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                .frame(width: 250, height: 250)
            Image(page.art)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: page.art == .carBadge ? 170 : 280)
        }
        .frame(height: 300)
        .accessibilityHidden(true)
    }

    private func texts(_ page: OnboardingPage) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(title: page.eyebrow, tint: page.glow)
            Text(page.title)
                .font(FloorFont.title(30))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(page.message)
                .font(FloorFont.regular(17))
                .foregroundStyle(Color.textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footer: some View {
        FloorActionButton(
            title: viewModel.actionTitle,
            systemImage: viewModel.isLastPage ? "car.fill" : "arrow.right",
            sound: viewModel.isLastPage ? nil : .tap
        ) {
            viewModel.advance()
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 20)
    }

    private var glow: some View {
        RadialGradient(colors: [viewModel.glow.opacity(0.25), .clear], center: .top, startRadius: 0, endRadius: 420)
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: viewModel.index)
    }
}
