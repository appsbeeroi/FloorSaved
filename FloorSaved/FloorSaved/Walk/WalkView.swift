import SwiftUI

struct WalkView: View {
    let onOpenTicket: () -> Void

    @State private var viewModel = WalkViewModel()
    @State private var dropTarget: UUID?

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .sheet(item: $viewModel.editorRequest) { request in
            StepEditorView(request: request)
        }
        .fullScreenCover(isPresented: $viewModel.isWalkModeShown) {
            WalkModeView()
        }
        .floorDialog($viewModel.dialog)
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Walk") {
            if viewModel.ticket != nil {
                IconCircleButton(systemImage: "plus", isHighlighted: true) {
                    viewModel.addStep()
                }
                .accessibilityLabel("Add step")
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                if viewModel.ticket == nil {
                    noTicket
                } else if viewModel.steps.isEmpty {
                    firstStep
                } else {
                    progressStrip
                    thread
                    actions
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    private var noTicket: some View {
        EmptyStateBlock(
            art: .emptyWalk,
            title: "No ticket, no trail",
            message: "Start a ticket first, then leave yourself a string of steps back to the car."
        ) {
            FloorActionButton(title: "Go to Ticket", systemImage: "ticket.fill") {
                onOpenTicket()
            }
        }
    }

    private var firstStep: some View {
        EmptyStateBlock(
            art: .emptyWalk,
            title: "Leave the first bead",
            message: "Write what you pass on the way out: the lift, the color of the wall, the shop by the door."
        ) {
            VStack(spacing: 10) {
                FloorActionButton(title: "Add the first step", systemImage: "plus") {
                    viewModel.addStep()
                }
                if viewModel.previousRoute != nil {
                    FloorActionButton(title: viewModel.previousRouteTitle, systemImage: "arrow.uturn.backward", tone: .secondary, sound: nil) {
                        viewModel.borrowPreviousRoute()
                    }
                }
            }
        }
    }

    private var progressStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(viewModel.progressText)
                    .font(FloorFont.heading(15))
                    .foregroundStyle(Color.textPrimary)
                    .contentTransition(.numericText())
                Spacer(minLength: 8)
                if viewModel.hasProgress {
                    ChipButton(title: "Reset", systemImage: "arrow.counterclockwise", tint: .grape) {
                        viewModel.askReset()
                    }
                }
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.hairline)
                    Capsule()
                        .fill(LinearGradient(colors: [.gold, .berry], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, proxy.size.width * viewModel.progress))
                        .shadow(color: .gold.opacity(0.6), radius: 6)
                }
            }
            .frame(height: 8)
            Text("Hold a bead and drag it onto another to reorder.")
                .font(FloorFont.regular(13))
                .foregroundStyle(Color.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .glassPanel(cornerRadius: 22)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.progress)
    }

    private var thread: some View {
        ZStack(alignment: .topLeading) {
            threadLine
            VStack(spacing: 14) {
                ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { index, step in
                    stepRow(step, index: index)
                        .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .opacity))
                }
                destinationRow
            }
        }
    }

    private var threadLine: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(LinearGradient(colors: [.goldLight, .gold, .berry.opacity(0.6)], startPoint: .top, endPoint: .bottom))
            .frame(width: 2)
            .padding(.leading, 19)
            .padding(.vertical, 24)
            .shadow(color: .gold.opacity(0.5), radius: 4)
    }

    private func stepRow(_ step: WalkStep, index: Int) -> some View {
        HStack(alignment: .top, spacing: 14) {
            bead(step, index: index)
            stepCard(step)
        }
        .draggable(step.id.uuidString) {
            dragPreview(step, index: index)
        }
        .dropDestination(for: String.self) { items, _ in
            viewModel.drop(items.first, onto: step)
        } isTargeted: { isTargeted in
            if isTargeted {
                dropTarget = step.id
            } else if dropTarget == step.id {
                dropTarget = nil
            }
        }
    }

    private func bead(_ step: WalkStep, index: Int) -> some View {
        let color = viewModel.color(for: step, at: index)
        return Button {
            viewModel.toggleDone(step)
        } label: {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.9), color, color.opacity(0.75)], center: UnitPoint(x: 0.3, y: 0.28), startRadius: 0, endRadius: 26))
                if step.isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Color.backdrop)
                } else {
                    Text("\(index + 1)")
                        .font(FloorFont.display(13))
                        .foregroundStyle(Color.backdrop)
                }
            }
            .frame(width: 40, height: 40)
            .shadow(color: color.opacity(0.6), radius: step.isDone ? 2 : 8)
            .opacity(step.isDone ? 0.7 : 1)
        }
        .buttonStyle(PressableStyle(pressedScale: 0.85))
        .padding(.top, 8)
        .accessibilityLabel(step.isDone ? "Mark step \(index + 1) as not walked" : "Mark step \(index + 1) as walked")
    }

    private func stepCard(_ step: WalkStep) -> some View {
        Button {
            SoundPlayer.shared.play(.tap)
            viewModel.edit(step)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(step.text)
                        .font(FloorFont.body(16))
                        .foregroundStyle(step.isDone ? Color.textTertiary : Color.textPrimary)
                        .strikethrough(step.isDone, color: .textTertiary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let color = step.color {
                        InfoTag(text: "\(color.title) landmark", systemImage: "paintpalette.fill", tint: color.swatch)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let photo = viewModel.photo(for: step) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 58, height: 58)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.3), lineWidth: 1))
                }
            }
            .padding(16)
            .glassPanel(cornerRadius: 22, tint: dropTarget == step.id ? .surfaceRaised : .surface)
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.gold, lineWidth: 1.5)
                    .opacity(dropTarget == step.id ? 1 : 0)
            }
            .scaleEffect(dropTarget == step.id ? 1.02 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dropTarget)
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private func dragPreview(_ step: WalkStep, index: Int) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(viewModel.color(for: step, at: index))
                .frame(width: 24, height: 24)
            Text(step.text)
                .font(FloorFont.body(15))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(width: 260, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.surfaceRaised))
    }

    private var destinationRow: some View {
        HStack(alignment: .top, spacing: 14) {
            Text("P")
                .font(FloorFont.display(16))
                .foregroundStyle(Color.backdrop)
                .frame(width: 40, height: 40)
                .background(Circle().fill(RadialGradient(colors: [.white.opacity(0.9), .spearmint, .spearmint.opacity(0.75)], center: UnitPoint(x: 0.3, y: 0.28), startRadius: 0, endRadius: 26)))
                .shadow(color: .spearmint.opacity(0.7), radius: 10)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.destinationTitle)
                    .font(FloorFont.title(20))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.destinationDetail)
                    .font(FloorFont.regular(14))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(cornerRadius: 22, tint: .surfaceRaised)
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.spearmint.opacity(0.5), lineWidth: 1))
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            FloorActionButton(title: viewModel.walkTitle, systemImage: "figure.walk") {
                viewModel.isWalkModeShown = true
            }
            FloorActionButton(title: "Add a step", systemImage: "plus", tone: .secondary) {
                viewModel.addStep()
            }
        }
        .padding(.top, 4)
    }
}
