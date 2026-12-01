import Foundation
import Observation

@Observable
final class CarLineViewModel {
    var text: String

    let colors = ["White", "Black", "Silver", "Red", "Blue", "Green", "Beige"]
    let bodies = ["Hatchback", "Sedan", "SUV", "Wagon", "Van", "Pickup", "Coupe"]

    private let store = ParkingStore.shared

    init() {
        text = ParkingStore.shared.carLine
    }

    var preview: String {
        text.trimmed.isEmpty ? "Your car in a few words" : text.trimmed
    }

    var isPlaceholder: Bool {
        text.trimmed.isEmpty
    }

    var canClear: Bool {
        !store.carLine.isEmpty
    }

    func contains(_ word: String) -> Bool {
        text.range(of: word, options: .caseInsensitive) != nil
    }

    func toggle(_ word: String) {
        if contains(word) {
            text = text
                .replacingOccurrences(of: word, with: "", options: .caseInsensitive)
                .split(separator: " ")
                .joined(separator: " ")
        } else {
            let lowered = text.trimmed.isEmpty ? word : word.lowercased()
            text = (text.trimmed + " " + lowered).trimmed
        }
    }

    func save() {
        store.setCarLine(text)
        SoundPlayer.shared.play(.ticketSet)
    }

    func clear() {
        text = ""
        store.setCarLine("")
    }
}
