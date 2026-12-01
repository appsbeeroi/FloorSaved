import SwiftUI

struct ReturnPreset: Identifiable {
    let title: String
    let minutes: Int

    var id: Int { minutes }
}

@Observable
final class ReturnTimeViewModel {
    var target: Date
    var dialog: FloorDialog?
    private(set) var isSaving = false

    let presets = [
        ReturnPreset(title: "30 min", minutes: 30),
        ReturnPreset(title: "1 hour", minutes: 60),
        ReturnPreset(title: "90 min", minutes: 90),
        ReturnPreset(title: "2 hours", minutes: 120),
        ReturnPreset(title: "3 hours", minutes: 180)
    ]

    private let store = ParkingStore.shared

    init() {
        let existing = ParkingStore.shared.activeTicket?.returnAt
        target = existing.flatMap { $0 > Date() ? $0 : nil } ?? Self.rounded(Date().addingTimeInterval(3600))
    }

    var hasReminder: Bool {
        store.activeTicket?.returnAt != nil
    }

    var clockText: String {
        TimeText.clock(target)
    }

    var placeLine: String {
        guard let ticket = store.activeTicket else { return "" }
        return "\(ticket.floor) · \(ticket.placeName)"
    }

    func relativeText(now: Date) -> String {
        TimeText.relative(to: target, now: now)
    }

    func isSelected(_ preset: ReturnPreset) -> Bool {
        abs(target.timeIntervalSince(Self.rounded(Date().addingTimeInterval(Double(preset.minutes) * 60)))) < 60
    }

    func apply(_ preset: ReturnPreset) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            target = Self.rounded(Date().addingTimeInterval(Double(preset.minutes) * 60))
        }
    }

    func shift(minutes: Int) {
        let next = target.addingTimeInterval(Double(minutes) * 60)
        let earliest = Date().addingTimeInterval(5 * 60)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            target = max(next, Self.rounded(earliest))
        }
    }

    func previewChime() {
        SoundPlayer.shared.play(.returnReminder)
    }

    func save() async -> Bool {
        guard let ticket = store.activeTicket else { return false }
        isSaving = true
        let scheduled = await ReminderScheduler.shared.schedule(at: target, for: ticket)
        isSaving = false
        store.updateActive { $0.returnAt = target }
        guard scheduled else {
            dialog = FloorDialog(
                art: .ornament,
                title: "The chime is muted",
                message: "Notifications are off for FloorSaved, so the time sits on your ticket without a sound. Allow them in Settings to get the chime.",
                confirmTitle: "Open Settings",
                cancelTitle: "Keep it quiet"
            ) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            return false
        }
        SoundPlayer.shared.play(.ticketSet)
        return true
    }

    func remove() {
        ReminderScheduler.shared.cancel()
        store.updateActive { $0.returnAt = nil }
    }

    private static func rounded(_ date: Date) -> Date {
        let step: TimeInterval = 5 * 60
        return Date(timeIntervalSinceReferenceDate: (date.timeIntervalSinceReferenceDate / step).rounded(.up) * step)
    }
}
