import SwiftUI

struct TicketEditorRequest: Identifiable {
    let id = UUID()
    let ticket: ParkingTicket
    let isNew: Bool
}

@Observable
final class TicketEditorViewModel {
    var draft: ParkingTicket
    var dialog: FloorDialog?

    let isNew: Bool

    private let original: ParkingTicket
    private let store = ParkingStore.shared
    private let photos = PhotoStore.shared

    @ObservationIgnored private var sessionPhotos: Set<String> = []

    init(request: TicketEditorRequest) {
        draft = request.ticket
        original = request.ticket
        isNew = request.isNew
    }

    var title: String {
        isNew ? "New ticket" : "Edit ticket"
    }

    var subtitle: String {
        isNew ? "Parking now" : "Parked at \(TimeText.clock(draft.parkedAt))"
    }

    var saveTitle: String {
        isNew ? "Park it here" : "Save ticket"
    }

    var garages: [Garage] {
        store.garages
    }

    var matchedGarage: Garage? {
        let name = draft.placeName.trimmed
        guard !name.isEmpty else { return nil }
        return store.garages.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    var labels: FieldLabels {
        if let garage = matchedGarage {
            return garage.labels
        }
        let lower = draft.placeName.lowercased()
        return ["terminal", "airport"].contains(where: lower.contains) ? .terminal : FieldLabels()
    }

    var floorSuggestions: [String] {
        matchedGarage?.floors.map(\.name) ?? []
    }

    var photo: UIImage? {
        photos.image(named: draft.photoName)
    }

    var canSave: Bool {
        draft.canPark
    }

    var missingHint: String? {
        if draft.placeName.trimmed.isEmpty { return "Add the mall or terminal to park" }
        if draft.floor.trimmed.isEmpty { return "Add the \(labels.level.lowercased()) to park" }
        return nil
    }

    var mixUpWarning: String? {
        guard let garage = matchedGarage, !draft.floor.trimmed.isEmpty else { return nil }
        let names = store.mixUps(garageID: garage.id, floorName: draft.floor).map(\.floor.name)
        guard !names.isEmpty else { return nil }
        return "You have mixed this up with \(names.joined(separator: ", ")) before"
    }

    func isSelected(_ garage: Garage) -> Bool {
        matchedGarage?.id == garage.id
    }

    func isSelected(floor name: String) -> Bool {
        draft.floor.trimmed.caseInsensitiveCompare(name) == .orderedSame
    }

    func select(_ garage: Garage) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            draft.garageID = garage.id
            draft.placeName = garage.name
            if draft.entranceNote.trimmed.isEmpty {
                draft.entranceNote = garage.entranceNote
            }
        }
    }

    func select(floor name: String) {
        draft.floor = name
    }

    func pick(_ image: UIImage) {
        dropSessionPhoto(draft.photoName)
        guard let name = photos.save(image) else { return }
        sessionPhotos.insert(name)
        draft.photoName = name
    }

    func removePhoto() {
        dropSessionPhoto(draft.photoName)
        draft.photoName = nil
    }

    func save() -> Bool {
        guard canSave else { return false }
        if let garage = matchedGarage {
            draft.garageID = garage.id
        } else {
            draft.garageID = nil
        }
        let warn = mixUpWarning != nil
        if let kept = draft.photoName {
            sessionPhotos.remove(kept)
        }
        sessionPhotos.forEach(photos.delete)
        sessionPhotos.removeAll()
        store.park(draft)
        SoundPlayer.shared.play(.ticketSet)
        if warn {
            Task {
                try? await Task.sleep(for: .milliseconds(900))
                SoundPlayer.shared.play(.floorWarning)
            }
        }
        return true
    }

    func requestClose(dismiss: @escaping () -> Void) {
        let untouched = draft == original
        if untouched || (isNew && draft.isBlank) {
            discard()
            dismiss()
            return
        }
        dialog = FloorDialog(
            art: .emptyTicket,
            title: isNew ? "Throw away this draft?" : "Drop your changes?",
            message: isNew
                ? "Nothing gets parked and any photo you added is removed."
                : "The ticket stays the way it was before you opened it.",
            confirmTitle: "Discard",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep editing"
        ) { [weak self] in
            self?.discard()
            dismiss()
        }
    }

    private func discard() {
        sessionPhotos.forEach(photos.delete)
        sessionPhotos.removeAll()
    }

    private func dropSessionPhoto(_ name: String?) {
        guard let name, sessionPhotos.contains(name) else { return }
        photos.delete(name)
        sessionPhotos.remove(name)
    }
}
