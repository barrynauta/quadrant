import Foundation

/// The Stint status file (I6, 5.6), read only.
public struct StintStatus: Equatable, Sendable {
    public var state: String
    public var phase: String?
    public var ends: Date?
    public var endsOffset: Int?
    public var remaining: Int?
    public var task: String?
    public var from: String?
    public var ref: String?
    public var started: Date?
    public var updated: Date?
    public var lastError: String?
    public var contract: Int?

    public init(state: String, phase: String? = nil, ends: Date? = nil, endsOffset: Int? = nil, remaining: Int? = nil, task: String? = nil, from: String? = nil,
                ref: String? = nil, started: Date? = nil, updated: Date? = nil, lastError: String? = nil, contract: Int? = nil) {
        self.state = state
        self.phase = phase
        self.ends = ends
        self.endsOffset = endsOffset
        self.remaining = remaining
        self.task = task
        self.from = from
        self.ref = ref
        self.started = started
        self.updated = updated
        self.lastError = lastError
        self.contract = contract
    }

    public static func parse(_ data: Data) -> StintStatus? {
        guard let o = JSONRead.object(data) else { return nil }
        let endsParsed = JSONRead.string(o, "ends").flatMap { TimeMath.parseISO($0) }
        return StintStatus(state: JSONRead.string(o, "state") ?? "idle", phase: JSONRead.string(o, "phase"),
                           ends: endsParsed?.date, endsOffset: endsParsed?.offset,
                           remaining: JSONRead.int(o, "remaining"), task: JSONRead.string(o, "task", "title"),
                           from: JSONRead.string(o, "from"), ref: JSONRead.string(o, "ref"),
                           started: JSONRead.string(o, "started").flatMap { TimeMath.parseISO($0)?.date },
                           updated: JSONRead.string(o, "updated").flatMap { TimeMath.parseISO($0)?.date },
                           lastError: JSONRead.string(o, "lastError"),
                           contract: JSONRead.int(o, "contract", "contractVersion", "contract_version"))
    }

    /// `running` with `ends` more than 5 s past counts as ended (AD-24, FD4).
    public func isEnded(now: Date) -> Bool {
        guard state == "running", let ends else { return false }
        return now.timeIntervalSince(ends) > 5
    }

    public enum Activity: Equatable, Sendable { case none, active, stale }

    /// Whether the status shows a timer (running, paused or waiting), with the stale rule of 2-V15.
    public func activity(now: Date, stintProcessRuns: Bool) -> Activity {
        switch state {
        case "running": return isEnded(now: now) ? .none : .active
        case "paused", "waiting":
            if let updated, now.timeIntervalSince(updated) > 600, !stintProcessRuns { return .stale }
            return .active
        default: return .none
        }
    }
}

public enum StatusRead: Equatable, Sendable {
    case notInstalled
    case unreadable
    case status(StintStatus)

    public var status: StintStatus? { if case .status(let s) = self { return s }; return nil }
}

/// An answer of Stint to a request (5.6).
public enum StintAnswer: Equatable, Sendable {
    case accepted
    /// exit 2: a timer is active that the status did not show yet (AD-27).
    case refusedActive(message: String)
    /// another refusal, with Stint's message.
    case refused(message: String)
    case failed(errorClass: String, message: String)
    case noAnswer
    case missing(notTrusted: Bool)

    public var isAccepted: Bool { self == .accepted }
}

/// A start request (5.6): focus until, break until, the task ref and title.
public struct StartRequest: Equatable, Sendable {
    public var until: Date?
    public var breakUntil: Date?
    public var ref: String?
    public var title: String?
    public var contract: Int

    public init(until: Date?, breakUntil: Date?, ref: String?, title: String?, contract: Int) {
        self.until = until
        self.breakUntil = breakUntil
        self.ref = ref
        self.title = title
        self.contract = contract
    }

    /// The classic Pomodoro (AD-29): focus and break from now, no task. Contract v1 takes no break end (2-V8).
    public static func pomodoro(now: Date, focusMinutes: Int, breakMinutes: Int, contract: Int) -> StartRequest {
        let until = now.addingTimeInterval(Double(focusMinutes) * 60)
        return StartRequest(until: until, breakUntil: contract >= 2 ? until.addingTimeInterval(Double(breakMinutes) * 60) : nil,
                            ref: nil, title: nil, contract: contract)
    }
}

/// The TimerService seam (6.10): the `stint` CLI and its status file, or the stand-in.
public protocol TimerService: AnyObject {
    func readStatus() -> StatusRead
    /// 2 when the status carries contract 2 or more, else when `stint --version` reports it, else 1.
    func contractVersion(_ status: StatusRead) -> Int
    func start(_ request: StartRequest) -> StintAnswer
    func retime(until: Date, breakUntil: Date?) -> StintAnswer
    func stop() -> StintAnswer
    func stintProcessRuns() -> Bool
}

/// Cleaning of Stint's words before they are shown (5.6, 5.7): one line, control and format
/// characters removed, at most 200 characters.
public enum TextCleaning {
    public static func stintMessage(_ text: String) -> String {
        var out = ""
        for scalar in text.replacingOccurrences(of: "\r\n", with: " ").unicodeScalars {
            if scalar == "\n" || scalar == "\r" || scalar == "\t" { out.unicodeScalars.append(" "); continue }
            switch scalar.properties.generalCategory {
            case .control, .format, .surrogate, .privateUse, .unassigned, .lineSeparator, .paragraphSeparator: continue
            default: out.unicodeScalars.append(scalar)
            }
        }
        out = out.trimmingCharacters(in: .whitespaces).precomposedStringWithCanonicalMapping
        return String(out.prefix(200))
    }
}

/// Timer ownership (AD-26): v2 by `ref`, v1 by `from` = quadrant and `started` within 5 s of the
/// request time kept in `day.json`.
public enum TimerOwnership {
    public static func owns(_ entry: DayEntry, status: StintStatus) -> Bool {
        guard entry.kind == .task, let taskId = entry.taskId, !entry.done else { return false }
        if let ref = status.ref { return ref == taskId }
        guard status.from == "quadrant", let link = entry.timer else { return false }
        if let started = status.started {
            if let s = link.started, abs(s.timeIntervalSince(started)) < 1 { return true }
            if let r = link.requestedAt, abs(started.timeIntervalSince(r)) <= 5 { return true }
        }
        return false
    }

    public static func owner(in entries: [DayEntry], status: StintStatus) -> DayEntry? {
        entries.first { [.running, .requested, .waiting, .armed, .ended, .missed].contains($0.arm) && owns($0, status: status) }
            ?? entries.first { $0.arm == .running && owns($0, status: status) }
    }
}
