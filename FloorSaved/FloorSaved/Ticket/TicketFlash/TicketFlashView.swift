import SwiftUI

struct TicketFlashView: View {
    @State private var viewModel = TicketFlashViewModel()
    @State private var isPulsing = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(glow)
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            viewModel.brighten()
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
        .onDisappear {
            viewModel.restore()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel(title: "Show this to yourself")
                Text(viewModel.ticket?.placeName ?? "")
                    .font(FloorFont.heading(18))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconCircleButton(systemImage: "xmark") {
                dismiss()
            }
        }
        .padding(.top, 16)
        .padding(.horizontal, 20)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 24) {
                level
                details
                if let photo = viewModel.photo {
                    PhotoPin(image: photo, height: 300, tilt: 0)
                        .padding(.horizontal, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
    }

    private var level: some View {
        VStack(spacing: 4) {
            Text(viewModel.labels.level.uppercased())
                .font(FloorFont.strong(16))
                .tracking(4)
                .foregroundStyle(Color.textSecondary)
            Text(viewModel.ticket?.floor ?? "")
                .font(FloorFont.display(150))
                .minimumScaleFactor(0.25)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.white)
                .shadow(color: (viewModel.ticket?.pillarColor?.swatch ?? .berry).opacity(0.8), radius: isPulsing ? 40 : 18)
                .fixedSize(horizontal: false, vertical: true)
            if let color = viewModel.ticket?.pillarColor {
                Capsule()
                    .fill(color.swatch)
                    .frame(width: 140, height: 14)
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.6), lineWidth: 1))
                    .padding(.top, 8)
                Text("\(color.title) pillar")
                    .font(FloorFont.heading(18))
                    .foregroundStyle(color.swatch)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var details: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(viewModel.details, id: \.title) { item in
                VStack(spacing: 6) {
                    Text(item.title.uppercased())
                        .font(FloorFont.strong(12))
                        .tracking(2)
                        .foregroundStyle(Color.textSecondary)
                    Text(item.value)
                        .font(FloorFont.title(30))
                        .foregroundStyle(Color.textPrimary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .glassPanel(cornerRadius: 24)
            }
        }
    }

    private var glow: some View {
        RadialGradient(
            colors: [(viewModel.ticket?.pillarColor?.swatch ?? .berry).opacity(isPulsing ? 0.45 : 0.25), .clear],
            center: .center,
            startRadius: 10,
            endRadius: 460
        )
        .ignoresSafeArea()
    }
}
