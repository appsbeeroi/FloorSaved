import SwiftUI

struct StepEditorRequest: Identifiable {
    let id = UUID()
    let step: WalkStep
    let isNew: Bool
    let position: Int
}

@Observable
final class StepEditorViewModel {
    var step: WalkStep
    var dialog: FloorDialog?

    let isNew: Bool
    let position: Int
    let starters = ["Lift by the", "Stairs next to", "Turn left at", "Turn right at", "Walk past", "Exit through"]

    private let original: WalkStep
    private let store = ParkingStore.shared
    private let photos = PhotoStore.shared

    @ObservationIgnored private var sessionPhotos: Set<String> = []

    init(request: StepEditorRequest) {
        step = request.step
        original = request.step
        isNew = request.isNew
        position = request.position
    }

    var title: String {
        isNew ? "New step" : "Edit step"
    }

    var subtitle: String {
        "Bead \(position)"
    }

    var saveTitle: String {
        isNew ? "Add to the walk" : "Save step"
    }

    var canSave: Bool {
        !step.text.trimmed.isEmpty
    }

    var photo: UIImage? {
        photos.image(named: step.photoName)
    }

    func useStarter(_ starter: String) {
        let current = step.text.trimmed
        step.text = current.isEmpty ? starter + " " : current + " " + starter.lowercased() + " "
    }

    func pick(_ image: UIImage) {
        dropSessionPhoto(step.photoName)
        guard let name = photos.save(image) else { return }
        sessionPhotos.insert(name)
        step.photoName = name
    }

    func removePhoto() {
        dropSessionPhoto(step.photoName)
        step.photoName = nil
    }

    func save() {
        step.text = step.text.trimmed
        if let kept = step.photoName {
            sessionPhotos.remove(kept)
        }
        sessionPhotos.forEach(photos.delete)
        sessionPhotos.removeAll()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            if isNew {
                store.addStep(step)
            } else {
                store.updateStep(step)
            }
        }
        SoundPlayer.shared.play(.stepNext)
    }

    func askDelete(dismiss: @escaping () -> Void) {
        dialog = FloorDialog(
            art: .emptyWalk,
            title: "Remove this bead?",
            message: "The step and its photo leave the walk. The rest of the string stays in order.",
            confirmTitle: "Remove step",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.discard()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                self.store.deleteStep(id: self.original.id)
            }
            dismiss()
        }
    }

    func requestClose(dismiss: @escaping () -> Void) {
        guard step != original, !(isNew && step.text.trimmed.isEmpty && step.photoName == nil) else {
            discard()
            dismiss()
            return
        }
        dialog = FloorDialog(
            art: .emptyWalk,
            title: "Drop this step?",
            message: "What you typed here will not be saved.",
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
