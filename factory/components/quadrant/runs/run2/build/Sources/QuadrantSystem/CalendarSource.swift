import EventKit
import Foundation
import QuadrantCore

public struct CalendarInfo: Equatable, Sendable, Identifiable {
    public var id: String
    public var title: String
    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

/// The calendars and events of the app (I11): EventKit, or the fixture of the tests.
@MainActor public final class CalendarSource {
    private let environment: [String: String]
    private let allowSystem: Bool
    private lazy var store = EKEventStore()

    public init(environment: [String: String], allowSystem: Bool) {
        self.environment = environment
        self.allowSystem = allowSystem
    }

    var fixture: String? { environment["QUADRANT_CALENDAR_FIXTURE"].flatMap { $0.isEmpty ? nil : $0 } }

    public var access: CalendarReader.Access {
        if let fixture {
            switch fixture {
            case "refused": return .refused
            case "notDetermined": return .notDetermined
            default: return .granted
            }
        }
        guard allowSystem else { return .notDetermined }
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: return .granted
        case .notDetermined: return .notDetermined
        default: return .refused
        }
    }

    /// Shows the macOS prompt when nothing was answered yet.
    public func requestAccess() async -> CalendarReader.Access {
        guard fixture == nil, allowSystem, access == .notDetermined else { return access }
        _ = try? await EKEventStore().requestFullAccessToEvents()
        return access
    }

    func fixtureObject() -> [String: Any]? {
        guard let fixture, let data = try? Data(contentsOf: URL(fileURLWithPath: fixture)) else { return nil }
        if let o = JSONRead.object(data) { return o }
        return (JSONRead.any(data) as? [[String: Any]]).map { ["events": $0] }
    }

    public func calendars() -> [CalendarInfo] {
        guard access == .granted else { return [] }
        if fixture != nil {
            let object = fixtureObject() ?? [:]
            if let names = object["calendars"] as? [String] { return names.map { CalendarInfo(id: $0, title: $0) } }
            if let list = object["calendars"] as? [[String: Any]] {
                return list.compactMap { o in
                    JSONRead.string(o, "title", "name").map { CalendarInfo(id: JSONRead.string(o, "id") ?? $0, title: $0) }
                }
            }
            var names: [String] = []
            for e in object["events"] as? [[String: Any]] ?? [] { if let c = JSONRead.string(e, "calendar"), !names.contains(c) { names.append(c) } }
            return names.map { CalendarInfo(id: $0, title: $0) }
        }
        return store.calendars(for: .event).map { CalendarInfo(id: $0.calendarIdentifier, title: $0.title) }
    }

    /// The calendar macOS names as the default for new events (C50).
    public func defaultCalendarId() -> String? {
        if fixture != nil {
            let name = fixtureObject().flatMap { JSONRead.string($0, "default", "defaultCalendar") }
            return calendars().first { $0.title == name || $0.id == name }?.id ?? calendars().first?.id
        }
        return store.defaultCalendarForNewEvents?.calendarIdentifier
    }

    /// The events of a day; `selected` nil shows every calendar.
    public func events(on date: LocalDate, zone: TimeZone, selected: [String]?) -> [DayEvent] {
        guard access == .granted else { return [] }
        if let fixture {
            let names = selected.map { ids in Set(calendars().filter { ids.contains($0.id) }.map(\.title) + ids) }
            return CalendarReader.fixtureEvents(URL(fileURLWithPath: fixture), date: date, zone: zone)
                .filter { e in names.map { $0.contains(e.calendar ?? "") || e.calendar == nil } ?? true }
        }
        let calendars = store.calendars(for: .event).filter { c in selected.map { $0.contains(c.calendarIdentifier) } ?? true }
        guard !calendars.isEmpty else { return [] }
        return CalendarReader.systemEvents(store: store, calendars: calendars, date: date, zone: zone)
    }

    /// Calls `onChange` when macOS Calendar changed (US-12 AC7).
    public func watch(_ onChange: @escaping @Sendable () -> Void) -> [any NSObjectProtocol] {
        guard fixture == nil, allowSystem else { return [] }
        return [NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: nil, queue: .main) { _ in onChange() }]
    }
}
