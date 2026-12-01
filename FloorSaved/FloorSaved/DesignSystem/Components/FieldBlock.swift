import SwiftUI

struct FieldBlock: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var allowsNewLines = false
    var capitalization: TextInputAutocapitalization = .sentences

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            caption
            input
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(container)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
        .animation(.easeOut(duration: 0.2), value: isFocused)
    }

    private var caption: some View {
        Text(label.uppercased())
            .font(FloorFont.strong(11))
            .tracking(1.6)
            .foregroundStyle(isFocused ? Color.gold : Color.textTertiary)
    }

    private var input: some View {
        TextField(
            "",
            text: $text,
            prompt: Text(placeholder).foregroundStyle(Color.textTertiary.opacity(0.8)),
            axis: .vertical
        )
        .font(FloorFont.body(17))
        .foregroundStyle(Color.textPrimary)
        .tint(.berry)
        .focused($isFocused)
        .textInputAutocapitalization(capitalization)
        .submitLabel(.done)
        .onChange(of: text) { _, newValue in
            guard !allowsNewLines, newValue.contains("\n") else { return }
            text = newValue.replacingOccurrences(of: "\n", with: "")
            isFocused = false
        }
    }

    private var container: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.surfaceRaised.opacity(isFocused ? 0.95 : 0.6))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isFocused ? Color.berry.opacity(0.8) : Color.hairline, lineWidth: 1)
            }
    }
}
