import SwiftUI

struct FloorLinkRequest: Identifiable {
    let id = UUID()
    let garageID: UUID
}

@Observable
final class FloorLinkViewModel {
    private(set) var first: UUID?
    private(set) var second: UUID?

    let garageID: UUID

    private let store = ParkingStore.shared

    init(request: FloorLinkRequest) {
        garageID = request.garageID
    }

    private var garage: Garage? {
        store.garage(id: garageID)
    }

    var subtitle: String {
        garage?.name ?? ""
    }

    var floors: [GarageFloor] {
        garage?.floors ?? []
    }

    var canSave: Bool {
        first != nil && second != nil
    }

    var firstName: String {
        first.flatMap { garage?.floor(id: $0)?.name } ?? "?"
    }

    var secondName: String {
        second.flatMap { garage?.floor(id: $0)?.name } ?? "?"
    }

    var previewNote: String {
        guard let first, let second, let garage else {
            return "Tap the two levels you keep confusing."
        }
        if let link = garage.links.first(where: { $0.contains(first) && $0.contains(second) }) {
            return "Already linked, mixed up \(link.mixUps) \(link.mixUps == 1 ? "time" : "times"). Linking again counts one more."
        }
        return "Both tickets will show the other sign so you can compare before walking away."
    }

    var saveTitle: String {
        guard let first, let second, let garage else { return "Link them" }
        return garage.links.contains { $0.contains(first) && $0.contains(second) } ? "Count one more mix-up" : "Link them"
    }

    func marker(for floor: GarageFloor) -> String? {
        if floor.id == first { return "1" }
        if floor.id == second { return "2" }
        return nil
    }

    func toggle(_ floor: GarageFloor) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            if floor.id == first {
                first = second
                second = nil
            } else if floor.id == second {
                second = nil
            } else if first == nil {
                first = floor.id
            } else if second == nil {
                second = floor.id
            } else {
                second = floor.id
            }
        }
    }

    func save() {
        guard let first, let second else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            store.link(first, second, in: garageID)
        }
        SoundPlayer.shared.play(.floorWarning)
    }
}
