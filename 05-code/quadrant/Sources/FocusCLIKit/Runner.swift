import ArgumentParser
import Foundation
import QuadrantCore
import QuadrantSystem

/// What one run of `focus` produced.
public struct RunResult: Sendable {
    public var exitCode: Int32
    public var stdout: String
    public var stderr: String
}

/// The seams of a run (docs/TEST-SEAMS.md): environment, stdin, terminal, adapters.
public struct RunEnvironment: @unchecked Sendable {
    public var environment: [String: String]
    public var stdoutIsTerminal: Bool
    public var stdinIsTerminal: Bool
    public var readStdin: () -> String
    public var currentDirectory: String
    public var clock: (any TimeSource)?
    public var timerFactory: ((Settings, [String: String], TimeZone) -> any TimerService)?
    public var kbWriterFactory: ((Settings, [String: String]) -> any KBWriter)?

    public init(environment: [String: String], stdoutIsTerminal: Bool = false, stdinIsTerminal: Bool = false,
                readStdin: @escaping () -> String = { "" }, currentDirectory: String = FileManager.default.currentDirectoryPath,
                clock: (any TimeSource)? = nil) {
        self.environment = environment
        self.stdoutIsTerminal = stdoutIsTerminal
        self.stdinIsTerminal = stdinIsTerminal
        self.readStdin = readStdin
        self.currentDirectory = currentDirectory
        self.clock = clock
    }
}

public enum FocusCLI {
    public static let version = "1.0.0"

    public static func run(_ argumentsIn: [String], _ env: RunEnvironment) -> RunResult {
        var arguments = argumentsIn
        // FD11: `focus help <command>` is `focus <command> --help`
        if arguments.first == "help" {
            let rest = Array(arguments.dropFirst())
            if let first = rest.first, !first.hasPrefix("-"), tree[""]?[first] == nil {
                let f = Failure.usage(T("error.usage.unknownCommand", ["command": first]), command: "")
                let printer = Printer(json: rest.contains("--json"), color: false)
                printer.failure(f)
                return finish(printer, f.exitCode)
            }
            arguments = rest.filter { $0 != "--json" } + ["--help"]
        }
        let beforeDashes = Array(arguments.prefix { $0 != "--" })
        let json = beforeDashes.contains("--json")
        // 1. help and version anywhere: exit 0 (FD1)
        if arguments.isEmpty || beforeDashes.contains("-h") || beforeDashes.contains("--help") {
            return RunResult(exitCode: 0, stdout: helpText(for: commandType(arguments)) + "\n", stderr: "")
        }
        if beforeDashes.contains("--version") {
            return RunResult(exitCode: 0, stdout: T("version.line", ["version": version]) + "\n", stderr: "")
        }
        let printer = Printer(json: json, color: false)
        let command: any ParsableCommand
        do {
            command = try Focus.parseAsRoot(arguments)
        } catch {
            let f = usageFailure(error, arguments: arguments)
            printer.failure(f)
            return finish(printer, f.exitCode)
        }
        guard let focusCommand = command as? any FocusCommand else {
            return RunResult(exitCode: 0, stdout: helpText(for: Focus.self) + "\n", stderr: "")
        }
        let g = focusCommand.global
        printer.json = g.json
        printer.color = env.stdoutIsTerminal && env.environment["NO_COLOR"] == nil && !g.noColor && !g.json
        let session = Session(env: env, printer: printer, global: g, path: type(of: focusCommand).path)
        let code = session.execute(focusCommand)
        return finish(printer, code)
    }

    static func finish(_ p: Printer, _ code: Int32) -> RunResult {
        RunResult(exitCode: code, stdout: p.out.map { $0 + "\n" }.joined(), stderr: p.err.map { $0 + "\n" }.joined())
    }

    // MARK: help

    static let tree: [String: [String: any ParsableCommand.Type]] = [
        "": ["boards": Boards.self, "matrix": Matrix.self, "home": Home.self, "list": ListCmd.self, "show": Show.self,
             "add": Add.self, "edit": Edit.self, "move": Move.self, "state": StateCmd.self, "done": DoneCmd.self,
             "restore": Restore.self, "due": Due.self, "completed": Completed.self, "day": Day.self, "plan": Plan.self,
             "unplan": Unplan.self, "start": Start.self, "stop": Stop.self, "disarm": Disarm.self, "status": Status.self,
             "backend": Backend.self, "log": Log.self],
        "boards": ["show": BoardsShow.self, "hide": BoardsHide.self, "add": BoardsAdd.self, "delete": BoardsDelete.self],
        "backend": ["set": BackendSet.self],
    ]

    /// The command named by the leading words of the arguments.
    static func commandPath(_ arguments: [String]) -> [String] {
        var path: [String] = []
        for a in arguments where !a.hasPrefix("-") {
            if a == "--" { break }
            if let next = tree[path.joined(separator: " ")], next[a] != nil { path.append(a) } else { break }
        }
        return path
    }

    static func commandType(_ arguments: [String]) -> any ParsableCommand.Type {
        let path = commandPath(Array(arguments.prefix { $0 != "--" }))
        guard let last = path.last else { return Focus.self }
        return tree[path.dropLast().joined(separator: " ")]?[last] ?? Focus.self
    }

    static func helpText(for type: any ParsableCommand.Type) -> String {
        var text = Focus.helpMessage(for: type, columns: 100_000)
        text = text.replacingOccurrences(of: "Show help information.", with: T("help.option.help"))
        while text.hasSuffix("\n") { text.removeLast() }
        return text
    }

    // MARK: usage errors (one line, exit 1, COMMANDS 0)

    static func usageFailure(_ error: any Error, arguments: [String]) -> Failure {
        let path = commandPath(arguments).joined(separator: " ")
        let raw = Focus.message(for: error)
        func quoted(_ s: String) -> String? {
            guard let a = s.firstIndex(of: "'"), let b = s[s.index(after: a)...].firstIndex(of: "'") else { return nil }
            return String(s[s.index(after: a)..<b])
        }
        let detail: String
        if raw.hasPrefix("Unknown option"), let o = quoted(raw) {
            detail = T("error.usage.unknownOption", ["option": o])
        } else if raw.hasPrefix("Missing expected argument"), let a = quoted(raw) {
            detail = T("error.usage.missingArgument", ["argument": a])
        } else if raw.hasPrefix("Missing value for"), let a = quoted(raw) {
            detail = T("error.usage.missingArgument", ["argument": a])
        } else if raw.hasPrefix("Unexpected argument"), let a = quoted(raw) {
            let hasSubcommands = tree[path] != nil
            detail = hasSubcommands ? T("error.usage.unknownCommand", ["command": a]) : T("error.usage.unknownOption", ["option": a])
        } else {
            detail = raw.split(separator: "\n").first.map(String.init) ?? raw
        }
        return Failure.usage(detail, command: path)
    }
}

/// One command run: the workspace, the printer and the collected notices and effects.
final class Session {
    let env: RunEnvironment
    let p: Printer
    let global: GlobalOptions
    let path: String
    let clock: any TimeSource
    var notices: [Notice] = []
    private var workspaceStore: Workspace?
    private var engineStore: ArmEngine?

    init(env: RunEnvironment, printer: Printer, global: GlobalOptions, path: String) {
        self.env = env
        self.p = printer
        self.global = global
        self.path = path
        self.clock = env.clock ?? ClockFactory.make(environment: env.environment)
    }

    var today: LocalDate { clock.today }
    var zone: TimeZone { clock.zone }

    var ws: Workspace {
        if let w = workspaceStore { return w }
        let e = env.environment
        let w = Workspace(
            environment: e, clock: clock, source: Workspace.source(option: global.source, environment: e),
            stateRoot: StateStore.defaultRoot(environment: e),
            kbWriterFactory: { s in
                self.env.kbWriterFactory?(s, e) ?? KBCommandWriter(command: s.kbWriteCommand, timeout: s.kbWriteTimeoutSeconds, environment: e)
            },
            timerFactory: { s in
                self.env.timerFactory?(s, e, self.clock.zone)
                    ?? StintCLI(command: s.stintCommand, statusFile: StintCLI.statusFile(environment: e), zone: self.clock.zone, environment: e)
            })
        workspaceStore = w
        return w
    }

    var engine: ArmEngine {
        if let a = engineStore { return a }
        let a = ArmEngine(state: ws.state, service: ws.timer, settings: ws.settings, clock: clock, source: ws.source)
        engineStore = a
        return a
    }

    /// The day plan rules shared with the app (NAT-04).
    var planner: DayPlanner { DayPlanner(state: ws.state, engine: engine, clock: clock) }

    func usage(_ detail: String) -> Failure { Failure.usage(detail, command: path) }
    func bad(_ option: String, _ value: String, _ expected: String) -> Failure { Failure.badValue(option, value, expected: expected, command: path) }

