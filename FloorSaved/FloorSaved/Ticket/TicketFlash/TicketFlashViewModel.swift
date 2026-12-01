import UIKit
import Observation

@Observable
final class TicketFlashViewModel {
    private let store = ParkingStore.shared

    @ObservationIgnored private var savedBrightness: CGFloat?

    var ticket: ParkingTicket? {
        store.activeTicket
    }

    var labels: FieldLabels {
        store.labels(for: ticket?.garageID)
    }

    var photo: UIImage? {
        PhotoStore.shared.image(named: ticket?.photoName)
    }

    var details: [(title: String, value: String)] {
        guard let ticket else { return [] }
        return [(labels.zone, ticket.zone), (labels.row, ticket.row)].filter { !$0.1.isEmpty }
    }

    func brighten() {
        guard let screen = currentScreen else { return }
        savedBrightness = screen.brightness
        screen.brightness = 1
    }

    func restore() {
        guard let screen = currentScreen, let savedBrightness else { return }
        screen.brightness = savedBrightness
        self.savedBrightness = nil
    }

    private var currentScreen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .screen
    }
}
