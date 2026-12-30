import Foundation
import Testing
@testable import QuadrantCore
@testable import QuadrantSystem

/// The store contract (NAT-05): the same behaviours run on every backend. `kb` goes through the
/// KB write command (the stand-in executable, I5); `folder` runs the engine in-process.
enum ContractBackend: String, CaseIterable, Sendable { case kb, folder }

let packageRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
let binDir = packageRoot.appendingPathComponent(".build/debug")
let fixedNow = at("2026-12-21T10:00:00+01:00")

/// A fresh KB under a temporary folder with two boards.
struct Fixture {
    let root: URL
    let kb: URL
    let boards: [Board]

    init(errands: String = exampleBoard, garden: String = "- [ ] Prune the roses #urgent <!-- id:r5s6t7v8w9 -->\n") throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-tests-\(UUID().uuidString)")
        kb = root.appendingPathComponent("kb")
        try FileManager.default.createDirectory(at: kb, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: root.appendingPathComponent("standin"), withIntermediateDirectories: true)
        try Data(#"{"boards": [{"id": "Errands", "title": "Errands"}, {"id": "Garden", "title": "Garden"}]}"#.utf8)
            .write(to: kb.appendingPathComponent("boards.json"))
        try Data(errands.utf8).write(to: kb.appendingPathComponent("Errands.md"))
        try Data(garden.utf8).write(to: kb.appendingPathComponent("Garden.md"))
        boards = try BoardCatalog(kind: .kb, folder: kb).list(settings: Settings(), now: fixedNow).boards
    }

    var environment: [String: String] {
        ["KB_DIR": kb.path, "STANDIN_DIR": root.appendingPathComponent("standin").path, "QUADRANT_NOW": "2026-12-21T10:00:00+01:00",
         "QUADRANT_CLOCK": "fixed", "TZ": "Europe/Brussels", "QUADRANT_STATE_DIR": root.appendingPathComponent("state").path]
    }

    func writer(_ backend: ContractBackend, fault: WriteFault = .none) -> (WriteRequest) throws(StoreError) -> WriteResult {
        switch backend {
        case .kb:
            let w = KBCommandWriter(command: binDir.appendingPathComponent("kb-write-standin").path, timeout: 10, environment: environment)
            let boards = self.boards
            return { r throws(StoreError) in
                guard let b = boards.first(where: { $0.id == r.board }) else { throw .boardNotFound(board: r.board) }
                return try w.perform(r, board: b)
            }
        case .folder:
            let engine = BoardEngine(boards: boards, zone: brussels, now: { fixedNow }, writer: FileWriter(fault: fault), lockWait: 0.5)
            return { r throws(StoreError) in try engine.perform(r) }
        }
    }

    func tasks(_ board: String) -> [TaskItem] {
        BoardReader(zone: brussels).read(boards.first { $0.id == board }!, checkDownload: false).tasks
    }

    func done(_ board: String) -> [TaskItem] {
        BoardReader(zone: brussels).readDone(boards.first { $0.id == board }!).tasks
    }

    func text(_ name: String) -> String { (try? String(contentsOf: kb.appendingPathComponent(name), encoding: .utf8)) ?? "" }
}

func req(_ op: WriteRequest.Op, _ board: String = "Errands", id: String? = nil, to: String? = nil, expect: String? = nil, _ fields: [String: Any] = [:]) -> WriteRequest {
    WriteRequest(op: op, board: board, toBoard: to, id: id, expect: expect, fields: fields, source: "cli:test")
}

@Suite("Store contract") struct ContractTests {
    @Test(arguments: ContractBackend.allCases)
    func addReadsBackAndRetryIsUnchanged(_ backend: ContractBackend) throws {
        let f = try Fixture()
        let w = f.writer(backend)
        let fields: [String: Any] = ["title": "Book the train", "quadrant": "#important", "due": "2026-12-22", "durationMinutes": 45,
                                     "added": "2026-12-21", "state": "open"]
        let r = try w(req(.add, id: "h2j3k4m5n6", fields))
        #expect(r.task?.hash == "da811a66a2f7360d2e9a9f7a57ca911881b70e309226e567a048f5d3151249c3")
        #expect(!r.unchanged)
        let again = try w(req(.add, id: "h2j3k4m5n6", fields))
        #expect(again.unchanged)
        #expect(f.tasks("Errands").filter { $0.id == "h2j3k4m5n6" }.count == 1)
    }

