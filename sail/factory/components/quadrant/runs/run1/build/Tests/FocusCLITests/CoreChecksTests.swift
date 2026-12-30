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
}
