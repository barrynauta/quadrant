import Foundation
import QuadrantCore

/// What `focus` answered to one of the app's calls.
public struct FocusAnswer: Sendable {
    public var task: TaskItem?
    public var gate: GateOutcome = .unchanged
    public var notices: [Notice] = []
    public var stoppedTimer = false
    public var unchanged = false // the change was stored already; nothing was written
}

/// The app's writes: the bundled `focus` run per change, with its own time limit (AD-07, US-44 AC12).
public struct FocusRunner: Sendable {
    public let command: String
    public let timeout: Double
    public let environment: [String: String]

    public init(command: String, timeout: Double, environment: [String: String]) {
        self.command = command
        self.timeout = timeout
        var e = environment
        e["QUADRANT_APP_CALL"] = "1"
        self.environment = e
    }

    public func run(_ arguments: [String]) throws(StoreError) -> FocusAnswer {
        guard FileManager.default.isExecutableFile(atPath: command) else { throw .commandMissing(setting: "focus", notTrusted: false) }
        var all = arguments
        let flags = ["--json", "--source", "app"]
        all.insert(contentsOf: flags, at: arguments.firstIndex(of: "--") ?? arguments.count)
        let result: ProcessRunner.Result
        do {
            result = try ProcessRunner.run(command, arguments: all, timeout: timeout, environment: environment)
        } catch {
            throw .commandMissing(setting: "focus", notTrusted: false)
        }
        if result.timedOut { throw .timedOut(seconds: timeout) }
        guard result.exitCode == 0 else { throw FocusRunner.error(stderr: result.stderr, exit: result.exitCode, timeout: timeout) }
        return FocusRunner.answer(stdout: result.stdout)
    }

    static func answer(stdout: Data) -> FocusAnswer {
        guard let o = JSONRead.object(stdout) else { return FocusAnswer() }
        var answer = FocusAnswer(gate: JSONRead.string(o, "gate") == "changed" ? .changed : .unchanged)
        if let t = o["task"] as? [String: Any] { answer.task = KBCommandWriter.task(from: t, board: "") }
        answer.notices = (o["notices"] as? [[String: Any]] ?? []).compactMap { n in
            JSONRead.string(n, "kind").map { Notice(kind: $0, taskId: JSONRead.string(n, "taskId"), message: JSONRead.string(n, "message") ?? "") }
        }
        answer.unchanged = o["unchanged"] as? Bool ?? false
        answer.stoppedTimer = (o["effects"] as? [[String: Any]] ?? []).contains { JSONRead.string($0, "kind") == "timerStopped" }
        return answer
    }

    /// The error line of `focus --json` as the store error it came from.
    static func error(stderr: Data, exit code: Int32, timeout: Double) -> StoreError {
        let lines = String(decoding: stderr, as: UTF8.self).split(separator: "\n")
        let object = lines.lazy.compactMap { JSONRead.object(Data($0.utf8))?["error"] as? [String: Any] }.first ?? [:]
        let id = JSONRead.string(object, "taskId") ?? ""
        let board = JSONRead.string(object, "board") ?? ""
        switch JSONRead.string(object, "class") ?? "" {
        case "conflict": return .conflict(taskId: id, hash: JSONRead.string(object, "hash") ?? "", writer: JSONRead.string(object, "writer"))
        case "quarantined": return .quarantined(taskId: id)
        case "invalid": return .invalid(field: JSONRead.string(object, "field") ?? "", message: JSONRead.string(object, "message") ?? "")
        case "busy": return .busy(board: board)
        case "timedOut": return .timedOut(seconds: 10)
        case "commandMissing", "commandNotTrusted":
            return .commandMissing(setting: "kbWriteCommand", notTrusted: (JSONRead.string(object, "message") ?? "").contains("regular file"))
        case "newerVersion": return .newerVersion(file: board)
        case "notFound", "boardNotFound": return .notFound(id: id)
        case "boardGone": return .boardGone(taskId: id, board: board)
        case "restoreWindowPassed": return .restoreWindowPassed(taskId: id, hours: 0)
        case "unreadable": return .unreadable(board: board)
        case "folderGone": return .folderGone(folder: "")
        case "boardsListUnreadable": return .boardsListUnreadable
        case let other: return .writeFailed(errorClass: JSONRead.string(object, "errorClass") ?? (other.isEmpty ? "exit\(code)" : other))
        }
    }
}
