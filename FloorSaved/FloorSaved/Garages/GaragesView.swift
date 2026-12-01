import SwiftUI

struct GaragesView: View {
    @State private var viewModel = GaragesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .sheet(item: $viewModel.garageRequest) { request in
            GarageEditorView(request: request)
        }
        .sheet(item: $viewModel.floorRequest) { request in
            FloorEditorView(request: request)
        }
        .sheet(item: $viewModel.linkRequest) { request in
            FloorLinkView(request: request)
        }
        .floorDialog($viewModel.dialog)
        .onChange(of: viewModel.garages.count) { old, new in
            if new > old {
                viewModel.selectNewest()
            }
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Garages") {
            IconCircleButton(systemImage: "plus", isHighlighted: true) {
                viewModel.addGarage()
            }
            .accessibilityLabel("Add garage")
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let garage = viewModel.selected {
                    selector
                    infoCard(garage)
                    crossSection(garage)
                    linksSection(garage)
                } else {
                    emptyBlock
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    private var emptyBlock: some View {
        EmptyStateBlock(
            art: .emptyGarages,
            title: "No garages yet",
            message: "They appear on their own when you park. Or add one now and teach it its own words for levels and rows."
        ) {
            FloorActionButton(title: "Add a garage", systemImage: "plus") {
                viewModel.addGarage()
            }
        }
        .padding(.horizontal, 20)
    }

    private var selector: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(viewModel.garages) { garage in
                    ChipButton(
                        title: garage.name,
                        systemImage: garage.kind == .terminal ? "airplane" : "bag.fill",
                        isSelected: viewModel.isSelected(garage),
                        tint: .frost
                    ) {
                        viewModel.select(garage)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }

    private func infoCard(_ garage: Garage) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    InfoTag(
                        text: garage.kind.title,
                        systemImage: garage.kind == .terminal ? "airplane" : "bag.fill",
                        tint: garage.kind == .terminal ? .frost : .berry
                    )
                    Text(garage.name)
                        .font(FloorFont.title(24))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(viewModel.usage(for: garage))
                        .font(FloorFont.strong(13))
                        .foregroundStyle(Color.textTertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                IconCircleButton(systemImage: "slider.horizontal.3") {
                    viewModel.edit(garage)
                }
                .accessibilityLabel("Edit garage")
            }
            HStack(spacing: 8) {
                labelCell(garage.labels.level)
                labelCell(garage.labels.zone)
                labelCell(garage.labels.row)
            }
            if !garage.entranceNote.isEmpty {
                Label {
                    Text(garage.entranceNote)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "door.left.hand.open")
                        .foregroundStyle(Color.gold)
                }
                .font(FloorFont.body(15))
                .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(18)
        .glassPanel(cornerRadius: 26)
        .padding(.horizontal, 20)
        .id(garage.id)
        .transition(.opacity)
    }

    private func labelCell(_ word: String) -> some View {
        Text(word)
            .font(FloorFont.strong(13))
            .foregroundStyle(Color.textPrimary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 6)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.surfaceRaised))
    }

