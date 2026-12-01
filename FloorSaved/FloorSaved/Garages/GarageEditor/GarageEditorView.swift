import SwiftUI

struct GarageEditorView: View {
    @State private var viewModel: GarageEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(request: GarageEditorRequest) {
        _viewModel = State(initialValue: GarageEditorViewModel(request: request))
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
        SheetHeader(title: viewModel.title, subtitle: "Mall or terminal") {
            viewModel.requestClose { dismiss() }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                FieldBlock(label: "Name", placeholder: "Westfield, Terminal 2", text: $viewModel.garage.name, capitalization: .words)
                if viewModel.isNameTaken {
                    InfoTag(text: "You already have a garage with this name", systemImage: "exclamationmark.circle.fill", tint: .berry)
                }
                kindPicker
                wordsSection
                preview
                FieldBlock(
                    label: "Usual entrance",
                    placeholder: "North doors by the bakery",
                    text: $viewModel.garage.entranceNote,
                    allowsNewLines: true
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var kindPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Type")
            HStack(spacing: 8) {
                ForEach(GarageKind.allCases) { kind in
                    ChipButton(
                        title: kind.title,
                        systemImage: kind == .terminal ? "airplane" : "bag.fill",
                        isSelected: viewModel.garage.kind == kind,
                        tint: kind == .terminal ? .frost : .berry
                    ) {
                        viewModel.setKind(kind)
                    }
                }
            }
        }
    }

    private var wordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Words this garage uses")
            FlowLayout(spacing: 8) {
                ForEach(viewModel.presets) { preset in
                    ChipButton(title: preset.title, isSelected: viewModel.isSelected(preset), tint: .grape) {
                        viewModel.apply(preset)
                    }
                }
            }
            FieldBlock(label: "First field", placeholder: "Level", text: $viewModel.garage.labels.level, capitalization: .words)
            FieldBlock(label: "Second field", placeholder: "Zone", text: $viewModel.garage.labels.zone, capitalization: .words)
            FieldBlock(label: "Third field", placeholder: "Row", text: $viewModel.garage.labels.row, capitalization: .words)
        }
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "On the ticket")
            HStack(spacing: 8) {
                previewCell(viewModel.garage.labels.level)
                previewCell(viewModel.garage.labels.zone)
                previewCell(viewModel.garage.labels.row)
            }
            .padding(14)
            .background {
                TicketShape(cornerRadius: 22, notchRadius: 9)
                    .fill(LinearGradient(colors: [.berry, .grape], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
        }
    }

    private func previewCell(_ title: String) -> some View {
        VStack(spacing: 4) {
            Text(title.trimmed.isEmpty ? "—" : title.uppercased())
                .font(FloorFont.strong(10))
                .tracking(1.2)
                .foregroundStyle(Color.textPrimary.opacity(0.75))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Capsule()
                .fill(Color.textPrimary.opacity(0.35))
                .frame(width: 28, height: 6)
                .padding(.vertical, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.18)))
    }

    private var footer: some View {
        FloorActionButton(title: viewModel.saveTitle, systemImage: "checkmark", sound: nil, isEnabled: viewModel.canSave) {
            viewModel.save()
            dismiss()
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
