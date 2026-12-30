import Foundation
import Testing
@testable import QuadrantCore

func tempFolder(_ name: String = "core") -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-\(name)-\(UUID().uuidString)")
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

struct FakeFileStatus: FileStatusSource {
    var notDownloaded: Set<String> = []
    var conflicts: Set<String> = []
    func isDownloaded(_ url: URL) -> Bool { !notDownloaded.contains(url.lastPathComponent) }
    func hasConflictVersion(_ url: URL) -> Bool { conflicts.contains(url.lastPathComponent) }
}

final class NoTimer: TimerService {
    func readStatus() -> StatusRead { .status(StintStatus(state: "idle")) }
    func contractVersion(_ status: StatusRead) -> Int { 2 }
    func start(_ request: StartRequest) -> StintAnswer { .accepted }
    func retime(until: Date, breakUntil: Date?) -> StintAnswer { .accepted }
    func stop() -> StintAnswer { .accepted }
    func stintProcessRuns() -> Bool { false }
}

struct NoKB: KBWriter {
    func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult { throw .writeFailed(errorClass: "none") }
}

/// A folder-backend workspace over the given files.
func folderWorkspace(_ files: [String: String], status: FakeFileStatus = FakeFileStatus(), settings extra: [String: Any] = [:]) throws -> (Workspace, URL) {
    let root = tempFolder("ws")
    let folder = root.appendingPathComponent("Tasks")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    for (name, text) in files { try Data(text.utf8).write(to: folder.appendingPathComponent(name)) }
    let stateRoot = root.appendingPathComponent("state")
    let clock = FixedClock(fixedNow, zone: brussels)
    let store = StateStore(root: stateRoot, clock: clock)
    store.ensureFolder()
    _ = try store.updateSettings(wait: 1) { s in
        s.raw["backend"] = "folder"
        s.raw["folder"] = folder.path
        for (k, v) in extra { s.raw[k] = v }
    }
    let ws = Workspace(environment: [:], clock: clock, source: "cli:test", stateRoot: stateRoot, fileStatus: status,
                       kbWriterFactory: { _ in NoKB() }, timerFactory: { _ in NoTimer() })
    return (ws, folder)
}

@Suite("State folder") struct StateStoreTests {
    @Test func aDamagedDayPlanIsSetAsideAndReset() throws {
        let root = tempFolder()
        let store = StateStore(root: root, clock: FixedClock(fixedNow, zone: brussels))
        store.ensureFolder()
        try Data("not json".utf8).write(to: store.dayURL)
        let plan = store.readDay()
        #expect(plan.entries.isEmpty)
        let notices = store.takeNotices()
        #expect(notices.first?.kind == "stateReset")
        #expect(notices.first?.message.contains("day.bad-20261221T100000.json") == true)
        #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent("day.bad-20261221T100000.json").path))
    }

    @Test func aNewerSettingsFileIsReadOnly() throws {
        let root = tempFolder()
        let store = StateStore(root: root, clock: FixedClock(fixedNow, zone: brussels))
        store.ensureFolder()
        try Data(#"{"schema": 9, "backend": "kb", "folder": "/x"}"#.utf8).write(to: store.settingsURL)
        #expect(store.readSettings().backend == .kb)
        #expect(throws: StateError.newerVersion(file: "settings.json")) { _ = try store.updateSettings(wait: 1) { $0.raw["x"] = 1 } }
    }

    @Test func aHeldStateLockIsBusy() throws {
        let root = tempFolder()
        let store = StateStore(root: root, clock: FixedClock(fixedNow, zone: brussels))
        store.ensureFolder()
        let other = FileLock(url: root.appendingPathComponent("state.lock"))
        #expect(other.acquire(wait: 0.1))
        defer { other.release() }
        #expect(throws: StateError.busy) { try store.updateDay(wait: 0.2) { $0.failedLogAppends += 1 } }
    }

    @Test func theDayPlanRoundTrips() throws {
        let root = tempFolder()
        let clock = FixedClock(fixedNow, zone: brussels)
        let store = StateStore(root: root, clock: clock)
        store.ensureFolder()
        var e = slot(start: "10:00", minutes: 30, arm: .running)
        e.timer = TimerLink(requestedAt: fixedNow, ref: "m4n5p6q7r8", started: fixedNow)
        try store.updateDay(wait: 1) { plan in
            plan.entries = [e]
            plan.firstSeen["q9w8e7r6t5"] = CompletedAt(date: fixedNow, offset: 3600)
            plan.moveJournal = [MoveJournalEntry(taskId: "m4n5p6q7r8", fromBoard: "A", toBoard: "B", op: "move", at: fixedNow)]
        }
        let back = store.readDay()
        #expect(back.entries == [e])
        #expect(back.firstSeen["q9w8e7r6t5"]?.iso == "2026-12-21T10:00:00+01:00")
        #expect(back.moveJournal.count == 1)
        #expect(back.nextEntryId() == "e2")
        let attributes = try FileManager.default.attributesOfItem(atPath: store.dayURL.path)
        #expect((attributes[.posixPermissions] as? Int) == 0o600)
    }
}

@Suite("Event log") struct EventLogTests {
    @Test func itRotatesAtOneMegabyteAndReadsNewestFirst() throws {
        let log = EventLog(stateRoot: tempFolder())
        let big = String(repeating: "x", count: 900)
        for n in 0..<1300 {
            #expect(log.append(LogEvent(t: fixedNow.addingTimeInterval(Double(n)), event: "write", source: "cli:test", taskId: "m4n5p6q7r8", error: big), zone: brussels))
        }
        #expect(FileManager.default.fileExists(atPath: log.rotated.path))
        let size = (try FileManager.default.attributesOfItem(atPath: log.current.path)[.size] as? Int) ?? 0
        #expect(size <= EventLog.cap)
        let newest = log.read(limit: 3)
        #expect(newest.count == 3)
        #expect(newest[0].t! > newest[1].t!)
    }

