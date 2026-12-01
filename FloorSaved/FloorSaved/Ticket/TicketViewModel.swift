import SwiftUI

@Observable
final class TicketViewModel {
    var editorRequest: TicketEditorRequest?
    var isReturnTimeShown = false
    var isCarLineShown = false
    var isFlashShown = false
    var dialog: FloorDialog?

    private let store = ParkingStore.shared
    private let photos = PhotoStore.shared

    var ticket: ParkingTicket? {
        store.activeTicket
    }

    var pendingDraftID: UUID? {
        store.pendingDraft?.id
    }

    var eyebrow: String {
        ticket == nil ? "No car parked" : "Parked now"
    }

    var labels: FieldLabels {
        store.labels(for: ticket?.garageID)
    }

    var placeCaption: String {
        guard let kind = store.garage(id: ticket?.garageID)?.kind else { return "Parked at" }
        return kind == .terminal ? "Terminal garage" : "Mall garage"
    }

    var photo: UIImage? {
        photos.image(named: ticket?.photoName)
    }

    var carLine: String {
        store.carLine
    }

    var recentGarages: [Garage] {
        Array(store.garages.suffix(5).reversed())
    }

    var mixUps: [FloorMixUp] {
        guard let ticket else { return [] }
        return store.mixUps(garageID: ticket.garageID, floorName: ticket.floor)
    }

    var stepsSummary: String {
        guard let ticket, !ticket.steps.isEmpty else { return "No steps yet" }
        let done = ticket.steps.filter(\.isDone).count
        return done > 0 ? "\(done) of \(ticket.steps.count) steps walked" : "\(ticket.steps.count) steps back"
    }

    func mixUpPhoto(_ mixUp: FloorMixUp) -> UIImage? {
        photos.image(named: mixUp.floor.photoName)
    }

    func mixUpMessage(_ mixUp: FloorMixUp) -> String {
        let times = mixUp.mixUps == 1 ? "once" : "\(mixUp.mixUps) times"
        return "You have mixed \(ticket?.floor ?? "this level") and \(mixUp.floor.name) up \(times). Check the sign before you walk away."
    }

    func parkedText(now: Date) -> String {
        guard let ticket else { return "" }
        return "Parked \(TimeText.clock(ticket.parkedAt)) · \(TimeText.span(from: ticket.parkedAt, to: now)) ago"
    }

    func returnClock() -> String? {
        guard let date = ticket?.returnAt else { return nil }
        return TimeText.clock(date)
    }

    func returnRelative(now: Date) -> String {
        guard let date = ticket?.returnAt else { return "" }
        return date >= now ? TimeText.relative(to: date, now: now) : "Time to head back"
    }

    func startTicket(at garage: Garage? = nil) {
        var ticket = ParkingTicket()
        ticket.carLine = store.carLine
        if let garage {
            ticket.garageID = garage.id
            ticket.placeName = garage.name
            ticket.entranceNote = garage.entranceNote
        }
        editorRequest = TicketEditorRequest(ticket: ticket, isNew: true)
    }

    func editTicket() {
        guard let ticket else { return }
        editorRequest = TicketEditorRequest(ticket: ticket, isNew: false)
    }

    func consumeDraft() {
        guard let draft = store.pendingDraft else { return }
        store.pendingDraft = nil
        if ticket != nil {
            dialog = FloorDialog(
                art: .emptyTicket,
                title: "A car is already parked",
                message: "Clear the current ticket first, then park here again from Cleared.",
                confirmTitle: "Got it",
                cancelTitle: nil
            )
            return
        }
        editorRequest = TicketEditorRequest(ticket: draft, isNew: true)
    }

    func askCarFound() {
        dialog = FloorDialog(
            art: .carBadge,
            title: "Car is found?",
            message: "The ticket moves to Cleared so it does not confuse you next time.",
            confirmTitle: "Yes, clear it",
            confirmTone: .success,
            confirmSound: .carFound,
            cancelTitle: "Still looking"
        ) { [weak self] in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                self?.store.clearActive()
            }
        }
    }

    func removeReminder() {
        SoundPlayer.shared.play(.remove)
        ReminderScheduler.shared.cancel()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateActive { $0.returnAt = nil }
        }
    }
}
