import Foundation

public enum StateError: Error, Equatable {
    /// `state.lock` not free within its wait (exit 5 `busy`, `error.busyState`).
    case busy
    /// A newer `schema` (exit 5 `newerVersion`).
    case newerVersion(file: String)
    /// The write failed (exit 5 `writeFailed`).
    case writeFailed(String)
    /// The file exists but cannot be read: never replaced (exit 5 `unreadable`, FD16).
    case unreadable(file: String)
}

/// The shared state folder (I4): settings, day plan, event log, `state.lock` (AD-16).
public final class StateStore: @unchecked Sendable {
    public let root: URL
    public let clock: any TimeSource
    public let writer: FileWriter
    private let lock: FileLock
    private var lockDepth = 0
    public private(set) var notices: [Notice] = []
    public private(set) var events: [LogEvent] = []

    public init(root: URL, clock: any TimeSource, writer: FileWriter = FileWriter()) {
        self.root = root
        self.clock = clock
        self.writer = writer
        self.lock = FileLock(url: root.appendingPathComponent("state.lock"))
    }

    /// `QUADRANT_STATE_DIR` (decision E1), else `~/Library/Application Support/Quadrant/` (O1 default).
    public static func defaultRoot(environment: [String: String]) -> URL {
        if let dir = environment["QUADRANT_STATE_DIR"], !dir.isEmpty {
            return URL(fileURLWithPath: dir, isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/Quadrant", isDirectory: true)
    }

    public var settingsURL: URL { root.appendingPathComponent("settings.json") }
    public var dayURL: URL { root.appendingPathComponent("day.json") }

    public func ensureFolder() {
        let fm = FileManager.default
        if !fm.fileExists(atPath: root.path) {
            try? fm.createDirectory(at: root, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        }
    }

    // MARK: lock

    /// Runs `body` holding `state.lock` (re-entrant within this process).
    public func withLock<T>(wait: Double, _ body: () throws -> T) throws -> T {
        if lockDepth == 0 {
            ensureFolder()
            guard lock.acquire(wait: wait) else { throw StateError.busy }
        }
        lockDepth += 1
        defer {
            lockDepth -= 1
            if lockDepth == 0 { lock.release() }
        }
        return try body()
    }

    public var holdsLock: Bool { lockDepth > 0 }

    // MARK: reading

    public enum ReadState { case missing, ok, reset, newer, unreadable }

    private func readJSON(_ url: URL, name: String, noticeKey: String) -> ([String: Any], ReadState) {
        guard let data = try? Data(contentsOf: url) else {
            // FD16: a file that exists but cannot be read is never replaced (5.4 stays for files that do not parse)
            var st = stat()
            return ([:], lstat(url.path, &st) == 0 ? .unreadable : .missing)
        }
        guard let object = JSONRead.object(data) else {
            setAside(url, name: name, noticeKey: noticeKey)
            return ([:], .reset)
        }
        if (JSONRead.int(object, "schema") ?? 1) > 1 { return (object, .newer) }
        return (object, .ok)
    }

    /// A file that does not parse is renamed to `<name>.bad-<timestamp>.json` (at most 5 kept).
    private func setAside(_ url: URL, name: String, noticeKey: String) {
        let stamp = StateStore.stamp(clock.now, zone: clock.zone)
        var badName = "\(name).bad-\(stamp).json"
        var n = 2
        while FileManager.default.fileExists(atPath: root.appendingPathComponent(badName).path) {
            badName = "\(name).bad-\(stamp)-\(n).json"
            n += 1
        }
        let bad = root.appendingPathComponent(badName)
        if rename(url.path, bad.path) != 0 { return }
        let prefix = "\(name).bad-"
        let all = ((try? FileManager.default.contentsOfDirectory(atPath: root.path)) ?? [])
            .filter { $0.hasPrefix(prefix) && $0.hasSuffix(".json") }
            .sorted { a, b in
                let ma = (try? FileManager.default.attributesOfItem(atPath: root.appendingPathComponent(a).path)[.modificationDate] as? Date) ?? .distantPast
                let mb = (try? FileManager.default.attributesOfItem(atPath: root.appendingPathComponent(b).path)[.modificationDate] as? Date) ?? .distantPast
                return ma == mb ? a < b : ma < mb
            }
        if all.count > 5 {
            for old in all.prefix(all.count - 5) where old != badName {
                try? FileManager.default.removeItem(at: root.appendingPathComponent(old))
            }
        }
        let message = (name == "day" ? CoreTexts.stateResetDay : CoreTexts.stateResetSettings).replacingOccurrences(of: "{badFile}", with: badName)
        notices.append(Notice(kind: "stateReset", message: message))
        events.append(LogEvent(event: "stateReset", error: name + ".json"))
    }

    static func stamp(_ date: Date, zone: TimeZone) -> String {
        let c = TimeMath.calendar(zone).dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        return String(format: "%04d%02d%02dT%02d%02d%02d", c.year!, c.month!, c.day!, c.hour!, c.minute!, c.second!)
    }

    public private(set) var settingsState: ReadState = .missing

    public func readSettings() -> Settings {
        let (object, state) = readJSON(settingsURL, name: "settings", noticeKey: "settings")
        settingsState = state
        if state == .newer, !notices.contains(where: { $0.kind == "newerVersion" }) {
            notices.append(Notice(kind: "newerVersion", message: CoreTexts.settingsNewer))
        }
        return Settings(raw: object)
    }

    public private(set) var dayState: ReadState = .missing

    public func readDay() -> DayPlan {
        let (object, state) = readJSON(dayURL, name: "day", noticeKey: "day")
        dayState = state
        return DayPlan.parse(object, zone: clock.zone)
    }

    // MARK: writing (lock, re-read, change, temporary file, rename)

    private func write(_ object: [String: Any], to url: URL) throws {
        guard let data = JSONRead.data(object) else { throw StateError.writeFailed("encoding") }
        do {
            try writer.write(data, to: url, mode: 0o600)
        } catch {
            throw StateError.writeFailed(error == .diskFull ? "diskFull" : "renameFailed")
        }
    }

    /// Changes `settings.json`: only the keys `change` sets, the later write wins per key.
    @discardableResult
    public func updateSettings(wait: Double, _ change: (inout Settings) throws -> Void) throws -> Settings {
        try withLock(wait: wait) {
            var settings = readSettings()
            if settingsState == .newer { throw StateError.newerVersion(file: "settings.json") }
            if settingsState == .unreadable { throw StateError.unreadable(file: "settings.json") }
            try change(&settings)
            settings.raw["schema"] = 1
            try write(settings.raw, to: settingsURL)
            return settings
        }
    }

    /// Changes `day.json` under `state.lock`, re-reading it first; entries merge by id.
    @discardableResult
    public func updateDay<T>(wait: Double, _ change: (inout DayPlan) throws -> T) throws -> T {
        try withLock(wait: wait) {
            var plan = readDay()
            if dayState == .newer { throw StateError.newerVersion(file: "day.json") }
            if dayState == .unreadable { throw StateError.unreadable(file: "day.json") }
            let result = try change(&plan)
            try write(plan.serialized(zone: clock.zone), to: dayURL)
            return result
        }
    }

    public func takeNotices() -> [Notice] {
        defer { notices = [] }
        return notices
    }

    public func takeEvents() -> [LogEvent] {
        defer { events = [] }
        return events
    }
}

/// Texts the core itself produces (the CLI texts of `texts.json` with the same keys).
public enum CoreTexts {
    public static let stateResetDay = "The day plan could not be read and was reset to empty. The old file is kept as {badFile}."
    public static let stateResetSettings = "The settings could not be read and were reset to the defaults. The old file is kept as {badFile}."
    public static let settingsNewer = "settings.json is from a newer version of Quadrant. It is read only here."
}
