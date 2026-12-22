import Foundation

/// A calendar event for the day view (read only).
public struct DayEvent: Equatable, Sendable {
    public var title: String
    public var startMinute: Int?
    public var endMinute: Int?
    public var allDay: Bool
    /// The name of the calendar, for the day view of the app (US-12 AC1).
    public var calendar: String?
    public init(title: String, startMinute: Int?, endMinute: Int?, allDay: Bool, calendar: String? = nil) {
        self.calendar = calendar
        self.title = title
        self.startMinute = startMinute
        self.endMinute = endMinute
        self.allDay = allDay
    }
}

/// Day plan rules (3.5, AD-22).
public enum DayRules {
    /// Two items overlap when they share at least one minute; touching items do not.
    public static func overlaps(_ a: (Int, Int), _ b: (Int, Int)) -> Bool {
        a.0 < b.1 && b.0 < a.1
    }

    /// The end shown for an entry: cut at midnight (24:00).
    public static func shownEnd(_ entry: DayEntry) -> Int { min(entry.endMinute, 1440) }

    /// The next free quarter hour from now, else 23:45 (C53). Free: no entry starts or runs in
    /// that quarter hour, and no timed event when events count.
    public static func nextFreeQuarter(now minute: Int, entries: [DayEntry], events: [DayEvent]) -> Int {
        var taken: [(Int, Int)] = entries.map { ($0.startMinute, $0.endMinute) }
        taken += events.filter { !$0.allDay }.compactMap { e in
            guard let s = e.startMinute, let en = e.endMinute else { return nil }
            return (s, en)
        }
        var q = ((minute + 14) / 15) * 15
        while q <= 23 * 60 + 45 {
            if !taken.contains(where: { overlaps($0, (q, q + 15)) }) { return q }
            q += 15
        }
        return 23 * 60 + 45
    }

    /// Overlap markers for entries and events of one day; all-day events never take part.
    public static func overlapFlags(entries: [DayEntry], events: [DayEvent]) -> (entries: [Bool], events: [Bool]) {
        var e = Array(repeating: false, count: entries.count)
        var v = Array(repeating: false, count: events.count)
        for i in entries.indices {
            let a = (entries[i].startMinute, shownEnd(entries[i]))
            for j in entries.indices where j != i && overlaps(a, (entries[j].startMinute, shownEnd(entries[j]))) { e[i] = true }
            for j in events.indices where !events[j].allDay {
                if let s = events[j].startMinute, let en = events[j].endMinute, overlaps(a, (s, en)) { e[i] = true; v[j] = true }
            }
        }
        return (e, v)
    }

    /// Quick items whose date is before today leave the plan; past task entries are kept 30 days (AD-19).
    public static func pruned(_ plan: DayPlan, today: LocalDate) -> DayPlan {
        var p = plan
        p.entries.removeAll { e in
            (e.kind == .quick && e.date < today) || e.date < today.adding(days: -30)
        }
        return p
    }
}

/// The focus and break split of a slot (AD-23, US-29).
public struct SlotTimes: Equatable, Sendable {
    public enum Plan: Equatable, Sendable {
        /// Focus until the first date, then the break until the second.
        case focusAndBreak(focusEnd: Date, breakEnd: Date)
        /// Focus only, until the slot end (a slot below the threshold).
        case focusOnly(end: Date)
        /// The focus end has passed; only the break runs to the slot end.
        case breakOnly(end: Date)
        /// The slot is over.
        case over
    }

    public static func plan(start: Date, end: Date, now: Date, thresholdMinutes: Int, breakMinutes: Int) -> Plan {
        if now >= end { return .over }
        let length = end.timeIntervalSince(start) / 60
        if length >= Double(thresholdMinutes) {
            let focusEnd = end.addingTimeInterval(-Double(breakMinutes) * 60)
            if now >= focusEnd { return .breakOnly(end: end) }
            return .focusAndBreak(focusEnd: focusEnd, breakEnd: end)
        }
        return .focusOnly(end: end)
    }
}
