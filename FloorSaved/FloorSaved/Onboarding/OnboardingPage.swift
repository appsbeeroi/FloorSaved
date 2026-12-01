import SwiftUI

struct OnboardingPage: Identifiable, Hashable {
    let id: Int
    let art: ImageResource
    let eyebrow: String
    let title: String
    let message: String
    let glow: Color
}
