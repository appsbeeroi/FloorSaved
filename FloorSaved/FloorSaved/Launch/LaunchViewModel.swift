import SwiftUI

enum LaunchStage {
    case loading
    case onboarding
    case main
}

@Observable
final class LaunchViewModel {
    private static let onboardingKey = "onboardingFinished"

    let appName = "FloorSaved"
    let tagline = "Your level, saved for the walk back"
    let bulbColors: [Color] = [.berry, .gold, .frost, .spearmint, .grape, .berry, .gold]

    private(set) var stage: LaunchStage = .loading
    private(set) var litBulbs = 0
    private(set) var isRevealed = false

    @ObservationIgnored private var hasStarted = false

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

    func start() async {
        guard !hasStarted else { return }
        hasStarted = true

        withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) {
            isRevealed = true
        }
        SoundPlayer.shared.play(.launchChime)

        for index in 1...bulbColors.count {
            try? await Task.sleep(for: .milliseconds(240))
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                litBulbs = index
            }
        }
        try? await Task.sleep(for: .milliseconds(450))

        let finished = UserDefaults.standard.bool(forKey: Self.onboardingKey)
        withAnimation(.easeInOut(duration: 0.6)) {
            stage = finished ? .main : .onboarding
        }
    }

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        withAnimation(.easeInOut(duration: 0.6)) {
            stage = .main
        }
    }
}
