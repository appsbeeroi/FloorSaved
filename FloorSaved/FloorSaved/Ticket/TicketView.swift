import SwiftUI

struct TicketView: View {
    @State private var viewModel = TicketViewModel()
    @State private var stubOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .sheet(item: $viewModel.editorRequest) { request in
            TicketEditorView(request: request)
        }
        .sheet(isPresented: $viewModel.isReturnTimeShown) {
            ReturnTimeView()
        }
        .sheet(isPresented: $viewModel.isCarLineShown) {
            CarLineView()
        }
        .fullScreenCover(isPresented: $viewModel.isFlashShown) {
            TicketFlashView()
        }
        .floorDialog($viewModel.dialog)
        .onAppear { viewModel.consumeDraft() }
        .onChange(of: viewModel.pendingDraftID) { _, _ in
            viewModel.consumeDraft()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Ticket") {
            if viewModel.ticket != nil {
                IconCircleButton(systemImage: "square.and.pencil") {
                    viewModel.editTicket()
                }
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let ticket = viewModel.ticket {
                    ticketCard(ticket)
                        .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .move(edge: .trailing).combined(with: .opacity)))
                    mixUpBanners
                    photoBlock
                    notesBlock(ticket)
                    returnBlock
                    carBlock
                    actions
                } else {
                    emptyBlock
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    quickStart
                    carBlock
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    private func ticketCard(_ ticket: ParkingTicket) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ticketTop(ticket)
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: StubOffsetKey.self, value: proxy.size.height)
                    }
                }
            PerforationLine(color: .textPrimary.opacity(0.4))
                .padding(.horizontal, 26)
            ticketStub
        }
        .onPreferenceChange(StubOffsetKey.self) { stubOffset = $0 }
        .background(ticketBackground)
        .onTapGesture {
            SoundPlayer.shared.play(.tap)
            viewModel.isFlashShown = true
        }
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Shows the level full screen")
    }

    private func ticketTop(_ ticket: ParkingTicket) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.placeCaption.uppercased())
                        .font(FloorFont.strong(11))
                        .tracking(1.8)
                        .foregroundStyle(Color.textPrimary.opacity(0.7))
                    Text(ticket.placeName)
                        .font(FloorFont.heading(20))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                pillarChip(ticket.pillarColor)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.labels.level.uppercased())
                    .font(FloorFont.strong(12))
                    .tracking(2.4)
                    .foregroundStyle(Color.textPrimary.opacity(0.75))
                Text(ticket.floor)
                    .font(FloorFont.display(78))
                    .minimumScaleFactor(0.4)
                    .foregroundStyle(LinearGradient(colors: [.white, .goldLight], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .top, spacing: 10) {
                valueCell(title: viewModel.labels.zone, value: ticket.zone)
                valueCell(title: viewModel.labels.row, value: ticket.row)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 20)
    }

    private var ticketStub: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            VStack(alignment: .leading, spacing: 6) {
                Label(viewModel.parkedText(now: context.date), systemImage: "clock.fill")
                Label(viewModel.stepsSummary, systemImage: "point.topleft.down.to.point.bottomright.curvepath.fill")
            }
            .font(FloorFont.strong(13))
            .foregroundStyle(Color.textPrimary.opacity(0.85))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
        }
    }

    private var ticketBackground: some View {
        let shape = TicketShape(cornerRadius: 30, notchRadius: 14, notchOffset: stubOffset)
        return shape
            .fill(LinearGradient(colors: [.berry, .grape], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                shape.fill(LinearGradient(colors: [.white.opacity(0.28), .clear], startPoint: .topLeading, endPoint: .center))
            }
            .overlay(shape.stroke(Color.white.opacity(0.3), lineWidth: 1))
            .shadow(color: .berry.opacity(0.35), radius: 26, y: 14)
    }

    private func pillarChip(_ color: PillarColor?) -> some View {
        VStack(spacing: 6) {
            Capsule()
                .fill(color?.swatch ?? Color.white.opacity(0.18))
                .frame(width: 22, height: 44)
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.6), lineWidth: 1.5))
            Text(color.map { "\($0.title) pillar" } ?? "No color")
                .font(FloorFont.strong(11))
                .foregroundStyle(Color.textPrimary.opacity(0.85))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 76)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black.opacity(0.18)))
    }

    private func valueCell(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(FloorFont.strong(11))
                .tracking(1.6)
                .foregroundStyle(Color.textPrimary.opacity(0.7))
            Text(value.isEmpty ? "—" : value)
                .font(FloorFont.title(22))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black.opacity(0.18)))
    }

    @ViewBuilder
    private var mixUpBanners: some View {
        ForEach(viewModel.mixUps) { mixUp in
            HStack(alignment: .top, spacing: 14) {
                mixUpThumb(mixUp)
                VStack(alignment: .leading, spacing: 6) {
                    InfoTag(text: "Not \(mixUp.floor.name)", systemImage: "exclamationmark.triangle.fill", tint: .frost)
                    Text(viewModel.mixUpMessage(mixUp))
                        .font(FloorFont.body(14))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    if !mixUp.floor.note.isEmpty {
                        Text(mixUp.floor.note)
                            .font(FloorFont.regular(13))
                            .foregroundStyle(Color.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            .glassPanel(cornerRadius: 24, tint: .surfaceRaised)
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color.frost.opacity(0.45), lineWidth: 1))
        }
    }

    @ViewBuilder
    private func mixUpThumb(_ mixUp: FloorMixUp) -> some View {
        if let image = viewModel.mixUpPhoto(mixUp) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.frost, lineWidth: 1.5))
        } else {
            Text(mixUp.floor.name)
                .font(FloorFont.display(18))
                .minimumScaleFactor(0.5)
                .foregroundStyle(Color.frost)
                .frame(width: 72, height: 72)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.frost.opacity(0.12)))
        }
    }

    @ViewBuilder
    private var photoBlock: some View {
        if let photo = viewModel.photo {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel(title: "Pillar photo")
                PhotoPin(image: photo, height: 220, tilt: -2.5)
                    .padding(.horizontal, 18)
                    .onTapGesture {
                        SoundPlayer.shared.play(.tap)
                        viewModel.isFlashShown = true
                    }
            }
        } else {
            promptCard(
                icon: "camera.fill",
                title: "Add a pillar photo",
                message: "A shot of the column or level sign beats any memory in a dark garage."
            ) {
                viewModel.editTicket()
            }
        }
    }

    private func notesBlock(_ ticket: ParkingTicket) -> some View {
        VStack(spacing: 12) {
            noteCard(title: "Came in through", text: ticket.entranceNote, placeholder: "Which door or lift you used", icon: "door.left.hand.open")
            noteCard(title: "In the car", text: ticket.cargoNote, placeholder: "Bags, gifts, the umbrella", icon: "bag.fill")
        }
    }

    private func noteCard(title: String, text: String, placeholder: String, icon: String) -> some View {
        Button {
            SoundPlayer.shared.play(.tap)
            viewModel.editTicket()
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.gold)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.gold.opacity(0.14)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title.uppercased())
                        .font(FloorFont.strong(11))
                        .tracking(1.6)
                        .foregroundStyle(Color.textTertiary)
                    Text(text.isEmpty ? placeholder : text)
                        .font(FloorFont.body(16))
                        .foregroundStyle(text.isEmpty ? Color.textTertiary : Color.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            .glassPanel(cornerRadius: 22)
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private var returnBlock: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            VStack(alignment: .leading, spacing: 14) {
                SectionLabel(title: "Back by", tint: .frost)
                if let clock = viewModel.returnClock() {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(clock)
                            .font(FloorFont.display(40))
                            .foregroundStyle(Color.textPrimary)
                            .minimumScaleFactor(0.6)
                        Text(viewModel.returnRelative(now: context.date))
                            .font(FloorFont.strong(14))
                            .foregroundStyle(Color.frost)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    FlowLayout(spacing: 8) {
                        ChipButton(title: "Change", systemImage: "clock.arrow.circlepath", tint: .frost) {
                            viewModel.isReturnTimeShown = true
                        }
                        ChipButton(title: "Remove", systemImage: "bell.slash.fill", tint: .frost) {
                            viewModel.removeReminder()
                        }
                    }
                } else {
                    Text("Pick a time and a soft chime reminds you to head back to the car.")
                        .font(FloorFont.regular(15))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ChipButton(title: "Set return time", systemImage: "bell.badge.fill", isSelected: true, tint: .grape) {
                        viewModel.isReturnTimeShown = true
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(cornerRadius: 24)
        }
    }

    private var carBlock: some View {
        Button {
            SoundPlayer.shared.play(.tap)
            viewModel.isCarLineShown = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "car.side.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.backdrop)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(LinearGradient(colors: [.spearmint, .frost], startPoint: .topLeading, endPoint: .bottomTrailing)))
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR CAR")
                        .font(FloorFont.strong(11))
                        .tracking(1.6)
                        .foregroundStyle(Color.textTertiary)
                    Text(viewModel.carLine.isEmpty ? "Describe it once, every ticket carries it" : viewModel.carLine)
                        .font(FloorFont.emphasis(16))
                        .foregroundStyle(viewModel.carLine.isEmpty ? Color.textSecondary : Color.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(16)
            .glassPanel(cornerRadius: 22)
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private var actions: some View {
        VStack(spacing: 12) {
            FloorActionButton(title: "Flash the level", systemImage: "sun.max.fill", tone: .secondary) {
                viewModel.isFlashShown = true
            }
            FloorActionButton(title: "Car is found", systemImage: "checkmark.seal.fill", tone: .success) {
                viewModel.askCarFound()
            }
        }
        .padding(.top, 4)
    }

    private var emptyBlock: some View {
        EmptyStateBlock(
            art: .emptyTicket,
            title: "No car on the books",
            message: "Start a ticket the moment you park. Level, zone and row in your own words, plus a photo of the pillar."
        ) {
            FloorActionButton(title: "Start a ticket", systemImage: "plus") {
                viewModel.startTicket()
            }
        }
    }

    @ViewBuilder
    private var quickStart: some View {
        if !viewModel.recentGarages.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel(title: "Park again at")
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.recentGarages) { garage in
                        ChipButton(title: garage.name, systemImage: garage.kind == .terminal ? "airplane" : "bag.fill") {
                            viewModel.startTicket(at: garage)
                        }
                    }
                }
            }
            .padding(18)
            .glassPanel(cornerRadius: 24)
        }
    }

    private func promptCard(icon: String, title: String, message: String, action: @escaping () -> Void) -> some View {
        Button {
            SoundPlayer.shared.play(.tap)
            action()
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.berry)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.berry.opacity(0.15)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(FloorFont.heading(16))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(message)
                        .font(FloorFont.regular(14))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.berry.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }
}

private struct StubOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
