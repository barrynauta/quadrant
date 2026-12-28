import Foundation

/// Stint failures of a command (exit 7).
public enum StintError: Error, Equatable {
    case refused(message: String, taskId: String?)
    case failed(errorClass: String, taskId: String?, context: Context)
    case noAnswer(taskId: String?)
    case commandMissing(notTrusted: Bool, taskId: String?)

    public enum Context: Equatable, Sendable { case start, stop, disarm }
}

/// The writer of a backend: the KB write command (I5) or the folder engine.
public protocol BoardWriting {
    func perform(_ request: WriteRequest, board: Board, boards: [Board]) throws(StoreError) -> WriteResult
}

/// The folder backend's writes: the engine inside `NSFileCoordinator` (6.1, AD-08).
public struct FolderWriter: BoardWriting {
    public let zone: TimeZone
    public let now: @Sendable () -> Date
    public let writer: FileWriter
    public let lockWait: Double

    public init(zone: TimeZone, now: @escaping @Sendable () -> Date, writer: FileWriter, lockWait: Double) {
        self.zone = zone
        self.now = now
        self.writer = writer
        self.lockWait = lockWait
    }

    public func perform(_ request: WriteRequest, board: Board, boards: [Board]) throws(StoreError) -> WriteResult {
        let engine = BoardEngine(boards: request.op == .addBoard ? boards + [board] : boards, zone: zone, now: now, writer: writer, lockWait: lockWait)
        var outcome: Result<WriteResult, StoreError> = .failure(.writeFailed(errorClass: "coordination"))
        var coordinationError: NSError?
        NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: board.file, options: .forMerging, error: &coordinationError) { _ in
            do throws(StoreError) {
                outcome = .success(try engine.perform(request))
            } catch {
                outcome = .failure(error)
            }
        }
        return try outcome.get()
    }
}

public struct KBWriting: BoardWriting {
    public let writer: any KBWriter
    public init(writer: any KBWriter) { self.writer = writer }
    public func perform(_ request: WriteRequest, board: Board, boards: [Board]) throws(StoreError) -> WriteResult {
        try writer.perform(request, board: board)
    }
}

/// Everything a `focus` command works on: settings, backend, boards, the day plan, the clock.
public final class Workspace {
    public let environment: [String: String]
    public let clock: any TimeSource
    public let state: StateStore
    public private(set) var settings: Settings
    public let source: String
    public var notices: [Notice] = []
    public var events: [LogEvent] = []
    public let fileStatus: any FileStatusSource
    public let writer: FileWriter
    let kbWriterFactory: (Settings) -> any KBWriter
    let timerFactory: (Settings) -> any TimerService

    public init(environment: [String: String], clock: any TimeSource, source: String, stateRoot: URL,
                fileStatus: any FileStatusSource = SystemFileStatus(), writer: FileWriter = FileWriter(),
                kbWriterFactory: @escaping (Settings) -> any KBWriter, timerFactory: @escaping (Settings) -> any TimerService) {
        self.environment = environment
        self.clock = clock
        self.source = source
        self.fileStatus = fileStatus
        self.writer = writer
        self.state = StateStore(root: stateRoot, clock: clock, writer: writer)
        self.kbWriterFactory = kbWriterFactory
        self.timerFactory = timerFactory
        self.settings = state.readSettings()
        notices += state.takeNotices()
        events += state.takeEvents()
    }

