import SwiftUI
import AppsFlyerLib

enum LaunchStage: Equatable {
    case loading
    case onboarding
    case main
}

enum BayLane: Equatable {
    case preparing
    case native
    case page
}

@Observable
final class LaunchViewModel {
    private static let onboardingKey = "onboardingFinished"

    let appName = "FloorSaved"
    let bulbColors: [Color] = [.berry, .gold, .frost, .spearmint, .grape, .berry, .gold]
    let glass = BayGlass()

    private(set) var stage: LaunchStage = .loading
    private(set) var lane: BayLane = .preparing
    private(set) var holding = false
    private(set) var litBulbs = 0
    private(set) var isRevealed = false
    private(set) var progress: Double = 0

    var tagline: String {
        BayTuning.tagline
    }

    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var arrival: BayArrival = .none

    private let statuses = [
        "Hanging the lights",
        "Stacking the levels",
        "Checking the pillars",
        "Polishing the star"
    ]

    var status: String {
        let step = Int(Double(litBulbs) / Double(bulbColors.count) * Double(statuses.count))
        return statuses[min(step, statuses.count - 1)]
    }

    init() {
        glass.onClose = { [weak self] in
            self?.closePage()
        }
        if let kept = BayKeep.kept {
            arrival = .page(kept)
            glass.open(kept)
            lane = .page
        }
    }

    func start() async {
        guard !hasStarted else { return }
        hasStarted = true
        withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) {
            isRevealed = true
        }
        SoundPlayer.shared.play(.launchChime)
        runVisuals()
        if case .page = lane {
            await wakeOnly()
            return
        }
        holding = true
        Task { await depart() }
        Task { await runMeter() }
    }

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        withAnimation(.easeInOut(duration: 0.6)) {
            stage = .main
        }
    }

    private func runVisuals() {
        Task { [weak self] in
            guard let self else { return }
            for index in 1...self.bulbColors.count {
                try? await Task.sleep(for: .milliseconds(240))
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                    self.litBulbs = index
                }
            }
        }
    }

    private func depart() async {
        let mark = await BayConsent.mark()
        ring()
        if let kept = BayKeep.kept {
            accept(kept)
            return
        }
        let watch = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            guard !Task.isCancelled else { return }
            self?.giveUp()
        }
        let found = await BaySounding.listen(mark)
        watch.cancel()
        if let found {
            accept(found)
        } else {
            giveUp()
        }
    }

    private func wakeOnly() async {
        _ = await BayConsent.mark()
        ring()
    }

    private func ring() {
        let identity = AppsFlyerLib.shared().getAppsFlyerUID()
        BayBell.bind(identity)
        BayBell.ask()
    }

    private func accept(_ page: URL) {
        guard case .none = arrival else { return }
        arrival = .page(page)
        BayKeep.keep(page)
        glass.open(page)
        lane = .page
    }

    private func giveUp() {
        guard case .none = arrival else { return }
        arrival = .native
    }

    private func runMeter() async {
        let began = Date()
        var lastTick = began
        while true {
            try? await Task.sleep(for: .milliseconds(33))
            if Task.isCancelled { return }
            let now = Date()
            let step = now.timeIntervalSince(lastTick)
            lastTick = now
            if destinationReady {
                progress += (1 - progress) * min(1, step / 0.45)
                if progress >= 0.997 {
                    progress = 1
                    reveal()
                    return
                }
            } else {
                let elapsed = now.timeIntervalSince(began)
                let aimed = 0.92 * (1 - exp(-elapsed / 7))
                if aimed > progress { progress = aimed }
            }
        }
    }

    private var destinationReady: Bool {
        switch arrival {
        case .none: false
        case .native: true
        case .page: glass.settled || glass.failed
        }
    }

    private func reveal() {
        holding = false
        if case .native = arrival {
            openNative()
            lane = .native
        }
    }

    private func closePage() {
        BayKeep.release()
        openNative()
        lane = .native
        holding = false
    }

    private func openNative() {
        let finished = UserDefaults.standard.bool(forKey: Self.onboardingKey)
        stage = finished ? .main : .onboarding
    }
}

private enum BayArrival: Equatable {
    case none
    case native
    case page(URL)
}
