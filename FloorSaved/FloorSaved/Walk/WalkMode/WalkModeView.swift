import SwiftUI

struct WalkModeView: View {
    @State private var viewModel = WalkModeViewModel()
    @State private var isBreathing = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            stage
            footer
        }
        .background(glow)
        .floorBackdrop(.sheet)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    SectionLabel(title: "Walk mode")
                    Text(viewModel.counter)
                        .font(FloorFont.title(22))
                        .foregroundStyle(Color.textPrimary)
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                IconCircleButton(systemImage: "xmark") {
                    dismiss()
                }
            }
            beads
        }
        .padding(.top, 16)
        .padding(.horizontal, 20)
    }

    private var beads: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { position, step in
                    miniBead(color: viewModel.color(for: step, at: position), state: viewModel.beadState(at: position))
                }
                miniBead(color: .spearmint, state: viewModel.isAtCar ? .current : .ahead)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 2)
        }
        .scrollIndicators(.hidden)
    }

    private func miniBead(color: Color, state: BeadState) -> some View {
        Circle()
            .fill(state == .ahead ? Color.hairline : color)
            .frame(width: state == .current ? 18 : 12, height: state == .current ? 18 : 12)
            .overlay(Circle().strokeBorder(Color.white.opacity(state == .current ? 0.8 : 0), lineWidth: 2))
            .shadow(color: state == .current ? color : .clear, radius: 6)
            .opacity(state == .walked ? 0.55 : 1)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: state)
    }

    private var stage: some View {
        ScrollView {
            Group {
                if viewModel.isAtCar {
                    arrival
                } else if let step = viewModel.current {
                    stepFocus(step)
                }
            }
            .id(viewModel.index)
            .transition(.asymmetric(
                insertion: .move(edge: .bottom).combined(with: .opacity),
                removal: .move(edge: .top).combined(with: .opacity)
            ))
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
        }
        .scrollIndicators(.hidden)
        .frame(maxHeight: .infinity)
    }

    private func stepFocus(_ step: WalkStep) -> some View {
        VStack(spacing: 26) {
            ZStack {
                Circle()
                    .fill(viewModel.currentColor.opacity(0.18))
                    .frame(width: 210, height: 210)
                    .scaleEffect(isBreathing ? 1.06 : 0.94)
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.95), viewModel.currentColor, viewModel.currentColor.opacity(0.7)], center: UnitPoint(x: 0.32, y: 0.28), startRadius: 0, endRadius: 90))
                    .frame(width: 150, height: 150)
                    .shadow(color: viewModel.currentColor.opacity(0.7), radius: 30)
                Text("\(viewModel.index + 1)")
                    .font(FloorFont.display(56))
                    .foregroundStyle(Color.backdrop)
            }
            Text(step.text)
                .font(FloorFont.title(26))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let color = step.color {
                InfoTag(text: "Look for \(color.title.lowercased())", systemImage: "eye.fill", tint: color.swatch)
            }
            if let photo = viewModel.currentPhoto {
                PhotoPin(image: photo, height: 220, tilt: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var arrival: some View {
        VStack(spacing: 20) {
            Image(.carBadge)
                .resizable()
                .scaledToFit()
                .frame(width: 170)
                .scaleEffect(isBreathing ? 1.04 : 0.96)
            Text(viewModel.isCleared ? "Ticket cleared" : "That should be your car")
                .font(FloorFont.title(28))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if !viewModel.isCleared {
                VStack(spacing: 6) {
                    Text(viewModel.carTitle)
                        .font(FloorFont.display(34))
                        .foregroundStyle(Color.spearmint)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    if !viewModel.carDetail.isEmpty {
                        Text(viewModel.carDetail)
                            .font(FloorFont.body(16))
                            .foregroundStyle(Color.textSecondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            } else {
                Text("Safe drive home. The ticket is waiting in Cleared if you need it.")
                    .font(FloorFont.body(16))
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if viewModel.isCleared {
                FloorActionButton(title: "Done", systemImage: "checkmark") {
                    dismiss()
                }
            } else if viewModel.isAtCar {
                FloorActionButton(title: "Car is found", systemImage: "checkmark.seal.fill", tone: .success, sound: nil) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        viewModel.carFound()
                    }
                }
            } else {
                FloorActionButton(title: "I’m here", systemImage: "location.north.fill", sound: nil) {
                    viewModel.advance()
                }
            }
            if viewModel.canGoBack && !viewModel.isCleared {
                FloorActionButton(title: "Back a step", systemImage: "arrow.uturn.backward", tone: .secondary, sound: nil) {
                    viewModel.back()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 16)
    }

    private var glow: some View {
        RadialGradient(colors: [viewModel.currentColor.opacity(0.3), .clear], center: .center, startRadius: 20, endRadius: 420)
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: viewModel.index)
    }
}
