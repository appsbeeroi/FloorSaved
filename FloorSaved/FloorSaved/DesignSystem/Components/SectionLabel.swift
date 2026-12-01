import SwiftUI

struct SectionLabel: View {
    let title: String
    var tint: Color = .gold

    var body: some View {
        HStack(spacing: 7) {
            Image(.snowflake)
                .renderingMode(.template)
                .resizable()
                .frame(width: 12, height: 12)
                .foregroundStyle(tint)
            Text(title.uppercased())
                .font(FloorFont.strong(11))
                .tracking(2)
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct InfoTag: View {
    let text: String
    var systemImage: String?
    var tint: Color = .frost

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .bold))
            }
            Text(text)
                .font(FloorFont.strong(12))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(tint.opacity(0.14)))
        .overlay(Capsule().strokeBorder(tint.opacity(0.35), lineWidth: 1))
    }
}
