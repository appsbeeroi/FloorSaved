import SwiftUI

struct FloorEditorRequest: Identifiable {
    let id = UUID()
    let garageID: UUID
    let floor: GarageFloor
    let isNew: Bool
}

@Observable
final class FloorEditorViewModel {
    var floor: GarageFloor
    var dialog: FloorDialog?

    let isNew: Bool
    let garageID: UUID

    private let original: GarageFloor
    private let store = ParkingStore.shared
    private let photos = PhotoStore.shared

    @ObservationIgnored private var sessionPhotos: Set<String> = []

    init(request: FloorEditorRequest) {
        floor = request.floor
        original = request.floor
        isNew = request.isNew
        garageID = request.garageID
    }

    private var garage: Garage? {
        store.garage(id: garageID)
    }

    var title: String {
        isNew ? "New \(levelWord.lowercased())" : "Edit \(levelWord.lowercased())"
    }

    var subtitle: String {
        garage?.name ?? ""
    }

    var levelWord: String {
        garage?.labels.level ?? "Level"
    }

    var photo: UIImage? {
        photos.image(named: floor.photoName)
    }

    var isNameTaken: Bool {
        let name = floor.name.trimmed
        return garage?.floors.contains { $0.id != floor.id && $0.name.caseInsensitiveCompare(name) == .orderedSame } ?? false
    }

    var canSave: Bool {
        !floor.name.trimmed.isEmpty && !isNameTaken
    }

    private var position: Int? {
        garage?.floors.firstIndex { $0.id == floor.id }
    }

    var canMoveUp: Bool {
        guard !isNew, let position else { return false }
        return position > 0
    }

    var canMoveDown: Bool {
        guard !isNew, let position, let garage else { return false }
        return position < garage.floors.count - 1
    }

    func move(by offset: Int) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            store.moveFloor(id: floor.id, by: offset, in: garageID)
        }
    }

    func pick(_ image: UIImage) {
        dropSessionPhoto(floor.photoName)
        guard let name = photos.save(image) else { return }
        sessionPhotos.insert(name)
        floor.photoName = name
    }

    func removePhoto() {
        dropSessionPhoto(floor.photoName)
        floor.photoName = nil
    }

    func save() {
        floor.name = floor.name.trimmed
        floor.note = floor.note.trimmed
        if let kept = floor.photoName {
            sessionPhotos.remove(kept)
        }
        sessionPhotos.forEach(photos.delete)
        sessionPhotos.removeAll()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            if isNew {
                store.addFloor(floor, to: garageID)
            } else {
                store.updateFloor(floor, in: garageID)
            }
        }
        SoundPlayer.shared.play(.ticketSet)
    }

    func askDelete(dismiss: @escaping () -> Void) {
        dialog = FloorDialog(
            art: .emptyGarages,
            title: "Remove \(original.name)?",
            message: "Its note, sign photo and any links to other levels go away.",
            confirmTitle: "Remove \(levelWord.lowercased())",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.sessionPhotos.forEach(self.photos.delete)
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                self.store.deleteFloor(id: self.original.id, in: self.garageID)
            }
            dismiss()
        }
    }

    func requestClose(dismiss: @escaping () -> Void) {
        guard floor != original else {
            dismiss()
            return
        }
        dialog = FloorDialog(
            art: .emptyGarages,
            title: "Leave without saving?",
            message: "Changes to this \(levelWord.lowercased()) will not be kept.",
            confirmTitle: "Discard",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep editing"
        ) { [weak self] in
            guard let self else { return }
            self.sessionPhotos.forEach(self.photos.delete)
            self.sessionPhotos.removeAll()
            dismiss()
        }
    }

    private func dropSessionPhoto(_ name: String?) {
        guard let name, sessionPhotos.contains(name) else { return }
        photos.delete(name)
        sessionPhotos.remove(name)
    }
}
