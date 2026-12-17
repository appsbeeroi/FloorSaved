import SwiftUI
import StoreKit

struct ClearedView: View {
    let onParkAgain: () -> Void

    @State private var viewModel = ClearedViewModel()
    @Environment(\.requestReview) private var requestReview
    @FocusState private var isSearchFocused: Bool
    @State private var stubNotches: [UUID: CGFloat] = [:]

    var body: some View {
        VStack(spacing: 0) {
            header
            if viewModel.hasTickets {
                searchBar
            }
            content
        }
        .sheet(item: $viewModel.detailTicket) { ticket in
            ClearedDetailView(ticket: ticket, onParkAgain: onParkAgain)
        }
        .fullScreenCover(isPresented: $viewModel.isPrivacyOpen) {
            PrivacyPolicyView()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Cleared")
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isSearchFocused ? Color.gold : Color.textTertiary)
            TextField(
                "",
                text: $viewModel.query,
                prompt: Text("Garage, level, note").foregroundStyle(Color.textTertiary.opacity(0.8))
            )
            .font(FloorFont.body(16))
            .foregroundStyle(Color.textPrimary)
            .focused($isSearchFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            if viewModel.isSearching {
                Button {
                    viewModel.clearQuery()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 17))
                        .foregroundStyle(Color.textTertiary)
                }
                .buttonStyle(PressableStyle(pressedScale: 0.85))
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .background(Capsule().fill(Color.surfaceRaised.opacity(0.75)))
        .overlay(Capsule().strokeBorder(isSearchFocused ? Color.gold.opacity(0.6) : Color.hairline, lineWidth: 1))
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .animation(.easeOut(duration: 0.2), value: isSearchFocused)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 22) {
                seasonCard
                if viewModel.hasTickets {
                    if viewModel.isSearching {
                        searchNote
                    } else {
                        statsGrid
                    }
                    months
                } else {
                    emptyBlock
                }
                settingsCard
            }
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.immediately)
    }

    private var emptyBlock: some View {
        EmptyStateBlock(
            art: .emptyCleared,
            title: "No found cars yet",
            message: "When you tap Car is found, the ticket lands here. Search it later, fix a detail or park in the same spot again."
        ) {
            EmptyView()
        }
        .padding(.horizontal, 20)
    }

    private var searchNote: some View {
        Text(viewModel.searchNote)
            .font(FloorFont.emphasis(14))
            .foregroundStyle(Color.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(viewModel.stats) { stat in
                statTile(stat)
            }
        }
        .padding(.horizontal, 20)
    }

    private func statTile(_ stat: ClearedStat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(stat.value)
                .font(FloorFont.display(22))
                .foregroundStyle(stat.tint)
                .fixedSize(horizontal: false, vertical: true)
            Text(stat.caption.uppercased())
                .font(FloorFont.strong(10))
                .tracking(1.4)
                .foregroundStyle(Color.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .glassPanel(cornerRadius: 20)
    }

    private var months: some View {
        LazyVStack(spacing: 22) {
            ForEach(viewModel.months) { month in
                VStack(spacing: 14) {
                    SectionLabel(title: month.title, tint: .spearmint)
                        .padding(.horizontal, 20)
                    ForEach(Array(month.tickets.enumerated()), id: \.element.id) { index, ticket in
                        stubCard(ticket, tilt: index.isMultiple(of: 2) ? -0.8 : 0.8)
                    }
                }
            }
        }
        .onPreferenceChange(StubNotchKey.self) { notches in
            stubNotches.merge(notches) { $1 }
        }
    }

    private func stubCard(_ ticket: ParkingTicket, tilt: Double) -> some View {
        Button {
            viewModel.open(ticket)
        } label: {
            VStack(spacing: 0) {
                stubTop(ticket)
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: StubNotchKey.self, value: [ticket.id: proxy.size.height])
                        }
                    }
                PerforationLine(color: Color.textPrimary.opacity(0.25))
                    .padding(.horizontal, 18)
                stubBottom(ticket)
            }
            .background {
                TicketShape(cornerRadius: 22, notchRadius: 10, notchOffset: stubNotches[ticket.id])
                    .fill(Color.surface.opacity(0.92))
                    .overlay {
                        TicketShape(cornerRadius: 22, notchRadius: 10, notchOffset: stubNotches[ticket.id])
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.3), radius: 12, y: 8)
            }
            .overlay(alignment: .topTrailing) {
                clearedStamp
            }
        }
        .buttonStyle(PressableStyle(pressedScale: 0.97))
        .rotationEffect(.degrees(tilt))
        .padding(.horizontal, 20)
    }

    private func stubTop(_ ticket: ParkingTicket) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Capsule()
                .fill(ticket.pillarColor?.swatch ?? Color.hairline)
                .frame(width: 5)
                .frame(minHeight: 40)
            VStack(alignment: .leading, spacing: 6) {
                Text(ticket.placeName)
                    .font(FloorFont.heading(18))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.dateText(for: ticket))
                    .font(FloorFont.regular(13))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let wrong = ticket.wrongFloorName, ticket.wrongFloorFirst {
                    InfoTag(text: "Went to \(wrong) first", systemImage: "arrow.uturn.left", tint: .berry)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, 64)
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 14)
    }

    private func stubBottom(_ ticket: ParkingTicket) -> some View {
        let labels = viewModel.labels(for: ticket)
        return HStack(alignment: .top, spacing: 8) {
            stubCell(labels.level, value: ticket.floor, tint: .gold)
            stubCell(labels.zone, value: ticket.zone, tint: .frost)
            stubCell(labels.row, value: ticket.row, tint: .berry)
            stubCell("Stay", value: viewModel.stayText(for: ticket), tint: .spearmint)
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 18)
    }

    private func stubCell(_ title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(FloorFont.strong(9))
                .tracking(1.2)
                .foregroundStyle(Color.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            Text(value.isEmpty ? "—" : value)
                .font(FloorFont.title(15))
                .foregroundStyle(value.isEmpty ? Color.textTertiary : tint)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var clearedStamp: some View {
        Text("FOUND")
            .font(FloorFont.display(11))
            .tracking(2)
            .foregroundStyle(Color.spearmint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(Color.spearmint, style: StrokeStyle(lineWidth: 1.5, dash: [4, 2]))
            }
            .rotationEffect(.degrees(-12))
            .opacity(0.85)
            .padding(.top, 18)
            .padding(.trailing, 16)
            .accessibilityHidden(true)
    }

    private var settingsCard: some View {
        VStack(spacing: 0) {
            SectionLabel(title: "App", tint: .grape)
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 8)
            soundRow
            Rectangle()
                .fill(Color.hairline.opacity(0.7))
                .frame(height: 1)
                .padding(.horizontal, 18)
            privacyRow
            Rectangle()
                .fill(Color.hairline.opacity(0.7))
                .frame(height: 1)
                .padding(.horizontal, 18)
            rateRow
            VStack(spacing: 4) {
                Text(viewModel.versionText)
                    .font(FloorFont.regular(12))
                    .foregroundStyle(Color.textTertiary)
                Text(viewModel.footerNote)
                    .font(FloorFont.regular(12))
                    .foregroundStyle(Color.textTertiary.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
        .glassPanel(cornerRadius: 26)
        .padding(.horizontal, 20)
    }

    private var seasonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "This season", tint: .gold)
            Text("Back to the car")
                .font(FloorFont.title(20))
                .foregroundStyle(Color.textPrimary)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.hairline.opacity(0.7))
                    Capsule()
                        .fill(LinearGradient(colors: [.goldLight, .gold], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * viewModel.seasonProgress)
                }
            }
            .frame(height: 8)
            Text(viewModel.seasonLine)
                .font(FloorFont.regular(14))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if !viewModel.recentPlaces.isEmpty {
                Text(viewModel.recentPlaces.joined(separator: " · "))
                    .font(FloorFont.regular(13))
                    .foregroundStyle(Color.frost)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(cornerRadius: 26)
        .padding(.horizontal, 20)
    }

    private var rateRow: some View {
        Button {
            SoundPlayer.shared.play(.tap)
            requestReview()
        } label: {
            HStack(spacing: 14) {
                settingsIcon("star.fill", tint: .gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Rate FloorSaved")
                        .font(FloorFont.emphasis(16))
                        .foregroundStyle(Color.textPrimary)
                    Text("A short review helps the next driver")
                        .font(FloorFont.regular(13))
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private var soundRow: some View {
        Button {
            viewModel.toggleSounds()
        } label: {
            HStack(spacing: 14) {
                settingsIcon(viewModel.soundsEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill", tint: .gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sounds")
                        .font(FloorFont.emphasis(16))
                        .foregroundStyle(Color.textPrimary)
                    Text("Chimes for tickets, steps and reminders")
                        .font(FloorFont.regular(13))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SoundSwitch(isOn: viewModel.soundsEnabled)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
        .accessibilityValue(viewModel.soundsEnabled ? "On" : "Off")
    }

    private var privacyRow: some View {
        Button {
            viewModel.openPrivacy()
        } label: {
            HStack(spacing: 14) {
                settingsIcon("lock.shield.fill", tint: .frost)
                Text("Privacy Policy")
                    .font(FloorFont.emphasis(16))
                    .foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private func settingsIcon(_ systemImage: String, tint: Color) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(tint)
            .frame(width: 38, height: 38)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(tint.opacity(0.15)))
            .contentTransition(.symbolEffect(.replace))
    }
}

private struct StubNotchKey: PreferenceKey {
    static let defaultValue: [UUID: CGFloat] = [:]

    static func reduce(value: inout [UUID: CGFloat], nextValue: () -> [UUID: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}

private struct SoundSwitch: View {
    let isOn: Bool

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn
                      ? AnyShapeStyle(LinearGradient(colors: [.berry, .grape], startPoint: .leading, endPoint: .trailing))
                      : AnyShapeStyle(Color.grapeDeep.opacity(0.55)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
            Image(.snowflake)
                .renderingMode(.template)
                .resizable()
                .padding(5)
                .foregroundStyle(isOn ? Color.berry : Color.textTertiary)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Color.textPrimary))
                .rotationEffect(.degrees(isOn ? 180 : 0))
                .padding(3)
        }
        .frame(width: 56, height: 32)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isOn)
    }
}
