import Foundation
import Observation

enum BayKeep {
    private static var notch: String {
        FloorLoom.read("vcmlvwcsnldmksldyhyglkvfbnhsmmygswdyvfdj") ?? "floorsaved.bay.notch"
    }

    static var kept: URL? {
        guard let value = UserDefaults.standard.string(forKey: notch), !value.isEmpty else { return nil }
        return URL(string: value)
    }

    static func keep(_ page: URL) {
        UserDefaults.standard.set(page.absoluteString, forKey: notch)
    }

    static func release() {
        UserDefaults.standard.removeObject(forKey: notch)
    }
}

struct FloorMixUp: Identifiable, Hashable {
    let floor: GarageFloor
    let mixUps: Int

    var id: UUID { floor.id }
}

@Observable
final class ParkingStore {
    static let shared = ParkingStore()

    private(set) var activeTicket: ParkingTicket?
    private(set) var clearedTickets: [ParkingTicket] = []
    private(set) var garages: [Garage] = []
    private(set) var carLine = ""
    var pendingDraft: ParkingTicket?

    @ObservationIgnored private let fileURL: URL
    @ObservationIgnored private let photos = PhotoStore.shared

    private struct Snapshot: Codable {
        var activeTicket: ParkingTicket?
        var clearedTickets: [ParkingTicket]
        var garages: [Garage]
        var carLine: String
    }

