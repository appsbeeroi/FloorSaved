import SwiftUI

@Observable
final class OnboardingViewModel {
    let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            art: .emptyTicket,
            eyebrow: "Ticket",
            title: "Write the level the way you would say it",
            message: "Mall or terminal, level, zone and row in your own words. Add a photo of the pillar and let the sign do the remembering.",
            glow: .berry
        ),
        OnboardingPage(
            id: 1,
            art: .emptyWalk,
            eyebrow: "Walk",
            title: "Leave a string of steps back to the car",
            message: "Short notes like “lift by the cinema” become a walk mode that shows one big step at a time.",
            glow: .grape
        ),
        OnboardingPage(
            id: 2,
            art: .emptyGarages,
            eyebrow: "Garages",
            title: "Teach it the levels you mix up",
            message: "Link two levels that look alike. Next time the ticket shows the other sign before you walk away.",
            glow: .frost
        ),
        OnboardingPage(
            id: 3,
            art: .carBadge,
            eyebrow: "Cleared",
            title: "Found the car? Clear the ticket",
            message: "Old tickets move to Cleared so the next trip starts clean. No GPS, no payments, just your own words.",
            glow: .spearmint
        )
    ]

    var currentPage: Int? = 0

    private let onFinish: () -> Void

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var index: Int {
        currentPage ?? 0
    }

    var isLastPage: Bool {
        index == pages.count - 1
    }

    var actionTitle: String {
        isLastPage ? "Start parking" : "Next"
    }

    var glow: Color {
        pages[index].glow
    }

    func advance() {
        if isLastPage {
            finish()
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                currentPage = index + 1
            }
        }
    }

    func finish() {
        SoundPlayer.shared.play(.ticketSet)
        onFinish()
    }
}
