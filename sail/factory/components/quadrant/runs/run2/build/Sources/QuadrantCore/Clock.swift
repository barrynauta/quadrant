import Foundation

/// The injectable clock (NAT-09, STD-07): every time in the core comes from here.
public protocol TimeSource: Sendable {
    var now: Date { get }
    var zone: TimeZone { get }
}

extension TimeSource {
    public var today: LocalDate { TimeMath.localDate(now, in: zone) }
    public var minuteNow: Int { TimeMath.minuteOfDay(now, in: zone) }
}

/// The system clock and the current time zone.
public struct SystemClock: TimeSource {
    public init() {}
    public var now: Date { Date() }
    public var zone: TimeZone { TimeZone.current }
}

/// A clock that stands still (decision E1 `QUADRANT_CLOCK=fixed`) or runs on from a start
/// (`running`).
public struct FixedClock: TimeSource {
    public let start: Date
    public let zone: TimeZone
    public let running: Bool
    private let createdAt: Date

    public init(_ start: Date, zone: TimeZone, running: Bool = false) {
        self.start = start
        self.zone = zone
        self.running = running
        self.createdAt = Date()
    }

    public var now: Date {
        running ? start.addingTimeInterval(Date().timeIntervalSince(createdAt)) : start
    }
}

/// A clock a test moves by hand (the fake clock of 6.4).
public final class FakeClock: TimeSource, @unchecked Sendable {
    private let lock = NSLock()
    private var current: Date
    public let zone: TimeZone

    public init(_ start: Date, zone: TimeZone) {
        current = start
        self.zone = zone
    }

    public var now: Date { lock.withLock { current } }
    public func set(_ date: Date) { lock.withLock { current = date } }
    public func advance(_ seconds: TimeInterval) { lock.withLock { current = current.addingTimeInterval(seconds) } }
}

public enum ClockFactory {
    /// Reads `QUADRANT_NOW` and `QUADRANT_CLOCK` (decision E1); `TZ` is read by the system.
    public static func make(environment: [String: String]) -> any TimeSource {
        let zone = environment["TZ"].flatMap { TimeZone(identifier: $0) } ?? TimeZone.current
        if let path = environment["QUADRANT_NOW_FILE"], !path.isEmpty {
            return FileClock(URL(fileURLWithPath: path), fallback: environment["QUADRANT_NOW"].flatMap { TimeMath.parseISO($0)?.date }, zone: zone)
        }
        if let nowText = environment["QUADRANT_NOW"], let parsed = TimeMath.parseISO(nowText) {
            let running = environment["QUADRANT_CLOCK"]?.lowercased() == "running"
            return FixedClock(parsed.date, zone: zone, running: running)
        }
        return ZoneClock(zone: zone)
    }
}

/// The system time in a named zone.
public struct ZoneClock: TimeSource {
    public let zone: TimeZone
    public init(zone: TimeZone) { self.zone = zone }
    public var now: Date { Date() }
}

/// A clock a black-box test moves while a program runs: the first line of the file is the instant,
/// an optional second line the time zone. Each read of the clock reads the file.
public struct FileClock: TimeSource {
    public let file: URL
    let fallback: Date?
    let defaultZone: TimeZone

    public init(_ file: URL, fallback: Date?, zone: TimeZone) {
        self.file = file
        self.fallback = fallback
        self.defaultZone = zone
    }

    func lines() -> [String] {
        guard let data = try? Data(contentsOf: file) else { return [] }
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    public var now: Date { lines().first.flatMap { TimeMath.parseISO($0)?.date } ?? fallback ?? Date() }
    public var zone: TimeZone { lines().dropFirst().first.flatMap { TimeZone(identifier: $0) } ?? defaultZone }
}
