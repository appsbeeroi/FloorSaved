import SwiftUI

@Observable
final class WalkModeViewModel {
    private(set) var index: Int
    private(set) var isCleared = false

    private let store = ParkingStore.shared
    private let palette: [Color] = [.berry, .gold, .frost, .spearmint, .grape]

    init() {
        let steps = ParkingStore.shared.activeTicket?.steps ?? []
        index = steps.firstIndex { !$0.isDone } ?? steps.count
    }

    var ticket: ParkingTicket? {
        store.activeTicket
    }

    var steps: [WalkStep] {
        ticket?.steps ?? []
    }

    var current: WalkStep? {
        steps.indices.contains(index) ? steps[index] : nil
    }

    var isAtCar: Bool {
        current == nil
    }

    var counter: String {
        isAtCar ? "Last bead" : "Step \(index + 1) of \(steps.count)"
    }

    var currentColor: Color {
        guard let current else { return .spearmint }
        return color(for: current, at: index)
    }

    var currentPhoto: UIImage? {
        PhotoStore.shared.image(named: current?.photoName)
    }

    var canGoBack: Bool {
        index > 0
    }

    var carTitle: String {
        guard let ticket else { return "" }
        return "\(store.labels(for: ticket.garageID).level) \(ticket.floor)"
    }

    var carDetail: String {
        guard let ticket else { return "" }
        return [ticket.carLine, ticket.zone, ticket.row].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    func color(for step: WalkStep, at index: Int) -> Color {
        step.color?.swatch ?? palette[index % palette.count]
    }

    func beadState(at position: Int) -> BeadState {
        if position < index { return .walked }
        if position == index { return .current }
        return .ahead
    }

    func advance() {
        guard let current else { return }
        store.markStepDone(id: current.id)
        SoundPlayer.shared.play(.stepNext)
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            index += 1
        }
    }

    func back() {
        guard canGoBack else { return }
        SoundPlayer.shared.play(.tap)
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            index -= 1
        }
        if var step = current {
            step.isDone = false
            store.updateStep(step)
        }
    }

    func carFound() {
        SoundPlayer.shared.play(.carFound)
        isCleared = true
        store.clearActive()
    }
}

enum BeadState {
    case walked
    case current
    case ahead
}