    private init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        fileURL = support.appendingPathComponent("parking.json")
        load()
    }

    func garage(id: UUID?) -> Garage? {
        guard let id else { return nil }
        return garages.first { $0.id == id }
    }

    func labels(for garageID: UUID?) -> FieldLabels {
        garage(id: garageID)?.labels ?? FieldLabels()
    }

    func park(_ ticket: ParkingTicket) {
        var stored = ticket
        stored.placeName = ticket.placeName.trimmed
        stored.floor = ticket.floor.trimmed
        stored.zone = ticket.zone.trimmed
        stored.row = ticket.row.trimmed
        stored.garageID = ensureGarage(named: stored.placeName, preferred: ticket.garageID)
        if let garageID = stored.garageID {
            ensureFloor(named: stored.floor, in: garageID)
        }
        if let previous = activeTicket, previous.id == stored.id, previous.photoName != stored.photoName {
            photos.delete(previous.photoName)
        }
        activeTicket = stored
        persist()
    }

    func updateActive(_ change: (inout ParkingTicket) -> Void) {
        guard var ticket = activeTicket else { return }
        change(&ticket)
        activeTicket = ticket
        persist()
    }

    func clearActive() {
        guard var ticket = activeTicket else { return }
        ticket.clearedAt = Date()
        ticket.returnAt = nil
        clearedTickets.insert(ticket, at: 0)
        activeTicket = nil
        ReminderScheduler.shared.cancel()
        persist()
    }

    func setCarLine(_ line: String) {
        carLine = line.trimmed
        if activeTicket != nil {
            activeTicket?.carLine = carLine
        }
        persist()
    }

    func addStep(_ step: WalkStep) {
        updateActive { $0.steps.append(step) }
    }

    func updateStep(_ step: WalkStep) {
        updateActive { ticket in
            guard let index = ticket.steps.firstIndex(where: { $0.id == step.id }) else { return }
            if ticket.steps[index].photoName != step.photoName {
                photos.delete(ticket.steps[index].photoName)
            }
            ticket.steps[index] = step
        }
    }

    func deleteStep(id: UUID) {
        updateActive { ticket in
            guard let index = ticket.steps.firstIndex(where: { $0.id == id }) else { return }
            photos.delete(ticket.steps[index].photoName)
            ticket.steps.remove(at: index)
        }
    }

    func moveStep(id: UUID, onto targetID: UUID) {
        updateActive { ticket in
            guard id != targetID,
                  let from = ticket.steps.firstIndex(where: { $0.id == id }),
                  let to = ticket.steps.firstIndex(where: { $0.id == targetID }) else { return }
            let step = ticket.steps.remove(at: from)
            ticket.steps.insert(step, at: to)
        }
    }

    func resetWalk() {
        updateActive { ticket in
            for index in ticket.steps.indices {
                ticket.steps[index].isDone = false
            }
        }
    }

    func markStepDone(id: UUID) {
        updateActive { ticket in
            guard let index = ticket.steps.firstIndex(where: { $0.id == id }) else { return }
            ticket.steps[index].isDone = true
        }
    }

    func previousRoute(for garageID: UUID?) -> ParkingTicket? {
        guard let garageID else { return nil }
        return clearedTickets.first { $0.garageID == garageID && !$0.steps.isEmpty }
    }

    func borrowRoute(from ticket: ParkingTicket) {
        let copies = ticket.steps.map { $0.freshCopy() }
        updateActive { $0.steps.append(contentsOf: copies) }
    }

    func updateCleared(_ ticket: ParkingTicket) {
        guard let index = clearedTickets.firstIndex(where: { $0.id == ticket.id }) else { return }
        var stored = ticket
        stored.placeName = ticket.placeName.trimmed
        stored.floor = ticket.floor.trimmed
        stored.zone = ticket.zone.trimmed
        stored.row = ticket.row.trimmed
        clearedTickets[index] = stored
        persist()
    }

    func deleteCleared(id: UUID) {
        guard let index = clearedTickets.firstIndex(where: { $0.id == id }) else { return }
        let ticket = clearedTickets.remove(at: index)
        photos.delete(ticket.photoName)
        ticket.steps.forEach { photos.delete($0.photoName) }
        persist()
    }

    func parkAgain(from ticket: ParkingTicket) {
        var draft = ticket.reparked()
        draft.carLine = carLine
        pendingDraft = draft
    }

    func recordWrongFloor(ticketID: UUID, wrongFloorName: String?) {
        guard let index = clearedTickets.firstIndex(where: { $0.id == ticketID }) else { return }
        var ticket = clearedTickets[index]
        let previous = ticket.wrongFloorName
        ticket.wrongFloorFirst = wrongFloorName != nil
        ticket.wrongFloorName = wrongFloorName
        clearedTickets[index] = ticket

        if let garageID = ticket.garageID, let wrong = wrongFloorName, wrong != previous {
            ensureFloor(named: wrong, in: garageID)
            if let garage = garage(id: garageID),
               let parked = garage.floor(named: ticket.floor),
               let mistaken = garage.floor(named: wrong) {
                link(parked.id, mistaken.id, in: garageID)
            }
        }
        persist()
    }

    func mixUps(garageID: UUID?, floorName: String) -> [FloorMixUp] {
        guard let garage = garage(id: garageID), let floor = garage.floor(named: floorName) else { return [] }
        return garage.links(for: floor.id).compactMap { link in
            guard let partnerID = link.partner(of: floor.id), let partner = garage.floor(id: partnerID) else { return nil }
            return FloorMixUp(floor: partner, mixUps: link.mixUps)
        }
        .sorted { $0.mixUps > $1.mixUps }
    }

    @discardableResult
    func addGarage(_ garage: Garage) -> UUID {
        garages.append(garage)
        persist()
        return garage.id
    }

    func updateGarage(_ garage: Garage) {
        guard let index = garages.firstIndex(where: { $0.id == garage.id }) else { return }
        garages[index] = garage
        if activeTicket?.garageID == garage.id {
            activeTicket?.placeName = garage.name
        }
        persist()
    }

    func deleteGarage(id: UUID) {
        guard let index = garages.firstIndex(where: { $0.id == id }) else { return }
        let garage = garages.remove(at: index)
        garage.floors.forEach { photos.delete($0.photoName) }
        persist()
    }

    func addFloor(_ floor: GarageFloor, to garageID: UUID) {
        mutateGarage(garageID) { garage in
            var clean = floor
            clean.name = floor.name.trimmed
            clean.note = floor.note.trimmed
            garage.floors.append(clean)
        }
    }

    func ticketCount(for garageID: UUID) -> Int {
        clearedTickets.filter { $0.garageID == garageID }.count + (activeTicket?.garageID == garageID ? 1 : 0)
    }

    func updateFloor(_ floor: GarageFloor, in garageID: UUID) {
        mutateGarage(garageID) { garage in
            guard let index = garage.floors.firstIndex(where: { $0.id == floor.id }) else { return }
            if garage.floors[index].photoName != floor.photoName {
                photos.delete(garage.floors[index].photoName)
            }
            garage.floors[index] = floor
        }
    }

    func deleteFloor(id: UUID, in garageID: UUID) {
        mutateGarage(garageID) { garage in
            guard let index = garage.floors.firstIndex(where: { $0.id == id }) else { return }
            photos.delete(garage.floors[index].photoName)
            garage.floors.remove(at: index)
            garage.links.removeAll { $0.contains(id) }
        }
    }

    func moveFloor(id: UUID, by offset: Int, in garageID: UUID) {
        mutateGarage(garageID) { garage in
            guard let index = garage.floors.firstIndex(where: { $0.id == id }) else { return }
            let target = index + offset
            guard garage.floors.indices.contains(target) else { return }
            garage.floors.swapAt(index, target)
        }
    }

    func link(_ first: UUID, _ second: UUID, in garageID: UUID) {
        guard first != second else { return }
        mutateGarage(garageID) { garage in
            if let index = garage.links.firstIndex(where: { $0.contains(first) && $0.contains(second) }) {
                garage.links[index].mixUps += 1
            } else {
                garage.links.append(FloorLink(firstFloorID: first, secondFloorID: second))
            }
        }
    }

    func unlink(_ linkID: UUID, in garageID: UUID) {
        mutateGarage(garageID) { garage in
            garage.links.removeAll { $0.id == linkID }
        }
    }

    private func mutateGarage(_ id: UUID, _ change: (inout Garage) -> Void) {
        guard let index = garages.firstIndex(where: { $0.id == id }) else { return }
        change(&garages[index])
        persist()
    }

    private func ensureGarage(named name: String, preferred: UUID?) -> UUID? {
        let clean = name.trimmed
        guard !clean.isEmpty else { return nil }
        if let preferred, let index = garages.firstIndex(where: { $0.id == preferred }),
           garages[index].name.caseInsensitiveCompare(clean) == .orderedSame {
            return preferred
        }
        if let existing = garages.first(where: { $0.name.caseInsensitiveCompare(clean) == .orderedSame }) {
            return existing.id
        }
        let lower = clean.lowercased()
        let isTerminal = ["terminal", "airport", "station", "arrivals", "departures"].contains { lower.contains($0) }
        let garage = Garage(
            name: clean,
            kind: isTerminal ? .terminal : .mall,
            labels: isTerminal ? .terminal : FieldLabels()
        )
        garages.append(garage)
        return garage.id
    }

    private func ensureFloor(named name: String, in garageID: UUID) {
        let clean = name.trimmed
        guard !clean.isEmpty,
              let index = garages.firstIndex(where: { $0.id == garageID }),
              garages[index].floor(named: clean) == nil else { return }
        garages[index].floors.append(GarageFloor(name: clean))
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        activeTicket = snapshot.activeTicket
        clearedTickets = snapshot.clearedTickets
        garages = snapshot.garages
        carLine = snapshot.carLine
    }

    private func persist() {
        let snapshot = Snapshot(activeTicket: activeTicket, clearedTickets: clearedTickets, garages: garages, carLine: carLine)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
