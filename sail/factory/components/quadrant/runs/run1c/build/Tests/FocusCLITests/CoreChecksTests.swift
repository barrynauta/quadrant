import Foundation
import Testing
@testable import FocusCLIKit
@testable import QuadrantCore

/// A KB write command that does only what I5 requires at the least: it answers a hash mismatch
/// with exit 3 and never compares the change itself, and it counts its calls. The core then has
/// to do the W1 compare, the id check of `add` and the format check (5.5).
final class NaiveKB: KBWriter, @unchecked Sendable {
    let folder: URL
    var calls: [WriteRequest.Op] = []
    init(folder: URL) { self.folder = folder }

    func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        calls.append(request.op)
        let zone = TimeZone(identifier: "Europe/Brussels")!
        if let expect = request.expect, let id = request.id {
            let content = BoardReader(zone: zone).read(board, checkDownload: false)
            if let t = content.tasks.first(where: { $0.id == id }), t.hash != expect {
                throw .conflict(taskId: id, hash: t.hash, writer: nil)
            }
        }
        let boards = ["Errands", "Garden", "Books"].map {
            Board(id: $0, title: $0, file: folder.appendingPathComponent("\($0).md"), doneFile: folder.appendingPathComponent("\($0)-done.md"), order: 0)
        }
        let now = TimeMath.parseISO("2026-12-21T10:00:00+01:00")!.date
        return try BoardEngine(boards: boards, zone: zone, now: { now }, writer: FileWriter(), lockWait: 0.5).perform(request)
    }
}

@Suite("core checks around the KB write command", .serialized) struct CoreChecksTests {
    func world() throws -> (CLIWorld, NaiveKB) {
        let w = try CLIWorld()
        return (w, NaiveKB(folder: w.root.appendingPathComponent("kb")))
    }

    func run(_ w: CLIWorld, _ kb: NaiveKB, _ args: [String]) -> RunResult {
        var env = RunEnvironment(environment: w.environment, currentDirectory: w.root.path)
        env.kbWriterFactory = { _, _ in kb }
        return FocusCLI.run(args, env)
    }

    func append(_ w: CLIWorld, _ name: String, _ line: String) throws {
        let url = w.root.appendingPathComponent("kb/\(name)")
        try (w.file("kb/\(name)") + line + "\n").write(to: url, atomically: true, encoding: .utf8)
    }

    @Test func aLostAnswerRetriedIsSuccessNotAConflict() throws {
        let (w, kb) = try world()
        try append(w, "Garden.md", "- [ ] Task X <!-- id:xxxxxxxxxx -->")
        let h = TaskHash.of(lines: ["- [ ] Task X <!-- id:xxxxxxxxxx -->"])
        // US-43 AC5: the title retry
        #expect(run(w, kb, ["edit", "xxxxxxxxxx", "--title", "My title", "--expect", h]).exitCode == 0)
        let after = w.file("kb/Garden.md")
        let again = run(w, kb, ["edit", "xxxxxxxxxx", "--title", "My title", "--expect", h])
        #expect(again.exitCode == 0)
        #expect(again.stdout.contains("already holds this change"))
        #expect(w.file("kb/Garden.md") == after)
        // US-43 AC6: the additive retry keeps the note once
        let h2 = TaskHash.of(lines: ["- [ ] My title <!-- id:xxxxxxxxxx -->"])
        #expect(run(w, kb, ["edit", "xxxxxxxxxx", "--add-note", "Call first", "--expect", h2]).exitCode == 0)
        #expect(run(w, kb, ["edit", "xxxxxxxxxx", "--add-note", "Call first", "--expect", h2]).exitCode == 0)
        #expect(w.file("kb/Garden.md").components(separatedBy: "note: Call first").count == 2)
        // a real conflict stays a conflict
        let r = run(w, kb, ["edit", "xxxxxxxxxx", "--title", "Other", "--expect", h])
        #expect(r.exitCode == 3)
    }

    @Test func anAddWithAStoredIdWritesNothing() throws {
        let (w, kb) = try world()
        #expect(run(w, kb, ["add", "Buy stamps", "--id", "bbbbbbbbbb", "--board", "Errands"]).exitCode == 0)
        let before = w.file("kb/Errands.md")
        let calls = kb.calls.count
        let r = run(w, kb, ["add", "Buy stamps", "--id", "bbbbbbbbbb", "--board", "Errands"])
        #expect(r.exitCode == 0)
        #expect(r.stdout == "bbbbbbbbbb already exists on Errands; nothing was added.\n")
        #expect(w.file("kb/Errands.md") == before)
        #expect(kb.calls.count == calls)
    }

