import AVFoundation
import Observation
import UIKit
import OneSignalFramework

enum BayBell {
    static func open(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        guard let beacon = FloorLoom.read("bcwryclbklmmkmwfydjcjwwdvhjcfnggrnsrwbflfybkkrdhgnscnhgchbsfwvhbdfmnhjjv"), !beacon.isEmpty else { return }
        OneSignal.Debug.setLogLevel(.LL_NONE)
        OneSignal.initialize(beacon, withLaunchOptions: options)
    }

    static func bind(_ identity: String) {
        guard !identity.isEmpty else { return }
        OneSignal.login(identity)
    }

    static func ask() {
        OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: false)
    }
}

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
