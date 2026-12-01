import SwiftUI

struct GarageEditorRequest: Identifiable {
    let id = UUID()
    let garage: Garage
    let isNew: Bool
}

struct LabelPreset: Identifiable {
    let labels: FieldLabels

    var id: String { title }

    var title: String {
        "\(labels.level) · \(labels.zone) · \(labels.row)"
    }
}

@Observable
final class GarageEditorViewModel {
    var garage: Garage
    var dialog: FloorDialog?

    let isNew: Bool
    let presets = [
        LabelPreset(labels: FieldLabels()),
        LabelPreset(labels: .terminal),
        LabelPreset(labels: FieldLabels(level: "Floor", zone: "Color", row: "Pillar")),
        LabelPreset(labels: FieldLabels(level: "Level", zone: "Section", row: "Bay"))
    ]

    private let original: Garage
    private let store = ParkingStore.shared

    init(request: GarageEditorRequest) {
        garage = request.garage
        original = request.garage
        isNew = request.isNew
    }

    var title: String {
        isNew ? "New garage" : "Edit garage"
    }

    var saveTitle: String {
        isNew ? "Save garage" : "Save changes"
    }

    var isNameTaken: Bool {
        let name = garage.name.trimmed
        return store.garages.contains { $0.id != garage.id && $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    var canSave: Bool {
        !garage.name.trimmed.isEmpty
            && !isNameTaken
            && !garage.labels.level.trimmed.isEmpty
            && !garage.labels.zone.trimmed.isEmpty
            && !garage.labels.row.trimmed.isEmpty
    }

    func isSelected(_ preset: LabelPreset) -> Bool {
        preset.labels == garage.labels
    }

    func setKind(_ kind: GarageKind) {
        let wasDefault = garage.labels == FieldLabels() || garage.labels == .terminal
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            garage.kind = kind
            if wasDefault {
                garage.labels = kind == .terminal ? .terminal : FieldLabels()
            }
        }
    }

    func apply(_ preset: LabelPreset) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            garage.labels = preset.labels
        }
    }

    func save() {
        garage.name = garage.name.trimmed
        garage.entranceNote = garage.entranceNote.trimmed
        garage.labels = FieldLabels(
            level: garage.labels.level.trimmed,
            zone: garage.labels.zone.trimmed,
            row: garage.labels.row.trimmed
        )
        if isNew {
            store.addGarage(garage)
        } else {
            store.updateGarage(garage)
        }
        SoundPlayer.shared.play(.ticketSet)
    }

    func requestClose(dismiss: @escaping () -> Void) {
        guard garage != original else {
            dismiss()
            return
        }
        dialog = FloorDialog(
            art: .emptyGarages,
            title: "Leave without saving?",
            message: "The garage keeps its old name, words and entrance.",
            confirmTitle: "Discard",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep editing",
            onConfirm: dismiss
        )
    }
}
