import SwiftUI

enum PillarColor: String, Codable, CaseIterable, Identifiable {
    case red
    case orange
    case yellow
    case green
    case blue
    case purple
    case pink
    case white
    case gray

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }

    var swatch: Color {
        switch self {
        case .red: Color(red: 0.95, green: 0.27, blue: 0.30)
        case .orange: Color(red: 1.0, green: 0.58, blue: 0.22)
        case .yellow: .gold
        case .green: .spearmint
        case .blue: .frost
        case .purple: .grape
        case .pink: .berry
        case .white: .textPrimary
        case .gray: Color(red: 0.6, green: 0.58, blue: 0.66)
        }
    }
}
