import Foundation

struct ParkingTicket: Identifiable, Codable, Hashable {
    var id = UUID()
    var garageID: UUID?
    var placeName = ""
    var floor = ""
    var zone = ""
    var row = ""
    var pillarColor: PillarColor?
    var photoName: String?
    var entranceNote = ""
    var cargoNote = ""
    var carLine = ""
    var parkedAt = Date()
    var returnAt: Date?
    var clearedAt: Date?
    var steps: [WalkStep] = []
    var wrongFloorFirst = false
    var wrongFloorName: String?

    var isBlank: Bool {
        [placeName, floor, zone, row, entranceNote, cargoNote]
            .allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            && photoName == nil
            && pillarColor == nil
    }

    var canPark: Bool {
        !placeName.trimmed.isEmpty && !floor.trimmed.isEmpty
    }

    var searchText: String {
        ([placeName, floor, zone, row, entranceNote, cargoNote, carLine] + steps.map(\.text))
            .joined(separator: " ")
            .lowercased()
    }

    func reparked() -> ParkingTicket {
        ParkingTicket(
            garageID: garageID,
            placeName: placeName,
            floor: floor,
            zone: zone,
            row: row,
            pillarColor: pillarColor,
            entranceNote: entranceNote,
            carLine: carLine
        )
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
