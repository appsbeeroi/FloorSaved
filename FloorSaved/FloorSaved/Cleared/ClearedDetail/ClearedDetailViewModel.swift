import SwiftUI

@Observable
final class ClearedDetailViewModel {
    var ticket: ParkingTicket
    var wrongFloor: String?
    var typedWrongFloor = ""
    var dialog: FloorDialog?

    private let original: ParkingTicket
    private let store = ParkingStore.shared
    private let photos = PhotoStore.shared

    init(ticket: ParkingTicket) {
        self.ticket = ticket
        original = ticket
        wrongFloor = ticket.wrongFloorFirst ? ticket.wrongFloorName : nil
    }

    var labels: FieldLabels {
        store.labels(for: ticket.garageID)
    }

    var title: String {
        original.placeName
    }

    var subtitle: String {
        TimeText.day(original.clearedAt ?? original.parkedAt)
    }

    var photo: UIImage? {
        photos.image(named: ticket.photoName)
    }

    func stepPhoto(_ step: WalkStep) -> UIImage? {
        photos.image(named: step.photoName)
    }

    var timeline: [(title: String, value: String)] {
        let cleared = original.clearedAt ?? original.parkedAt
        return [
            ("Parked", TimeText.clock(original.parkedAt)),
            ("Found", TimeText.clock(cleared)),
            ("Stay", TimeText.span(from: original.parkedAt, to: cleared))
        ]
    }

    var floorChoices: [String] {
        let parked = ticket.floor.trimmed
        var names = store.garage(id: ticket.garageID)?.floors.map(\.name) ?? []
        if let wrongFloor, !names.contains(wrongFloor) {
            names.append(wrongFloor)
        }
        return names.filter { $0.caseInsensitiveCompare(parked) != .orderedSame }
    }

    var wrongFloorNote: String {
        if let wrongFloor {
            return "\(wrongFloor) and \(ticket.floor.trimmed) get linked in Garages, and the next ticket on either level warns you."
        }
        return "Tell the app which level you checked first. Next time it shows a warning with that level's sign."
    }

    var canSave: Bool {
        !ticket.placeName.trimmed.isEmpty && !ticket.floor.trimmed.isEmpty
    }

    var hasChanges: Bool {
        ticket != original || wrongFloor != (original.wrongFloorFirst ? original.wrongFloorName : nil)
    }

    var canAddTyped: Bool {
        let name = typedWrongFloor.trimmed
        return !name.isEmpty && name.caseInsensitiveCompare(ticket.floor.trimmed) != .orderedSame
    }

    func isWrongFloor(_ name: String) -> Bool {
        wrongFloor == name
    }

    func toggleWrongFloor(_ name: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            wrongFloor = wrongFloor == name ? nil : name
        }
        if wrongFloor != nil {
            SoundPlayer.shared.play(.floorWarning)
        }
    }

    func addTypedWrongFloor() {
        guard canAddTyped else { return }
        let name = typedWrongFloor.trimmed
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            wrongFloor = name
            typedWrongFloor = ""
        }
        SoundPlayer.shared.play(.floorWarning)
    }

    func save() {
        var stored = ticket
        stored.wrongFloorFirst = original.wrongFloorFirst
        stored.wrongFloorName = original.wrongFloorName
        store.updateCleared(stored)
        let previous = original.wrongFloorFirst ? original.wrongFloorName : nil
        if wrongFloor != previous {
            store.recordWrongFloor(ticketID: ticket.id, wrongFloorName: wrongFloor)
        }
        SoundPlayer.shared.play(.ticketSet)
    }

    func parkAgain() {
        if hasChanges && canSave {
            save()
        }
        let source = store.clearedTickets.first { $0.id == ticket.id } ?? ticket
        store.parkAgain(from: source)
    }

    func askDelete(dismiss: @escaping () -> Void) {
        dialog = FloorDialog(
            art: .emptyCleared,
            title: "Delete this ticket?",
            message: "Its photo and walking steps go away too. Garage links you already made stay.",
            confirmTitle: "Delete ticket",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.store.deleteCleared(id: self.original.id)
            dismiss()
        }
    }

    func requestClose(dismiss: @escaping () -> Void) {
        guard hasChanges else {
            dismiss()
            return
        }
        dialog = FloorDialog(
            art: .emptyCleared,
            title: "Leave without saving?",
            message: "Your edits to this ticket will not be kept.",
            confirmTitle: "Discard",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep editing",
            onConfirm: dismiss
        )
    }
}
