import Foundation
import Testing
@testable import FocusCLIKit
@testable import QuadrantCore

/// FD13 (a task open on its board and also in the done file) and FD9 (a done entry on the plan).
@Suite("double state and done entries", .serialized) struct DoubleStateTests {
    static let id = "m4n5p6q7r8"

    /// Errands holds the task open; its done file holds it too, with another text.
    func world(folder: Bool = false) throws -> CLIWorld {
        let w = try CLIWorld()
        if folder { #expect(w.run("backend", "set", "folder", w.root.appendingPathComponent("kb").path).exitCode == 0) }
        let url = w.root.appendingPathComponent("kb/Errands-done.md")
        try (w.file("kb/Errands-done.md") + "- [x] Pay the bill (done 2026-12-21T09:30+01:00) <!-- id:\(Self.id) -->\n").write(to: url, atomically: true, encoding: .utf8)
        return w
    }

    func copies(_ w: CLIWorld) -> [Int] { ["Errands.md", "Errands-done.md"].map { w.file("kb/\($0)").components(separatedBy: Self.id).count - 1 } }
    func ids(_ w: CLIWorld, _ r: RunResult) -> [String] { (w.json(r)["tasks"] as? [[String: Any]] ?? []).compactMap { $0["id"] as? String } }

    @Test(arguments: [false, true]) func readsShowTheDoneCopyAndReportIt(_ folder: Bool) throws {
        let w = try world(folder: folder)
        let list = w.run("list", "--json")
        #expect(!ids(w, list).contains(Self.id))
        #expect(list.stderr.contains("also in its done file"))
        #expect(ids(w, w.run("completed", "--json")).filter { $0 == Self.id }.count == 1)
        #expect(w.run("show", Self.id).stdout.contains("Pay the bill"))
        #expect(copies(w) == [1, 1]) // a read changes no file
    }

    @Test(arguments: [false, true]) func aRepeatedDoneRepairsIt(_ folder: Bool) throws {
        let w = try world(folder: folder)
        let done = w.file("kb/Errands-done.md")
        let r = w.run("done", Self.id)
        #expect(r.exitCode == 0)
        #expect(!r.stderr.contains("also in its done file"))
        #expect(copies(w) == [0, 1])
        #expect(w.file("kb/Errands-done.md") == done)
    }

    @Test(arguments: [false, true]) func theNextWriteToTheBoardRepairsIt(_ folder: Bool) throws {
        let w = try world(folder: folder)
        #expect(w.run("add", "Elsewhere", "--board", "Garden").exitCode == 0)
        #expect(copies(w) == [1, 1])
        #expect(w.run("edit", "c2d3e4f5g6", "--add-note", "Ring twice").exitCode == 0)
        #expect(copies(w) == [0, 1])
        #expect(w.run("list").stderr.isEmpty)
    }

    @Test func anOpenCopyEditedSinceItWasReadIsKept() throws {
        let w = try world()
        let kb = w.root.appendingPathComponent("kb")
        let board = Board(id: "Errands", title: "Errands", file: kb.appendingPathComponent("Errands.md"), doneFile: kb.appendingPathComponent("Errands-done.md"), order: 0)
        let engine = BoardEngine(boards: [board], zone: .gmt, now: { Date() }, writer: FileWriter(), lockWait: 0.5)
        #expect(throws: StoreError.self) { try engine.perform(WriteRequest(op: .complete, board: "Errands", id: Self.id, expect: "older", source: "test")) }
        #expect(copies(w) == [1, 1])
    }

    @Test func aRestoreThatStoppedHalfwayKeepsTheOpenCopy() throws {
        let w = try world()
        let url = w.root.appendingPathComponent("state/day.json")
        var o = JSONRead.object(try Data(contentsOf: url)) ?? [:]
        o["moveJournal"] = [["taskId": Self.id, "fromBoard": "Errands", "toBoard": "Errands", "op": "restore", "at": "2026-12-21T09:59:00+01:00"]]
        try JSONSerialization.data(withJSONObject: o).write(to: url)
        #expect(ids(w, w.run("list", "--json")).contains(Self.id))
        #expect(!ids(w, w.run("completed", "--json")).contains(Self.id))
        #expect(w.run("edit", "c2d3e4f5g6", "--add-note", "Ring twice").exitCode == 0)
        #expect(copies(w) == [1, 0])
    }

    @Test func planLeavesADoneEntryAlone() throws {
        let w = try CLIWorld()
        let id = "c2d3e4f5g6"
        func entry() -> [String: Any]? { (w.json(w.run("day", "--json"))["entries"] as? [[String: Any]])?.first { $0["taskId"] as? String == id } }
        for args in [["plan", id, "--at", "10:00", "--length", "60"], ["done", id], ["restore", id]] { #expect(w.run(args).exitCode == 0) }
        let r = w.run("plan", id, "--at", "14:00")
        #expect(r.exitCode == 0)
        #expect(r.stderr.contains("already done"))
        #expect(entry()?["start"] as? String == "10:00")
        #expect(entry()?["end"] as? String == "11:00")
        #expect(entry()?["state"] as? String == "done")
        #expect(w.run("unplan", id).exitCode == 0)
        #expect(w.run("plan", id, "--at", "14:00").exitCode == 0)
        #expect(entry()?["start"] as? String == "14:00")
        #expect(entry()?["state"] as? String == "open")
    }
}