    private func crossSection(_ garage: Garage) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                SectionLabel(title: "Cross-section", tint: .frost)
                ChipButton(title: "Add level", systemImage: "plus", tint: .frost) {
                    viewModel.addFloor(to: garage)
                }
            }
            if garage.floors.isEmpty {
                Text("No levels yet. Add the ones you use, top to bottom, and give each a note or a sign photo.")
                    .font(FloorFont.regular(15))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassPanel(cornerRadius: 22)
            } else {
                slabs(garage)
            }
        }
        .padding(.horizontal, 20)
    }

    private func slabs(_ garage: Garage) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(garage.floors.enumerated()), id: \.element.id) { index, floor in
                if index > 0 {
                    pillars
                }
                slab(floor, index: index, in: garage)
                    .anchorPreference(key: SlabAnchorKey.self, value: .bounds) { [floor.id: $0] }
            }
        }
        .padding(.leading, garage.links.isEmpty ? 0 : 34)
        .overlayPreferenceValue(SlabAnchorKey.self) { anchors in
            GeometryReader { proxy in
                ForEach(Array(garage.links.enumerated()), id: \.element.id) { order, link in
                    if let first = anchors[link.firstFloorID], let second = anchors[link.secondFloorID] {
                        thread(from: proxy[first], to: proxy[second], depth: CGFloat(order % 3) * 9, count: link.mixUps)
                    }
                }
            }
            .allowsHitTesting(false)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: garage.floors)
    }

    private var pillars: some View {
        HStack {
            ForEach(0..<3, id: \.self) { _ in
                Capsule()
                    .fill(LinearGradient(colors: [.textPrimary.opacity(0.35), .textPrimary.opacity(0.12)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 8, height: 22)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 24)
    }

    private func slab(_ floor: GarageFloor, index: Int, in garage: Garage) -> some View {
        let tint = viewModel.tint(at: index)
        return Button {
            SoundPlayer.shared.play(.tap)
            viewModel.edit(floor, in: garage)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    Text(floor.name)
                        .font(FloorFont.display(26))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if viewModel.hasCar(on: floor, in: garage) {
                        Image(.ornament)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 34)
                            .accessibilityLabel("Your car is on this level")
                    }
                    if let photo = viewModel.photo(for: floor) {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 46, height: 46)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                    }
                }
                if viewModel.hasCar(on: floor, in: garage) {
                    InfoTag(text: "Your car is here", systemImage: "car.fill", tint: .gold)
                }
                if !floor.note.isEmpty {
                    Text(floor.note)
                        .font(FloorFont.regular(14))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                let linked = viewModel.linkedLevels(for: floor, in: garage)
                if !linked.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(linked) { item in
                            InfoTag(text: "Looks like \(item.partner.name) ×\(item.link.mixUps)", systemImage: "arrow.left.arrow.right", tint: .frost)
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(slabBackground(tint: tint))
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private func slabBackground(tint: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(tint.opacity(0.45))
                .offset(y: 7)
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [.surfaceRaised, .surface], startPoint: .top, endPoint: .bottom))
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(LinearGradient(colors: [tint.opacity(0.9), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
        }
    }

    private func thread(from first: CGRect, to second: CGRect, depth: CGFloat, count: Int) -> some View {
        let start = CGPoint(x: first.minX - 4, y: first.midY)
        let end = CGPoint(x: second.minX - 4, y: second.midY)
        let bend = first.minX - 28 - depth
        let middle = CGPoint(x: bend + 6, y: (start.y + end.y) / 2)
        return ZStack {
            Path { path in
                path.move(to: start)
                path.addCurve(to: end, control1: CGPoint(x: bend, y: start.y), control2: CGPoint(x: bend, y: end.y))
            }
            .stroke(LinearGradient(colors: [.frost, .grape], startPoint: .top, endPoint: .bottom), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            .shadow(color: .frost.opacity(0.8), radius: 6)
            Text("\(count)")
                .font(FloorFont.display(11))
                .foregroundStyle(Color.backdrop)
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.frost))
                .position(middle)
        }
    }

    @ViewBuilder
    private func linksSection(_ garage: Garage) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Levels you mix up", tint: .frost)
            if garage.links.isEmpty {
                Text("Link two levels that look alike. The ticket will show the other sign before you leave the car.")
                    .font(FloorFont.regular(15))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(garage.links) { link in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.title(for: link, in: garage))
                                .font(FloorFont.heading(17))
                                .foregroundStyle(Color.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(viewModel.mixUpText(link.mixUps))
                                .font(FloorFont.strong(13))
                                .foregroundStyle(Color.frost)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        IconCircleButton(systemImage: "scissors", tint: .frost, sound: nil) {
                            viewModel.unlink(link, in: garage)
                        }
                        .accessibilityLabel("Unlink levels")
                    }
                    .padding(14)
                    .glassPanel(cornerRadius: 20, tint: .surfaceRaised)
                }
            }
            VStack(spacing: 10) {
                FloorActionButton(
                    title: "Link two levels",
                    systemImage: "arrow.left.arrow.right",
                    tone: .secondary,
                    isEnabled: garage.floors.count > 1
                ) {
                    viewModel.openLinks(for: garage)
                }
                FloorActionButton(title: "Remove garage", systemImage: "trash", tone: .danger) {
                    viewModel.askDelete(garage)
                }
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 20)
    }
}

private struct SlabAnchorKey: PreferenceKey {
    static let defaultValue: [UUID: Anchor<CGRect>] = [:]

    static func reduce(value: inout [UUID: Anchor<CGRect>], nextValue: () -> [UUID: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}
