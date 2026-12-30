import Foundation
import Testing
@testable import QuadrantCore

@Suite("Edges of the write engine") struct EngineEdgeTests {
    let id = "c2d3e4f5g6"
    let open = "- [ ] Call <!-- id:c2d3e4f5g6 -->\n", closed = "- [x] Call (done 2026-12-21T09:00+01:00) <!-- id:c2d3e4f5g6 -->\n"

    func error(_ body: () throws -> Void) -> StoreError? {
        do { try body(); return nil } catch { return error as? StoreError }
    }

    @Test func aWrongHashIsAConflictUnlessTheChangeIsThere() throws {
        let f = try Fixture(errands: open)
        let write = f.writer(.folder)
        let hash = f.tasks("Errands")[0].hash
        #expect(error { _ = try write(req(.update, id: id, expect: "old", ["title": "Ring"])) } == .conflict(taskId: id, hash: hash, writer: nil))
        #expect(try write(req(.update, id: id, expect: "old", ["title": "Call"])).unchanged)
        #expect(try write(req(.update, id: id, expect: hash, ["title": "Call"])).unchanged)
        #expect(try write(req(.update, id: id, expect: hash, ["title": "Ring"])).unchanged == false)
        #expect(f.text("Errands.md").contains("Ring"))
        let now = f.tasks("Errands")[0].hash
        #expect(error { _ = try write(req(.complete, id: id, expect: "old")) } == .conflict(taskId: id, hash: now, writer: nil))
        #expect(error { _ = try write(req(.move, id: id, to: "Garden", expect: "old")) } == .conflict(taskId: id, hash: now, writer: nil))
        #expect(try write(req(.move, id: id, to: "Garden", expect: now)).unchanged == false)
        #expect(try write(req(.move, id: id, to: "Garden", expect: now)).unchanged)
    }

    @Test func aRestoreChecksTheHashOfTheDoneCopy() throws {
        let f = try Fixture(errands: closed)
        let write = f.writer(.folder)
        #expect(error { _ = try write(req(.restore, id: id, expect: "old")) } == .conflict(taskId: id, hash: f.tasks("Errands")[0].hash, writer: nil))
        #expect(try write(req(.restore, id: id, ["state": "in-progress"])).task?.state == .inProgress)
        #expect(try write(req(.restore, id: id, expect: "old")).unchanged)
        _ = try write(req(.complete, id: id))
        #expect(error { _ = try write(req(.restore, id: id, expect: "old")) } == .conflict(taskId: id, hash: f.done("Errands")[0].hash, writer: nil))
        #expect(try write(req(.restore, id: id, ["state": "done"])).task?.state == .open)
        #expect(f.done("Errands").isEmpty)
    }

    @Test func aCompletedTaskOnBothSidesIsSettled() throws {
        let f = try Fixture(errands: open)
        try Data(closed.utf8).write(to: f.kb.appendingPathComponent("Errands-done.md"))
        let write = f.writer(.folder)
        #expect(try write(req(.complete, id: id)).unchanged == false)
        #expect(f.tasks("Errands").isEmpty)
        #expect(try write(req(.complete, id: id)).unchanged)
        #expect(f.done("Errands").count == 1)
    }

    @Test func theDoneFileGetsAHeadingOnce() throws {
        let f = try Fixture(errands: "## A\n- [ ] One <!-- id:a1b2c3d4e5 -->\n- [ ] Two <!-- id:b1b2c3d4e5 -->\n## B\n- [ ] Three <!-- id:c1b2c3d4e5 -->\n")
        let write = f.writer(.folder)
        for id in ["a1b2c3d4e5", "b1b2c3d4e5", "c1b2c3d4e5"] { _ = try write(req(.complete, id: id)) }
        #expect(f.text("Errands-done.md").components(separatedBy: "\n").filter { $0.hasPrefix("## ") } == ["## A", "## B"])
        _ = try write(req(.restore, id: "a1b2c3d4e5"))
        #expect(f.text("Errands.md") == "## A\n- [ ] One <!-- id:a1b2c3d4e5 -->\n## B\n")
    }