    func execute(_ command: any FocusCommand) -> Int32 {
        var code: Int32 = 0
        do {
            code = try dispatch(command)
        } catch {
            let f = Failure.from(any: error, workspace: workspaceStore)
            flushNotices()
            p.failure(f)
            code = f.exitCode
            if f.exitCode != 1 { workspaceStore?.flushEvents() }
            return code
        }
        flushNotices()
        workspaceStore?.flushEvents()
        return code
    }

    /// Every notice once, on stderr (U54).
    func collectNotices() -> [Notice] {
        if let w = workspaceStore {
            notices = w.notices + w.state.takeNotices() + (engineStore?.notices ?? []) + notices
            w.notices = []
            if let a = engineStore { w.events += a.events }
            engineStore = nil
        }
        var seen = Set<String>()
        notices = notices.filter { seen.insert($0.kind + "|" + $0.message).inserted }
        return notices
    }

    private var flushed = false
    func flushNotices() {
        guard !flushed else { return }
        flushed = true
        for n in collectNotices() { p.notice(n) }
    }

    func dispatch(_ command: any FocusCommand) throws -> Int32 {
        switch command {
        case let c as Boards: return try boards(c)
        case let c as BoardsShow: return try boardsSetHidden(c.board, hidden: false)
        case let c as BoardsHide: return try boardsSetHidden(c.board, hidden: true)
        case let c as BoardsAdd: return try boardsAdd(c.title)
        case let c as BoardsDelete: return try boardsDelete(c.board)
        case let c as Matrix: return try matrix(c)
        case let c as Home: return try home(c)
        case let c as ListCmd: return try list(c)
        case let c as Show: return try show(c)
        case let c as Add: return try add(c)
        case let c as Edit: return try edit(c)
        case let c as Move: return try move(c)
        case let c as StateCmd: return try state(c)
        case let c as DoneCmd: return try done(c.id, expect: c.expect)
        case let c as Restore: return try restore(c.id, expect: c.expect, state: nil)
        case let c as Due: return try due(c)
        case let c as Completed: return try completed(c)
        case let c as Day: return try day(c)
        case let c as Plan: return try plan(c)
        case let c as Unplan: return try unplan(c)
        case let c as Start: return try start(c)
        case _ as Stop: return try stop()
        case let c as Disarm: return try disarm(c)
        case _ as Status: return status()
        case _ as Backend: return backendShow()
        case let c as BackendSet: return try backendSet(c)
        case let c as Log: return try log(c)
        default: return 0
        }
    }

    // MARK: shared checks

    func checkId(_ text: String, option: String = "id") throws -> String {
        let t = text.lowercased()
        guard TaskID.isValidPrefix(t) || TaskID.isValid(t) else { throw bad(option, text, "id") }
        return t
    }

    func parseWithin(_ text: String?) throws -> Horizon {
        guard let text else { return Horizon(days: nil) }
        guard let h = Horizon(text: text) else { throw bad("--within", text, "within") }
        return h
    }

    func parseDate(_ text: String?, option: String) throws -> LocalDate? {
        guard let text else { return nil }
        guard let d = InputGrammar.date(text, today: today) else { throw bad(option, text, "date") }
        return d
    }

    func parseDuration(_ text: String?, option: String) throws -> Int? {
        guard let text else { return nil }
        guard let d = InputGrammar.duration(text) else { throw bad(option, text, "duration") }
        return d
    }

    func readDescription(_ value: String?) throws -> [String]? {
        guard let value else { return nil }
        var text = value
        if value == "-" {
            if env.stdinIsTerminal { throw usage(T("error.usage.stdinTerminal")) }
            text = env.readStdin()
        }
        text = text.replacingOccurrences(of: "\r\n", with: "\n")
        while text.hasSuffix("\n") { text.removeLast() }
        return text.isEmpty ? [] : text.components(separatedBy: "\n")
    }

    func boardJSON(_ b: Board) -> JSONValue {
        .object([("id", .string(b.id)), ("title", .string(b.title)), ("hidden", .bool(ws.isHidden(b))),
                 ("health", .string(ws.content(of: b).health.rawValue))])
    }

    func boardTitle(_ id: String) -> String {
        (try? ws.boards())?.first { $0.id == id }?.title ?? id
    }

    func effectsJSON(_ effects: [Effect]) -> JSONValue { .array(effects.map(\.json)) }
    func noticesJSON() -> JSONValue { .array(collectNotices().map(\.json)) }

    // MARK: boards

    func boards(_ c: Boards) throws -> Int32 {
        let (kind, _) = try ws.backend()
        let all = try ws.boards()
        if p.json {
            p.document(.object([("schema", .int(1)), ("backend", .string(kind.rawValue)), ("boards", .array(all.map(boardJSON)))]))
        } else {
            for b in all {
                var parts = [b.title]
                if ws.isHidden(b) { parts.append(T("label.hidden")) }
                let h = ws.content(of: b).health
                if h != .ok { parts.append(p.red(Render.healthWord(h))) }
                p.line(parts.joined(separator: "  "))
            }
        }
        return 0
    }

