import Foundation

enum TimeText {
    static func clock(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    static func day(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    static func span(from start: Date, to end: Date) -> String {
        let minutes = max(0, Int(end.timeIntervalSince(start) / 60))
        let hours = minutes / 60
        let rest = minutes % 60
        if hours >= 24 {
            return "\(hours / 24)d \(hours % 24)h"
        }
        if hours > 0 {
            return "\(hours)h " + String(format: "%02dm", rest)
        }
        return "\(rest)m"
    }

    static func relative(to target: Date, now: Date) -> String {
        if target >= now {
            return "in " + span(from: now, to: target)
        }
        return span(from: target, to: now) + " ago"
    }
}