    @Test func eventsCarryNoTextAndVersionOnlyWhenStarted() {
        let e = LogEvent(t: fixedNow, event: "started", source: "app", version: "1.0.0")
        #expect(e.json(zone: brussels).compact().contains("\"version\":\"1.0.0\""))
        let w = LogEvent(t: fixedNow, event: "write", source: "cli:cli", taskId: "a1b2c3d4e5")
        #expect(!w.json(zone: brussels).compact().contains("version"))
    }
}

@Suite("Views and day rules") struct ViewTests {
    let tasks: [TaskItem] = {
        let parsed = ParsedBoard(text: BoardText(parsing: exampleBoard))
        return parsed.blocks.compactMap { parsed.task($0, boardId: "Errands", zone: brussels) }
    }()

    @Test func horizonsHideLaterTasksOnly() {
        let today = LocalDate("2026-12-21")!
        #expect(Horizon(text: "0d") == nil)
        #expect(Horizon(text: "3651d") == nil)
        #expect(Horizon(text: "week")?.days == 7)
        let view = MatrixView.build(tasks: tasks.filter { $0.state != .done }, quadrants: Quadrant.defaults, horizon: Horizon(days: 1), today: today)
        #expect(view.hiddenCount == 1)
        let all = MatrixView.build(tasks: tasks, quadrants: Quadrant.defaults, horizon: Horizon(days: nil), today: today)
        #expect(all.hiddenCount == 0)
    }

    @Test func listFiltersCombineAndCount() {
        let today = LocalDate("2026-12-21")!
        let r = ListFilter(quadrant: .some("#important"), state: .open, limit: 1).apply(tasks, quadrants: Quadrant.defaults, today: today)
        #expect(r.tasks.map(\.id) == ["7f3k9x2m4q"])
        let unsorted = ListFilter(quadrant: .some(nil)).apply(tasks, quadrants: Quadrant.defaults, today: today)
        #expect(unsorted.tasks.isEmpty)
        let limited = ListFilter(limit: 1).apply(tasks, quadrants: Quadrant.defaults, today: today)
        #expect(limited.truncated && limited.total == 3)
        let before = ListFilter(dueBefore: LocalDate("2026-12-25")).apply(tasks, quadrants: Quadrant.defaults, today: today)
        #expect(before.tasks.count == 1)
    }

    @Test func theDoneListKeepsTheWindow() {
        let done = tasks.filter { $0.state == .done }
        #expect(DoneList.build(done, now: fixedNow, windowHours: 24).count == 1)
        #expect(DoneList.build(done, now: at("2026-12-22T10:01:00+01:00"), windowHours: 24).isEmpty)
    }