    func boardsSetHidden(_ name: String, hidden: Bool) throws -> Int32 {
        let (kind, _) = try ws.backend()
        let board = try ws.resolveBoard(name)
        var effects: [Effect] = []
        let already = ws.isHidden(board) == hidden
        if !already {
            let change = try planner.setHidden(hidden, board: board.id, kind: kind)
            ws.reloadSettings()
            ws.events.append(LogEvent(event: hidden ? "boardHidden" : "boardShown", source: ws.source, boardId: board.id))
            effects = leftTheDay(change.left, change.removal, reason: "boardHidden")
        }
        if p.json {
            p.document(.object([("schema", .int(1)), ("board", boardJSON(board)), ("effects", effectsJSON(effects)), ("notices", noticesJSON())]))
        } else if already {
            p.line(T("done.boardAlready", ["board": board.title, "state": hidden ? "hidden" : "shown"]))
        } else {
            p.line(T(hidden ? "done.boardHidden" : "done.boardShown", ["board": board.title]))
            effects.forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    func boardsAdd(_ typed: String) throws -> Int32 {
        let (kind, folder) = try ws.backend()
        let title = BoardAdmin.clean(typed)
        func refused(_ problem: BoardAdmin.TitleProblem) -> StoreError {
            .invalid(field: "title", message: T(problem == .taken ? "error.invalid.boardTaken" : "error.invalid.boardTitle",
                                                ["title": title, "max": String(BoardAdmin.titleLimit)]))
        }
        if let problem = BoardAdmin.problem(title, boards: try ws.boards(), kind: kind) { throw refused(problem) }
        let added: Board
        do {
            guard let b = try ws.changeBoards(.addBoard, board: BoardAdmin.planned(title, in: folder)) else { throw StoreError.writeFailed(errorClass: "boardNotListed") }
            added = b
        } catch StoreError.invalid(let field, let reason) {
            throw field == "op" ? StoreError.invalid(field: field, message: T("error.invalid.boardOp")) : refused(reason == "taken" ? .taken : .notValid)
        }
        if p.json {
            p.document(.object([("schema", .int(1)), ("board", boardJSON(added)), ("effects", .array([])), ("notices", noticesJSON())]))
        } else {
            p.line(T("done.boardAdded", ["board": added.title]))
        }
        return 0
    }

    func boardsDelete(_ name: String) throws -> Int32 {
        let (kind, _) = try ws.backend()
        let board = try ws.resolveBoard(name)
        func open(_ n: Int) -> StoreError {
            .invalid(field: "openTasks", message: T(n == 1 ? "error.invalid.boardOpen.one" : "error.invalid.boardOpen.other", ["board": board.title, "count": String(n)]))
        }
        let keeps = StoreError.invalid(field: "board", message: T("error.invalid.boardKeeps", ["board": board.title]))
        let count = BoardAdmin.openCount(try ws.requireReadable(board))
        if count > 0 { throw open(count) }
        if try ws.boards().count == 1 { throw StoreError.invalid(field: "board", message: T("error.invalid.boardLast", ["board": board.title])) }
        do {
            _ = try ws.changeBoards(.deleteBoard, board: board)
        } catch StoreError.invalid(let field, let reason) {
            if field == "openTasks" { throw open(Int(reason) ?? 1) }
            throw field == "op" ? StoreError.invalid(field: field, message: T("error.invalid.boardOp")) : keeps
        }
        // the board is gone, whatever happens to what is left of it in the state folder
        notices += (try? planner.forget(board: board.id, kind: kind))?.notices ?? []
        ws.reloadSettings()
        if p.json {
            p.document(.object([("schema", .int(1)), ("board", .object([("id", .string(board.id)), ("title", .string(board.title))])),
                                ("effects", .array([])), ("notices", noticesJSON())]))
        } else {
            p.line(T("done.boardDeleted", ["board": board.title]))
        }
        return 0
    }

    /// Entries that left the day (FOC-R85), with the notice `entriesLeftDay`.
    func leftTheDay(_ n: Int, _ removal: ArmEngine.Removal, reason: String) -> [Effect] {
        guard n > 0 else { return [] }
        notices += removal.notices
        let r = T("notice.reason.\(reason)")
        let message = n == 1 ? T("notice.entriesLeftDay.one", ["reason": r]) : T("notice.entriesLeftDay.other", ["count": String(n), "reason": r])
        notices.append(Notice(kind: "entriesLeftDay", message: message))
        return removal.effects
    }

    // MARK: matrix, home, list, show

    func taskLines(_ tasks: [TaskItem], indent: String = "", board: Bool = false, quadrants: [Quadrant]? = nil, showDone: Bool = false) {
        for t in tasks {
            p.line(indent + Render.taskLine(t, p: p, today: today, zone: zone, board: board ? boardTitle(t.boardId) : nil,
                                            quadrants: quadrants, showDone: showDone))
        }
    }

    func matrix(_ c: Matrix) throws -> Int32 {
        let horizon = try parseWithin(c.within)
        _ = try ws.backend()
        let board: Board
        if let name = c.board {
            board = try ws.resolveBoard(name)
        } else {
            guard let first = try ws.shownBoards().first else { throw StoreError.noShownBoard }
            board = first
        }
        _ = try ws.allBoardTasks()
        let content = try ws.requireReadable(board)
        let tasks = content.tasks.filter { $0.state != .done }
        let quadrants = ws.settings.quadrants
        let view = MatrixView.build(tasks: tasks, quadrants: quadrants, horizon: horizon, today: today)
        if p.json {
            p.document(.object([
                ("schema", .int(1)), ("board", boardJSON(board)),
                ("quadrants", .array(view.quadrants.map { q in
                    .object([("key", .string(q.quadrant.key)), ("label", .string(q.quadrant.label)), ("tasks", .array(q.tasks.map { $0.json() }))])
                })),
                ("unsorted", .array(view.unsorted.map { $0.json() })), ("hiddenCount", .int(view.hiddenCount)),
            ]))
            return 0
        }
        p.line(board.title)
        for q in view.quadrants {
            p.line("")
            p.line(p.bold(q.quadrant.label))
            if q.tasks.isEmpty { p.line("  " + T("label.noTasks")) } else { taskLines(q.tasks, indent: "  ") }
        }
        p.line("")
        p.line(p.bold(T("label.unsorted")))
        if view.unsorted.isEmpty { p.line("  " + T("label.noTasks")) } else { taskLines(view.unsorted, indent: "  ") }
        if let h = Render.hiddenLine(view.hiddenCount) { p.line(""); p.line(h) }
        return 0
    }

    func home(_ c: Home) throws -> Int32 {
        let horizon = try parseWithin(c.within)
        _ = try ws.backend()
        _ = try ws.allBoardTasks()
        let shown = try ws.shownBoards()
        var lists: [[TaskItem]] = []
        for b in shown { lists.append(try ws.requireReadable(b).tasks.filter { $0.state != .done }) }
        let view = MatrixView.home(boards: lists, quadrants: ws.settings.quadrants, horizon: horizon, today: today)
        if p.json {
            p.document(.object([
                ("schema", .int(1)),
                ("quadrants", .array(view.quadrants.map { q in
                    .object([("key", .string(q.quadrant.key)), ("label", .string(q.quadrant.label)), ("tasks", .array(q.tasks.map { $0.json() }))])
                })),
                ("hiddenCount", .int(view.hiddenCount)),
            ]))
            return 0
        }
        for (n, q) in view.quadrants.enumerated() {
            if n > 0 { p.line("") }
            p.line(p.bold(q.quadrant.label))
            if q.tasks.isEmpty { p.line("  " + T("label.noTasks")) } else { taskLines(q.tasks, indent: "  ", board: true) }
        }
        if let h = Render.hiddenLine(view.hiddenCount) { p.line(""); p.line(h) }
        return 0
    }

    func list(_ c: ListCmd) throws -> Int32 {
        let horizon = try parseWithin(c.within)
        var state: TaskState?
        if let s = c.state {
            guard let st = TaskState(input: s) else { throw bad("--state", s, "state") }
            state = st
        }
        let dueBefore = try parseDate(c.dueBefore, option: "--due-before")
        var limit: Int?
        if let l = c.limit {
            guard let n = Int(l), n >= 1 else { throw usage(T("error.usage.badValue", ["option": "--limit", "value": l, "expected": "use a whole number from 1"])) }
            limit = n
        }
        var quadrant: String?? = .none
        if let q = c.quadrant { quadrant = q.lowercased() == "none" ? .some(nil) : .some(TaskValidation.quadrantKey(q)) }
        _ = try ws.backend()
        _ = try ws.allBoardTasks()
        var boards = try ws.boards()
        if let name = c.board { boards = [try ws.resolveBoard(name)] }
        var tasks: [TaskItem] = []
        for b in boards { tasks += try ws.requireReadable(b).tasks }
        let quadrants = ws.settings.quadrants
        let result = ListFilter(quadrant: quadrant, state: state, dueBefore: dueBefore, horizon: horizon, limit: limit)
            .apply(tasks, quadrants: quadrants, today: today)
        if p.json {
            p.document(.object([("schema", .int(1)), ("tasks", .array(result.tasks.map { $0.json() })), ("hiddenCount", .int(result.hiddenCount)),
                                ("truncated", .bool(result.truncated)), ("total", .int(result.total))]))
            return 0
        }
        taskLines(result.tasks, board: true, quadrants: quadrants)
        if result.truncated { p.line(T("list.moreLine", ["count": String(result.total - result.tasks.count)])) }
        if let h = Render.hiddenLine(result.hiddenCount) { p.line(h) }
        return 0
    }

    func show(_ c: Show) throws -> Int32 {
        let id = try checkId(c.id)
        _ = try ws.backend()
        let task = try ws.locate(id).task
        if p.json {
            p.document(.object([("schema", .int(1)), ("task", task.json())]))
            return 0
        }
        let quadrants = ws.settings.quadrants
        let none = T("label.none")
        let names = ["id", "board", "quadrant", "state", "due", "duration", "added", "completed", "hash", "description", "subtasks", "links", "notes"]
        let width = names.map { T("show.field.\($0)").count }.max()! + 2
        func field(_ key: String, _ value: String) {
            let name = T("show.field.\(key)")
            p.line(name + String(repeating: " ", count: width - name.count) + value)
        }
        p.line(task.title)
        field("id", task.id ?? none)
        field("board", boardTitle(task.boardId))
        if let key = task.quadrantKey, let q = quadrants.first(where: { $0.key == key }) {
            field("quadrant", "\(q.label) (\(key))")
        } else {
            field("quadrant", task.quadrantKey ?? none)
        }
        field("state", task.state.rawValue)
        field("due", task.due?.description ?? none)
        field("duration", task.durationMinutes.map { T("label.duration", ["minutes": String($0)]) } ?? none)
        field("added", task.added?.description ?? none)
        field("completed", task.completedAt.map { c in
            "\(TimeMath.localDate(c.date, in: zone)) \(TimeMath.hhmm(TimeMath.minuteOfDay(c.date, in: zone)))"
        } ?? none)
        field("hash", task.hash)
        if !task.description.isEmpty {
            p.line(T("show.field.description"))
            task.description.forEach { p.line("  " + $0) }
        }
        if !task.subtasks.isEmpty {
            p.line(T("show.field.subtasks"))
            for (n, s) in task.subtasks.enumerated() { p.line("  \(n + 1)  \(s.done ? "[x]" : "[ ]")  \(s.text)") }
        }
        if !task.links.isEmpty { p.line(T("show.field.links")); task.links.forEach { p.line("  " + $0) } }
        if !task.notes.isEmpty { p.line(T("show.field.notes")); task.notes.forEach { p.line("  " + $0) } }
        return 0
    }

    // MARK: writes

    func printWrite(_ result: WriteResult, main: String, effects: [Effect] = []) {
        if result.gate == .changed, let id = result.task?.id {
            notices.append(Notice(kind: "gateChanged", taskId: id, message: T("notice.gateChanged", ["id": id])))
        }
        if p.json {
            // `unchanged` only when it is true: every other answer keeps its shape
            p.document(.object([("schema", .int(1)), ("task", result.task.map { $0.json() } ?? .null), ("gate", .string(result.gate.rawValue)),
                                ("notices", noticesJSON()), ("effects", effectsJSON(effects))] + (result.unchanged ? [("unchanged", .bool(true))] : [])))
        } else {
            p.line(main)
            effects.forEach { p.line(Render.effectLine($0)) }
        }
    }

    func add(_ c: Add) throws -> Int32 {
        var id: String?
        if let given = c.id {
            guard TaskID.isValid(given.lowercased()) else { throw bad("--id", given, "id") }
            id = given.lowercased()
        }
        let due = try parseDate(c.due, option: "--due")
        let duration = try parseDuration(c.duration, option: "--duration")
        let description = try readDescription(c.description)
        _ = try ws.backend()
        let board: Board
        if let name = c.board {
            board = try ws.resolveBoard(name)
        } else {
            guard let first = try ws.shownBoards().first else {
                try TaskValidation.title(c.title)
                throw StoreError.noShownBoard
            }
            board = first
        }
        let quadrantKey = c.quadrant.flatMap { $0.lowercased() == "none" ? nil : TaskValidation.quadrantKey($0) }
        let candidate = TaskItem(id: id, title: c.title, description: description ?? [], due: due, durationMinutes: duration,
                                 quadrantKey: quadrantKey, state: .open, added: today, notes: c.note, links: c.link,
                                 subtasks: c.subtask.map { Subtask(text: $0, done: false) }, boardId: board.id, hash: "")
        try TaskValidation.task(candidate, quadrants: ws.settings.quadrants)
        let readable = try ws.requireReadable(board)
        if readable.readOnly { throw StoreError.newerVersion(file: board.file.lastPathComponent) }
        if let id, let existing = readable.tasks.first(where: { $0.id == id }) ?? ws.doneTasks(of: board).first(where: { $0.id == id }) {
            printWrite(WriteResult(task: existing, unchanged: true), main: T("done.addedExisting", ["id": id, "board": board.title]))
            return 0
        }
        let newId = id ?? TaskID.makeBlockId() // operator patch CR-02 step 2
        var fields = candidate.fieldsObject()
        fields["added"] = today.description
        fields["completedAt"] = NSNull()
        let result = try ws.write(WriteRequest(op: .add, board: board.id, id: newId, fields: fields, source: ws.source), board: board)
        let shownId = result.task?.id ?? newId
        let main = result.unchanged ? T("done.addedExisting", ["id": shownId, "board": board.title])
            : T("done.added", ["id": shownId, "board": board.title, "title": result.task?.title ?? c.title])
        printWrite(result, main: main)
        return 0
    }

    func edit(_ c: Edit) throws -> Int32 {
        let id = try checkId(c.id)
        let pairs: [(Bool, Bool, String, String)] = [
            (c.due != nil, c.clearDue, "--due", "--clear-due"), (c.duration != nil, c.clearDuration, "--duration", "--clear-duration"),
            (!c.addNote.isEmpty, c.clearNotes, "--add-note", "--clear-notes"), (!c.addLink.isEmpty, c.clearLinks, "--add-link", "--clear-links"),
            (!c.addSubtask.isEmpty || !c.tickSubtask.isEmpty || !c.untickSubtask.isEmpty, c.clearSubtasks, "--add-subtask", "--clear-subtasks"),
        ]
        for (a, b, x, y) in pairs where a && b { throw usage("\(x) and \(y) cannot be given together.") }
        let due = try parseDate(c.due, option: "--due")
        let duration = try parseDuration(c.duration, option: "--duration")
        var ticks: [(Int, Bool)] = []
        for (list, value) in [(c.tickSubtask, true), (c.untickSubtask, false)] {
            for s in list {
                guard let n = Int(s), n >= 1 else { throw usage(T("error.usage.badValue", ["option": value ? "--tick-subtask" : "--untick-subtask", "value": s, "expected": "use a subtask number from 1"])) }
                ticks.append((n, value))
            }
        }
        let description = try readDescription(c.description)
        let anyChange = c.title != nil || description != nil || c.due != nil || c.clearDue || c.duration != nil || c.clearDuration
            || !c.addNote.isEmpty || c.clearNotes || !c.addLink.isEmpty || c.clearLinks || !c.addSubtask.isEmpty || !ticks.isEmpty || c.clearSubtasks
            || c.setNotes != nil || c.setLinks != nil || c.setSubtasks != nil
        guard anyChange else { throw usage(T("error.usage.noChange")) }
        _ = try ws.backend()
        let located = try ws.locate(id, includeDone: false)
        var task = located.task
        guard let taskId = task.id else { throw StoreError.notFound(id: id) }
        if let t = c.title { task.title = t }
        if let d = description { task.description = d }
        if let d = due { task.due = d }
        if c.clearDue { task.due = nil }
        if let d = duration { task.durationMinutes = d }
        if c.clearDuration { task.durationMinutes = nil }
        // W1: an added text that already is the last entry of its list counts as applied (5.1)
        func additive<T>(_ list: [T], _ added: [T], same: (T, T) -> Bool) -> [T] {
            guard !added.isEmpty, list.count >= added.count, zip(list.suffix(added.count), added).allSatisfy(same) else { return list + added }
            return list
        }
        if c.clearNotes { task.notes = [] }
        task.notes = additive(task.notes, c.addNote, same: ==)
        if c.clearLinks { task.links = [] }
        task.links = additive(task.links, c.addLink, same: ==)
        if c.clearSubtasks { task.subtasks = [] }
        task.subtasks = additive(task.subtasks, c.addSubtask.map { Subtask(text: $0, done: false) }, same: { $0.text == $1.text })
        for (n, value) in ticks {
            guard n <= task.subtasks.count else {
                throw StoreError.invalid(field: "subtasks", message: T("error.invalid.subtasks", ["id": taskId, "number": String(n), "count": String(task.subtasks.count)]))
            }
            task.subtasks[n - 1].done = value
        }
        try applyWholeLists(c, to: &task)
        try TaskValidation.task(task, quadrants: ws.settings.quadrants + (task.quadrantKey.map { [Quadrant(key: $0, label: $0, onHome: false)] } ?? []))
        var fields: [String: Any] = [:]
        let all = task.fieldsObject()
        if c.title != nil { fields["title"] = all["title"] }
        if description != nil { fields["description"] = all["description"] }
        if c.due != nil || c.clearDue { fields["due"] = all["due"] }
        if c.duration != nil || c.clearDuration { fields["durationMinutes"] = all["durationMinutes"] }
        if c.clearNotes || !c.addNote.isEmpty || c.setNotes != nil { fields["notes"] = all["notes"] }
        if c.clearLinks || !c.addLink.isEmpty || c.setLinks != nil { fields["links"] = all["links"] }
        if c.clearSubtasks || !c.addSubtask.isEmpty || !ticks.isEmpty || c.setSubtasks != nil { fields["subtasks"] = all["subtasks"] }
        let result = try ws.write(WriteRequest(op: .update, board: located.board.id, id: taskId, expect: c.expect ?? located.task.hash, fields: fields, source: ws.source),
                                  board: located.board)
        if !result.unchanged, c.title != nil { updateEntryTitles(taskId, title: result.task?.title ?? task.title) }
        printWrite(result, main: result.unchanged ? T("done.unchanged", ["id": taskId]) : T("done.edited", ["id": taskId, "title": result.task?.title ?? task.title]))
        return 0
    }

    /// The app edits or removes one note, link or subtask by sending the whole list as JSON (US-09 AC24,
    /// AC25). The options are hidden: they are the app's side of I5, not part of the CLI contract.
    func applyWholeLists(_ c: Edit, to task: inout TaskItem) throws {
        if let text = c.setNotes {
            guard let list = JSONRead.any(Data(text.utf8)) as? [String] else { throw usage("--set-notes needs a JSON list of texts.") }
            task.notes = list
        }
        if let text = c.setLinks {
            guard let list = JSONRead.any(Data(text.utf8)) as? [String] else { throw usage("--set-links needs a JSON list of texts.") }
            task.links = list
        }
        if let text = c.setSubtasks {
            guard let list = JSONRead.any(Data(text.utf8)) as? [[String: Any]] else { throw usage("--set-subtasks needs a JSON list of objects.") }
            task.subtasks = list.map { Subtask(text: JSONRead.string($0, "text") ?? "", done: JSONRead.bool($0, "done") ?? false) }
        }
    }

    func updateEntryTitles(_ taskId: String, title: String) {
        planner.updateTitles(taskId: taskId, title: title)
    }

    func move(_ c: Move) throws -> Int32 {
        let id = try checkId(c.id)
        guard (c.quadrant != nil) != (c.board != nil) else {
            throw usage(c.quadrant == nil ? T("error.usage.missingArgument", ["argument": "--quadrant or --board"]) : "--quadrant and --board cannot be given together.")
        }
        _ = try ws.backend()
        let located = try ws.locate(id, includeDone: false)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        if let q = c.quadrant {
            let key: String? = q.lowercased() == "none" ? nil : TaskValidation.quadrantKey(q)
            let quadrants = ws.settings.quadrants
            if let key, !quadrants.contains(where: { $0.key == key }) {
                throw StoreError.invalid(field: "quadrant", message: T("error.invalid.quadrant", ["key": key, "keys": quadrants.map(\.key).joined(separator: ", ")]))
            }
            let result = try ws.write(WriteRequest(op: .update, board: located.board.id, id: taskId, expect: c.expect ?? located.task.hash,
                                                   fields: ["quadrant": key as Any? ?? NSNull()], source: ws.source), board: located.board)
            let main = result.unchanged ? T("done.unchanged", ["id": taskId])
                : key == nil ? T("done.movedUnsorted", ["id": taskId])
                : T("done.movedQuadrant", ["id": taskId, "quadrant": Render.quadrantLabel(key, quadrants: quadrants)])
            printWrite(result, main: main)
            return 0
        }
        let target = try ws.resolveBoard(c.board!)
        let fromId = located.board.id
        let journaled = target.id != fromId
        if journaled { try writeJournal(taskId, from: fromId, to: target.id, op: "move") }
        let result = try ws.write(WriteRequest(op: .move, board: located.board.id, toBoard: target.id, id: taskId, expect: c.expect ?? located.task.hash, source: ws.source),
                                  board: located.board)
        if journaled {
            try undoIfEditedOutside(read: located.task, result: result, undo: WriteRequest(op: .move, board: target.id, toBoard: fromId, id: taskId, source: ws.source),
                                    board: target) { self.removeJournal(taskId, to: target.id) }
        }
        if journaled { removeJournal(taskId, to: target.id) }
        var effects: [Effect] = []
        if !result.unchanged && target.id != located.board.id {
            let entries = ws.state.readDay().entries.filter { $0.taskId == taskId && $0.kind == .task && !$0.done }
            if ws.isHidden(target) {
                let removal = try engine.takeOff(entries)
                notices += removal.notices
                effects = removal.effects
            }
            try ws.state.updateDay(wait: ws.settings.stateLockWaitSeconds) { plan in
                for i in plan.entries.indices where plan.entries[i].taskId == taskId { plan.entries[i].boardId = target.id }
            }
        }
        printWrite(result, main: result.unchanged ? T("done.unchanged", ["id": taskId]) : T("done.movedBoard", ["id": taskId, "board": target.title]), effects: effects)
        return 0
    }

    /// FD18: the KB write command reports success, but the task it stored is not the task this command
    /// read (another program edited it before or between the command's writes) and the KB gate did not
    /// change it. The write is undone with the stored, edited task kept, and the command is a conflict:
    /// nothing is lost and the user runs it again.
    func undoIfEditedOutside(read: TaskItem, result: WriteResult, undo: WriteRequest, board: Board, onUndone: () -> Void = {}) throws {
        guard !result.unchanged, result.gate != .changed, var stored = result.task, let taskId = read.id else { return }
        stored.state = read.state
        stored.completedAt = read.completedAt
        stored.id = read.id
        guard !stored.sameContent(as: read) else { return }
        var hash = result.task?.hash ?? ""
        do {
            let undone = try ws.write(undo, board: board)
            if let h = undone.task?.hash { hash = h }
            onUndone()
        } catch {
            notices.append(Notice(kind: "undoFailed", taskId: taskId,
                                  message: "\(taskId) was changed by another program during this command, and undoing the change failed (\(Workspace.errorClass(error))). Check it with: focus show \(taskId)"))
        }
        throw StoreError.conflict(taskId: taskId, hash: hash, writer: nil)
    }

    /// The move journal entry, written before a move or restore call (AD-06).
    func writeJournal(_ taskId: String, from: String, to: String, op: String) throws {
        let now = clock.now
        try ws.state.updateDay(wait: ws.settings.stateLockWaitSeconds) { plan in
            plan.moveJournal.append(MoveJournalEntry(taskId: taskId, fromBoard: from, toBoard: to, op: op, at: now))
            if plan.moveJournal.count > 200 { plan.moveJournal.removeFirst(plan.moveJournal.count - 200) }
        }
    }

    /// Removed after the call succeeded (best effort: a left entry only guides the duplicate repair).
    func removeJournal(_ taskId: String, to: String) {
        _ = try? ws.state.updateDay(wait: ws.settings.stateLockWaitSeconds) { plan in
            plan.moveJournal.removeAll { $0.taskId == taskId && $0.toBoard == to }
        }
    }

    func state(_ c: StateCmd) throws -> Int32 {
        let id = try checkId(c.id)
        guard let st = TaskState(input: c.state) else { throw bad("state", c.state, "state") }
        if st == .done { return try done(c.id, expect: c.expect) }
        _ = try ws.backend()
        let located = try ws.locate(id)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        if located.task.state == .done { return try restore(c.id, expect: c.expect, state: st) }
        let result = try ws.write(WriteRequest(op: .setState, board: located.board.id, id: taskId, expect: c.expect ?? located.task.hash,
                                               fields: ["state": st.rawValue], source: ws.source), board: located.board)
        printWrite(result, main: result.unchanged ? T("done.unchanged", ["id": taskId]) : T("done.state", ["id": taskId, "state": st.rawValue]))
        return 0
    }

    func done(_ idText: String, expect: String?) throws -> Int32 {
        let id = try checkId(idText)
        _ = try ws.backend()
        let located = try ws.locate(id)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        if located.task.state == .done {
            // FD13: a copy still open on the board goes now; the done copy stays as it is
            try ws.repairDouble(taskId, board: located.board)
            let c = located.task.completedAt
            let time = c.map { "\(TimeMath.localDate($0.date, in: zone)) \(TimeMath.hhmm(TimeMath.minuteOfDay($0.date, in: zone)))" } ?? ""
            // the repeat changes no board, but its timer still stops and its entries are marked done (FOC-R85, FOC-R40)
            let entries = ws.state.readDay().entries.filter { $0.taskId == taskId && $0.kind == .task && !$0.done }
            var removal = try engine.takeOff(entries, completedTitle: located.task.title) { message in
                T("notice.stintRequestFailed", ["id": taskId, "stintMessage": message])
            }
            if !removal.effects.contains(where: { $0.kind == .timerStopped }), removal.notices.isEmpty {
                let extra = engine.stopTimerOfTask(taskId, date: today)
                removal.effects += extra.effects; removal.notices += extra.notices
            }
            notices += removal.notices
            printWrite(WriteResult(task: located.task, unchanged: true), main: T("done.alreadyCompleted", ["id": taskId, "time": time]), effects: removal.effects)
            return 0
        }
        // FD16: a done file that exists but cannot be read is never replaced
        _ = try ws.requireReadableDone(located.board)
        // FD18: the hash as read is the base, so an outside edit before the write is a conflict, not lost
        let result = try ws.write(WriteRequest(op: .complete, board: located.board.id, id: taskId, expect: expect ?? located.task.hash, source: ws.source), board: located.board)
        try undoIfEditedOutside(read: located.task, result: result, undo: WriteRequest(op: .restore, board: located.board.id, id: taskId,
                                                                                      fields: ["state": located.task.state.rawValue], source: ws.source), board: located.board)
        let entries = ws.state.readDay().entries.filter { $0.taskId == taskId && $0.kind == .task && !$0.done }
        let title = result.task?.title ?? located.task.title
        var removal = try engine.takeOff(entries, completedTitle: title) { message in
            T("notice.stintRequestFailed", ["id": taskId, "stintMessage": message])
        }
        if !removal.effects.contains(where: { $0.kind == .timerStopped }), removal.notices.isEmpty {
            let extra = engine.stopTimerOfTask(taskId, date: today)
            removal.effects += extra.effects; removal.notices += extra.notices
        }
        notices += removal.notices
        printWrite(result, main: T("done.completed", ["id": taskId, "title": title]), effects: removal.effects)
        return 0
    }

    func restore(_ idText: String, expect: String?, state: TaskState?) throws -> Int32 {
        let id = try checkId(idText)
        _ = try ws.backend()
        let located = try ws.locate(id)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        if located.task.state != .done {
            printWrite(WriteResult(task: located.task, unchanged: true), main: T("done.alreadyRestored", ["id": taskId, "board": located.board.title]))
            return 0
        }
        if located.boardGone { throw StoreError.boardGone(taskId: taskId, board: located.board.title) }
        let hours = ws.settings.restoreWindowHours
        if let c = located.task.completedAt, !DoneList.withinWindow(c, now: clock.now, windowHours: hours) {
            throw StoreError.restoreWindowPassed(taskId: taskId, hours: hours)
        }
        var fields: [String: Any] = [:]
        if let state { fields["state"] = state.rawValue }
        _ = try ws.requireReadableDone(located.board)
        try writeJournal(taskId, from: located.board.id, to: located.board.id, op: "restore")
        let result = try ws.write(WriteRequest(op: .restore, board: located.board.id, id: taskId, expect: expect, fields: fields, source: ws.source),
                                  board: located.board)
        removeJournal(taskId, to: located.board.id)
        let main = state == nil || result.unchanged
            ? T("done.restored", ["id": taskId, "board": located.board.title, "title": result.task?.title ?? located.task.title])
            : T("done.restored", ["id": taskId, "board": located.board.title, "title": result.task?.title ?? located.task.title])
        printWrite(result, main: main)
        return 0
    }

    func due(_ c: Due) throws -> Int32 {
        let id = try checkId(c.id)
        if c.date != nil && c.clearDue { throw usage("<date> and --clear-due cannot be given together.") }
        if c.date == nil && !c.clearDue { throw usage(T("error.usage.missingArgument", ["argument": "<date>"])) }
        let date = try parseDate(c.date, option: "date")
        _ = try ws.backend()
        let located = try ws.locate(id, includeDone: false)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        let result = try ws.write(WriteRequest(op: .update, board: located.board.id, id: taskId, expect: c.expect ?? located.task.hash,
                                               fields: ["due": date?.description as Any? ?? NSNull()], source: ws.source), board: located.board)
        let main = result.unchanged ? T("done.unchanged", ["id": taskId])
            : date.map { T("done.due", ["id": taskId, "date": $0.description]) } ?? T("done.dueCleared", ["id": taskId])
        printWrite(result, main: main)
        return 0
    }

    // MARK: completed

    func completed(_ c: Completed) throws -> Int32 {
        if c.within != nil { throw usage(T("error.usage.withinNotHere", ["command": "completed"])) }
        _ = try ws.backend()
        var tasks: [TaskItem] = []
        _ = try ws.allBoardTasks()
        for b in try ws.boards() {
            tasks += try ws.requireReadable(b).tasks.filter { $0.state == .done }
            tasks += try ws.requireReadableDone(b)
        }
        let hours = ws.settings.restoreWindowHours
        let list = DoneList.build(tasks, now: clock.now, windowHours: hours)
        if p.json {
            p.document(.object([("schema", .int(1)), ("tasks", .array(list.map { $0.json() })), ("hiddenCount", .int(0))]))
            return 0
        }
        if list.isEmpty { p.line(T("completed.empty", ["hours": String(hours)])) }
        taskLines(list, board: true, quadrants: ws.settings.quadrants, showDone: true)
        return 0
    }

    // MARK: the day

    struct CalendarView {
        var state: String // shown, off, notAllowed
        var events: [DayEvent]
    }

    func calendar(_ date: LocalDate, quiet: Bool) -> CalendarView {
        guard ws.settings.calendarInclusion else { return CalendarView(state: "off", events: []) }
        let read = CalendarReader.read(date: date, zone: zone, environment: env.environment, selected: ws.settings.calendars, names: ws.settings.calendarNames)
        if read.access == .granted { return CalendarView(state: "shown", events: read.events) }
        if !quiet {
            notices.append(Notice(kind: "calendarNotAllowed", message: T("day.calendar.notAllowed")))
            ws.events.append(LogEvent(event: "permissionRefused", source: ws.source, error: "calendar"))
        }
        return CalendarView(state: "notAllowed", events: [])
    }

    /// Tasks by id over every board (for entry titles, boards and states).
    func taskIndex() -> [String: TaskItem] {
        var index: [String: TaskItem] = [:]
        _ = try? ws.allBoardTasks()
        guard let boards = try? ws.boards() else { return index }
        for b in boards {
            for t in ws.content(of: b).tasks { if let id = t.id, index[id] == nil { index[id] = t } }
        }
        return index
    }

    func entryJSON(_ e: DayEntry, arm: ArmState, task: TaskItem?, overlaps: Bool) -> JSONValue {
        let title: String = e.done ? (e.title ?? task?.title ?? "") : (task?.title ?? e.title ?? "")
        let state: JSONValue = e.kind == .quick ? .null : .string(e.done ? TaskState.done.rawValue : (task?.state.rawValue ?? TaskState.open.rawValue))
        return .object([
            ("entryId", .string(e.entryId)), ("kind", .string(e.kind.rawValue)), ("taskId", .str(e.taskId)),
            ("board", .str(e.kind == .quick ? nil : (task?.boardId ?? e.boardId))), ("title", .string(title)),
            ("date", .string(e.date.description)), ("start", .string(TimeMath.hhmm(e.startMinute))),
            ("end", .string(TimeMath.hhmm(DayRules.shownEnd(e)))), ("arm", .string(arm.rawValue)), ("state", state), ("overlaps", .bool(overlaps)),
        ])
    }

    func overlapsOf(_ entry: DayEntry, plan: DayPlan, events: [DayEvent]) -> Bool {
        let day = plan.entries(on: entry.date)
        let flags = DayRules.overlapFlags(entries: day, events: events)
        return day.firstIndex { $0.entryId == entry.entryId }.map { flags.entries[$0] } ?? false
    }

    func day(_ c: Day) throws -> Int32 {
        if c.within != nil { throw usage(T("error.usage.withinNotHere", ["command": "day"])) }
        let date = try parseDate(c.date, option: "--date") ?? today
        _ = try ws.backend()
        var plan = planner.prunedPlan()
        let cal = calendar(date, quiet: false)
        var entries = plan.entries(on: date).sorted { $0.startMinute < $1.startMinute }
        let read: StatusRead = entries.contains { $0.arm == .running || $0.arm == .requested } ? engine.status() : .status(StintStatus(state: "idle"))
        if entries.contains(where: { $0.arm == .requested }), !engine.resolveRequested(read: read).isEmpty {
            plan = ws.state.readDay()
            entries = plan.entries(on: date).sorted { $0.startMinute < $1.startMinute }
        }
        let flags = DayRules.overlapFlags(entries: entries, events: cal.events)
        let index = entries.contains { $0.kind == .task } ? taskIndex() : [:]
        let arms = entries.map { engine.shownArm($0, read: read) }
        if p.json {
            p.document(.object([
                ("schema", .int(1)), ("date", .string(date.description)), ("calendar", .string(cal.state)),
                ("events", .array(cal.events.enumerated().map { n, e in
                    .object([("title", .string(e.title)), ("start", .str(e.allDay ? nil : e.startMinute.map(TimeMath.hhmm))),
                             ("end", .str(e.allDay ? nil : e.endMinute.map(TimeMath.hhmm))), ("allDay", .bool(e.allDay)),
                             ("overlaps", .bool(flags.events[n]))])
                })),
                ("entries", .array(entries.enumerated().map { n, e in entryJSON(e, arm: arms[n], task: e.taskId.flatMap { index[$0] }, overlaps: flags.entries[n]) })),
            ]))
            return 0
        }
        p.line(T("day.title", ["weekday": Render.weekday(date), "date": date.description]))
        var items: [(Int, Int, String)] = []
        func pad(_ k: String) -> String { k + String(repeating: " ", count: max(0, 5 - k.count)) }
        for (n, e) in cal.events.enumerated() {
            if e.allDay {
                items.append((-1, 0, "all day  \(pad(T("label.kind.event")))  \(e.title)"))
            } else {
                var parts = ["\(TimeMath.hhmm(e.startMinute ?? 0))-\(TimeMath.hhmm(e.endMinute ?? 0))", pad(T("label.kind.event")), e.title]
                if flags.events[n] { parts.append(T("label.overlaps")) }
                items.append((e.startMinute ?? 0, 0, parts.joined(separator: "  ")))
            }
        }
        for (n, e) in entries.enumerated() {
            var parts = ["\(TimeMath.hhmm(e.startMinute))-\(TimeMath.hhmm(DayRules.shownEnd(e)))"]
            if e.kind == .quick {
                parts += [pad(T("label.kind.quick")), e.title ?? ""]
            } else {
                let task = e.taskId.flatMap { index[$0] }
                let state: TaskState = e.done ? .done : (task?.state ?? .open)
                parts += [pad(T("label.kind.task")), e.taskId ?? "", Render.stateLabel(state),
                          e.done ? (e.title ?? task?.title ?? "") : (task?.title ?? e.title ?? ""),
                          boardTitle(task?.boardId ?? e.boardId ?? "")]
                let word = T("label.arm.\(arms[n].rawValue)")
                if !word.isEmpty { parts.append(word) }
            }
            if flags.entries[n] { parts.append(T("label.overlaps")) }
            items.append((e.startMinute, 1, parts.joined(separator: "  ")))
        }
        if items.isEmpty { p.line(T("day.empty")) }
        for item in items.enumerated().sorted(by: { a, b in
            (a.element.0, a.element.1, a.offset) < (b.element.0, b.element.1, b.offset)
        }) { p.line(item.element.2) }
        return 0
    }

    func plan(_ c: Plan) throws -> Int32 {
        let id = try checkId(c.id)
        var at: Int?
        if let a = c.at {
            guard let m = InputGrammar.time(a) else { throw bad("--at", a, "time") }
            at = m
        }
        let date = try parseDate(c.date, option: "--date") ?? today
        let lengthIn = try parseDuration(c.length, option: "--length")
        _ = try ws.backend()
        let located = try ws.locate(id, includeDone: false)
        guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
        let settings = ws.settings
        let minimum = settings.minimumItemMinutes
        let length = lengthIn ?? located.task.durationMinutes ?? settings.defaultBlockMinutes
        if lengthIn != nil, !(minimum...1440).contains(length) {
            throw StoreError.invalid(field: "length", message: T("error.invalid.length", ["min": String(minimum)]))
        }
        let cal = calendar(date, quiet: true)
        let change = try planner.place(taskId: taskId, boardId: located.board.id, title: located.task.title, on: date, start: at, length: length, events: cal.events)
        guard let entry = change.entry else { throw StateError.writeFailed("entryGone") }
        let effects = change.effects
        notices += change.notices
        let kept = change.notices.contains { $0.kind == DayPlanner.doneEntryKept }
        if !kept { ws.events.append(LogEvent(event: "planned", source: ws.source, taskId: taskId, boardId: located.board.id)) }
        let overlaps = overlapsOf(entry, plan: ws.state.readDay(), events: cal.events)
        if p.json {
            p.document(.object([("schema", .int(1)), ("entry", entryJSON(entry, arm: entry.arm, task: located.task, overlaps: overlaps)),
                                ("notices", noticesJSON()), ("effects", effectsJSON(effects))]))
        } else if !kept {
            p.line(T("done.planned", ["id": taskId, "date": date.description, "start": TimeMath.hhmm(entry.startMinute),
                                      "end": TimeMath.hhmm(DayRules.shownEnd(entry))]))
            effects.forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    /// The task id of an `<id>` argument: from the boards, else from the day plan (a task that left).
    func dayTaskId(_ id: String) throws -> (String, TaskItem?) {
        do {
            let located = try ws.locate(id)
            guard let taskId = located.task.id else { throw StoreError.notFound(id: id) }
            return (taskId, located.task)
        } catch StoreError.notFound(let missing) {
            let ids = Set(ws.state.readDay().entries.compactMap(\.taskId).filter { $0.hasPrefix(id) })
            if ids.count == 1 { return (ids.first!, nil) }
            throw StoreError.notFound(id: missing)
        }
    }

    func unplan(_ c: Unplan) throws -> Int32 {
        let id = try checkId(c.id)
        let date = try parseDate(c.date, option: "--date") ?? today
        _ = try ws.backend()
        let (taskId, task) = try dayTaskId(id)
        guard let entry = ws.state.readDay().entry(taskId: taskId, on: date) else {
            notices.append(Notice(kind: "notOnDay", taskId: taskId, message: T("notice.notOnDay", ["id": taskId, "date": date.description])))
            if p.json { p.document(.object([("schema", .int(1)), ("entry", .null), ("notices", noticesJSON()), ("effects", .array([]))])) }
            return 0
        }
        let removal = try engine.takeOff([entry])
        notices += removal.notices
        ws.events.append(LogEvent(event: "unplanned", source: ws.source, taskId: taskId, boardId: entry.boardId))
        var shown = entry
        shown.arm = .unarmed
        if p.json {
            p.document(.object([("schema", .int(1)), ("entry", entryJSON(shown, arm: .unarmed, task: task, overlaps: overlapsOf(entry, plan: ws.state.readDay(), events: []))),
                                ("notices", noticesJSON()), ("effects", effectsJSON(removal.effects))]))
        } else {
            p.line(T("done.unplanned", ["id": taskId, "date": date.description]))
            removal.effects.filter { $0.kind != .entryRemoved }.forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    // MARK: the timer

    func start(_ c: Start) throws -> Int32 {
        let id = try checkId(c.id)
        _ = try ws.backend()
        let (taskId, task) = try dayTaskId(id)
        guard let entry = ws.state.readDay().entry(taskId: taskId, on: today), !entry.done else { throw StoreError.notPlanned(taskId: taskId) }
        let (after, outcome) = try engine.start(entryId: entry.entryId)
        let plan = ws.state.readDay()
        let overlaps = overlapsOf(after, plan: plan, events: [])
        let (s, e) = after.interval(in: zone)
        func hm(_ d: Date) -> String { TimeMath.hhmm(TimeMath.minuteOfDay(d, in: zone)) }
        func success(_ main: String) {
            if p.json {
                p.document(.object([("schema", .int(1)), ("entry", entryJSON(after, arm: after.arm, task: task, overlaps: overlaps)),
                                    ("notices", noticesJSON()), ("effects", .array([]))]))
            } else {
                p.line(main)
            }
        }
        switch outcome {
        case .started(let slot):
            switch slot {
            case .focusAndBreak(let f, let b): success(T("done.started", ["id": taskId, "focusEnd": hm(f), "end": hm(b)]))
            case .focusOnly(let end): success(T("done.startedNoBreak", ["id": taskId, "end": hm(end)]))
            case .breakOnly(let end): success(T("done.startedBreakOnly", ["id": taskId, "end": hm(end)]))
            case .over: success(T("done.startedNoBreak", ["id": taskId, "end": hm(e)]))
            }
            return 0
        case .armed:
            success(T("done.armed", ["id": taskId, "start": hm(s), "end": hm(e)]))
            return 0
        case .alreadyRunning:
            success(T("done.alreadyRunning", ["id": taskId]))
            return 0
        case .waiting(let message):
            success(T("done.waiting", ["id": taskId]))
            throw Failure(errorClass: "stintRefused", message: T("error.stintRefused", ["stintMessage": message]), taskId: taskId, exitCode: 7)
        case .refused(let message):
            throw Failure(errorClass: "stintRefused", message: T("error.stintRefused", ["stintMessage": message]), taskId: taskId, exitCode: 7)
        case .failed(let errorClass):
            throw Failure(errorClass: "stintFailed", message: T("error.stintFailed", ["errorClass": errorClass, "id": taskId]), taskId: taskId,
                          extras: [("errorClass", .string(errorClass))], exitCode: 7)
        case .noAnswer:
            throw Failure(errorClass: "stintNoAnswer", message: T("error.stintNoAnswer", ["id": taskId]), taskId: taskId, exitCode: 7)
        case .commandMissing(let notTrusted):
            var f = Failure.from(StoreError.commandMissing(setting: "stintCommand", notTrusted: notTrusted), workspace: nil)
            f.taskId = taskId
            throw f
        case .slotOver:
            throw Failure(errorClass: "notPlanned", message: "The slot of \(taskId) today is over. Plan it again: focus plan \(taskId)", taskId: taskId, exitCode: 4)
        }
    }

    func stop() throws -> Int32 {
        _ = try ws.backend()
        let r = try engine.userStop()
        if let failure = r.failure {
            throw Failure(errorClass: "stintFailed", message: T("error.stintFailed.stop", ["errorClass": failure]),
                          extras: [("errorClass", .string(failure))], exitCode: 7)
        }
        if !r.stopped {
            notices.append(Notice(kind: "noTimer", message: T("notice.noTimer")))
            if p.json { p.document(.object([("schema", .int(1)), ("notices", noticesJSON()), ("effects", .array([]))])) }
            return 0
        }
        if p.json {
            p.document(.object([("schema", .int(1)), ("notices", noticesJSON()), ("effects", effectsJSON(r.effects))]))
        } else {
            p.line(T("done.stopped"))
            r.effects.dropFirst().forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    func disarm(_ c: Disarm) throws -> Int32 {
        let id = try checkId(c.id)
        _ = try ws.backend()
        let (taskId, task) = try dayTaskId(id)
        let plan = ws.state.readDay()
        let entry = plan.entry(taskId: taskId, on: today)
            ?? plan.entries.first { $0.taskId == taskId && [.armed, .waiting, .requested, .running].contains($0.arm) }
        guard let entry else {
            notices.append(Notice(kind: "notArmed", taskId: taskId, message: T("notice.notArmed", ["id": taskId])))
            if p.json { p.document(.object([("schema", .int(1)), ("entry", .null), ("notices", noticesJSON()), ("effects", .array([]))])) }
            return 0
        }
        let r = try engine.disarm(entryId: entry.entryId)
        if let failure = r.failure {
            throw Failure(errorClass: "stintFailed", message: T("error.stintFailed.disarm", ["errorClass": failure, "id": taskId]), taskId: taskId,
                          extras: [("errorClass", .string(failure))], exitCode: 7)
        }
        if !r.wasArmed { notices.append(Notice(kind: "notArmed", taskId: taskId, message: T("notice.notArmed", ["id": taskId]))) }
        else { ws.events.append(LogEvent(event: "disarmed", source: ws.source, taskId: taskId, boardId: entry.boardId)) }
        let overlaps = overlapsOf(r.entry, plan: ws.state.readDay(), events: [])
        if p.json {
            p.document(.object([("schema", .int(1)), ("entry", entryJSON(r.entry, arm: r.entry.arm, task: task, overlaps: overlaps)),
                                ("notices", noticesJSON()), ("effects", effectsJSON(r.effects))]))
        } else if r.wasArmed {
            p.line(T("done.disarmed", ["id": taskId]))
            r.effects.forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    // MARK: status, backend, log

    func status() -> Int32 {
        let settings = ws.settings
        engine.retryPendingStop() // a failed stop is retried once at the next status read (2-V9)
        let read = engine.status()
        engine.resolveRequested(read: read)
        let plan = ws.state.readDay()
        var timer: [(String, JSONValue)] = []
        var line: String
        func val(_ s: String?) -> JSONValue { s.map { .string($0) } ?? .null }
        switch read {
        case .notInstalled:
            timer = [("state", .string("notInstalled"))]
            line = T("status.timer.notInstalled")
        case .unreadable:
            timer = [("state", .string("unreadable"))]
            line = T("status.timer.unreadable")
        case .status(let s):
            let activity = s.activity(now: clock.now, stintProcessRuns: ws.timer.stintProcessRuns())
            if activity != .active {
                timer = [("state", .string("idle"))]
                line = T("status.timer.idle")
                if let e = s.lastError { timer.append(("lastError", .string(e))) }
            } else {
                let remaining = s.ends.map { max(0, Int($0.timeIntervalSince(clock.now).rounded())) } ?? s.remaining ?? 0
                let owner = TimerOwnership.owner(in: plan.entries, status: s)
                let state = s.state == "running" ? "running" : "paused"
                timer = [("state", .string(state)), ("phase", val(s.phase)),
                         ("ends", val(s.ends.map { TimeMath.iso($0, offsetSeconds: s.endsOffset ?? zone.secondsFromGMT(for: $0)) })),
                         ("remaining", .int(remaining)), ("ref", val(s.ref)), ("from", val(s.from)),
                         ("taskId", val(owner?.taskId)), ("title", val(owner.map { $0.title ?? s.task ?? "" })), ("lastError", val(s.lastError))]
                let minutes = String(Int((Double(remaining) / 60).rounded(.up)))
                if state == "paused" {
                    line = T("status.timer.paused", ["from": s.from ?? "another app", "minutes": minutes])
                } else {
                    let task = owner.map { T("status.timer.task", ["title": $0.title ?? s.task ?? "", "id": $0.taskId ?? ""]) } ?? ""
                    let ends = s.ends.map { TimeMath.hhmm(TimeMath.minuteOfDay($0, in: zone)) } ?? ""
                    line = T(s.phase == "break" ? "status.timer.break" : "status.timer.focus", ["minutes": minutes, "ends": ends, "task": task])
                }
            }
        }
        let keys = ["state", "phase", "ends", "remaining", "ref", "from", "taskId", "title", "lastError"]
        let timerJSON = JSONValue.object(keys.map { k in (k, timer.first { $0.0 == k }?.1 ?? .null) })
        let log = EventLog(stateRoot: ws.state.root)
        let recent = log.read(limit: 2000)
        let events = Array(recent.prefix(5))
        let appEvent = recent.first { ["started", "quit", "watcherFellBackToPolling"].contains($0.event) }
        let watching: String
        switch appEvent?.event {
        case "started": watching = "watching"
        case "watcherFellBackToPolling": watching = "polling"
        default: watching = "appNotRunning"
        }
        let appVersion = recent.first { $0.event == "started" }?.version
        if p.json {
            p.document(.object([
                ("schema", .int(1)), ("timer", timerJSON), ("backend", val(settings.backend?.rawValue)), ("folder", val(settings.folder)),
                ("watching", .string(watching)), ("events", .array(events.map { $0.json(zone: zone) })),
                ("failedLogAppends", .int(plan.failedLogAppends)),
                ("versions", .object([("app", val(appVersion)), ("cli", .string(FocusCLI.version))])),
            ]))
            return 0
        }
        p.line(line)
        if let b = settings.backend, let f = settings.folder {
            p.line(T("status.backend", ["backend": b.rawValue, "folder": f]))
        } else {
            p.line(T("status.backend.none"))
        }
        p.line(T("status.watching.\(watching)", ["seconds": String(settings.pollIntervalSeconds)]))
        p.line(T("status.events"))
        for e in events {
            let time = e.t.map { TimeMath.hhmm(TimeMath.minuteOfDay($0, in: zone)) } ?? "--:--"
            let part = e.taskId ?? e.boardId ?? (e.event == "started" ? e.version : nil)
            p.line("  " + ([time, e.event, e.source ?? ""] + (part.map { [$0] } ?? [])).joined(separator: "  "))
        }
        p.line(T("status.failedLogAppends", ["count": String(plan.failedLogAppends)]))
        p.line(T("status.versions", ["app": appVersion ?? T("status.version.unknown"), "cli": FocusCLI.version]))
        return 0
    }

    func backendShow() -> Int32 {
        let s = ws.settings
        if p.json {
            p.document(.object([("schema", .int(1)), ("backend", .str(s.backend?.rawValue)), ("folder", .str(s.backend == nil ? nil : s.folder))]))
        } else if let b = s.backend, let f = s.folder {
            p.line(T("backend.line", ["backend": b.rawValue, "folder": f]))
        } else {
            p.line(T("backend.none"))
        }
        return 0
    }

    func absolute(_ path: String) -> String {
        var p = path
        if p == "~" || p.hasPrefix("~/") { p = NSHomeDirectory() + p.dropFirst() }
        if !p.hasPrefix("/") { p = (env.currentDirectory as NSString).appendingPathComponent(p) }
        var standard = (p as NSString).standardizingPath
        while standard.count > 1 && standard.hasSuffix("/") { standard.removeLast() }
        return standard
    }

    func backendSet(_ c: BackendSet) throws -> Int32 {
        guard let kind = BackendKind(rawValue: c.kind.lowercased()) else { throw bad("kind", c.kind, "kind") }
        if kind == .folder, c.writeCommand != nil { throw usage("--write-command applies to kb only.") }
        let folder = absolute(c.path)
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder, isDirectory: &isDir), isDir.boolValue else {
            throw Failure(errorClass: "notFound", message: T("error.folderNotFound", ["folder": folder]), exitCode: 2)
        }
        if kind == .kb, !FileManager.default.fileExists(atPath: (folder as NSString).appendingPathComponent("boards.json")) {
            throw StoreError.invalid(field: "boards.json", message: T("error.notKb", ["folder": folder]))
        }
        var command: String?
        if let w = c.writeCommand {
            let path = absolute(w)
            guard CommandTrust.check(path) == .trusted else { throw StoreError.commandMissing(setting: "kbWriteCommand", notTrusted: true) }
            command = path
        }
        ws.state.ensureFolder()
        let change = try planner.setBackend(kind, folder: folder, writeCommand: command)
        ws.reloadSettings()
        if change.switched { ws.events.append(LogEvent(event: "backendSwitched", source: ws.source, error: kind.rawValue)) }
        let effects = leftTheDay(change.left, change.removal, reason: "backendSwitch")
        if command != nil { ws.events.append(LogEvent(event: "commandPathSet", source: ws.source, error: "kbWriteCommand")) }
        if p.json {
            p.document(.object([("schema", .int(1)), ("backend", .string(kind.rawValue)), ("folder", .string(folder)),
                                ("effects", effectsJSON(effects)), ("notices", noticesJSON())]))
        } else {
            p.line(T("done.backendSet", ["backend": kind.rawValue, "folder": folder]))
            effects.forEach { p.line(Render.effectLine($0)) }
        }
        return 0
    }

    func log(_ c: Log) throws -> Int32 {
        var limit = 20
        if let l = c.limit {
            guard let n = Int(l), n >= 1 else { throw usage(T("error.usage.badValue", ["option": "--limit", "value": l, "expected": "use a whole number from 1"])) }
            limit = n
        }
        let events = EventLog(stateRoot: StateStore.defaultRoot(environment: env.environment)).read(limit: limit)
        if p.json {
            p.document(.object([("schema", .int(1)), ("events", .array(events.map { $0.json(zone: zone) }))]))
            return 0
        }
        if events.isEmpty { p.line(T("log.empty")) }
        for e in events {
            let time = e.t.map { "\(TimeMath.localDate($0, in: zone)) \(TimeMath.hhmm(TimeMath.minuteOfDay($0, in: zone))):\(String(format: "%02d", Calendar(identifier: .gregorian).component(.second, from: $0)))" } ?? (e.tText ?? "")
            var parts = [time, e.event, e.source ?? ""]
            if let t = e.taskId { parts.append(t); if let b = e.boardId { parts.append(b) } }
            else if let b = e.boardId { parts.append(b) }
            if let err = e.error { parts.append(err) }
            p.line(parts.filter { !$0.isEmpty }.joined(separator: "  "))
        }
        return 0
    }
}