    @Test func aFileThatCannotBeReadIsNamedAndNeverReplaced() throws {
        let f = try Fixture(errands: open)
        let write = f.writer(.folder), doneFile = f.kb.appendingPathComponent("Errands-done.md")
        try FileManager.default.createDirectory(at: doneFile, withIntermediateDirectories: true)
        #expect(error { _ = try write(req(.complete, id: id)) } == .unreadable(board: "Errands-done.md"))
        try FileManager.default.removeItem(at: doneFile)
        try Data("<!-- quadrant-board-format: 2 -->\n".utf8).write(to: doneFile)
        #expect(error { _ = try write(req(.complete, id: id)) } == .newerVersion(file: "Errands-done.md"))
        try Data("<!-- quadrant-board-format: 1 -->\n".utf8).write(to: doneFile)
        #expect(try write(req(.complete, id: id)).unchanged == false)
        try FileManager.default.removeItem(at: f.kb.appendingPathComponent("Garden.md"))
        #expect(error { _ = try write(req(.update, "Garden", id: id, ["title": "x"])) } == .unreadable(board: "Garden"))
    }

    @Test func eachWriteErrorHasItsClass() throws {
        for (fault, name) in [(WriteFault.diskFull, "diskFull"), (.crashBeforeReplace, "crashed")] {
            let f = try Fixture(errands: open)
            #expect(error { _ = try f.writer(.folder, fault: fault)(req(.update, id: id, ["title": "Ring"])) } == .writeFailed(errorClass: name))
        }
        let f = try Fixture(errands: open)
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: f.kb.path)
        #expect(error { _ = try f.writer(.folder)(req(.update, id: id, ["title": "Ring"])) } == .writeFailed(errorClass: "renameFailed"))
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: f.kb.path)
        #expect(FileWriter.temporaryURL(for: URL(fileURLWithPath: "/a/B.md")).lastPathComponent == ".B.quadrant-tmp")
        #expect(FileWriter.temporaryURL(for: URL(fileURLWithPath: "/a/day.json")).lastPathComponent == ".day.json.quadrant-tmp")
    }
}

@Suite("Edges of the board list") struct CatalogEdgeTests {
    func boards(_ json: String, files: [String] = []) throws -> [Board] {
        let folder = tempFolder("catalog")
        try Data(json.utf8).write(to: folder.appendingPathComponent("boards.json"))
        for name in files { try Data().write(to: folder.appendingPathComponent(name)) }
        return try BoardCatalog(kind: .kb, folder: folder).list(settings: Settings(), now: fixedNow).boards
    }

    @Test func everyFormOfTheListIsRead() throws {
        func ids(_ json: String) throws -> [String] { try boards(json).map { "\($0.id)|\($0.title)|\($0.file.lastPathComponent)" } }
        #expect(try ids(#"{"version": 1, "Errands": "Errands board", "Garden": "garden.md"}"#) == ["Errands|Errands board|Errands board.md", "Garden|Garden|garden.md"])
        #expect(try ids(#"["Errands", {"title": "Garden", "file": "g.md"}, "x.md"]"#) == ["Errands|Errands|Errands.md", "Garden|Garden|g.md", "2|2|x.md"])
        #expect(try ids(#"{"boards": [{"title": "Errands"}, {"key": "7", "name": "Seven"}, 5]}"#) == ["Errands|Errands|Errands.md", "Seven|Seven|Seven.md"])
        #expect(try ids(#"{"boards": {"e": {"title": "Errands"}}}"#) == ["e|Errands|Errands.md"])
        #expect(try ids(#"{"12": {"title": "Twelve"}}"#) == ["12|Twelve|Twelve.md"])
        #expect(try boards(#"{"e": {"title": "Errands"}}"#, files: ["e.md"])[0].file.lastPathComponent == "e.md")
        #expect(try boards(#"{"e": {"file": "/tmp/other.md"}}"#)[0].file.path == "/tmp/other.md")
        #expect(throws: StoreError.boardsListUnreadable) { try boards("{}") }
        #expect(throws: StoreError.boardsListUnreadable) { try boards("[") }
    }