    @Test func nextFreeQuarterAndOverlaps() {
        let entries = [slot(start: "10:00", minutes: 30)]
        #expect(DayRules.nextFreeQuarter(now: 600, entries: entries, events: []) == 630)
        #expect(DayRules.nextFreeQuarter(now: 1430, entries: [], events: []) == 1425 || DayRules.nextFreeQuarter(now: 1430, entries: [], events: []) == 1425 + 0)
        let allDay = DayEvent(title: "Holiday", startMinute: nil, endMinute: nil, allDay: true)
        let dentist = DayEvent(title: "Dentist", startMinute: 600, endMinute: 615, allDay: false)
        let flags = DayRules.overlapFlags(entries: entries, events: [allDay, dentist])
        #expect(flags.entries == [true])
        #expect(flags.events == [false, true])
        var old = DayPlan()
        old.entries = [slot(start: "10:00", minutes: 30, date: "2026-10-01")]
        #expect(DayRules.pruned(old, today: LocalDate("2026-12-21")!).entries.isEmpty)
    }

    @Test func slotSplit() {
        let s = at("2026-12-21T10:00:00+01:00"), e = at("2026-12-21T11:00:00+01:00")
        #expect(SlotTimes.plan(start: s, end: e, now: s, thresholdMinutes: 20, breakMinutes: 5) == .focusAndBreak(focusEnd: e.addingTimeInterval(-300), breakEnd: e))
        #expect(SlotTimes.plan(start: s, end: e, now: e, thresholdMinutes: 20, breakMinutes: 5) == .over)
    }
}

@Suite("Settings, validation and trust") struct RulesTests {
    @Test func quadrantKeysFromLabels() throws {
        #expect(QuadrantRules.key(forLabel: "Waiting on", taken: []) == "#waiting-on")
        #expect(QuadrantRules.key(forLabel: "Q&A 2027", taken: []) == "#qa-2027")
        #expect(QuadrantRules.key(forLabel: "Low", taken: ["#low"]) == "#low-2")
        var qs = Quadrant.defaults
        qs = try QuadrantRules.adding(label: "Someday", onHome: false, to: qs)
        qs = try QuadrantRules.adding(label: "Later", onHome: false, to: qs)
        #expect(throws: QuadrantRules.Refusal.quadrants) { try QuadrantRules.adding(label: "More", onHome: false, to: qs) }
        #expect(throws: QuadrantRules.Refusal.home) {
            var only = try QuadrantRules.setting(home: false, for: "#urgent", in: Quadrant.defaults)
            only = try QuadrantRules.setting(home: false, for: "#important", in: only)
        }
        var s = Settings(raw: ["backend": "kb", "hiddenBoards": ["Books"]])
        #expect(s.hiddenBoards(for: .kb) == ["Books"])
        s.setHidden(["Garden"], for: .folder)
        #expect(s.hiddenBoards(for: .folder) == ["Garden"])
        #expect(s.hiddenBoards(for: .kb) == ["Books"])
        #expect(s.restoreWindowHours == 24 && s.defaultBlockMinutes == 30)
        #expect(Settings(raw: ["quadrants": QuadrantRules.raw(qs)]).quadrants.count == 6)
    }

