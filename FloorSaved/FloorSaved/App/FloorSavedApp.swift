import SwiftUI

@main
struct FloorSavedApp: App {
    init() {
        ReminderScheduler.shared.activate()
        SoundPlayer.shared.prepare()
    }

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .preferredColorScheme(.dark)
                .tint(.berry)
        }
    }
}
