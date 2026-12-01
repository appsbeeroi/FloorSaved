import SwiftUI

struct ReturnTimeView: View {
    @State private var viewModel = ReturnTimeViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            footer
        }
        .floorSheet()
        .presentationDetents([.large])
        .floorDialog($viewModel.dialog)
    }

    private var header: some View {
        SheetHeader(title: "Return time", subtitle: viewModel.placeLine) {
            dismiss()
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                dial
                presets
                chime
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var dial: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            HStack(spacing: 12) {
                IconCircleButton(systemImage: "minus") {
                    viewModel.shift(minutes: -15)
                }
                .accessibilityLabel("Fifteen minutes earlier")
                VStack(spacing: 6) {
                    Text(viewModel.clockText)
                        .font(FloorFont.display(54))
                        .foregroundStyle(LinearGradient(colors: [.white, .frost], startPoint: .top, endPoint: .bottom))
                        .contentTransition(.numericText())
                        .minimumScaleFactor(0.5)
                    Text(viewModel.relativeText(now: context.date))
                        .font(FloorFont.strong(14))
                        .foregroundStyle(Color.frost)
                        .contentTransition(.opacity)
                }
                .frame(maxWidth: .infinity)
                IconCircleButton(systemImage: "plus") {
                    viewModel.shift(minutes: 15)
                }
                .accessibilityLabel("Fifteen minutes later")
            }
            .padding(.vertical, 26)
            .padding(.horizontal, 16)
            .background {
                TicketShape(cornerRadius: 28, notchRadius: 12)
                    .fill(Color.surface.opacity(0.9))
                    .overlay(TicketShape(cornerRadius: 28, notchRadius: 12).stroke(Color.frost.opacity(0.4), lineWidth: 1))
            }
        }
    }

    private var presets: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "From now", tint: .frost)
            FlowLayout(spacing: 8) {
                ForEach(viewModel.presets) { preset in
                    ChipButton(title: preset.title, isSelected: viewModel.isSelected(preset), tint: .grape) {
                        viewModel.apply(preset)
                    }
                }
            }
        }
    }

    private var chime: some View {
        Button {
            viewModel.previewChime()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "bell.and.waves.left.and.right.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.gold)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.gold.opacity(0.15)))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hear the chime")
                        .font(FloorFont.heading(15))
                        .foregroundStyle(Color.textPrimary)
                    Text("A short music box tune plays with the reminder.")
                        .font(FloorFont.regular(14))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "play.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(16)
            .glassPanel(cornerRadius: 22)
        }
        .buttonStyle(PressableStyle(pressedScale: 0.98))
    }

    private var footer: some View {
        VStack(spacing: 10) {
            FloorActionButton(
                title: viewModel.isSaving ? "Setting…" : "Remind me",
                systemImage: "bell.fill",
                sound: nil,
                isEnabled: !viewModel.isSaving
            ) {
                Task {
                    if await viewModel.save() {
                        dismiss()
                    }
                }
            }
            if viewModel.hasReminder {
                FloorActionButton(title: "Remove reminder", systemImage: "bell.slash.fill", tone: .danger, sound: .remove) {
                    viewModel.remove()
                    dismiss()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
