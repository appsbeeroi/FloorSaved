import SwiftUI

struct ClearedMonth: Identifiable {
    let id: String
    let title: String
    let tickets: [ParkingTicket]
}

struct ClearedStat: Identifiable {
    let id: String
    let value: String
    let caption: String
    let tint: Color
}

@Observable
final class ClearedViewModel {
    var query = ""
    var detailTicket: ParkingTicket?
    var isPrivacyOpen = false

    private let store = ParkingStore.shared
    private let sounds = SoundPlayer.shared

    var eyebrow: String {
        let count = store.clearedTickets.count
        return count == 0 ? "Found cars" : "\(count) found \(count == 1 ? "car" : "cars")"
    }

    var hasTickets: Bool {
        !store.clearedTickets.isEmpty
    }

    var isSearching: Bool {
        !query.trimmed.isEmpty
    }

    var soundsEnabled: Bool {
        sounds.isEnabled
    }

    var searchNote: String {
        let count = filtered.count
        return count == 0 ? "Nothing matches “\(query.trimmed)”" : "\(count) \(count == 1 ? "ticket" : "tickets") match"
    }

    private var filtered: [ParkingTicket] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        guard !words.isEmpty else { return store.clearedTickets }
        return store.clearedTickets.filter { ticket in
            let text = ticket.searchText + " " + (ticket.wrongFloorName ?? "").lowercased()
            return words.allSatisfy { text.contains($0) }
        }
    }

    var months: [ClearedMonth] {
        let calendar = Calendar.current
        var order: [String] = []
        var groups: [String: [ParkingTicket]] = [:]
        var titles: [String: String] = [:]
        for ticket in filtered {
            let date = ticket.clearedAt ?? ticket.parkedAt
            let parts = calendar.dateComponents([.year, .month], from: date)
            let key = "\(parts.year ?? 0)-\(parts.month ?? 0)"
            if groups[key] == nil {
                order.append(key)
                titles[key] = date.formatted(.dateTime.month(.wide).year())
            }
            groups[key, default: []].append(ticket)
        }
        return order.map { ClearedMonth(id: $0, title: titles[$0] ?? "", tickets: groups[$0] ?? []) }
    }

    var stats: [ClearedStat] {
        let tickets = store.clearedTickets
        let minutes = tickets.reduce(0) { total, ticket in
            total + Int((ticket.clearedAt ?? ticket.parkedAt).timeIntervalSince(ticket.parkedAt) / 60)
        }
        let average = tickets.isEmpty ? 0 : minutes / tickets.count
        let mixUps = tickets.filter(\.wrongFloorFirst).count
        let place = Dictionary(grouping: tickets, by: \.placeName)
            .max { $0.value.count < $1.value.count }?.key ?? "—"
        return [
            ClearedStat(id: "count", value: "\(tickets.count)", caption: "Cars found", tint: .spearmint),
            ClearedStat(id: "average", value: TimeText.span(from: .distantPast, to: Date.distantPast.addingTimeInterval(TimeInterval(average * 60))), caption: "Average stay", tint: .frost),
            ClearedStat(id: "mixups", value: "\(mixUps)", caption: mixUps == 1 ? "Wrong level" : "Wrong levels", tint: .berry),
            ClearedStat(id: "place", value: place, caption: "Most visited", tint: .gold)
        ]
    }

    func labels(for ticket: ParkingTicket) -> FieldLabels {
        store.labels(for: ticket.garageID)
    }

    func stayText(for ticket: ParkingTicket) -> String {
        TimeText.span(from: ticket.parkedAt, to: ticket.clearedAt ?? ticket.parkedAt)
    }

    func dateText(for ticket: ParkingTicket) -> String {
        let date = ticket.clearedAt ?? ticket.parkedAt
        guard Calendar.current.isDate(ticket.parkedAt, inSameDayAs: date) else {
            return "\(TimeText.day(ticket.parkedAt)), \(TimeText.clock(ticket.parkedAt)) – \(TimeText.day(date)), \(TimeText.clock(date))"
        }
        return "\(TimeText.day(date)) · \(TimeText.clock(ticket.parkedAt))–\(TimeText.clock(date))"
    }

    var seasonGoal: Int {
        max(1, BayTuning.seasonStallGoal)
    }

    private var seasonTickets: [ParkingTicket] {
        let since = Calendar.current.date(byAdding: .day, value: -90, to: Date()) ?? .distantPast
        return store.clearedTickets
            .filter { ($0.clearedAt ?? .distantPast) >= since }
            .sorted { ($0.clearedAt ?? .distantPast) > ($1.clearedAt ?? .distantPast) }
    }

    var seasonValue: Int {
        seasonTickets.count
    }

    var seasonProgress: Double {
        min(1, Double(seasonValue) / Double(seasonGoal))
    }

    var seasonLine: String {
        "\(seasonValue) of \(seasonGoal) cars found this season"
    }

    var recentPlaces: [String] {
        seasonTickets.prefix(BayTuning.slipPreviewDepth).map { ticket in
            let name = ticket.placeName.trimmed
            return name.isEmpty ? ticket.floor : name
        }
    }

    var footerNote: String {
        BayTuning.garageFooter
    }

    var versionText: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "FloorSaved \(short) (\(build))"
    }

    func open(_ ticket: ParkingTicket) {
        SoundPlayer.shared.play(.tap)
        detailTicket = ticket
    }

    func clearQuery() {
        query = ""
    }

    func toggleSounds() {
        sounds.setEnabled(!sounds.isEnabled)
    }

    func openPrivacy() {
        SoundPlayer.shared.play(.tap)
        isPrivacyOpen = true
    }
}