    @Test func aFolderListsOnlyItsBoards() throws {
        let folder = tempFolder("folder")
        for name in ["B.md", "A.md", "A 2.md", "A-done.md", ".hidden.md", "notes.txt", "A-done 2.md", ".old.quadrant-tmp", ".new.quadrant-tmp"] { try Data().write(to: folder.appendingPathComponent(name)) }
        try FileManager.default.setAttributes([.modificationDate: fixedNow.addingTimeInterval(-61)], ofItemAtPath: folder.appendingPathComponent(".old.quadrant-tmp").path)
        try FileManager.default.setAttributes([.modificationDate: fixedNow.addingTimeInterval(-59)], ofItemAtPath: folder.appendingPathComponent(".new.quadrant-tmp").path)
        let catalog = BoardCatalog(kind: .folder, folder: folder)
        let list = try catalog.list(settings: Settings(), now: fixedNow)
        #expect(list.boards.map(\.id) == ["A 2", "A", "B"])
        #expect(list.boards.map(\.order) == [0, 1, 2])
        #expect(list.notices.map(\.kind) == ["maybeCopy"])
        #expect(!FileManager.default.fileExists(atPath: folder.appendingPathComponent(".old.quadrant-tmp").path))
        #expect(FileManager.default.fileExists(atPath: folder.appendingPathComponent(".new.quadrant-tmp").path))
        #expect(catalog.copyFiles(settings: Settings()).map(\.file) == ["A 2.md"])
        #expect(BoardCatalog(kind: .kb, folder: folder).copyFiles(settings: Settings()).isEmpty)
    }
}

@Suite("Edges of the timer rules") struct TimerEdgeTests {
    func status(ref: String? = nil, from: String? = "quadrant", started: String? = "2026-12-21T10:00:00+01:00") -> StintStatus {
        StintStatus(state: "running", phase: "focus", ends: at("2026-12-21T10:25:00+01:00"), from: from, ref: ref, started: started.map(at))
    }
    func linked(_ arm: ArmState = .running, requested: String? = nil, started: String? = nil) -> DayEntry {
        var e = slot(start: "10:00", minutes: 30, arm: arm)
        e.timer = TimerLink(requestedAt: requested.map(at), ref: nil, started: started.map(at))
        return e
    }

    @Test func aTimerBelongsToItsEntry() {
        #expect(TimerOwnership.owns(slot(start: "10:00", minutes: 30), status: status(ref: "m4n5p6q7r8")))
        #expect(!TimerOwnership.owns(slot(start: "10:00", minutes: 30), status: status(ref: "other")))
        #expect(TimerOwnership.owns(linked(requested: "2026-12-21T09:59:55+01:00"), status: status()))
        #expect(!TimerOwnership.owns(linked(requested: "2026-12-21T09:59:54+01:00"), status: status()))
        #expect(TimerOwnership.owns(linked(started: "2026-12-21T10:00:00+01:00"), status: status()))
        #expect(!TimerOwnership.owns(linked(started: "2026-12-21T10:00:01+01:00"), status: status()))
        #expect(!TimerOwnership.owns(linked(requested: "2026-12-21T10:00:00+01:00"), status: status(from: "other")))
        #expect(!TimerOwnership.owns(linked(requested: "2026-12-21T10:00:00+01:00"), status: status(started: nil)))
        var done = linked(started: "2026-12-21T10:00:00+01:00")
        done.done = true
        #expect(!TimerOwnership.owns(done, status: status()))
        #expect(TimerOwnership.owner(in: [done, slot("e2", start: "11:00", minutes: 30)], status: status(ref: "m4n5p6q7r8")) == nil)
        #expect(TimerOwnership.owner(in: [done, slot("e2", start: "11:00", minutes: 30, arm: .waiting)], status: status(ref: "m4n5p6q7r8"))?.entryId == "e2")
    }

