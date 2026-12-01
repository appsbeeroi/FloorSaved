import AVFoundation
import Observation

enum SoundEffect: String, CaseIterable {
    case launchChime = "launch_chime"
    case tap
    case tabSwitch = "tab_switch"
    case ticketSet = "ticket_set"
    case carFound = "car_found"
    case stepNext = "step_next"
    case floorWarning = "floor_warning"
    case returnReminder = "return_reminder"
    case remove
    case photoPinned = "photo_pinned"

    var fileName: String { rawValue + ".caf" }
}

@Observable
final class SoundPlayer {
    static let shared = SoundPlayer()

    private static let enabledKey = "soundsEnabled"

    private(set) var isEnabled: Bool

    @ObservationIgnored private var players: [SoundEffect: AVAudioPlayer] = [:]

    private init() {
        isEnabled = UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
    }

    func prepare() {
        SoundEffect.allCases.forEach { _ = player(for: $0) }
    }

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: Self.enabledKey)
        if enabled {
            play(.tap)
        }
    }

    func play(_ effect: SoundEffect) {
        guard isEnabled, let player = player(for: effect) else { return }
        player.currentTime = 0
        player.play()
    }

    private func player(for effect: SoundEffect) -> AVAudioPlayer? {
        if let cached = players[effect] {
            return cached
        }
        guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "caf"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.prepareToPlay()
        players[effect] = player
        return player
    }
}
