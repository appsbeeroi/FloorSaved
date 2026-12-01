import SwiftUI

struct ClearedDetailView: View {
    let onParkAgain: () -> Void

    @State private var viewModel: ClearedDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(ticket: ParkingTicket, onParkAgain: @escaping () -> Void) {
        self.onParkAgain = onParkAgain
        _viewModel = State(initialValue: ClearedDetailViewModel(ticket: ticket))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            footer
        }
        .floorSheet()
        .interactiveDismissDisabled(viewModel.hasChanges)
        .floorDialog($viewModel.dialog)
    }

    private var header: some View {
        SheetHeader(title: viewModel.title, subtitle: viewModel.subtitle) {
            viewModel.requestClose { dismiss() }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                timeline
                if let photo = viewModel.photo {
                    PhotoPin(image: photo, height: 180, tilt: 2)
                        .padding(.horizontal, 6)
                }
                spotSection
                wrongFloorSection
                notesSection
                if !viewModel.ticket.steps.isEmpty {
                    stepsSection
                }
                FloorActionButton(title: "Delete ticket", systemImage: "trash", tone: .danger) {
                    viewModel.askDelete { dismiss() }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var timeline: some View {
        HStack(spacing: 0) {
            ForEach(Array(viewModel.timeline.enumerated()), id: \.offset) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(Color.hairline)
                        .frame(width: 1)
                        .padding(.vertical, 6)
                }
                VStack(spacing: 4) {
                    Text(item.title.uppercased())
                        .font(FloorFont.strong(10))
                        .tracking(1.4)
                        .foregroundStyle(Color.textTertiary)
                    Text(item.value)
                        .font(FloorFont.title(17))
                        .foregroundStyle(index == 2 ? Color.spearmint : Color.textPrimary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .glassPanel(cornerRadius: 22)
    }

    private var spotSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Spot")
            FieldBlock(label: "Place", placeholder: "Mall or terminal", text: $viewModel.ticket.placeName, capitalization: .words)
            HStack(alignment: .top, spacing: 10) {
                FieldBlock(label: viewModel.labels.level, placeholder: "B2", text: $viewModel.ticket.floor, capitalization: .characters)
                FieldBlock(label: viewModel.labels.zone, placeholder: "C", text: $viewModel.ticket.zone, capitalization: .characters)
            }
            FieldBlock(label: viewModel.labels.row, placeholder: "14", text: $viewModel.ticket.row, capitalization: .characters)
            SwatchPicker(title: "Pillar color", selection: $viewModel.ticket.pillarColor)
        }
    }

    private var wrongFloorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "I went to the wrong level first", tint: .berry)
            Text(viewModel.wrongFloorNote)
                .font(FloorFont.regular(14))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if !viewModel.floorChoices.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.floorChoices, id: \.self) { name in
                        ChipButton(
                            title: name,
                            systemImage: viewModel.isWrongFloor(name) ? "arrow.uturn.left" : nil,
                            isSelected: viewModel.isWrongFloor(name),
                            tint: .berry
                        ) {
                            viewModel.toggleWrongFloor(name)
                        }
                    }
                }
            }
            HStack(alignment: .bottom, spacing: 10) {
                FieldBlock(label: "Another level", placeholder: "B3", text: $viewModel.typedWrongFloor, capitalization: .characters)
                IconCircleButton(systemImage: "plus", isHighlighted: viewModel.canAddTyped, sound: nil) {
                    viewModel.addTypedWrongFloor()
                }
                .disabled(!viewModel.canAddTyped)
                .padding(.bottom, 10)
                .accessibilityLabel("Add level")
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.berry.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color.berry.opacity(0.3), lineWidth: 1))
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Notes", tint: .frost)
            FieldBlock(label: "Entrance", placeholder: "Which doors you came in", text: $viewModel.ticket.entranceNote, allowsNewLines: true)
            FieldBlock(label: "In the car", placeholder: "Bags, stroller, umbrella", text: $viewModel.ticket.cargoNote, allowsNewLines: true)
        }
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Walk back", tint: .spearmint)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(viewModel.ticket.steps.enumerated()), id: \.element.id) { index, step in
                    stepRow(step, number: index + 1, isLast: index == viewModel.ticket.steps.count - 1)
                }
            }
        }
    }

    private func stepRow(_ step: WalkStep, number: Int, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Text("\(number)")
                    .font(FloorFont.display(12))
                    .foregroundStyle(Color.backdrop)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(step.color?.swatch ?? Color.spearmint))
                if !isLast {
                    Rectangle()
                        .fill(Color.spearmint.opacity(0.35))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(step.text)
                    .font(FloorFont.body(16))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if let photo = viewModel.stepPhoto(step) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 84)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(.top, 3)
            .padding(.bottom, isLast ? 0 : 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var footer: some View {
        HStack(spacing: 10) {
            FloorActionButton(title: "Park here again", systemImage: "arrow.counterclockwise", tone: .secondary) {
                viewModel.parkAgain()
                dismiss()
                onParkAgain()
            }
            if viewModel.hasChanges {
                FloorActionButton(title: "Save", systemImage: "checkmark", sound: nil, isEnabled: viewModel.canSave) {
                    viewModel.save()
                    dismiss()
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.hasChanges)
    }
}
