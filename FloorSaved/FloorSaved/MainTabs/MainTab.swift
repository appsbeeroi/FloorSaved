import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable {
    case ticket
    case walk
    case garages
    case cleared

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .ticket: "Ticket"
        case .walk: "Walk"
        case .garages: "Garages"
        case .cleared: "Cleared"
        }
    }

    var icon: ImageResource {
        switch self {
        case .ticket: .tabTicket
        case .walk: .tabWalk
        case .garages: .tabGarages
        case .cleared: .tabCleared
        }
    }

    var selectedIcon: ImageResource {
        switch self {
        case .ticket: .tabTicketFill
        case .walk: .tabWalkFill
        case .garages: .tabGaragesFill
        case .cleared: .tabClearedFill
        }
    }

    var levelMark: String {
        "L\(rawValue + 1)"
    }

    var glow: Color {
        switch self {
        case .ticket: .berry
        case .walk: .gold
        case .garages: .frost
        case .cleared: .spearmint
        }
    }
}