    /// `--source` or `FOCUS_SOURCE`: letters, digits and hyphen, 1 to 32 characters, else `cli` (C13).
    public static func source(option: String?, environment: [String: String]) -> String {
        let name = option ?? environment["FOCUS_SOURCE"] ?? "cli"
        // the app's own calls carry this variable next to `--source app` (I5, US-08 AC12)
        if environment["QUADRANT_APP_CALL"] == "1", name == "app" { return "app" }
        let valid = (1...32).contains(name.count) && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }
        return "cli:" + (valid ? name : "cli")
    }

    public var zone: TimeZone { clock.zone }
    public var now: Date { clock.now }
    public var today: LocalDate { clock.today }

    public lazy var timer: any TimerService = timerFactory(settings)

    public func reloadSettings() {
        settings = state.readSettings()
        notices += state.takeNotices()
    }

    // MARK: backend and boards

    public func backend() throws(StoreError) -> (kind: BackendKind, folder: URL) {
        // FD16: settings.json that exists but cannot be read is not "no backend"; it is never replaced
        if state.settingsState == .unreadable { throw .unreadable(board: "settings.json") }
        guard let kind = settings.backend, let folder = settings.folder else { throw .notConfigured }
        return (kind, URL(fileURLWithPath: folder, isDirectory: true))
    }

    private var cachedBoards: [Board]?

    public func boards() throws(StoreError) -> [Board] {
        if let cachedBoards { return cachedBoards }
        let (kind, folder) = try backend()
        let listing = try BoardCatalog(kind: kind, folder: folder, status: fileStatus).list(settings: settings, now: now)
        notices += listing.notices
        events += listing.events
        if listing.boards.count > Limits.boards {
            notices.append(Notice(kind: "capacity", message: "The backend holds \(listing.boards.count) boards, more than 10. They work, but may be slow."))
        }
        cachedBoards = listing.boards
        return listing.boards
    }

    public func isHidden(_ board: Board) -> Bool {
        guard let kind = settings.backend else { return false }
        return settings.hiddenBoards(for: kind).contains(board.id)
    }

    public func shownBoards() throws(StoreError) -> [Board] {
        try boards().filter { !isHidden($0) }
    }

    /// `<board>` and `--board`: the id exactly, else the title without regard to case (U50).
    public func resolveBoard(_ text: String) throws(StoreError) -> Board {
        let all = try boards()
        if let b = all.first(where: { $0.id == text }) { return b }
        let matches = all.filter { $0.title.lowercased() == text.lowercased() }
        if matches.count > 1 { throw .ambiguousBoard(board: text, matches: matches.map(\.id)) }
        guard let b = matches.first else { throw .boardNotFound(board: text) }
        return b
    }

    public func boardWriter() throws(StoreError) -> any BoardWriting {
        let (kind, _) = try backend()
        switch kind {
        case .kb: return KBWriting(writer: kbWriterFactory(settings))
        case .folder:
            let clock = self.clock
            return FolderWriter(zone: zone, now: { clock.now }, writer: writer, lockWait: settings.boardLockWaitSeconds)
        }
    }

    /// Adds or deletes a board (CR-N1) and forgets what was read. An added board comes back as it is listed.
    public func changeBoards(_ op: WriteRequest.Op, board: Board) throws(StoreError) -> Board? {
        let all = try boards()
        let fields: [String: Any] = op == .addBoard ? ["title": board.title] : [:]
        let request = WriteRequest(op: op, board: board.id, fields: fields, source: source)
        let result: WriteResult
        do throws(StoreError) {
            result = try boardWriter().perform(request, board: board, boards: all)
        } catch {
            events.append(LogEvent(event: "writeFailed", source: source, error: Workspace.errorClass(error)))
            throw error
        }
        cachedBoards = nil
        invalidate()
        events.append(LogEvent(event: op == .addBoard ? "boardAdded" : "boardDeleted", source: source, boardId: result.boardId ?? board.id))
        guard op == .addBoard else { return nil }
        let known = Set(all.map(\.id))
        let new = try boards()
        return new.first { $0.id == result.boardId } ?? new.first { !known.contains($0.id) }
    }

    // MARK: reading boards (ids given as a best effort, AD-05)

    private var contents: [String: BoardContent] = [:]
    private var doneContents: [String: [TaskItem]] = [:]
    public var assignIds = true

    public func content(of board: Board) -> BoardContent {
        if let c = contents[board.id] { return c }
        let reader = BoardReader(zone: zone, status: fileStatus)
        let checkDownload = settings.backend == .folder
        var c = reader.read(board, checkDownload: checkDownload)
        if c.health == .downloading {
            events.append(LogEvent(event: "notDownloaded", source: source, boardId: board.id))
        }
        if assignIds, c.health != .unreadable, c.health != .downloading, !c.readOnly, c.tasks.contains(where: { $0.id == nil }) {
            do {
                let result = try boardWriter().perform(WriteRequest(op: .assignIds, board: board.id, source: source), board: board, boards: (try? boards()) ?? [board])
                if !result.unchanged {
                    events.append(LogEvent(event: "idsAssigned", source: source, boardId: board.id))
                }
                c = reader.read(board, checkDownload: checkDownload)
            } catch {
                notices.append(Notice(kind: "idAssignFailed", message: "Could not give ids to the tasks without one on \(board.title) (\(Workspace.errorClass(error))); they are listed without an id."))
            }
        }
        settleDoubles(board, &c)
        c.tasks = c.tasks.map(applyFirstSeen)
        notices += c.notices
        contents[board.id] = c
        return c
    }

    public func doneTasks(of board: Board) -> [TaskItem] {
        if let d = doneContents[board.id] { return d }
        let read = readDone(board)
        notices += read.notices
        _ = content(of: board) // finds the tasks that are in both files
        let reopened = Set((doubles[board.id] ?? []).filter(\.restored).compactMap(\.copy.id))
        let tasks = read.tasks.filter { !reopened.contains($0.id ?? "") }.map(applyFirstSeen)
        doneContents[board.id] = tasks
        return tasks
    }

    public func invalidate(_ boardIds: [String]? = nil) {
        if let boardIds {
            for id in boardIds { contents[id] = nil; doneContents[id] = nil; doneReads[id] = nil; doubles[id] = nil }
        } else {
            contents = [:]
            doneContents = [:]
            doneReads = [:]
            doubles = [:]
        }
    }

    /// A done task with no time at all gets the time it was first seen, kept in `day.json` (AD-13).
    private var firstSeenPending: [String: CompletedAt] = [:]
    private lazy var firstSeen: [String: CompletedAt] = state.readDay().firstSeen

    func applyFirstSeen(_ taskIn: TaskItem) -> TaskItem {
        var task = taskIn
        guard task.state == .done, task.completedAt == nil, let id = task.id else { return task }
        if let seen = firstSeen[id] ?? firstSeenPending[id] {
            task.completedAt = seen
        } else {
            let c = CompletedAt(date: now, offset: zone.secondsFromGMT(for: now))
            firstSeenPending[id] = c
            task.completedAt = c
        }
        task.completedAtFromFirstSeen = true
        return task
    }

    /// Writes the first-seen times found by this run (best effort).
    public func flushFirstSeen() {
        guard !firstSeenPending.isEmpty else { return }
        let pending = firstSeenPending
        _ = try? state.updateDay(wait: settings.stateLockWaitSeconds) { plan in
            for (id, c) in pending where plan.firstSeen[id] == nil { plan.firstSeen[id] = c }
        }
        firstSeenPending = [:]
    }

    /// The done file of a board, refused when it exists but cannot be decoded (I3, FOC-R87).
    public func requireReadableDone(_ board: Board) throws(StoreError) -> [TaskItem] {
        if BoardReader(zone: zone, status: fileStatus).doneFileUnreadable(board) {
            throw .unreadable(board: board.doneFile.lastPathComponent)
        }
        return doneTasks(of: board)
    }

    /// Fails like a write would when the board cannot be read (FD1 step 4).
    public func requireReadable(_ board: Board) throws(StoreError) -> BoardContent {
        let c = content(of: board)
        switch c.health {
        case .unreadable: throw .unreadable(board: board.title)
        case .downloading, .notAvailableOffline: throw .notDownloaded(board: board.title)
        default: return c
        }
    }

    // MARK: a task open on its board and also in the done file (FD13, AD-06)

    struct Double {
        var copy: TaskItem // the open copy on the board
        var restored: Bool // the move journal names a restore: the board copy wins, else the done copy
    }

    private var doubles: [String: [Double]] = [:]
    private var doneReads: [String: (tasks: [TaskItem], notices: [Notice])] = [:]

    private func readDone(_ board: Board) -> (tasks: [TaskItem], notices: [Notice]) {
        if let read = doneReads[board.id] { return read }
        let read = BoardReader(zone: zone, status: fileStatus).readDone(board)
        doneReads[board.id] = (read.tasks, read.notices)
        return (read.tasks, read.notices)
    }

    /// Reads show one copy and report the double state; they change no file. The next write to the
    /// board, or a repeated done, repairs it.
    private func settleDoubles(_ board: Board, _ c: inout BoardContent) {
        doubles[board.id] = nil
        let open = Set(c.tasks.filter { $0.state != .done }.compactMap(\.id))
        // the done file grows for years: it is parsed only when the text of an open id is in it
        guard !open.isEmpty, BoardReader.doneFile(board, mentions: open) else { return }
        let doneIds = Set(readDone(board).tasks.compactMap(\.id))
        let copies = c.tasks.filter { $0.state != .done && doneIds.contains($0.id ?? "") }
        guard !copies.isEmpty else { return }
        let journal = state.readDay().moveJournal
        let found = copies.map { t in Double(copy: t, restored: journal.last { $0.taskId == t.id }?.op == "restore") }
        doubles[board.id] = found
        let dropped = Set(found.filter { !$0.restored }.compactMap(\.copy.id))
        c.tasks.removeAll { $0.state != .done && dropped.contains($0.id ?? "") }
        c.notices += found.filter { !$0.restored }.map { d in
            Notice(kind: "duplicateId", taskId: d.copy.id,
                   message: "\(d.copy.id ?? "") is open on \(board.title) and also in its done file. The done copy counts; the next change to \(board.title) removes the open one.")
        }
    }

    /// Removes the losing copy of a double task. An open copy edited since it was read is a conflict (FD18).
    @discardableResult
    public func repairDouble(_ id: String, board: Board) throws(StoreError) -> Bool {
        _ = content(of: board)
        guard let double = doubles[board.id]?.first(where: { $0.copy.id == id }) else { return false }
        try repair(double, board: board)
        invalidate([board.id])
        return true
    }

    private func repair(_ double: Double, board: Board) throws(StoreError) {
        guard let id = double.copy.id else { return }
        let request = WriteRequest(op: double.restored ? .restore : .complete, board: board.id, id: id, expect: double.copy.hash, source: source)
        let result = try boardWriter().perform(request, board: board, boards: (try? boards()) ?? [board])
        events.append(LogEvent(event: "write", source: source, taskId: id, boardId: board.id, hash: result.task?.hash))
        notices.removeAll { $0.kind == "duplicateId" && $0.taskId == id } // reported while it lasted, repaired now
        if double.restored {
            _ = try? state.updateDay(wait: settings.stateLockWaitSeconds) { plan in plan.moveJournal.removeAll { $0.taskId == id && $0.op == "restore" } }
        }
    }

    /// After a write to these boards: every double task on them is repaired. A copy that cannot be
    /// removed now stays reported and is tried again with the next write.
    private func repairDoubles(on boards: [Board], except written: String?) {
        for board in boards {
            _ = content(of: board)
            guard let found = doubles[board.id], !found.isEmpty else { continue }
            for double in found where double.copy.id != written { try? repair(double, board: board) }
            invalidate([board.id])
        }
    }

    // MARK: duplicates (AD-06)

    public var repairDuplicates = true

    /// Every board's tasks, with copies of one id settled.
    public func allBoardTasks() throws(StoreError) -> [(board: Board, tasks: [TaskItem])] {
        let all = try boards()
        var result = all.map { ($0, content(of: $0).tasks) }
        guard repairDuplicates else { return result }
        var byId: [String: [Int]] = [:]
        for (n, entry) in result.enumerated() {
            for t in entry.1 where t.state != .done { if let id = t.id { byId[id, default: []].append(n) } }
        }
        let duplicates = byId.filter { Set($0.value).count > 1 }
        guard !duplicates.isEmpty else { return result }
        let journal = state.readDay().moveJournal
        var changed = false
        for (id, indexes) in duplicates.sorted(by: { $0.key < $1.key }) {
            let unique = Array(Set(indexes)).sorted()
            guard unique.count >= 2 else { continue }
            let a = unique[0], b = unique[1]
            let boardA = result[a].0, boardB = result[b].0
            guard let ta = result[a].1.first(where: { $0.id == id }), let tb = result[b].1.first(where: { $0.id == id }) else { continue }
            let modA = content(of: boardA).modified ?? .distantPast
            let modB = content(of: boardB).modified ?? .distantPast
            let laterIsB = modB >= modA
            var keep: Board
            if let j = journal.last(where: { $0.taskId == id && ($0.toBoard == boardA.id || $0.toBoard == boardB.id) }) {
                keep = j.toBoard == boardA.id ? boardA : boardB
            } else if ta.hash == tb.hash {
                keep = laterIsB ? boardB : boardA
            } else {
                // both open and different: the later one gets a new id
                let later = laterIsB ? boardB : boardA
                let laterTask = laterIsB ? tb : ta
                let newId = TaskID.make()
                if settings.backend == .kb {
                    // FD14: I5 has no way to change an id, so on the KB backend both copies stay and are listed
                    let other = laterIsB ? boardA : boardB
                    notices.append(Notice(kind: "duplicateId", taskId: id,
                                          message: "The id \(id) is on \(other.title) and on \(later.title) with different tasks. The KB write command cannot give a new id, so both are listed; change one of them in the KB."))
                    continue
                }
                do {
                    // the folder backend writes the new id itself (FD14 keeps AC7 for it)
                    let r = try boardWriter().perform(WriteRequest(op: .update, board: later.id, id: id, expect: laterTask.hash,
                                                                   fields: ["id": newId], source: source), board: later, boards: all)
                    invalidate([later.id])
                    let stored = r.task?.id == newId || content(of: later).tasks.contains { $0.id == newId }
                    guard stored else {
                        // the command kept the old id: say so, never claim a new id that was not written
                        notices.append(Notice(kind: "idAssignFailed", taskId: id,
                                              message: "The id \(id) is on \(laterIsB ? boardA.title : boardB.title) and on \(later.title) with different tasks; the KB write command did not store a new id, so both are listed."))
                        continue
                    }
                    let other = laterIsB ? boardA : boardB
                    notices.append(Notice(kind: "duplicateId", taskId: id, message: "The id \(id) was on \(other.title) and on \(later.title). The task on \(later.title) now has the id \(newId)."))
                    changed = true
                } catch {
                    notices.append(Notice(kind: "idAssignFailed", message: "Could not give ids to the tasks without one on \(later.title) (\(Workspace.errorClass(error))); they are listed without an id."))
                }
                continue
            }
            let drop = keep.id == boardA.id ? boardB : boardA
            do {
                _ = try boardWriter().perform(WriteRequest(op: .move, board: drop.id, toBoard: keep.id, id: id, source: source), board: drop, boards: all)
                changed = true
                // the interrupted move is finished: its journal entry goes (AD-06)
                _ = try? state.updateDay(wait: settings.stateLockWaitSeconds) { plan in plan.moveJournal.removeAll { $0.taskId == id } }
            } catch {
                // keep both until the next read
            }
        }
        if changed {
            invalidate()
            result = all.map { ($0, content(of: $0).tasks) }
        }
        return result
    }

    // MARK: finding a task by id or prefix

    public struct Located {
        public var task: TaskItem
        public var board: Board
        /// The board no longer exists (a done file left behind).
        public var boardGone: Bool
    }

    /// A full id or a unique start of at least 4 characters, on the boards and in the done files.
    public func locate(_ prefix: String, includeDone: Bool = true) throws(StoreError) -> Located {
        var matches: [String: Located] = [:]
        let all = try allBoardTasks()
        for (board, tasks) in all {
            for t in tasks { if let id = t.id, id.hasPrefix(prefix), matches[id] == nil { matches[id] = Located(task: t, board: board, boardGone: false) } }
        }
        if prefix.count < 10 || matches.isEmpty, includeDone {
            for (board, _) in all {
                for t in doneTasks(of: board) {
                    if let id = t.id, id.hasPrefix(prefix) {
                        if let existing = matches[id], existing.task.state == .done, !existing.task.inDoneFile {
                            matches[id] = Located(task: t, board: board, boardGone: false) // the archived copy wins
                        } else if matches[id] == nil {
                            matches[id] = Located(task: t, board: board, boardGone: false)
                        }
                    }
                }
            }
            if matches.isEmpty {
                for (board, tasks) in orphanDoneFiles() {
                    for t in tasks { if let id = t.id, id.hasPrefix(prefix), matches[id] == nil { matches[id] = Located(task: t, board: board, boardGone: true) } }
                }
            }
        }
        if matches.count > 1 { throw .ambiguousId(prefix: prefix, matches: matches.keys.sorted()) }
        guard let found = matches.values.first else { throw .notFound(id: prefix) }
        return found
    }

    /// Done files whose board the backend no longer has.
    func orphanDoneFiles() -> [(Board, [TaskItem])] {
        guard let (_, folder) = try? backend(), let all = try? boards() else { return [] }
        let known = Set(all.map { $0.doneFile.standardizedFileURL.path })
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        var result: [(Board, [TaskItem])] = []
        for name in names where name.hasSuffix("-done.md") {
            let url = folder.appendingPathComponent(name)
            if known.contains(url.standardizedFileURL.path) { continue }
            let stem = String(name.dropLast("-done.md".count))
            let board = Board(id: stem, title: stem, file: folder.appendingPathComponent(stem + ".md"), doneFile: url, order: -1)
            result.append((board, BoardReader(zone: zone, status: fileStatus).readDone(board).tasks.map(applyFirstSeen)))
        }
        return result
    }

    // MARK: writing

    /// Runs one write and logs it (I13): `write` with the hash after, or the failure class.
    public func write(_ requestIn: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        let all = (try? boards()) ?? [board]
        var request = requestIn
        // A board of a newer format version is read only (FD1 step 4, FOC-R02): checked before any writer runs.
        if request.op != .assignIds, content(of: board).readOnly {
            throw .newerVersion(file: board.file.lastPathComponent)
        }
        if let target = request.toBoard, target != board.id, let t = all.first(where: { $0.id == target }), content(of: t).readOnly {
            throw .newerVersion(file: t.file.lastPathComponent)
        }
        // A done task without a done token gets its first-seen time with this write (AD-13).
        var firstSeenWritten: String?
        if [.update, .setState, .move, .complete].contains(request.op), let id = request.id, !request.fields.keys.contains("completedAt"),
           let t = content(of: board).tasks.first(where: { $0.id == id }), t.completedAtFromFirstSeen, let c = t.completedAt {
            let staysDone = (request.fields["state"] as? String).flatMap { TaskState(input: $0) }.map { $0 == .done } ?? true
            if staysDone {
                request.fields["completedAt"] = c.isoMinutes
                firstSeenWritten = id
            }
        }
        do throws(StoreError) {
            let result: WriteResult
            do throws(StoreError) {
                result = try boardWriter().perform(request, board: board, boards: all)
            } catch {
                // on a conflict the core compares the stored task with its change (5.5, W1)
                guard case .conflict = error, let applied = alreadyApplied(request, board: board, boards: all) else { throw error }
                result = applied
            }
            if let id = firstSeenWritten, !result.unchanged { forgetFirstSeen(id) }
            if !result.unchanged || request.op == .add {
                events.append(LogEvent(event: "write", source: source, taskId: result.task?.id ?? request.id,
                                       boardId: result.task?.boardId ?? request.toBoard ?? board.id, hash: result.task?.hash))
            }
            if result.gate == .changed {
                events.append(LogEvent(event: "gateChanged", source: source, taskId: result.task?.id ?? request.id, boardId: board.id))
            }
            let touched = [board.id] + (request.toBoard.map { [$0] } ?? [])
            invalidate(touched)
            repairDoubles(on: all.filter { touched.contains($0.id) }, except: request.id)
            return result
        } catch {
            switch error {
            case .quarantined: events.append(LogEvent(event: "quarantined", source: source, taskId: request.id, boardId: board.id, error: "quarantined"))
            case .conflict(_, let hash, _): events.append(LogEvent(event: "conflict", source: source, taskId: request.id, boardId: board.id, hash: hash))
            default: events.append(LogEvent(event: "writeFailed", source: source, taskId: request.id, boardId: board.id, error: Workspace.errorClass(error)))
            }
            throw error
        }
    }

    /// W1, apply then compare: the stored task already holds the change, so the write counts as done.
    func alreadyApplied(_ request: WriteRequest, board: Board, boards all: [Board]) -> WriteResult? {
        guard let id = request.id else { return nil }
        invalidate()
        switch request.op {
        case .update, .setState:
            guard let stored = content(of: board).tasks.first(where: { $0.id == id }) else { return nil }
            let wanted = BoardEngine.apply(request.fields, to: stored)
            return wanted.sameContent(as: stored) ? WriteResult(task: stored, unchanged: true) : nil
        case .move:
            guard let target = all.first(where: { $0.id == request.toBoard }),
                  let stored = content(of: target).tasks.first(where: { $0.id == id }),
                  !content(of: board).tasks.contains(where: { $0.id == id }) else { return nil }
            return WriteResult(task: stored, unchanged: true)
        case .complete:
            guard let stored = doneTasks(of: board).first(where: { $0.id == id }),
                  !content(of: board).tasks.contains(where: { $0.id == id && $0.state != .done }),
                  doubles[board.id]?.contains(where: { $0.copy.id == id }) != true else { return nil }
            return WriteResult(task: stored, unchanged: true)
        case .restore:
            guard let stored = content(of: board).tasks.first(where: { $0.id == id && $0.state != .done }) else { return nil }
            return WriteResult(task: stored, unchanged: true)
        default:
            return nil
        }
    }

    /// The first-seen time is kept only until the done token is written (AD-13).
    func forgetFirstSeen(_ id: String) {
        firstSeenPending[id] = nil
        firstSeen[id] = nil
        _ = try? state.updateDay(wait: settings.stateLockWaitSeconds) { plan in plan.firstSeen[id] = nil }
    }

    public static func errorClass(_ error: any Error) -> String {
        if let e = error as? StoreError {
            switch e {
            case .busy: return "busy"
            case .timedOut: return "timedOut"
            case .quarantined: return "quarantined"
            case .writeFailed(let c): return c
            case .commandMissing: return "commandMissing"
            case .unreadable: return "unreadable"
            case .newerVersion: return "newerVersion"
            case .notFound: return "notFound"
            case .conflict: return "conflict"
            default: return "writeFailed"
            }
        }
        return "writeFailed"
    }

    /// The writer of the change that gave a task its current hash, from the event log.
    public func writer(ofHash hash: String, taskId: String) -> String? {
        EventLog(stateRoot: state.root).read(limit: 2000).first { $0.taskId == taskId && $0.hash == hash && $0.event == "write" }?.source
    }

    // MARK: event log

    /// Appends the collected events; a failed append is counted, never fails the action.
    public func flushEvents() {
        flushFirstSeen()
        events += state.takeEvents()
        guard !events.isEmpty else { return }
        let log = EventLog(stateRoot: state.root)
        var failed = 0
        let pending = events
        events = []
        state.ensureFolder()
        let appendAll = {
            for var e in pending {
                if e.t == nil { e.t = self.now }
                if e.source == nil { e.source = self.source }
                if !log.append(e, zone: self.zone) { failed += 1 }
            }
        }
        do {
            try state.withLock(wait: settings.stateLockWaitSeconds) { appendAll() }
        } catch {
            failed = pending.count
        }
        if failed > 0 {
            _ = try? state.updateDay(wait: settings.stateLockWaitSeconds) { $0.failedLogAppends += failed }
        }
    }
}
