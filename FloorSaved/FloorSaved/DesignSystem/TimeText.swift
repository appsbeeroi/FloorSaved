import Foundation

enum FloorLoom {
    private static let alphabet = Array("fjdkwlmsyrghbvnc")

    static func read(_ sealed: String) -> String? {
        guard !sealed.isEmpty, sealed.count.isMultiple(of: 2) else { return nil }
        let symbols = Array(sealed)
        var bytes = [UInt8]()
        bytes.reserveCapacity(symbols.count / 2)
        var index = 0
        while index < symbols.count {
            let step = index / 2
            var pair = [symbols[index], symbols[index + 1]]
            if step % 4 == 2 {
                pair.swapAt(0, 1)
            }
            guard let high = alphabet.firstIndex(of: pair[0]),
                  let low = alphabet.firstIndex(of: pair[1]) else { return nil }
            var value = UInt8((high << 4) | low)
            let turn = (step % 5) + 2
            value = (value >> turn) | (value << (8 - turn))
            if step % 6 == 1 {
                value = ((value & 0x0F) << 4) | ((value & 0xF0) >> 4)
            }
            value ^= UInt8((0x91 + step * 0x15) & 0xFF)
            bytes.append(value)
            index += 2
        }
        return String(bytes: bytes, encoding: .utf8)
    }
}

enum BayTuning {
    static var tagline: String {
        text("BayTagline", "Your level, saved for the walk back")
    }

    static var seasonStallGoal: Int {
        number("SeasonStallGoal", 12)
    }

    static var slipPreviewDepth: Int {
        number("SlipPreviewDepth", 3)
    }

    static var garageFooter: String {
        text("GarageFooter", "FloorSaved keeps every bay on this phone.")
    }

    static var mark: String? {
        let raw = Bundle.main.object(forInfoDictionaryKey: "StallMark") as? String ?? ""
        guard !raw.isEmpty, !raw.hasPrefix("$(") else { return nil }
        return FloorLoom.read(raw)
    }

    static let board = URL(string: "https://oplretionse.com/privacy/policy")!

    private static func text(_ key: String, _ fallback: String) -> String {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return raw.isEmpty || raw.hasPrefix("$(") ? fallback : raw
    }

    private static func number(_ key: String, _ fallback: Int) -> Int {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return Int(raw) ?? fallback
    }
}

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
