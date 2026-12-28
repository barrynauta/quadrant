import Foundation
import EventKit
import QuadrantCore

/// The real TimerService: the `stint` CLI by absolute path, 3 s limit, and its status file (AD-24).
public final class StintCLI: TimerService {
    public let command: String
    public let statusFile: URL
    public let zone: TimeZone
    public let environment: [String: String]
    public static let answerLimit = 3.0

    public init(command: String, statusFile: URL, zone: TimeZone, environment: [String: String]) {
        self.command = command
        self.statusFile = statusFile
        self.zone = zone
        self.environment = environment
    }

    /// `QUADRANT_STINT_STATUS` (E1), else Stint's own status file.
    public static func statusFile(environment: [String: String]) -> URL {
        if let p = environment["QUADRANT_STINT_STATUS"], !p.isEmpty { return URL(fileURLWithPath: p) }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Stint/status.json")
    }

    public func readStatus() -> StatusRead {
        // FD10: the Stint program is checked first; missing means not installed, whatever status file exists
        if CommandTrust.check(command) == .missing { return .notInstalled }
        guard let data = try? Data(contentsOf: statusFile) else {
            // no file is no timer; a file that cannot be read is a failure (US-18 AC8)
            return FileManager.default.fileExists(atPath: statusFile.path) ? .unreadable : .status(StintStatus(state: "idle"))
        }
        guard let status = StintStatus.parse(data) else { return .unreadable }
        return .status(status)
    }

    public func contractVersion(_ status: StatusRead) -> Int {
        if let c = status.status?.contract { return c >= 2 ? 2 : 1 }
        guard CommandTrust.check(command) == .trusted,
              let r = try? ProcessRunner.run(command, arguments: ["--version"], timeout: StintCLI.answerLimit, environment: environment) else { return 1 }
        let text = String(decoding: r.stdout + r.stderr, as: UTF8.self).lowercased()
        if let range = text.range(of: "contract") {
            let digits = text[range.upperBound...].drop { !$0.isNumber }.prefix { $0.isNumber }
            if let n = Int(digits), n >= 2 { return 2 }
        }
        return 1
    }

    /// Slots are whole minutes; the classic Pomodoro starts at any second and keeps its full length (US-03 AC1).
    /// Always with seconds: Stint reads `--until` with ISO8601DateFormatter, which refuses a time without
    /// seconds ("2026-12-23T11:55+01:00" was a usage error, exit 1; operator patch, 23 Dec 2026).
    func iso(_ d: Date) -> String { TimeMath.iso(d, in: zone) }

    func run(_ arguments: [String]) -> StintAnswer {
        switch CommandTrust.check(command) {
        case .missing: return .missing(notTrusted: false)
        case .notTrusted: return .missing(notTrusted: true)
        case .trusted: break
        }
        guard let r = try? ProcessRunner.run(command, arguments: arguments, timeout: StintCLI.answerLimit, environment: environment) else {
            return .failed(errorClass: "cannotStart", message: "cannot start")
        }
        if r.timedOut { return .noAnswer }
        let message = TextCleaning.stintMessage(String(decoding: r.stderr.isEmpty ? r.stdout : r.stderr, as: UTF8.self))
        switch r.exitCode {
        case 0: return .accepted
        case 2: return .refusedActive(message: message)
        case 1: return .refused(message: message)
        default: return .failed(errorClass: "exit\(r.exitCode)", message: message)
        }
    }

    public func start(_ request: StartRequest) -> StintAnswer {
        var args = ["start"]
        if let u = request.until { args += ["--until", iso(u)] }
        if let b = request.breakUntil { args += ["--break-until", iso(b)] }
        args += ["--from", "quadrant"]
        if let ref = request.ref, TaskID.isValid(ref) || ref.hasPrefix("quick:e") { args += ["--ref", ref] } // FOC-R44: quick items
        if let title = request.title { args += ["--", title] }
        return run(args)
    }

    public func retime(until: Date, breakUntil: Date?) -> StintAnswer {
        var args = ["retime", "--until", iso(until)]
        if let b = breakUntil { args += ["--break-until", iso(b)] }
        return run(args)
    }

    public func stop() -> StintAnswer {
        switch run(["stop"]) {
        case .refused(let m): return .failed(errorClass: "exit1", message: m)
        case .refusedActive(let m): return .failed(errorClass: "exit2", message: m)
        case let other: return other
        }
    }

    public func stintProcessRuns() -> Bool {
        let count = proc_listallpids(nil, 0)
        guard count > 0 else { return false }
        var pids = [pid_t](repeating: 0, count: Int(count) * 2)
        let n = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<pid_t>.size))
        var name = [CChar](repeating: 0, count: 256)
        for pid in pids.prefix(Int(max(0, n))) where pid > 0 {
            let length = proc_name(pid, &name, UInt32(name.count))
            guard length > 0 else { continue }
            let text = String(decoding: name.prefix(Int(length)).map { UInt8(bitPattern: $0) }, as: UTF8.self)
            if text == "stint" || text == "Stint" { return true }
        }
        return false
    }
}