    @Test(arguments: ContractBackend.allCases)
    func updateChecksTheHashAfterApplying(_ backend: ContractBackend) throws {
        let f = try Fixture()
        let w = f.writer(backend)
        let old = "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c"
        let r = try w(req(.update, id: "7f3k9x2m4q", expect: old, ["notes": ["Ask before the 23rd.", "Bring the receipt."]]))
        #expect(r.task?.hash == "b3863faf2b808dc3beeb812498825b0409b2e7466aa6363cfb68d1ca1e86dae8")
        // the same change with the old hash: the stored task already holds it, so no conflict (W1)
        let same = try w(req(.update, id: "7f3k9x2m4q", expect: old, ["notes": ["Ask before the 23rd.", "Bring the receipt."]]))
        #expect(same.task?.hash == r.task?.hash)
        // a different change with the old hash: conflict carrying the current hash
        #expect(throws: StoreError.conflict(taskId: "7f3k9x2m4q", hash: r.task!.hash, writer: nil)) {
            try w(req(.update, id: "7f3k9x2m4q", expect: old, ["title": "Other"]))
        }
    }

    @Test(arguments: ContractBackend.allCases)
    func completeMovesToTheDoneFileTargetFirst(_ backend: ContractBackend) throws {
        let f = try Fixture()
        let w = f.writer(backend)
        let r = try w(req(.complete, id: "a1b2c3d4e5"))
        #expect(r.task?.state == .done)
        #expect(r.task?.completedAt?.iso == "2026-12-21T10:00:00+01:00")
        #expect(!f.tasks("Errands").contains { $0.id == "a1b2c3d4e5" })
        #expect(f.done("Errands").contains { $0.id == "a1b2c3d4e5" })
        #expect(f.text("Errands-done.md").hasPrefix("## This week\n"))
        // restore brings it back under its heading, open, without the done token
        let back = try w(req(.restore, id: "a1b2c3d4e5"))
        #expect(back.task?.state == .open)
        #expect(f.tasks("Errands").contains { $0.id == "a1b2c3d4e5" && $0.completedAt == nil })
        #expect(!f.done("Errands").contains { $0.id == "a1b2c3d4e5" })
    }

    @Test(arguments: ContractBackend.allCases)
    func moveKeepsTheIdAndLeavesNoCopy(_ backend: ContractBackend) throws {
        let f = try Fixture()
        let w = f.writer(backend)
        let r = try w(req(.move, id: "7f3k9x2m4q", to: "Garden"))
        #expect(r.task?.id == "7f3k9x2m4q")
        #expect(f.tasks("Garden").contains { $0.id == "7f3k9x2m4q" && $0.subtasks.count == 2 })
        #expect(!f.tasks("Errands").contains { $0.id == "7f3k9x2m4q" })
    }

    @Test(arguments: ContractBackend.allCases)
    func unknownIdIsNotFound(_ backend: ContractBackend) throws {
        let f = try Fixture()
        let w = f.writer(backend)
        #expect(throws: StoreError.notFound(id: "zzzz9999zz")) { try w(req(.update, id: "zzzz9999zz", ["title": "x"])) }
    }

    @Test(arguments: ContractBackend.allCases)
    func assignIdsKeepsTheLineText(_ backend: ContractBackend) throws {
        let f = try Fixture(garden: "- [ ] Water the plants (due 2026-12-30)\n- [ ] Prune the roses #urgent <!-- id:r5s6t7v8w9 -->\n")
        let w = f.writer(backend)
        _ = try w(req(.assignIds, "Garden"))
        let tasks = f.tasks("Garden")
        #expect(tasks.allSatisfy { $0.id != nil })
        #expect(f.text("Garden.md").hasPrefix("- [ ] Water the plants (due 2026-12-30) <!-- id:"))
    }

    @Test(arguments: ContractBackend.allCases)
    func setStateAndUnknownTokensSurvive(_ backend: ContractBackend) throws {
        let f = try Fixture(garden: "- [ ] Prune the roses #urgent (zone north) <!-- id:r5s6t7v8w9 -->\n")
        let w = f.writer(backend)
        let r = try w(req(.setState, "Garden", id: "r5s6t7v8w9", ["state": "in_progress"]))
        #expect(r.task?.state == .inProgress)
        #expect(f.text("Garden.md").contains("(zone north)"))
    }
}

@Suite("Atomic and coordinated writes") struct AtomicWriteTests {
    @Test func aCrashBeforeTheReplaceLeavesTheBoardWhole() throws {
        let f = try Fixture()
        let before = f.text("Errands.md")
        let w = f.writer(.folder, fault: .crashBeforeReplace)
        #expect(throws: (any Error).self) { try w(req(.update, id: "7f3k9x2m4q", ["title": "New"])) }
        #expect(f.text("Errands.md") == before)
    }

    @Test func aFullDiskWritesNothing() throws {
        let f = try Fixture()
        let before = f.text("Errands.md")
        let w = f.writer(.folder, fault: .diskFull)
        #expect(throws: (any Error).self) { try w(req(.update, id: "7f3k9x2m4q", ["title": "New"])) }
        #expect(f.text("Errands.md") == before)
        let names = try FileManager.default.contentsOfDirectory(atPath: f.kb.path)
        #expect(!names.contains { $0.contains("quadrant-tmp") })
    }