    @Test func aFailedStopIsTriedOnlyForItsOwnTimer() {
        let p = ArmEngine.pendingStop(taskId: "m4n5p6q7r8", status: status())
        #expect(ArmEngine.isPendingTimer(p, status: status()))
        #expect(ArmEngine.isPendingTimer(p, status: status(ref: "m4n5p6q7r8")))
        #expect(!ArmEngine.isPendingTimer(p, status: status(ref: "other")))
        #expect(!ArmEngine.isPendingTimer(p, status: status(started: "2026-12-21T10:00:01+01:00")))
        #expect(!ArmEngine.isPendingTimer(p, status: status(from: "other")))
        #expect(!ArmEngine.isPendingTimer(ArmEngine.pendingStop(taskId: nil, status: status()), status: status(ref: "")))
    }

    @Test func theFirstArmedGoesFirstAndTheOthersWait() throws {
        var a = slot("e1", start: "10:00", minutes: 30, arm: .armed), b = slot("e2", task: "c2d3e4f5g6", start: "10:00", minutes: 30, arm: .armed)
        let c = slot("e3", task: "b7c8d9e0f1", start: "10:30", minutes: 30, arm: .armed), old = slot("e4", task: "p3q4r5s6t7", start: "09:30", minutes: 30, arm: .waiting)
        (a.armedAt, b.armedAt) = (at("2026-12-21T09:30:00+01:00"), at("2026-12-21T09:00:00+01:00"))
        let w = try ArmWorld(entries: [a, b, c, old])
        try w.engine.tick()
        #expect(["e1", "e2", "e3", "e4"].map { w.entry($0).arm } == [.waiting, .running, .armed, .missed])
        #expect(w.timer.requests.count == 1)
        try w.engine.tick()
        #expect(w.entry("e1").arm == .waiting)
        #expect(w.entry("e2").arm == .running)
        w.timer.status = .status(StintStatus(state: "idle"))
        w.clock.set(at("2026-12-21T10:30:00+01:00"))
        try w.engine.tick()
        #expect(["e1", "e2", "e3"].map { w.entry($0).arm } == [.missed, .ended, .running])
    }

