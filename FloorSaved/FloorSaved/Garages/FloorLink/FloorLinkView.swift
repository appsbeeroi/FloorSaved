import SwiftUI

struct FloorLinkView: View {
    @State private var viewModel: FloorLinkViewModel
    @Environment(\.dismiss) private var dismiss

    init(request: FloorLinkRequest) {
        _viewModel = State(initialValue: FloorLinkViewModel(request: request))
    }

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
        SheetHeader(title: "Link two levels", subtitle: viewModel.subtitle) {
            dismiss()
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                preview
                SectionLabel(title: "Levels", tint: .frost)
                FlowLayout(spacing: 10) {
                    ForEach(viewModel.floors) { floor in
                        levelTile(floor)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var preview: some View {
        VStack(spacing: 10) {
            Image(.emptyGarages)
                .resizable()
                .scaledToFit()
                .frame(height: 110)
                .accessibilityHidden(true)
            pairLine
            Text(viewModel.previewNote)
                .font(FloorFont.regular(15))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .glassPanel(cornerRadius: 26)
        .animation(.easeInOut(duration: 0.2), value: viewModel.firstName + viewModel.secondName)
    }

    private var pairLine: some View {
        HStack(spacing: 14) {
            pairName(viewModel.firstName)
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 18, weight: .heavy))
                .foregroundStyle(Color.gold)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.gold.opacity(0.14)))
                .overlay(Circle().strokeBorder(Color.gold.opacity(0.4), lineWidth: 1))
            pairName(viewModel.secondName)
        }
    }

    private func pairName(_ name: String) -> some View {
        Text(name)
            .font(FloorFont.display(28))
            .foregroundStyle(name == "?" ? Color.textTertiary : Color.frost)
            .multilineTextAlignment(.center)
            .contentTransition(.opacity)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func levelTile(_ floor: GarageFloor) -> some View {
        let marker = viewModel.marker(for: floor)
        return Button {
            viewModel.toggle(floor)
        } label: {
            HStack(spacing: 10) {
                Text(floor.name)
                    .font(FloorFont.display(20))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if let marker {
                    Text(marker)
                        .font(FloorFont.display(11))
                        .foregroundStyle(Color.backdrop)
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(Color.frost))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(marker == nil ? Color.surfaceRaised.opacity(0.7) : Color.frost.opacity(0.18))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(marker == nil ? Color.hairline : Color.frost, lineWidth: 1.5)
            }
        }
        .buttonStyle(PressableStyle(pressedScale: 0.94))
    }

    private var footer: some View {
        FloorActionButton(title: viewModel.saveTitle, systemImage: "arrow.left.arrow.right", sound: nil, isEnabled: viewModel.canSave) {
            viewModel.save()
            dismiss()
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
}