    @Test func fieldLimits() {
        #expect(throws: StoreError.self) { try TaskValidation.title("") }
        #expect(throws: StoreError.self) { try TaskValidation.title("two\nlines") }
        #expect(throws: StoreError.self) { try TaskValidation.title(String(repeating: "a", count: 201)) }
        #expect(throws: StoreError.self) { try TaskValidation.title("bell\u{07}") }
        let base = TaskItem(title: "Ok", boardId: "B", hash: "")
        var t = base; t.links = ["ftp://x"]
        #expect(throws: StoreError.self) { try TaskValidation.task(t, quadrants: Quadrant.defaults) }
        t = base; t.durationMinutes = 1441
        #expect(throws: StoreError.self) { try TaskValidation.task(t, quadrants: Quadrant.defaults) }
        t = base; t.quadrantKey = "#someday"
        #expect(throws: StoreError.invalid(field: "quadrant", message: "The quadrant #someday is not configured. Configured: #urgent, #important, #followup, #low.")) {
            try TaskValidation.task(t, quadrants: Quadrant.defaults)
        }
        t = base; t.notes = Array(repeating: "n", count: 51)
        #expect(throws: StoreError.self) { try TaskValidation.task(t, quadrants: Quadrant.defaults) }
        t = base; t.subtasks = Array(repeating: Subtask(text: "s", done: false), count: 51)
        #expect(throws: StoreError.self) { try TaskValidation.task(t, quadrants: Quadrant.defaults) }
        t = base; t.description = [String(repeating: "d", count: 4001)]
        #expect(throws: StoreError.self) { try TaskValidation.task(t, quadrants: Quadrant.defaults) }
        #expect(TaskValidation.isLink("https://example.org/offer"))
    }

    @Test func inputGrammar() {
        let today = LocalDate("2026-12-21")!
        #expect(InputGrammar.date("tomorrow", today: today) == LocalDate("2026-12-22"))
        #expect(InputGrammar.date("2026-13-01", today: today) == nil)
        #expect(InputGrammar.duration("1h30m") == 90)
        #expect(InputGrammar.duration("25m") == 25)
        #expect(InputGrammar.duration("90x") == nil)
        #expect(InputGrammar.time("25:00") == nil)
        #expect(InputGrammar.time("12:15") == 735)
        #expect(Workspace.source(option: "claude-code", environment: [:]) == "cli:claude-code")
        #expect(Workspace.source(option: "bad name!", environment: [:]) == "cli:cli")
    }

    @Test func trustChecks() throws {
        let dir = tempFolder("trust")
        let file = dir.appendingPathComponent("tool")
        try Data("#!/bin/sh\n".utf8).write(to: file)
        chmod(file.path, 0o755)
        #expect(CommandTrust.check(file.path) == .trusted)
        chmod(file.path, 0o777)
        #expect(CommandTrust.check(file.path) == .notTrusted)
        #expect(CommandTrust.check(dir.appendingPathComponent("missing").path) == .missing)
        #expect(CommandTrust.check("relative/tool") != .trusted)
    }

    @Test func clocks() {
        let c = ClockFactory.make(environment: ["QUADRANT_NOW": "2026-12-21T10:00:00+01:00", "QUADRANT_CLOCK": "fixed", "TZ": "Europe/Brussels"])
        #expect(c.now == fixedNow)
        #expect(c.today == LocalDate("2026-12-21"))
        #expect(c.minuteNow == 600)
        let running = ClockFactory.make(environment: ["QUADRANT_NOW": "2026-12-21T10:00:00+01:00", "QUADRANT_CLOCK": "running"])
        #expect(running.now >= fixedNow)
    }
}

@Suite("Folder workspace: outside changes, copies, older and newer versions") struct WorkspaceTests {
    @Test func idsAreGivenAndPrefixesResolve() throws {
        let (ws, folder) = try folderWorkspace(["Errands.md": exampleBoard, "Garden.md": "- [ ] Water the plants\n"])
        let garden = try ws.resolveBoard("garden")
        #expect(ws.content(of: garden).tasks.allSatisfy { $0.id != nil })
        #expect(try String(contentsOf: folder.appendingPathComponent("Garden.md"), encoding: .utf8).contains("<!-- id:"))
        #expect(try ws.locate("7f3k").task.title == "Draft the trip budget")
        #expect(throws: StoreError.notFound(id: "zzzz")) { try ws.locate("zzzz") }
        #expect(throws: StoreError.boardNotFound(board: "Nope")) { try ws.resolveBoard("Nope") }
        ws.flushEvents()
        #expect(EventLog(stateRoot: ws.state.root).read(limit: 10).contains { $0.event == "idsAssigned" })
    }

    @Test func twoOpenCopiesOfOneIdAreSplit() throws {
        let line = "- [ ] Same id <!-- id:d1d2d3d4d5 -->\n"
        let (ws, _) = try folderWorkspace(["A.md": line, "B.md": "- [ ] Other text <!-- id:d1d2d3d4d5 -->\n"])
        let all = try ws.allBoardTasks().flatMap(\.tasks)
        #expect(Set(all.compactMap(\.id)).count == 2)
        #expect(ws.notices.contains { $0.kind == "duplicateId" })
    }

    @Test func identicalCopiesAreSettledToOne() throws {
        let line = "- [ ] Same task <!-- id:d1d2d3d4d5 -->\n"
        let (ws, _) = try folderWorkspace(["A.md": line, "B.md": line])
        let all = try ws.allBoardTasks().flatMap(\.tasks)
        #expect(all.filter { $0.id == "d1d2d3d4d5" }.count == 1)
    }