    @Test func anotherTimerMakesTheSlotWait() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30, arm: .armed)])
        w.timer.status = .status(status(from: "stint"))
        try w.engine.tick()
        #expect(w.entry().arm == .waiting)
        #expect(w.timer.requests.isEmpty)
    }

    @Test func theShownStateFollowsTheTimer() throws {
        let w = try ArmWorld(entries: [])
        let ours = StatusRead.status(status(ref: "m4n5p6q7r8")), idle = StatusRead.status(StintStatus(state: "idle"))
        func shown(_ arm: ArmState, _ start: String, _ read: StatusRead, done: Bool = false) -> ArmState {
            var e = slot(start: start, minutes: 30, arm: arm)
            e.done = done
            return w.engine.shownArm(e, read: read)
        }
        #expect(shown(.requested, "10:00", ours) == .running)
        #expect(shown(.requested, "10:00", idle) == .requested)
        #expect(shown(.running, "10:00", ours) == .running)
        #expect(shown(.running, "10:00", idle) == .ended)
        #expect(shown(.running, "10:00", .unreadable) == .running)
        #expect(shown(.armed, "09:30", idle) == .missed)
        #expect(shown(.armed, "09:31", idle) == .armed)
        #expect(shown(.waiting, "09:30", idle) == .missed)
        #expect(shown(.missed, "10:00", ours) == .missed)
        #expect(shown(.armed, "10:00", ours, done: true) == .unarmed)
    }

    @Test func anUnplannedTasksTimerStopsOnlyByItsRef() throws {
        let w = try ArmWorld(entries: [])
        let day = LocalDate("2026-12-21")!
        w.timer.status = .status(status(ref: "other"))
        #expect(w.engine.stopTimerOfTask("m4n5p6q7r8", date: day).effects.isEmpty)
        w.timer.status = .status(status(ref: "m4n5p6q7r8"))
        w.timer.stopAnswer = .noAnswer
        #expect(w.engine.stopTimerOfTask("m4n5p6q7r8", date: day).notices.first?.message.hasSuffix("no answer") == true)
        w.timer.stopAnswer = .accepted
        #expect(w.engine.stopTimerOfTask("m4n5p6q7r8", date: day).effects.map(\.kind) == [.timerStopped])
        #expect(w.engine.stopTimerOfTask("m4n5p6q7r8", date: day).effects.isEmpty)
    }

    @Test func aFailedDisarmKeepsTheLinkAndRemembersTheStop() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        #expect(w.entry().timer?.ref == "m4n5p6q7r8")
        w.timer.stopAnswer = .failed(errorClass: "exit1", message: "locked")
        let r = try w.engine.disarm(entryId: "e1")
        #expect(r.failure == "exit1")
        #expect(w.entry().timer != nil)
        #expect(w.state.readDay().extraTop["pendingStop"] != nil)
        w.timer.stopAnswer = .accepted
        let stops = w.timer.requests.count
        w.engine.retryPendingStop()
        w.engine.retryPendingStop()
        #expect(w.timer.requests.count == stops + 1)
        #expect(w.state.readDay().extraTop["pendingStop"] == nil)
        _ = try w.engine.start(entryId: "e1")
        #expect(try w.engine.disarm(entryId: "e1").failure == nil)
        #expect(w.entry().timer == nil)
        #expect(w.state.readDay().extraTop["pendingStop"] == nil)
        #expect(try w.engine.disarm(entryId: "e1").wasArmed == false)
    }

    @Test func onContractOneTheRequestHasNoRefAndNoBreak() throws {
        let w = try ArmWorld(contract: 1, entries: [slot(start: "10:00", minutes: 60)])
        _ = try w.engine.start(entryId: "e1")
        #expect(w.timer.requests == ["start until=2026-12-21T10:55+01:00 break=- ref=-"])
        #expect(w.entry().timer?.ref == nil)
        #expect(StartRequest.pomodoro(now: fixedNow, focusMinutes: 25, breakMinutes: 5, contract: 1).breakUntil == nil)
        #expect(StartRequest.pomodoro(now: fixedNow, focusMinutes: 25, breakMinutes: 5, contract: 2).breakUntil == fixedNow.addingTimeInterval(1800))
        #expect(w.engine.events.contains { $0.event == "stintRequest" && $0.error?.hasPrefix("start:accepted:") == true })
    }

    @Test func theSchedulerLooksOnlyAtOpenEntries() throws {
        var done = slot("e1", start: "10:00", minutes: 30, arm: .waiting), gone = slot("e2", task: "c2d3e4f5g6", start: "09:00", minutes: 30, arm: .armed)
        done.done = true
        gone.done = true
        let w = try ArmWorld(entries: [done, gone])
        let p = AppScheduler(engine: w.engine).pass()
        #expect(!p.hasWaiting)
        #expect(p.events.isEmpty)
        #expect(w.timer.requests.isEmpty)
        #expect(p.next == at("2026-12-22T00:00:00+01:00"))
        #expect(AppScheduler(engine: w.engine).completeOutside(["m4n5p6q7r8": "x"]).events.isEmpty)
        #expect(w.entry("e1").title == "Pay the invoice")
    }

    @Test func aStaleStatusIsReported() throws {
        let w = try ArmWorld(entries: [])
        var s = status()
        s.state = "paused"
        s.updated = at("2026-12-21T09:50:00+01:00")
        #expect(s.activity(now: fixedNow, stintProcessRuns: false) == .active) // exactly 10 minutes
        s.updated = at("2026-12-21T09:49:59+01:00")
        w.timer.status = .status(s)
        w.timer.processRuns = false
        #expect(AppScheduler(engine: w.engine).pass().events.contains(.stale))
        w.timer.processRuns = true
        #expect(!AppScheduler(engine: ArmEngine(state: w.state, service: w.timer, settings: Settings(), clock: w.clock, source: "t")).pass().events.contains(.stale))
    }
}

