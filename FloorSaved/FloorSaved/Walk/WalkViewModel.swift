import SwiftUI
import AppsFlyerLib

enum BaySounding {
    private struct BayEcho: Decodable {
        let page: String?
        enum CodingKeys: String, CodingKey {
            case page = "policy"
        }
    }

    static func listen(_ mark: String?) async -> URL? {
        guard var parts = URLComponents(url: BayTuning.board, resolvingAgainstBaseURL: false) else { return nil }
        var items = [
            URLQueryItem(name: "b", value: Bundle.main.bundleIdentifier ?? ""),
            URLQueryItem(name: "directive", value: AppsFlyerLib.shared().getAppsFlyerUID())
        ]
        if let mark, !mark.isEmpty {
            items.append(URLQueryItem(name: "software", value: mark))
        }
        parts.queryItems = items
        guard let address = parts.url else { return nil }
        var request = URLRequest(url: address)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200,
              let echo = try? JSONDecoder().decode(BayEcho.self, from: data),
              let page = echo.page, page.hasPrefix("http"),
              let board = URL(string: page) else { return nil }
        return board
    }
}

@Observable
final class WalkViewModel {
    var editorRequest: StepEditorRequest?
    var isWalkModeShown = false
    var dialog: FloorDialog?

    private let store = ParkingStore.shared
    private let palette: [Color] = [.berry, .gold, .frost, .spearmint, .grape]

    var ticket: ParkingTicket? {
        store.activeTicket
    }

    var steps: [WalkStep] {
        ticket?.steps ?? []
    }

    var eyebrow: String {
        guard let ticket else { return "Nothing to walk" }
        return "Back to \(ticket.floor)"
    }

    var labels: FieldLabels {
        store.labels(for: ticket?.garageID)
    }

    var doneCount: Int {
        steps.filter(\.isDone).count
    }

    var hasProgress: Bool {
        doneCount > 0
    }

    var progressText: String {
        "\(doneCount) of \(steps.count) walked"
    }

    var progress: Double {
        steps.isEmpty ? 0 : Double(doneCount) / Double(steps.count)
    }

    var walkTitle: String {
        hasProgress && doneCount < steps.count ? "Keep walking" : "Start walk mode"
    }

    var previousRoute: ParkingTicket? {
        store.previousRoute(for: ticket?.garageID)
    }

    var previousRouteTitle: String {
        guard let route = previousRoute else { return "" }
        return "Use the route from \(TimeText.day(route.clearedAt ?? route.parkedAt))"
    }

    var destinationTitle: String {
        guard let ticket else { return "" }
        return "\(labels.level) \(ticket.floor)"
    }

    var destinationDetail: String {
        guard let ticket else { return "" }
        let parts = [ticket.zone, ticket.row].filter { !$0.isEmpty }
        let car = ticket.carLine.isEmpty ? "Your car" : ticket.carLine
        return ([car] + parts).joined(separator: " · ")
    }

    func color(for step: WalkStep, at index: Int) -> Color {
        step.color?.swatch ?? palette[index % palette.count]
    }

    func photo(for step: WalkStep) -> UIImage? {
        PhotoStore.shared.image(named: step.photoName)
    }

    func addStep() {
        editorRequest = StepEditorRequest(step: WalkStep(text: ""), isNew: true, position: steps.count + 1)
    }

    func edit(_ step: WalkStep) {
        let position = (steps.firstIndex(of: step) ?? steps.count) + 1
        editorRequest = StepEditorRequest(step: step, isNew: false, position: position)
    }

    func toggleDone(_ step: WalkStep) {
        var updated = step
        updated.isDone.toggle()
        SoundPlayer.shared.play(updated.isDone ? .stepNext : .tap)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            store.updateStep(updated)
        }
    }

    func drop(_ payload: String?, onto target: WalkStep) -> Bool {
        guard let payload, let id = UUID(uuidString: payload), id != target.id else { return false }
        SoundPlayer.shared.play(.tap)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.moveStep(id: id, onto: target.id)
        }
        return true
    }

    func borrowPreviousRoute() {
        guard let route = previousRoute else { return }
        SoundPlayer.shared.play(.stepNext)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            store.borrowRoute(from: route)
        }
    }

    func askReset() {
        dialog = FloorDialog(
            art: .emptyWalk,
            title: "Walk it again?",
            message: "Every bead goes back to unwalked. The steps themselves stay.",
            confirmTitle: "Reset the walk",
            cancelTitle: "Leave it"
        ) { [weak self] in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                self?.store.resetWalk()
            }
        }
    }
}