    @Test func conflictAndPossibleCopiesAreNoticed() throws {
        let (ws, _) = try folderWorkspace(["Errands.md": exampleBoard, "Errands 2.md": "- [ ] x\n", "Garden.md": "- [ ] y\n"],
                                          status: FakeFileStatus(conflicts: ["Garden.md"]))
        let boards = try ws.boards()
        #expect(boards.map(\.id).contains("Errands 2"))
        #expect(ws.notices.contains { $0.kind == "maybeCopy" })
        #expect(ws.notices.contains { $0.kind == "conflictCopy" })
        // an answered copy is skipped
        let (ws2, _) = try folderWorkspace(["Errands.md": exampleBoard, "Errands 2.md": "- [ ] x\n"], settings: ["copyAnswers": ["Errands 2.md": "copy"]])
        #expect(try ws2.boards().map(\.id) == ["Errands"])
    }

    @Test func notDownloadedAndUnreadableBoardsRefuse() throws {
        let (ws, folder) = try folderWorkspace(["Errands.md": exampleBoard, "Bin.md": ""], status: FakeFileStatus(notDownloaded: ["Errands.md"]))
        try Data([0xFF, 0xFE, 0x00]).write(to: folder.appendingPathComponent("Bin.md"))
        #expect(throws: StoreError.notDownloaded(board: "Errands")) { _ = try ws.requireReadable(try ws.resolveBoard("Errands")) }
        #expect(throws: StoreError.unreadable(board: "Bin")) { _ = try ws.requireReadable(try ws.resolveBoard("Bin")) }
    }

    @Test func aNewerBoardFormatIsReadOnly() throws {
        let newer = "<!-- quadrant-board-format: 9 -->\n- [ ] Future task <!-- id:f1f2f3f4f5 -->\n"
        let (ws, _) = try folderWorkspace(["Future.md": newer])
        let board = try ws.resolveBoard("Future")
        let content = ws.content(of: board)
        #expect(content.readOnly)
        #expect(throws: StoreError.self) {
            try ws.write(WriteRequest(op: .update, board: board.id, id: "f1f2f3f4f5", fields: ["title": "x"], source: "cli:test"), board: board)
        }
    }

    @Test func aDoneTaskWithoutATimeGetsItsFirstSeenTime() throws {
        let (ws, _) = try folderWorkspace(["Errands.md": "- [x] Old done task <!-- id:o1o2o3o4o5 -->\n".replacingOccurrences(of: "o", with: "0")])
        let t = try ws.locate("0102").task
        #expect(t.completedAt?.iso == "2026-12-21T10:00:00+01:00")
        ws.flushEvents()
        #expect(ws.state.readDay().firstSeen.count == 1)
    }

    @Test func writesAreLoggedWithSourceAndHash() throws {
        let (ws, _) = try folderWorkspace(["Errands.md": exampleBoard])
        let board = try ws.resolveBoard("Errands")
        let r = try ws.write(WriteRequest(op: .update, board: board.id, id: "7f3k9x2m4q", fields: ["title": "New"], source: ws.source), board: board)
        ws.flushEvents()
        let events = EventLog(stateRoot: ws.state.root).read(limit: 5)
        #expect(events.contains { $0.event == "write" && $0.hash == r.task?.hash && $0.source == "cli:test" })
        #expect(ws.writer(ofHash: r.task!.hash, taskId: "7f3k9x2m4q") == "cli:test")
        #expect(throws: StoreError.self) {
            try ws.write(WriteRequest(op: .update, board: board.id, id: "7f3k9x2m4q", expect: "0000", fields: ["title": "Other"], source: ws.source), board: board)
        }
    }

    @Test func aGoneFolderAndNoBackend() throws {
        let (ws, folder) = try folderWorkspace([:])
        try FileManager.default.removeItem(at: folder)
        #expect(throws: StoreError.self) { _ = try ws.boards() }
        let empty = Workspace(environment: [:], clock: FixedClock(fixedNow, zone: brussels), source: "cli:test", stateRoot: tempFolder(),
                              kbWriterFactory: { _ in NoKB() }, timerFactory: { _ in NoTimer() })
        #expect(throws: StoreError.notConfigured) { _ = try empty.backend() }
    }

    @Test func aLargeBoardAndDoneFileGiveCapacityNotices() throws {
        var board = ""
        for n in 0..<501 { board += "- [ ] Task \(n) <!-- id:\(String(format: "%05d", n))abcde -->\n" }
        let (ws, _) = try folderWorkspace(["Big.md": board])
        let content = ws.content(of: try ws.resolveBoard("Big"))
        #expect(content.tasks.count == 501)
        #expect(ws.notices.contains { $0.kind == "capacity" })
    }
}
