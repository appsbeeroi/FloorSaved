import SwiftUI

struct FloorEditorView: View {
    @State private var viewModel: FloorEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(request: FloorEditorRequest) {
        _viewModel = State(initialValue: FloorEditorViewModel(request: request))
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
                FieldBlock(label: "Name on the sign", placeholder: "B2, P3, Level 4", text: $viewModel.floor.name, capitalization: .characters)
                if viewModel.isNameTaken {
                    InfoTag(text: "This garage already has a \(viewModel.levelWord.lowercased()) with that name", systemImage: "exclamationmark.circle.fill", tint: .berry)
                }
                FieldBlock(
                    label: "What makes it different",
                    placeholder: "Green walls, the lift opens to the left",
                    text: $viewModel.floor.note,
                    allowsNewLines: true
                )
                PhotoAttachBlock(
                    title: "Sign photo",
                    hint: "The board by the lift or the number painted on the wall.",
                    image: viewModel.photo,
                    onPick: viewModel.pick,
                    onRemove: viewModel.removePhoto
                )
                if viewModel.canMoveUp || viewModel.canMoveDown {
                    order
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var order: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Place in the stack", tint: .frost)
            HStack(spacing: 8) {
                if viewModel.canMoveUp {
                    ChipButton(title: "Move up", systemImage: "arrow.up", tint: .frost) {
                        viewModel.move(by: -1)
                    }
                }
                if viewModel.canMoveDown {
                    ChipButton(title: "Move down", systemImage: "arrow.down", tint: .frost) {
                        viewModel.move(by: 1)
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            FloorActionButton(title: viewModel.isNew ? "Add to the stack" : "Save", systemImage: "checkmark", sound: nil, isEnabled: viewModel.canSave) {
                viewModel.save()
                dismiss()
            }
            if !viewModel.isNew {
                FloorActionButton(title: "Remove", systemImage: "trash", tone: .danger) {
                    viewModel.askDelete { dismiss() }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