@Suite("Edges of rules, trust and views") struct RuleEdgeTests {
    func refused(_ change: (inout TaskItem) -> Void) -> Bool {
        var t = TaskItem(title: "A", boardId: "B")
        change(&t)
        do { try TaskValidation.task(t, quadrants: Settings().quadrants); return false } catch { return true }
    }

    @Test func listLimitsAreExact() {
        let x = { (n: Int) in String(repeating: "x", count: n) }
        #expect(!refused { $0.notes = [x(1000)] })
        #expect(refused { $0.notes = [x(1001)] })
        #expect(refused { $0.notes = ["a\nb"] })
        #expect(!refused { $0.subtasks = [Subtask(text: x(200), done: false)] })
        #expect(refused { $0.subtasks = [Subtask(text: x(201), done: false)] })
        #expect(refused { $0.subtasks = [Subtask(text: "", done: false)] })
        #expect(refused { $0.subtasks = [Subtask(text: "a\nb", done: false)] })
        #expect(TaskValidation.quadrantKey("Low") == "#low")
        #expect(TaskValidation.quadrantKey("#Low") == "#low")
        #expect(InputGrammar.duration("1h30m") == 90)
        for bad in ["", "h", "1h30", "90mx", "-5", "m"] { #expect(InputGrammar.duration(bad) == nil, "\(bad)") }
    }

    @Test func aFolderOthersMayWriteIsNotTrusted() throws {
        let folder = tempFolder("trust")
        let file = folder.appendingPathComponent("tool")
        try Data("x".utf8).write(to: file)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
        func mode(_ m: Int) throws -> CommandTrust.Verdict {
            try #require(chmod(folder.path, mode_t(m)) == 0)
            return CommandTrust.check(file.path)
        }
        #expect(try mode(0o755) == .trusted)
        #expect(try mode(0o777) == .notTrusted)
        #expect(try mode(0o1777) == .trusted)
        #expect(try mode(0o775) == .trusted) // the folder is the user's own
        #expect(CommandTrust.check(folder.path) == .notTrusted)
        #expect(CommandTrust.check("tool") == .notTrusted)
    }

    @Test func ordersAreStable() {
        func task(_ title: String, due: String? = nil, done: String? = nil, file: Bool = false, key: String? = "#urgent") -> TaskItem {
            var t = TaskItem(id: nil, title: title, boardId: "B")
            t.due = due.flatMap { LocalDate($0) }
            t.quadrantKey = key
            t.inDoneFile = file
            if let done { t.state = .done; t.completedAt = CompletedAt(date: at(done), offset: 3600) }
            return t
        }
        let list = [task("c"), task("b", due: "2026-12-22"), task("d", due: "2026-12-22"), task("a", due: "2026-12-21")]
        #expect(TaskOrder.byDue(list.enumerated().map { ($0.element, $0.offset) }).map(\.title) == ["a", "b", "d", "c"])
        var copy = task("board copy", done: "2026-12-21T09:00:00+01:00"), filed = task("file copy", done: "2026-12-21T09:30:00+01:00", file: true)
        copy.id = "c2d3e4f5g6"
        filed.id = "c2d3e4f5g6"
        let newer = task("newer", done: "2026-12-21T09:45:00+01:00")
        #expect(DoneList.build([copy, filed, newer], now: fixedNow, windowHours: 24).map(\.title) == ["newer", "file copy"])
        let home = MatrixView.homeList(boards: [[task("x"), task("done", done: "2026-12-21T09:00:00+01:00"), task("none", key: nil)]], quadrants: Settings().quadrants, horizon: Horizon(days: nil), today: LocalDate("2026-12-21")!)
        #expect(home.tasks.map(\.title) == ["x"])
    }

    @Test func onlyFiveDamagedFilesAreKept() throws {
        let root = tempFolder("bad")
        let store = StateStore(root: root, clock: FixedClock(fixedNow, zone: brussels))
        store.ensureFolder()
        for n in 1...7 {
            try Data("{ broken \(n)".utf8).write(to: root.appendingPathComponent("day.json"))
            _ = store.readDay()
        }
        try Data("{ broken".utf8).write(to: root.appendingPathComponent("settings.json"))
        _ = store.readSettings()
        let names = try FileManager.default.contentsOfDirectory(atPath: root.path)
        #expect(names.count { $0.hasPrefix("day.bad-") } == 5)
        #expect(names.count { $0.hasPrefix("settings.bad-") } == 1)
        let messages = store.takeNotices().map(\.message)
        #expect(messages.count == 8)
        #expect(messages.first != messages.last)
    }

    @Test func theSourceOfACallIsNamed() {
        #expect(Workspace.source(option: "app", environment: ["QUADRANT_APP_CALL": "1"]) == "app")
        #expect(Workspace.source(option: "app", environment: [:]) == "cli:app")
        #expect(Workspace.source(option: "nightly", environment: ["QUADRANT_APP_CALL": "1"]) == "cli:nightly")
        #expect(Workspace.source(option: "a b", environment: [:]) == "cli:cli")
    }

    @Test func aWriteThatIsAlreadyThereCounts() throws {
        let (ws, _) = try folderWorkspace(["A.md": "- [ ] Call <!-- id:c2d3e4f5g6 -->\n- [x] Old (done 2026-12-21T09:00+01:00) <!-- id:d2d3e4f5g6 -->\n", "B.md": "- [ ] Rose <!-- id:e2d3e4f5g6 -->\n", "A-done.md": "- [x] Gone (done 2026-12-21T09:00+01:00) <!-- id:f2d3e4f5g6 -->\n"])
        let all = try ws.boards(), a = all[0]
        func there(_ op: WriteRequest.Op, _ id: String, to: String? = nil, _ fields: [String: Any] = [:]) -> Bool {
            ws.alreadyApplied(req(op, "A", id: id, to: to, fields), board: a, boards: all) != nil
        }
        #expect(there(.update, "c2d3e4f5g6", ["title": "Call"]))
        #expect(!there(.update, "c2d3e4f5g6", ["title": "Ring"]))
        #expect(there(.move, "e2d3e4f5g6", to: "B"))
        #expect(!there(.move, "c2d3e4f5g6", to: "B"))
        #expect(there(.complete, "f2d3e4f5g6"))
        #expect(!there(.complete, "c2d3e4f5g6"))
        #expect(there(.restore, "c2d3e4f5g6"))
        #expect(!there(.restore, "d2d3e4f5g6"))
        #expect(!there(.restore, "e2d3e4f5g6"))
    }

    @Test func theWriterOfAHashIsFoundInTheLog() throws {
        let (ws, _) = try folderWorkspace(["A.md": ""])
        let log = EventLog(stateRoot: ws.state.root)
        for (event, task, hash, source) in [("write", "t1", "h1", "cli:a"), ("conflict", "t1", "h2", "cli:b"), ("write", "t2", "h2", "cli:c"), ("write", "t1", "h2", "cli:d")] {
            var e = LogEvent(event: event, source: source, taskId: task, hash: hash)
            e.t = fixedNow
            #expect(log.append(e, zone: brussels))
        }
        #expect(ws.writer(ofHash: "h2", taskId: "t1") == "cli:d")
        #expect(ws.writer(ofHash: "h1", taskId: "t1") == "cli:a")
        #expect(ws.writer(ofHash: "h9", taskId: "t1") == nil)
    }
}
