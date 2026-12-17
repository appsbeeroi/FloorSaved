import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var glass = BayGlass(backdrop: .white)

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                BayPane(glass: glass)
                    .ignoresSafeArea(edges: .bottom)
                if !glass.settled && !glass.failed {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.black)
                        .controlSize(.large)
                }
            }
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear {
            glass.open(BayTuning.board)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                SoundPlayer.shared.play(.tap)
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.black)
            }
            Text("Privacy Policy")
                .font(FloorFont.emphasis(17))
                .foregroundStyle(.black)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.white)
    }
}
