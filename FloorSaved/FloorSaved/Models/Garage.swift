import Foundation

enum GarageKind: String, Codable, CaseIterable, Identifiable {
    case mall
    case terminal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mall: "Mall"
        case .terminal: "Terminal"
        }
    }
}

struct FieldLabels: Codable, Hashable {
    var level = "Level"
    var zone = "Zone"
    var row = "Row"

    static let terminal = FieldLabels(level: "Deck", zone: "Row", row: "Stall")
}

struct GarageFloor: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var note = ""
    var photoName: String?
}

struct FloorLink: Identifiable, Codable, Hashable {
    var id = UUID()
    var firstFloorID: UUID
    var secondFloorID: UUID
    var mixUps = 1

    func contains(_ floorID: UUID) -> Bool {
        firstFloorID == floorID || secondFloorID == floorID
    }

    func partner(of floorID: UUID) -> UUID? {
        if firstFloorID == floorID { return secondFloorID }
        if secondFloorID == floorID { return firstFloorID }
        return nil
    }
}

struct Garage: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var kind: GarageKind = .mall
    var labels = FieldLabels()
    var entranceNote = ""
    var floors: [GarageFloor] = []
    var links: [FloorLink] = []

    func floor(named name: String) -> GarageFloor? {
        floors.first { $0.name.trimmed.caseInsensitiveCompare(name.trimmed) == .orderedSame }
    }

    func floor(id: UUID) -> GarageFloor? {
        floors.first { $0.id == id }
    }

    func links(for floorID: UUID) -> [FloorLink] {
        links.filter { $0.contains(floorID) }
    }
}
