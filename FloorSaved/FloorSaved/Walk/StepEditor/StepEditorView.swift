import SwiftUI

struct StepEditorView: View {
    @State private var viewModel: StepEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(request: StepEditorRequest) {
        _viewModel = State(initialValue: StepEditorViewModel(request: request))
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
                FieldBlock(
                    label: "What you see",
                    placeholder: "Take the lift by the cinema up to Level 2",
                    text: $viewModel.step.text
                )
                starters
                SwatchPicker(title: "Landmark color", selection: $viewModel.step.color)
                PhotoAttachBlock(
                    title: "Landmark photo",
                    hint: "A sign, a door or a shop front that marks this turn.",
                    image: viewModel.photo,
                    onPick: viewModel.pick,
                    onRemove: viewModel.removePhoto
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var starters: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Quick starts")
            FlowLayout(spacing: 8) {
                ForEach(viewModel.starters, id: \.self) { starter in
                    ChipButton(title: starter, tint: .gold) {
                        viewModel.useStarter(starter)
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            FloorActionButton(title: viewModel.saveTitle, systemImage: "checkmark", sound: nil, isEnabled: viewModel.canSave) {
                viewModel.save()
                dismiss()
            }
            if !viewModel.isNew {
                FloorActionButton(title: "Remove step", systemImage: "trash", tone: .danger) {
                    viewModel.askDelete { dismiss() }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