/// The KB write command (I5) run as a child process with one JSON request on stdin.
public struct KBCommandWriter: KBWriter {
    public let command: String?
    public let timeout: Double
    public let environment: [String: String]

    public init(command: String?, timeout: Double, environment: [String: String]) {
        self.command = command
        self.timeout = timeout
        self.environment = environment
    }

    static let knownClasses: Set<String> = ["busy", "timedOut", "writeFailed", "diskFull", "renameFailed", "lockFailed", "notFound", "conflict",
                                             "invalid", "quarantined", "unreadable", "newerVersion", "boardNotFound", "ioError", "gateFailed"]

    /// An error class from stderr: one identifier, never free text (US-44 AC10).
    static func errorClass(_ stderr: Data, exit: Int32) -> String {
        let text = String(decoding: stderr, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        if let o = JSONRead.object(stderr), let c = JSONRead.string(o, "class", "errorClass", "error"), isIdentifier(c) { return c }
        let first = text.split(separator: "\n").first.map(String.init) ?? ""
        let candidate = first.hasPrefix("error: ") ? String(first.dropFirst(7)) : first
        if isIdentifier(candidate) { return candidate }
        return "exit\(exit)"
    }

    static func isIdentifier(_ s: String) -> Bool {
        guard let first = s.first, first.isLetter, s.count <= 40 else { return false }
        return s.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
    }

    public func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        guard let command, !command.isEmpty else { throw .commandMissing(setting: "kbWriteCommand", notTrusted: false) }
        switch CommandTrust.check(command) {
        case .missing: throw .commandMissing(setting: "kbWriteCommand", notTrusted: false)
        case .notTrusted: throw .commandMissing(setting: "kbWriteCommand", notTrusted: true)
        case .trusted: break
        }
        guard let body = JSONRead.data(request.jsonObject, pretty: false) else { throw .writeFailed(errorClass: "encoding") }
        let r: ProcessRunner.Result
        do {
            r = try ProcessRunner.run(command, arguments: [], stdin: body, timeout: timeout, environment: environment)
        } catch {
            throw .commandMissing(setting: "kbWriteCommand", notTrusted: false)
        }
        if r.timedOut { throw .timedOut(seconds: timeout) }
        let response = JSONRead.object(r.stdout)
        switch r.exitCode {
        case 0:
            var result = WriteResult(task: nil, gate: (response.flatMap { JSONRead.string($0, "gate") } == "changed") ? .changed : .unchanged)
            if let t = response?["task"] as? [String: Any] { result.task = KBCommandWriter.task(from: t, board: board.id) }
            if let ids = response?["ids"] as? [String] { result.ids = ids }
            result.unchanged = (response?["unchanged"] as? Bool) ?? false
            result.boardId = (response?["board"] as? [String: Any]).flatMap { JSONRead.string($0, "id") }
            return result
        case 2 where request.op == .deleteBoard: throw .boardNotFound(board: board.title)
        case 2: throw .notFound(id: request.id ?? "")
        case 3:
            let hash = response.flatMap { JSONRead.string($0, "hash", "currentHash") } ?? ""
            throw .conflict(taskId: request.id ?? "", hash: hash, writer: nil)
        case 4:
            let field = response.flatMap { JSONRead.string($0, "field") } ?? "title"
            if field == "openTasks", let n = response?["open"] as? Int { throw .invalid(field: field, message: String(n)) }
            if [.addBoard, .deleteBoard].contains(request.op) { throw .invalid(field: field, message: response.flatMap { JSONRead.string($0, "reason") } ?? "") }
            throw .invalid(field: field, message: "The KB write command refused the \(field) as not valid.")
        case 6: throw .quarantined(taskId: request.id)
        default:
            let c = KBCommandWriter.errorClass(r.stderr, exit: r.exitCode)
            if c == "busy" { throw .busy(board: board.title) }
            if c == "timedOut" { throw .timedOut(seconds: timeout) }
            if c == "newerVersion" { throw .newerVersion(file: board.file.lastPathComponent) }
            if c == "unreadable" { throw .unreadable(board: board.title) }
            throw .writeFailed(errorClass: c)
        }
    }

    /// The stored task as the command answers it (I2 JSON).
    public static func task(from o: [String: Any], board: String) -> TaskItem {
        var t = TaskItem(id: o["id"] as? String, title: o["title"] as? String ?? "", boardId: o["board"] as? String ?? board,
                         hash: o["hash"] as? String ?? "")
        t = BoardEngine.apply(o.filter { $0.key != "id" && $0.key != "board" && $0.key != "hash" }, to: t)
        t.id = o["id"] as? String
        if let s = o["state"] as? String, let st = TaskState(input: s) { t.state = st }
        if let c = o["completedAt"] as? String, let p = TimeMath.parseISO(c) { t.completedAt = CompletedAt(date: p.date, offset: p.offset) }
        return t
    }
}

/// Calendar events for `focus day` (I11): read only when access is already granted; never asks.
public enum CalendarReader {
    public enum Access: Equatable { case granted, refused, notDetermined }

    public struct Read {
        public var access: Access
        public var events: [DayEvent]
    }

