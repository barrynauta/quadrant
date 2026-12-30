import Foundation
import QuadrantCore

/// One wording from texts.json with its `{placeholders}` filled.
func T(_ key: String, _ values: [String: String] = [:]) -> String {
    var text = TextTable.all[key] ?? key
    for (k, v) in values { text = text.replacingOccurrences(of: "{\(k)}", with: v) }
    return text
}

/// A command failure: the class, the exit code of COMMANDS 0.1 and the extra JSON fields of 0.2.
struct Failure: Error {
    var errorClass: String
    var message: String
    var taskId: String?
    var extras: [(String, JSONValue)] = []
    var exitCode: Int32

    static func usage(_ detail: String, command: String) -> Failure {
        let see = command.isEmpty ? "See focus --help." : "See focus \(command) --help."
        return Failure(errorClass: "usage", message: "\(detail) \(see)", exitCode: 1)
    }

    static func badValue(_ option: String, _ value: String, expected: String, command: String) -> Failure {
        usage(T("error.usage.badValue", ["option": option, "value": value, "expected": T("error.expected.\(expected)")]), command: command)
    }

    static func from(_ error: StoreError, workspace: Workspace?) -> Failure {
        switch error {
        case .notConfigured:
            return Failure(errorClass: "notConfigured", message: T("error.notConfigured"), exitCode: 8)
        case .folderGone(let folder):
            return Failure(errorClass: "folderGone", message: T("error.folderGone", ["folder": folder]), exitCode: 5)
        case .boardsListUnreadable:
            return Failure(errorClass: "boardsListUnreadable", message: T("error.boardsListUnreadable"), exitCode: 5)
        case .unreadable(let board):
            return Failure(errorClass: "unreadable", message: T("error.unreadable", ["board": board]), extras: [("board", .string(board))], exitCode: 5)
        case .notDownloaded(let board):
            return Failure(errorClass: "notDownloaded", message: T("error.notDownloaded", ["board": board]), extras: [("board", .string(board))], exitCode: 5)
        case .notFound(let id):
            return Failure(errorClass: "notFound", message: T("error.notFound", ["id": id]), taskId: id, exitCode: 2)
        case .ambiguousId(let prefix, let matches):
            return Failure(errorClass: "ambiguousId", message: T("error.ambiguousId", ["prefix": prefix, "matches": matches.joined(separator: ", ")]),
                           extras: [("matches", .array(matches.map { .string($0) }))], exitCode: 2)
        case .boardNotFound(let board):
            return Failure(errorClass: "boardNotFound", message: T("error.boardNotFound", ["board": board]), extras: [("board", .string(board))], exitCode: 2)
        case .ambiguousBoard(let board, let matches):
            return Failure(errorClass: "ambiguousBoard", message: T("error.ambiguousBoard", ["board": board, "matches": matches.joined(separator: ", ")]),
                           extras: [("matches", .array(matches.map { .string($0) }))], exitCode: 2)
        case .conflict(let taskId, let hash, let writerIn):
            let writer = writerIn ?? workspace?.writer(ofHash: hash, taskId: taskId)
            return Failure(errorClass: "conflict",
                           message: T("error.conflict", ["id": taskId, "writer": writer ?? T("error.writer.unknown"), "hash": hash]),
                           taskId: taskId, extras: [("hash", .string(hash)), ("writer", writer.map { .string($0) } ?? .null)], exitCode: 3)
        case .invalid(let field, let message):
            return Failure(errorClass: "invalid", message: message, extras: [("field", .string(field))], exitCode: 4)
        case .quarantined(let taskId):
            return Failure(errorClass: "quarantined", message: T("error.quarantined"), taskId: taskId, exitCode: 6)
        case .writeFailed(let errorClass):
            return Failure(errorClass: "writeFailed", message: T("error.writeFailed", ["errorClass": errorClass]),
                           extras: [("errorClass", .string(errorClass))], exitCode: 5)
        case .restoreWindowPassed(let taskId, let hours):
            return Failure(errorClass: "restoreWindowPassed", message: T("error.restoreWindowPassed", ["id": taskId, "hours": String(hours)]), taskId: taskId, exitCode: 4)
        case .boardGone(let taskId, let board):
            return Failure(errorClass: "boardGone", message: T("error.boardGone", ["id": taskId, "board": board]), taskId: taskId,
                           extras: [("board", .string(board))], exitCode: 4)
        case .busy(let board):
            return Failure(errorClass: "busy", message: T("error.busy", ["board": board]), exitCode: 5)
        case .timedOut(let seconds):
            let s = seconds == seconds.rounded() ? String(Int(seconds)) : String(seconds)
            return Failure(errorClass: "timedOut", message: T("error.timedOut", ["seconds": s]), exitCode: 5)
        case .commandMissing(let setting, let notTrusted):
            let key = setting == "stintCommand" ? (notTrusted ? "error.commandMissing.stintNotTrusted" : "error.commandMissing.stint")
                : (notTrusted ? "error.commandMissing.kbNotTrusted" : "error.commandMissing.kb")
            return Failure(errorClass: "commandMissing", message: T(key), extras: [("setting", .string(setting))], exitCode: setting == "stintCommand" ? 7 : 5)
        case .newerVersion(let file):
            return Failure(errorClass: "newerVersion", message: T("error.newerVersion", ["file": file]), exitCode: 5)
        case .noShownBoard:
            return Failure(errorClass: "noShownBoard", message: T("error.noShownBoard"), exitCode: 4)
        case .notPlanned(let taskId):
            return Failure(errorClass: "notPlanned", message: T("error.notPlanned", ["id": taskId]), taskId: taskId, exitCode: 4)
        }
    }

