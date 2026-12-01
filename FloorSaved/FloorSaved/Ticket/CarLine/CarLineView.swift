import SwiftUI

struct CarLineView: View {
    @State private var viewModel = CarLineViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            footer
        }
        .floorSheet()
        .presentationDetents([.large])
    }

    private var header: some View {
        SheetHeader(title: "Your car", subtitle: "Printed on every ticket") {
            dismiss()
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                preview
                FieldBlock(
                    label: "What you call it",
                    placeholder: "Silver hatchback “Biscuit”",
                    text: $viewModel.text
                )
                wordGroup(title: "Color", words: viewModel.colors, tint: .berry)
                wordGroup(title: "Body", words: viewModel.bodies, tint: .grape)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var preview: some View {
        HStack(spacing: 16) {
            Image(.carBadge)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
            VStack(alignment: .leading, spacing: 4) {
                Text("ON THE TICKET")
                    .font(FloorFont.strong(11))
                    .tracking(1.6)
                    .foregroundStyle(Color.textPrimary.opacity(0.7))
                Text(viewModel.preview)
                    .font(FloorFont.heading(18))
                    .foregroundStyle(viewModel.isPlaceholder ? Color.textPrimary.opacity(0.5) : Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .background {
            TicketShape(cornerRadius: 24, notchRadius: 10)
                .fill(LinearGradient(colors: [.berry, .grape], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(TicketShape(cornerRadius: 24, notchRadius: 10).stroke(Color.white.opacity(0.3), lineWidth: 1))
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.preview)
    }

    private func wordGroup(title: String, words: [String], tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: title)
            FlowLayout(spacing: 8) {
                ForEach(words, id: \.self) { word in
                    ChipButton(title: word, isSelected: viewModel.contains(word), tint: tint) {
                        viewModel.toggle(word)
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            FloorActionButton(title: "Save my car", systemImage: "checkmark", sound: nil) {
                viewModel.save()
                dismiss()
            }
            if viewModel.canClear {
                FloorActionButton(title: "Clear description", tone: .danger, sound: .remove) {
                    viewModel.clear()
                    dismiss()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