    /// `selected` holds the ids or titles of the chosen calendars; nil means no choice was made (US-12 AC1).
    public static func read(date: LocalDate, zone: TimeZone, environment: [String: String], selected: [String]? = nil, names: [String: String] = [:]) -> Read {
        if let fixture = environment["QUADRANT_CALENDAR_FIXTURE"], !fixture.isEmpty {
            switch fixture {
            case "refused": return Read(access: .refused, events: [])
            case "notDetermined": return Read(access: .notDetermined, events: [])
            default: return Read(access: .granted, events: fixtureEvents(URL(fileURLWithPath: fixture), date: date, zone: zone, selected: selected, names: names))
            }
        }
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: break
        case .notDetermined: return Read(access: .notDetermined, events: [])
        default: return Read(access: .refused, events: [])
        }
        let store = EKEventStore()
        let calendars = selected.map { ids in store.calendars(for: .event).filter { ids.contains($0.calendarIdentifier) } }
        if let calendars, calendars.isEmpty { return Read(access: .granted, events: []) }
        return Read(access: .granted, events: systemEvents(store: store, calendars: calendars, date: date, zone: zone))
    }

    static func systemEvents(store: EKEventStore, calendars: [EKCalendar]?, date: LocalDate, zone: TimeZone) -> [DayEvent] {
        let start = TimeMath.startOfDay(date, in: zone)
        let end = TimeMath.startOfDay(date.adding(days: 1), in: zone)
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)
        return store.events(matching: predicate).map { e -> DayEvent in
            if e.isAllDay { return DayEvent(title: e.title ?? "", startMinute: nil, endMinute: nil, allDay: true, calendar: e.calendar?.title) }
            let s = TimeMath.localDate(e.startDate, in: zone) < date ? 0 : TimeMath.minuteOfDay(e.startDate, in: zone)
            let en = TimeMath.localDate(e.endDate, in: zone) > date ? 1440 : TimeMath.minuteOfDay(e.endDate, in: zone)
            return DayEvent(title: e.title ?? "", startMinute: s, endMinute: en, allDay: false, calendar: e.calendar?.title)
        }
    }

    /// The events of a fixture (E9): `{"calendars": [{id, name}], "events": [{calendar, title, start, end, allDay}]}` with
    /// ISO 8601 times, where `calendar` is an id; also a plain list with `HH:MM` times and a `date`. A calendar is
    /// chosen by its id or its name.
    static func fixtureEvents(_ url: URL, date: LocalDate, zone: TimeZone, selected: [String]? = nil, names: [String: String] = [:]) -> [DayEvent] {
        guard let data = try? Data(contentsOf: url), let any = JSONRead.any(data) else { return [] }
        let object = any as? [String: Any]
        let list = (any as? [[String: Any]]) ?? (object?["events"] as? [[String: Any]]) ?? []
        var titles: [String: String] = [:]
        for c in object?["calendars"] as? [[String: Any]] ?? [] {
            if let id = JSONRead.string(c, "id"), let name = JSONRead.string(c, "name", "title") { titles[id] = name }
        }
        return list.compactMap { o in
            let key = JSONRead.string(o, "calendar", "calendarTitle"), calendar = key.map { titles[$0] ?? $0 }
            if let selected, let key, let calendar, !selected.contains(where: { $0 == key || $0 == calendar || names[$0] == calendar }) { return nil }
            guard let slot = slot(o, on: date, zone: zone) else { return nil }
            return DayEvent(title: JSONRead.string(o, "title") ?? "", startMinute: slot.start, endMinute: slot.end, allDay: slot.start == nil, calendar: calendar)
        }
    }

    /// The minutes of a fixture event on a day, cut at midnight as EventKit events are; nil when it is on other days.
    private static func slot(_ o: [String: Any], on date: LocalDate, zone: TimeZone) -> (start: Int?, end: Int?)? {
        func moment(_ key: String) -> (date: LocalDate?, minute: Int?) {
            guard let s = JSONRead.string(o, key) else { return (nil, nil) }
            if s == "24:00" { return (nil, 1440) }
            if let m = TimeMath.parseHHMM(s) { return (nil, m) }
            if let p = TimeMath.parseISO(s) { return (TimeMath.localDate(p.date, in: zone), TimeMath.minuteOfDay(p.date, in: zone)) }
            return (LocalDate(s), nil)
        }
        let start = moment("start"), end = moment("end")
        let first = JSONRead.string(o, "date").flatMap { LocalDate($0) } ?? start.date
        let last = max(end.date ?? first ?? date, first ?? date)
        if JSONRead.bool(o, "allDay") == true || start.minute == nil {
            guard let first else { return (nil, nil) } // without a date it is on every day
            // an end at midnight is the end of the day before
            return date == first || (date > first && (date < last || (date == last && (end.minute ?? 0) > 0))) ? (nil, nil) : nil
        }
        guard let first else { return (start.minute, end.minute ?? start.minute) }
        guard date >= first, date <= last else { return nil }
        let from = date == first ? start.minute! : 0, to = date == last ? end.minute ?? from : 1440
        return date > first && to == 0 ? nil : (from, to)
    }
}
