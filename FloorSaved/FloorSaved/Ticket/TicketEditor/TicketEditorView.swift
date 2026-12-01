import SwiftUI

struct TicketEditorView: View {
    @State private var viewModel: TicketEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(request: TicketEditorRequest) {
        _viewModel = State(initialValue: TicketEditorViewModel(request: request))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            form
            footer
        }
        .floorSheet()
        .interactiveDismissDisabled()
        .floorDialog($viewModel.dialog)
    }

    private var header: some View {
        SheetHeader(title: viewModel.title, subtitle: viewModel.subtitle) {
            viewModel.requestClose { dismiss() }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                placeSection
                spotSection
                SwatchPicker(title: "Pillar color", selection: $viewModel.draft.pillarColor)
                PhotoAttachBlock(
                    title: "Pillar or sign photo",
                    hint: "Snap the column or the level sign next to the car.",
                    image: viewModel.photo,
                    onPick: viewModel.pick,
                    onRemove: viewModel.removePhoto
                )
                notesSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var placeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Where")
            FieldBlock(
                label: "Mall or terminal",
                placeholder: "Westfield, Terminal 2",
                text: $viewModel.draft.placeName,
                capitalization: .words
            )
            if !viewModel.garages.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.garages) { garage in
                        ChipButton(
                            title: garage.name,
                            systemImage: garage.kind == .terminal ? "airplane" : "bag.fill",
                            isSelected: viewModel.isSelected(garage)
                        ) {
                            viewModel.select(garage)
                        }
                    }
                }
            }
        }
    }

    private var spotSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Spot")
            FieldBlock(
                label: viewModel.labels.level,
                placeholder: "B2, P3, Level 4",
                text: $viewModel.draft.floor,
                capitalization: .characters
            )
            if !viewModel.floorSuggestions.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.floorSuggestions, id: \.self) { name in
                        ChipButton(title: name, isSelected: viewModel.isSelected(floor: name), tint: .grape) {
                            viewModel.select(floor: name)
                        }
                    }
                }
            }
            if let warning = viewModel.mixUpWarning {
                InfoTag(text: warning, systemImage: "exclamationmark.triangle.fill", tint: .frost)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            FieldBlock(
                label: viewModel.labels.zone,
                placeholder: "Blue zone, North",
                text: $viewModel.draft.zone,
                capitalization: .words
            )
            FieldBlock(
                label: viewModel.labels.row,
                placeholder: "Row 14, by pillar C7",
                text: $viewModel.draft.row,
                capitalization: .words
            )
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.mixUpWarning)
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Notes for later")
            FieldBlock(
                label: "Came in through",
                placeholder: "Door 4 by the food court",
                text: $viewModel.draft.entranceNote,
                allowsNewLines: true
            )
            FieldBlock(
                label: "In the car",
                placeholder: "Gym bag, umbrella, the cake",
                text: $viewModel.draft.cargoNote,
                allowsNewLines: true
            )
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            if let hint = viewModel.missingHint {
                Text(hint)
                    .font(FloorFont.strong(13))
                    .foregroundStyle(Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FloorActionButton(
                title: viewModel.saveTitle,
                systemImage: "checkmark",
                sound: nil,
                isEnabled: viewModel.canSave
            ) {
                if viewModel.save() {
                    dismiss()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(Color.backdrop.opacity(0.6).ignoresSafeArea())
    }
}