    static func from(_ error: StateError) -> Failure {
        switch error {
        case .busy: return Failure(errorClass: "busy", message: T("error.busyState"), exitCode: 5)
        case .newerVersion(let file): return Failure(errorClass: "newerVersion", message: T("error.newerVersion", ["file": file]), exitCode: 5)
        case .writeFailed(let c): return Failure(errorClass: "writeFailed", message: T("error.writeFailed", ["errorClass": c]), extras: [("errorClass", .string(c))], exitCode: 5)
        case .unreadable(let file): return Failure(errorClass: "unreadable", message: T("error.unreadable", ["board": file]), extras: [("file", .string(file))], exitCode: 5)
        }
    }

    static func from(any error: any Error, workspace: Workspace?) -> Failure {
        if let f = error as? Failure { return f }
        if let e = error as? StoreError { return from(e, workspace: workspace) }
        if let e = error as? StateError { return from(e) }
        return Failure(errorClass: "writeFailed", message: T("error.writeFailed", ["errorClass": "internal"]), extras: [("errorClass", .string("internal"))], exitCode: 5)
    }

    func jsonLine() -> String {
        var pairs: [(String, JSONValue)] = [("class", .string(errorClass)), ("message", .string(message)), ("taskId", taskId.map { .string($0) } ?? .null)]
        pairs += extras
        return JSONValue.object([("schema", .int(1)), ("error", .object(pairs))]).compact()
    }
}

/// Where the lines go: stdout and stderr, with or without colour and JSON.
final class Printer {
    var json: Bool
    var color: Bool
    var out: [String] = []
    var err: [String] = []

    init(json: Bool, color: Bool) {
        self.json = json
        self.color = color
    }

    func line(_ s: String) { out.append(s) }

    func notice(_ n: Notice) {
        if json {
            err.append(JSONValue.object([("schema", .int(1)), ("notice", n.json)]).compact())
        } else {
            err.append(T("notice.prefix") + n.message)
        }
    }

    func failure(_ f: Failure) {
        err.append(json ? f.jsonLine() : T("error.prefix") + f.message)
    }

    func document(_ value: JSONValue) { out.append(value.pretty()) }

    // colour (only on a terminal, COMMANDS 0)
    func bold(_ s: String) -> String { color ? "\u{1B}[1m\(s)\u{1B}[0m" : s }
    func red(_ s: String) -> String { color ? "\u{1B}[31m\(s)\u{1B}[0m" : s }
    func yellow(_ s: String) -> String { color ? "\u{1B}[33m\(s)\u{1B}[0m" : s }
}

/// Plain renderings shared by several commands.
enum Render {
    static func stateLabel(_ s: TaskState) -> String {
        switch s {
        case .open: return T("label.state.open")
        case .inProgress: return T("label.state.inProgress")
        case .done: return T("label.state.done")
        }
    }

    static func quadrantLabel(_ key: String?, quadrants: [Quadrant]) -> String {
        guard let key, let q = quadrants.first(where: { $0.key == key }) else { return T("label.unsorted") }
        return q.label
    }

    static func healthWord(_ h: BoardHealth) -> String { T("label.health.\(h.rawValue)") }

    /// `<id>  <state>  <title>[  <board>][  <label>][  due D[  overdue Nd]][  Nm][  done D HH:MM]` (2.1).
    static func taskLine(_ t: TaskItem, p: Printer, today: LocalDate, zone: TimeZone, board: String? = nil,
                         quadrants: [Quadrant]? = nil, showDone: Bool = false) -> String {
        var parts: [String] = [t.id ?? String(repeating: " ", count: 10)]
        let st = stateLabel(t.state)
        parts.append(t.state == .inProgress ? p.yellow(st) : st)
        parts.append(t.title)
        if let board { parts.append(board) }
        if let quadrants { parts.append(quadrantLabel(t.quadrantKey, quadrants: quadrants)) }
        if let due = t.due {
            parts.append(T("label.due", ["date": due.description]))
            if let n = TaskOrder.overdueDays(t, today: today) { parts.append(p.red(T("label.overdue", ["days": String(n)]))) }
        }
        if let d = t.durationMinutes { parts.append(T("label.duration", ["minutes": String(d)])) }
        if showDone, let c = t.completedAt {
            let local = TimeMath.localDate(c.date, in: zone)
            parts.append("done \(local) \(TimeMath.hhmm(TimeMath.minuteOfDay(c.date, in: zone)))")
        }
        return parts.joined(separator: "  ")
    }

    static func hiddenLine(_ n: Int) -> String? {
        if n == 0 { return nil }
        return n == 1 ? T("list.hiddenLine.one") : T("list.hiddenLine.other", ["count": String(n)])
    }

    static func effectLine(_ e: Effect) -> String {
        switch e.kind {
        case .entryDisarmed: return T("effect.entryDisarmed", ["id": e.taskId ?? "", "date": e.date.description])
        case .entryRemoved: return T("effect.entryRemoved", ["id": e.taskId ?? "", "date": e.date.description])
        case .timerStopped:
            return e.taskId == nil ? T("effect.timerStoppedOther") : T("effect.timerStopped", ["id": e.taskId!])
        }
    }

    static func weekday(_ d: LocalDate) -> String {
        let names = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]
        return T("weekday.\(names[(d.isoWeekday - 1) % 7])")
    }

    static func remaining(_ seconds: Int) -> String { "\(max(0, Int((Double(seconds) / 60).rounded(.up))))m" }
}