    @Test func aNewerBoardFormatRefusesEveryWrite() throws {
        let (w, kb) = try world()
        let url = w.root.appendingPathComponent("kb/Errands.md")
        try ("<!-- quadrant-board-format: 2 -->\n" + w.file("kb/Errands.md")).write(to: url, atomically: true, encoding: .utf8)
        let before = w.file("kb/Errands.md")
        let r = run(w, kb, ["add", "Buy milk", "--board", "Errands"])
        #expect(r.exitCode == 5)
        #expect(r.stderr.contains("newer"))
        #expect(run(w, kb, ["edit", "7f3k9x2m4q", "--title", "New"]).exitCode == 5)
        #expect(run(w, kb, ["move", "r5s6t7v8w9", "--board", "Errands"]).exitCode == 5)
        #expect(w.file("kb/Errands.md") == before)
        #expect(kb.calls.isEmpty)
    }

    @Test func aTaskBlockOver16KBIsRefused() throws {
        let (w, kb) = try world()
        var args = ["add", "Limit task"]
        for _ in 0..<17 { args += ["--note", String(repeating: "n", count: 1000)] }
        let r = run(w, kb, args)
        #expect(r.exitCode == 4)
        #expect(kb.calls.isEmpty)
        var fits = ["add", "Fits"]
        for _ in 0..<15 { fits += ["--note", String(repeating: "n", count: 1000)] }
        #expect(run(w, kb, fits).exitCode == 0)
    }

    @Test func aFirstSeenTimeIsWrittenWithTheNextWrite() throws {
        let (w, kb) = try world()
        try append(w, "Errands.md", "- [x] Task X <!-- id:xxxxxxxxxx -->")
        w.environment["QUADRANT_NOW"] = "2026-12-21T08:00:00+01:00"
        #expect(run(w, kb, ["show", "xxxxxxxxxx"]).stdout.contains("2026-12-21 08:00"))
        w.environment["QUADRANT_NOW"] = "2026-12-21T20:00:00+01:00"
        #expect(run(w, kb, ["show", "xxxxxxxxxx"]).stdout.contains("2026-12-21 08:00"))
        #expect(run(w, kb, ["edit", "xxxxxxxxxx", "--add-note", "n"]).exitCode == 0)
        #expect(w.file("kb/Errands.md").contains("- [x] Task X (done 2026-12-21T08:00+01:00) <!-- id:xxxxxxxxxx -->\n  note: n\n"))
        #expect(!w.file("state/day.json").contains("xxxxxxxxxx"))
    }

