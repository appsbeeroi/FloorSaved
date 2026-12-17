import SwiftUI
import UIKit
import AppTrackingTransparency
import AdSupport

enum BayConsent {
    static func mark() async -> String? {
        await waitForActiveScene()
        var attempt = 0
        while attempt < 3 {
            attempt += 1
            let status = await ATTrackingManager.requestTrackingAuthorization()
            if status == .notDetermined {
                try? await Task.sleep(for: .milliseconds(400))
                continue
            }
            guard status == .authorized else { return nil }
            let value = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            if value == "00000000-0000-0000-0000-000000000000" { return nil }
            return value
        }
        return nil
    }

    private static func waitForActiveScene() async {
        for _ in 0..<80 {
            let active = UIApplication.shared.connectedScenes.contains { $0.activationState == .foregroundActive }
            if active { return }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}

struct LinkedLevel: Identifiable {
    let link: FloorLink
    let partner: GarageFloor

    var id: UUID { link.id }
}

@Observable
final class GaragesViewModel {
    var selectedID: UUID?
    var garageRequest: GarageEditorRequest?
    var floorRequest: FloorEditorRequest?
    var linkRequest: FloorLinkRequest?
    var dialog: FloorDialog?

    private let store = ParkingStore.shared
    private let tints: [Color] = [.berry, .frost, .gold, .spearmint, .grape]

    var garages: [Garage] {
        store.garages
    }

    var selected: Garage? {
        garages.first { $0.id == selectedID } ?? garages.first
    }

    var eyebrow: String {
        switch garages.count {
        case 0: "Places you park"
        case 1: "One place saved"
        default: "\(garages.count) places saved"
        }
    }

    func isSelected(_ garage: Garage) -> Bool {
        selected?.id == garage.id
    }

    func select(_ garage: Garage) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            selectedID = garage.id
        }
    }

    func selectNewest() {
        guard let newest = garages.last else { return }
        select(newest)
    }

    func tint(at index: Int) -> Color {
        tints[index % tints.count]
    }

    func usage(for garage: Garage) -> String {
        let count = store.ticketCount(for: garage.id)
        switch count {
        case 0: return "No tickets here yet"
        case 1: return "Parked here once"
        default: return "Parked here \(count) times"
        }
    }

    func hasCar(on floor: GarageFloor, in garage: Garage) -> Bool {
        guard let ticket = store.activeTicket, ticket.garageID == garage.id else { return false }
        return garage.floor(named: ticket.floor)?.id == floor.id
    }

    func photo(for floor: GarageFloor) -> UIImage? {
        PhotoStore.shared.image(named: floor.photoName)
    }

    func linkedLevels(for floor: GarageFloor, in garage: Garage) -> [LinkedLevel] {
        garage.links(for: floor.id).compactMap { link in
            guard let partnerID = link.partner(of: floor.id), let partner = garage.floor(id: partnerID) else { return nil }
            return LinkedLevel(link: link, partner: partner)
        }
    }

    func title(for link: FloorLink, in garage: Garage) -> String {
        let first = garage.floor(id: link.firstFloorID)?.name ?? "?"
        let second = garage.floor(id: link.secondFloorID)?.name ?? "?"
        return "\(first) ↔ \(second)"
    }

    func mixUpText(_ count: Int) -> String {
        count == 1 ? "Mixed up once" : "Mixed up \(count) times"
    }

    func addGarage() {
        garageRequest = GarageEditorRequest(garage: Garage(name: ""), isNew: true)
    }

    func edit(_ garage: Garage) {
        garageRequest = GarageEditorRequest(garage: garage, isNew: false)
    }

    func addFloor(to garage: Garage) {
        floorRequest = FloorEditorRequest(garageID: garage.id, floor: GarageFloor(name: ""), isNew: true)
    }

    func edit(_ floor: GarageFloor, in garage: Garage) {
        floorRequest = FloorEditorRequest(garageID: garage.id, floor: floor, isNew: false)
    }

    func openLinks(for garage: Garage) {
        linkRequest = FloorLinkRequest(garageID: garage.id)
    }

    func unlink(_ link: FloorLink, in garage: Garage) {
        SoundPlayer.shared.play(.remove)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.unlink(link.id, in: garage.id)
        }
    }

    func askDelete(_ garage: Garage) {
        dialog = FloorDialog(
            art: .emptyGarages,
            title: "Remove \(garage.name)?",
            message: "Its levels, notes, sign photos and links go away. Cleared tickets stay in your history.",
            confirmTitle: "Remove garage",
            confirmTone: .danger,
            confirmSound: .remove,
            cancelTitle: "Keep it"
        ) { [weak self] in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                self?.store.deleteGarage(id: garage.id)
                self?.selectedID = nil
            }
        }
    }
}
