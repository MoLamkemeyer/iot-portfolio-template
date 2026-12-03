import Foundation

/// Termin, unabhaengig von EventKit, damit die Regeln testbar sind.
public struct CalendarEntry: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let start: Date
    public let end: Date
    public let isAllDay: Bool

    public init(id: String, title: String, start: Date, end: Date, isAllDay: Bool = false) {
        self.id = id
        self.title = title
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
    }
}

public struct CalendarConflict: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case overlap
        /// Weniger als die Mindestpause zwischen zwei Terminen (in Minuten).
        case tight(minutes: Int)
    }

    public let earlier: CalendarEntry
    public let later: CalendarEntry
    public let kind: Kind

    /// z. B. „Training 18 Uhr und Besuch 19 Uhr, das wird knapp“
    public var message: String {
        switch kind {
        case .overlap:
            return "„\(later.title)“ überschneidet sich mit „\(earlier.title)“."
        case .tight(let minutes):
            return "Nur \(minutes) Min. zwischen „\(earlier.title)“ und „\(later.title)“, das wird knapp."
        }
    }
}

public enum ConflictDetector {
    /// Vergleicht aufeinanderfolgende Termine mit Uhrzeit (ganztägige werden ignoriert).
    public static func conflicts(in entries: [CalendarEntry], minimumGapMinutes: Int = 30) -> [CalendarConflict] {
        let timed = entries.filter { !$0.isAllDay }.sorted { $0.start < $1.start }
        var result: [CalendarConflict] = []
        var latest: CalendarEntry?
        for entry in timed {
            if let previous = latest {
                let gap = Int(entry.start.timeIntervalSince(previous.end) / 60)
                if gap < 0 {
                    result.append(.init(earlier: previous, later: entry, kind: .overlap))
                } else if gap < minimumGapMinutes {
                    result.append(.init(earlier: previous, later: entry, kind: .tight(minutes: gap)))
                }
                // Der Termin, der am laengsten dauert, bleibt Referenz.
                if entry.end > previous.end { latest = entry }
            } else {
                latest = entry
            }
        }
        return result
    }
}