    @Test func aMoveJournalsBeforeTheCallAndReadsSettleCopies() throws {
        let (w, kb) = try world()
        // a move that succeeds leaves no journal entry behind
        #expect(run(w, kb, ["move", "7f3k9x2m4q", "--board", "Books"]).exitCode == 0)
        #expect(!w.file("state/day.json").contains("\"op\":\"move\""))
        // an interrupted move: the journal names Garden, the task is open on both boards
        let line = "- [ ] Pay the invoice #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:m4n5p6q7r8 -->"
        try append(w, "Garden.md", line)
        var plan = StateStore(root: w.root.appendingPathComponent("state"), clock: FixedClock(Date(), zone: .gmt), writer: FileWriter()).readDay()
        plan.moveJournal.append(MoveJournalEntry(taskId: "m4n5p6q7r8", fromBoard: "Errands", toBoard: "Garden", op: "move", at: Date()))
        _ = try StateStore(root: w.root.appendingPathComponent("state"), clock: FixedClock(Date(), zone: .gmt), writer: FileWriter())
            .updateDay(wait: 1) { $0.moveJournal = plan.moveJournal }
        // Errands changed last, but the journal wins
        let errands = w.root.appendingPathComponent("kb/Errands.md")
        try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(60)], ofItemAtPath: errands.path)
        let r = run(w, kb, ["list", "--json"])
        let tasks = (w.json(r)["tasks"] as? [[String: Any]] ?? []).filter { $0["id"] as? String == "m4n5p6q7r8" }
        #expect(tasks.count == 1)
        #expect(tasks.first?["board"] as? String == "Garden")
        #expect(!w.file("kb/Errands.md").contains("m4n5p6q7r8"))
    }

    @Test func dayDropsQuickItemsOfEarlierDays() throws {
        let (w, kb) = try world()
        #expect(run(w, kb, ["day"]).exitCode == 0)
        let url = w.root.appendingPathComponent("state/day.json")
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        var entries = o["entries"] as? [[String: Any]] ?? []
        entries.append(["entryId": "q9", "kind": "quick", "title": "Lunch", "date": "2026-12-21", "startMinute": 720, "lengthMinutes": 30, "arm": "unarmed"])
        o["entries"] = entries
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        w.environment["QUADRANT_NOW"] = "2026-12-22T00:01:00+01:00"
        let r = run(w, kb, ["day", "--date", "2026-12-21"])
        #expect(r.exitCode == 0)
        #expect(!r.stdout.contains("Lunch"))
        #expect(!w.file("state/day.json").contains("Lunch"))
    }

    @Test func doneStopsATimerWhoseRefIsTheTask() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        let status = #"{"contract": 2, "state": "running", "phase": "focus", "task": "Call the plumber", "from": "quadrant", "ref": "c2d3e4f5g6", "started": "2026-12-21T09:30:00+01:00", "ends": "2026-12-21T10:20:00+01:00", "updated": "2026-12-21T09:59:00+01:00"}"#
        w.script("status.json", status)
        let r = w.run("done", "c2d3e4f5g6", "--json")
        #expect(r.exitCode == 0)
        let effects = w.json(r)["effects"] as? [[String: Any]] ?? []
        #expect(effects.contains { $0["kind"] as? String == "timerStopped" })
        #expect(w.file("standin/stint-requests.jsonl").components(separatedBy: "\"stop\"").count == 2)
    }

    func running(_ ref: String?, from: String = "quadrant", task: String = "Call the plumber") -> String {
        let r = ref.map { "\"ref\": \"\($0)\", " } ?? ""
        return #"{"contract": 2, "state": "running", "phase": "focus", "task": ""# + task + #"", "from": ""# + from + #"", "# + r
            + #""started": "2026-12-21T09:30:00+01:00", "ends": "2026-12-21T10:20:00+01:00", "updated": "2026-12-21T09:59:00+01:00"}"#
    }

    func stops(_ w: CLIWorld) -> Int { w.file("standin/stint-requests.jsonl").components(separatedBy: "[\"stop\"]").count - 1 }

    @Test func anUndecodableDoneFileIsUnreadableNotEmpty() throws {
        let w = try CLIWorld()
        try Data([0x2D, 0x20, 0x5B, 0x78, 0x5D, 0x20, 0xFF, 0xFE, 0x0A]).write(to: w.root.appendingPathComponent("kb/Errands-done.md"))
        let r = w.run("completed", "--json")
        #expect(r.exitCode == 5)
        #expect(r.stderr.contains("\"class\":\"unreadable\""))
    }

    @Test func aRetriedStopLeavesATimerThatIsNotQuadrantsOwn() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        w.script("status.json", running("c2d3e4f5g6"))
        w.script("stint-script.json", #"{"contract": 2, "stop": {"answer": "fail", "exit": 1, "message": "status file locked"}}"#)
        #expect(w.run("done", "c2d3e4f5g6").exitCode == 0)
        #expect(stops(w) == 1)
        // by the next status read another app runs a timer of its own
        w.script("stint-script.json", #"{"contract": 2}"#)
        w.script("status.json", running(nil, from: "other-app", task: "Something else"))
        #expect(w.run("status").exitCode == 0)
        #expect(stops(w) == 1)
        #expect(!w.file("state/day.json").contains("pendingStop"))
    }

    @Test func aRetriedStopStopsTheTimerItWasMeantFor() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        w.script("status.json", running("c2d3e4f5g6"))
        w.script("stint-script.json", #"{"contract": 2, "stop": {"answer": "fail", "exit": 1, "message": "status file locked"}}"#)
        #expect(w.run("done", "c2d3e4f5g6").exitCode == 0)
        w.script("stint-script.json", #"{"contract": 2}"#)
        #expect(w.run("status").exitCode == 0)
        #expect(stops(w) == 2)
    }

    @Test func doneOnADoneTaskStillStopsItsTimerAndMarksItsEntry() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        // the task was ticked off outside focus while its timer runs
        let url = w.root.appendingPathComponent("kb/Errands.md")
        try w.file("kb/Errands.md").replacingOccurrences(of: "- [ ] Call the plumber", with: "- [x] Call the plumber (done 2026-12-21T09:50+01:00)")
            .write(to: url, atomically: true, encoding: .utf8)
        w.script("status.json", running("c2d3e4f5g6"))
        let r = w.run("done", "c2d3e4f5g6", "--json")
        #expect(r.exitCode == 0)
        #expect(stops(w) == 1)
        let day = w.json(w.run("day", "--json"))
        let entry = (day["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }
        #expect(entry?["state"] as? String == "done")
        #expect(entry?["arm"] as? String == "unarmed")
    }

    @Test func anEntryLeftInRequestedBecomesRunning() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        let url = w.root.appendingPathComponent("state/day.json")
        // planning a running slot arms it; a lost answer to the start request leaves it in requested
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        o["entries"] = (o["entries"] as? [[String: Any]] ?? []).map { e in
            var e = e
            if e["taskId"] as? String == "c2d3e4f5g6" { e["arm"] = "requested" }
            return e
        }
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        #expect(w.file("state/day.json").contains("requested"))
        w.script("status.json", running("c2d3e4f5g6"))
        let day = w.json(w.run("day", "--json"))
        let entry = (day["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }
        #expect(entry?["arm"] as? String == "running")
        let stored = (JSONRead.object(try Data(contentsOf: url))?["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }
        #expect(stored?["arm"] as? String == "running")
    }

    @Test func aNewIdTheCommandDidNotStoreIsNotClaimed() throws {
        let (w, _) = try world()
        final class NoIdKB: KBWriter, @unchecked Sendable {
            func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult { WriteResult(task: nil, unchanged: true) }
        }
        try "- [ ] First title <!-- id:7f3k9x2m4q -->\n".write(to: w.root.appendingPathComponent("kb/Errands.md"), atomically: true, encoding: .utf8)
        Thread.sleep(forTimeInterval: 0.05)
        try "- [ ] Second title <!-- id:7f3k9x2m4q -->\n".write(to: w.root.appendingPathComponent("kb/Garden.md"), atomically: true, encoding: .utf8)
        var env = RunEnvironment(environment: w.environment, currentDirectory: w.root.path)
        env.kbWriterFactory = { _, _ in NoIdKB() }
        let r = FocusCLI.run(["list", "--json"], env)
        #expect(r.exitCode == 0)
        #expect(!r.stderr.contains("now has the id"))
        #expect(r.stderr.contains("cannot give a new id, so both are listed"))
    }

    @Test func statusSaysNotInstalledWhenTheProgramIsGone() throws {
        let w = try CLIWorld()
        let url = w.root.appendingPathComponent("state/settings.json")
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        o["stintCommand"] = w.root.path + "/gone/stint"
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        w.script("status.json", running("c2d3e4f5g6"))
        let r = w.run("status")
        #expect(r.stdout.hasPrefix("Timer: Stint is not installed"))
        #expect((w.json(w.run("status", "--json"))["timer"] as? [String: Any])?["state"] as? String == "notInstalled")
    }

    @Test func helpForOneCommandIsThatCommandsHelp() throws {
        let w = try CLIWorld()
        let a = w.run("help", "add"), b = w.run("add", "--help")
        #expect(a.exitCode == 0)
        #expect(a.stdout == b.stdout)
        #expect(w.run("help", "boards", "hide").stdout == w.run("boards", "hide", "--help").stdout)
        #expect(w.run("help").stdout == w.run("--help").stdout)
        #expect(w.run("help", "nosuch").exitCode == 1)
    }

    @Test func stateAndDoneFilesThatCannotBeReadAreNeverReplaced() throws {
        let w = try CLIWorld()
        let day = w.root.appendingPathComponent("state/day.json")
        let before = try Data(contentsOf: day)
        chmod(day.path, 0)
        defer { chmod(day.path, 0o600) }
        let r = w.run("plan", "c2d3e4f5g6", "--at", "14:00", "--length", "30")
        #expect(r.exitCode == 5)
        #expect(r.stderr.contains("day.json"))
        chmod(day.path, 0o600)
        #expect(try Data(contentsOf: day) == before)
        let done = w.root.appendingPathComponent("kb/Errands-done.md")
        let doneBefore = try Data(contentsOf: done)
        chmod(done.path, 0)
        let d = w.run("done", "c2d3e4f5g6")
        chmod(done.path, 0o644)
        #expect(d.exitCode == 5)
        #expect(d.stderr.contains("Errands-done.md"))
        #expect(try Data(contentsOf: done) == doneBefore)
        #expect(w.file("kb/Errands.md").contains("- [ ] Call the plumber"))
        let settings = w.root.appendingPathComponent("state/settings.json")
        chmod(settings.path, 0)
        let s = w.run("list")
        chmod(settings.path, 0o600)
        #expect(s.exitCode == 5)
        #expect(s.stderr.contains("settings.json"))
    }

    @Test func aRequestStintNeverSawIsMissedAndNotRequestedAgain() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        let url = w.root.appendingPathComponent("state/day.json")
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        o["entries"] = (o["entries"] as? [[String: Any]] ?? []).map { e in
            var e = e
            if e["taskId"] as? String == "c2d3e4f5g6" { e["arm"] = "requested" }
            return e
        }
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        let r = w.run("day", "--json")
        let entry = (w.json(r)["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }
        #expect(entry?["arm"] as? String == "missed")
        #expect(r.stderr.contains("marked missed"))
        #expect(w.run("status").exitCode == 0)
        #expect(!w.file("standin/stint-requests.jsonl").contains("start"))
        #expect(w.file("state/log/events.jsonl").contains("slotMissed"))
    }

    /// A KB command that never compares `expect`, and that sees an outside edit of the task before its
    /// writes: it completes or moves the edited task and reports success.
    final class BlindKB: KBWriter, @unchecked Sendable {
        let inner: NaiveKB
        var edited = false
        init(folder: URL) { inner = NaiveKB(folder: folder) }
        func perform(_ requestIn: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
            var request = requestIn
            if !edited, request.op == .complete || request.op == .move {
                edited = true
                let url = board.file
                let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
                try? text.replacingOccurrences(of: "Call the plumber", with: "Call the plumber edited outside").write(to: url, atomically: true, encoding: .utf8)
            }
            request.expect = nil
            return try inner.perform(request, board: board)
        }
    }

    @Test func doneAfterAnOutsideEditIsAConflictAndLosesNothing() throws {
        let w = try CLIWorld()
        let kb = BlindKB(folder: w.root.appendingPathComponent("kb"))
        var env = RunEnvironment(environment: w.environment, currentDirectory: w.root.path)
        env.kbWriterFactory = { _, _ in kb }
        let r = FocusCLI.run(["done", "c2d3e4f5g6"], env)
        #expect(r.exitCode == 3)
        #expect(w.file("kb/Errands.md").contains("- [ ] Call the plumber edited outside"))
        #expect(!w.file("kb/Errands-done.md").contains("c2d3e4f5g6"))
        // the user runs it again
        #expect(FocusCLI.run(["done", "c2d3e4f5g6"], env).exitCode == 0)
        #expect(w.file("kb/Errands-done.md").contains("Call the plumber edited outside"))
    }

    @Test func moveAfterAnOutsideEditIsAConflictAndLosesNothing() throws {
        let w = try CLIWorld()
        let kb = BlindKB(folder: w.root.appendingPathComponent("kb"))
        var env = RunEnvironment(environment: w.environment, currentDirectory: w.root.path)
        env.kbWriterFactory = { _, _ in kb }
        let r = FocusCLI.run(["move", "c2d3e4f5g6", "--board", "Garden"], env)
        #expect(r.exitCode == 3)
        #expect(w.file("kb/Errands.md").contains("Call the plumber edited outside"))
        #expect(!w.file("kb/Garden.md").contains("c2d3e4f5g6"))
        #expect(!w.file("state/day.json").contains("\"toBoard\""))
        #expect(FocusCLI.run(["move", "c2d3e4f5g6", "--board", "Garden"], env).exitCode == 0)
        #expect(w.file("kb/Garden.md").contains("Call the plumber edited outside"))
    }

    @Test func aStartRequestInFlightIsNotMarkedMissed() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "09:30", "--length", "60").exitCode == 0)
        let url = w.root.appendingPathComponent("state/day.json")
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        var entryId = ""
        o["entries"] = (o["entries"] as? [[String: Any]] ?? []).map { e in
            var e = e
            if e["taskId"] as? String == "c2d3e4f5g6" { e["arm"] = "requested"; entryId = e["entryId"] as? String ?? "" }
            return e
        }
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        // another process holds the in-flight marker while it waits for Stint
        let marker = FileLock(url: w.root.appendingPathComponent("state/request-\(entryId).lock"))
        #expect(marker.acquire(wait: 0))
        let held = w.json(w.run("day", "--json"))
        #expect((held["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }?["arm"] as? String == "requested")
        marker.release()
        let after = w.json(w.run("day", "--json"))
        #expect((after["entries"] as? [[String: Any]] ?? []).first { $0["taskId"] as? String == "c2d3e4f5g6" }?["arm"] as? String == "missed")
    }
}
