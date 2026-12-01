import SwiftUI

struct PhotoPin: View {
    let image: UIImage
    var height: CGFloat = 190
    var tilt: Double = -3

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(10)
            .padding(.bottom, 16)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.textPrimary)
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 10)
            }
            .overlay(alignment: .top) {
                Image(.ornament)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30)
                    .offset(y: -30)
                    .accessibilityHidden(true)
            }
            .rotationEffect(.degrees(tilt))
            .padding(.top, 26)
    }
}
