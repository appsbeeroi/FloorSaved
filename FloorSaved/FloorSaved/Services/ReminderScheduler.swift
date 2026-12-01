import UserNotifications

final class ReminderScheduler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderScheduler()

    private let identifier = "floorsaved.return"

    func activate() {
        UNUserNotificationCenter.current().delegate = self
    }

    func schedule(at date: Date, for ticket: ParkingTicket) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }

        let content = UNMutableNotificationContent()
        content.title = "Time to head back"
        let level = ticket.floor.trimmed.isEmpty ? "your level" : ticket.floor.trimmed
        let place = ticket.placeName.trimmed.isEmpty ? "the garage" : ticket.placeName.trimmed
        content.body = "Your car is waiting on \(level) at \(place)."
        content.sound = UNNotificationSound(named: UNNotificationSoundName(SoundEffect.returnReminder.fileName))

        let interval = max(5, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        do {
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
