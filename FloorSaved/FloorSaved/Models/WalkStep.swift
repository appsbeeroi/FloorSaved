import Foundation

struct WalkStep: Identifiable, Codable, Hashable {
    var id = UUID()
    var text: String
    var color: PillarColor?
    var photoName: String?
    var isDone = false

    func freshCopy() -> WalkStep {
        WalkStep(text: text, color: color, photoName: nil, isDone: false)
    }
}