    @Test func anOutsideChangeBeforeTheReplaceIsMergedNotLost() throws {
        let f = try Fixture()
        let outside = f.text("Errands.md") + "- [ ] Added by another program <!-- id:x1x2x3x4x5 -->\n"
        let w = f.writer(.folder, fault: .changeBeforeReplace(newContent: Data(outside.utf8), everyTime: false))
        _ = try w(req(.update, id: "7f3k9x2m4q", ["title": "Draft the budget"]))
        let tasks = f.tasks("Errands")
        #expect(tasks.contains { $0.title == "Added by another program" })
        #expect(tasks.contains { $0.title == "Draft the budget" })
    }

    @Test func anOutsideEditBetweenTheTwoWritesOfAMoveIsAConflictAndLosesNothing() throws {
        let f = try Fixture()
        let src = f.kb.appendingPathComponent("Errands.md")
        let edited = f.text("Errands.md").replacingOccurrences(of: "Draft the trip budget", with: "Draft the trip budget edited outside")
        // write 1 is the target (Garden); the edit lands just before write 2 replaces the source
        let w = f.writer(.folder, fault: .changeFileBeforeAttempt(attempt: 2, file: src, newContent: Data(edited.utf8)))
        #expect(throws: StoreError.self) { try w(req(.move, id: "7f3k9x2m4q", to: "Garden")) }
        #expect(f.text("Errands.md") == edited)
        #expect(!f.tasks("Garden").contains { $0.id == "7f3k9x2m4q" })
    }

    @Test func anOutsideEditBetweenTheTwoWritesOfACompletionIsAConflictAndLosesNothing() throws {
        let f = try Fixture()
        let src = f.kb.appendingPathComponent("Errands.md")
        let edited = f.text("Errands.md").replacingOccurrences(of: "Draft the trip budget", with: "Draft the trip budget edited outside")
        let w = f.writer(.folder, fault: .changeFileBeforeAttempt(attempt: 2, file: src, newContent: Data(edited.utf8)))
        #expect(throws: StoreError.self) { try w(req(.complete, id: "7f3k9x2m4q")) }
        #expect(f.text("Errands.md") == edited)
        #expect(!f.text("Errands-done.md").contains("7f3k9x2m4q"))
    }

    @Test func anOutsideEditOfAnotherTaskBetweenTheTwoWritesIsMerged() throws {
        let f = try Fixture()
        let src = f.kb.appendingPathComponent("Errands.md")
        let edited = f.text("Errands.md") + "- [ ] Added by another program <!-- id:x1x2x3x4x5 -->\n"
        let w = f.writer(.folder, fault: .changeFileBeforeAttempt(attempt: 2, file: src, newContent: Data(edited.utf8)))
        _ = try w(req(.move, id: "7f3k9x2m4q", to: "Garden"))
        #expect(f.tasks("Garden").contains { $0.id == "7f3k9x2m4q" })
        #expect(!f.tasks("Errands").contains { $0.id == "7f3k9x2m4q" })
        #expect(f.tasks("Errands").contains { $0.id == "x1x2x3x4x5" })
    }

    @Test func aBoardThatKeepsChangingFailsCleanly() throws {
        let f = try Fixture()
        let outside = f.text("Errands.md") + "- [ ] Again <!-- id:y1y2y3y4y5 -->\n"
        let w = f.writer(.folder, fault: .changeBeforeReplace(newContent: Data(outside.utf8), everyTime: true))
        #expect(throws: (any Error).self) { try w(req(.update, id: "7f3k9x2m4q", ["title": "x"])) }
    }

    @Test func aStopBetweenTargetAndSourceLeavesACopyThatIsSettled() throws {
        let f = try Fixture()
        let w = f.writer(.folder, fault: .stopAfterWrites(1))
        #expect(throws: (any Error).self) { try w(req(.move, id: "7f3k9x2m4q", to: "Garden")) }
        // target first: the task is on both boards, never on none
        #expect(f.tasks("Garden").contains { $0.id == "7f3k9x2m4q" })
        // the next move settles it
        _ = try f.writer(.folder)(req(.move, id: "7f3k9x2m4q", to: "Garden"))
        #expect(!f.tasks("Errands").contains { $0.id == "7f3k9x2m4q" })
    }

    @Test func aHeldBoardLockIsBusy() throws {
        let f = try Fixture()
        let engine = BoardEngine(boards: f.boards, zone: brussels, now: { fixedNow }, lockWait: 0.3)
        let held = try engine.lock(f.boards[0])
        defer { held.release() }
        let other = BoardEngine(boards: f.boards, zone: brussels, now: { fixedNow }, lockWait: 0.3)
        #expect(throws: StoreError.busy(board: "Errands")) { try other.perform(req(.update, id: "7f3k9x2m4q", ["title": "x"])) }
    }

    @Test func folderWriterCoordinates() throws {
        let f = try Fixture()
        let w = FolderWriter(zone: brussels, now: { fixedNow }, writer: FileWriter(), lockWait: 0.5)
        let r = try w.perform(req(.update, id: "7f3k9x2m4q", ["title": "Coordinated"]), board: f.boards[0], boards: f.boards)
        #expect(r.task?.title == "Coordinated")
    }
}
