import Foundation
import Testing
@testable import QuadrantCore
@testable import QuadrantSystem

/// A file events double: the test says when something changed.
final class FakeEvents: FileEvents, @unchecked Sendable {
    var works = true
    var fire: (@Sendable () -> Void)?
    var stopped = false
    func start(_ folders: [URL], onChange: @escaping @Sendable () -> Void) -> Bool { fire = onChange; return works }
    func stop() { stopped = true }
}

@Suite("Outside changes (US-11, US-43 AC12, NAT-06)") struct ChangeStreamTests {
    @Test func oneEventPerChangedBoardAndNoneForATouch() async throws {
        let f = try Fixture()
        let events = FakeEvents()
        let list = f.kb.appendingPathComponent("boards.json")
        let stream = BoardChangeStream(boards: f.boards, listFile: list, events: events)
        #expect(stream.start())
        try Data((f.text("Errands.md") + "- [ ] New\n").utf8).write(to: f.boards[0].file)
        events.fire?()
        events.fire?()
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 1)], ofItemAtPath: f.boards[1].file.path)
        events.fire?()
        try Data(#"{"boards": []}"#.utf8).write(to: list)
        stream.check()
        stream.stop()
        var seen: [BoardChange] = []
        for await c in stream.changes { seen.append(c) }
        #expect(seen == [.board(id: "Errands"), .boardsList])
        #expect(events.stopped)
    }

    @Test func aDoneFileCountsAsItsBoardAndTheWatcherMayFail() throws {
        let f = try Fixture()
        let events = FakeEvents()
        events.works = false
        #expect(!BoardChangeStream(boards: f.boards, events: events).start())
        let d = BoardChangeDetector()
        #expect(d.changes(boards: f.boards, listFile: nil).isEmpty)
        try Data("- [x] Old\n".utf8).write(to: f.boards[1].doneFile)
        #expect(d.changes(boards: f.boards, listFile: nil) == [.board(id: "Garden")])
        #expect(d.changes(boards: f.boards, listFile: nil, force: true).isEmpty)
    }

    /// Same size and date, other content: only the poll sees it, by the hash.
    @Test func thePollFindsAChangeTheDateHides() throws {
        let f = try Fixture()
        let file = f.boards[1].file, d = BoardChangeDetector()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: file.path)
        _ = d.changes(boards: f.boards, listFile: nil)
        let h = try FileHandle(forWritingTo: file)
        try h.write(contentsOf: Data(f.text("Garden.md").replacingOccurrences(of: "Prune", with: "Plant").utf8))
        try h.close()
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: file.path)
        #expect(d.changes(boards: f.boards, listFile: nil).isEmpty)
        #expect(d.changes(boards: f.boards, listFile: nil, force: true) == [.board(id: "Garden")])
    }

    @Test func fileEventsTellAboutARealWrite() async throws {
        let f = try Fixture()
        let events = FolderEvents()
        #expect(!events.start([URL(fileURLWithPath: "/nowhere/at/all")]) {})
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self)
        #expect(events.start([f.kb]) { continuation.yield() })
        try await Task.sleep(for: .milliseconds(200))
        try Data("- [ ] New\n".utf8).write(to: f.boards[0].file)
        let guardTask = Task { try? await Task.sleep(for: .seconds(5)); continuation.finish() }
        var got = false
        for await _ in stream { got = true; break }
        guardTask.cancel()
        events.stop()
        #expect(got)
    }

    @Test func theClockFileMovesTheClockAndTheZone() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-now-\(UUID().uuidString)")
        let clock = FileClock(file, fallback: fixedNow, zone: brussels)
        #expect(clock.now == fixedNow)
        try Data("2026-12-22T08:00:00+01:00\nAmerica/New_York\n".utf8).write(to: file)
        #expect(clock.now == at("2026-12-22T08:00:00+01:00"))
        #expect(clock.zone.identifier == "America/New_York")
        #expect(ClockFactory.make(environment: ["QUADRANT_NOW_FILE": file.path, "TZ": "UTC"]).today == LocalDate("2026-12-22")!)
        #expect(ClockFactory.make(environment: ["TZ": "Asia/Tokyo"]).zone.identifier == "Asia/Tokyo")
        #expect(abs(ClockFactory.make(environment: [:]).now.timeIntervalSinceNow) < 5)
    }

    @Test func copiesAreListedForTheFolderBackendOnly() throws {
        let f = try Fixture()
        try Data("- [ ] Copy\n".utf8).write(to: f.kb.appendingPathComponent("Errands 2.md"))
        try Data("- [ ] Own board\n".utf8).write(to: f.kb.appendingPathComponent("Year 2026.md"))
        #expect(BoardCatalog(kind: .kb, folder: f.kb).copyFiles(settings: Settings()).isEmpty)
        #expect(BoardCatalog(kind: .folder, folder: f.kb).copyFiles(settings: Settings()) == [.init(board: "Errands", file: "Errands 2.md", answer: nil)])
    }

    @Test func homeListCountsWhatTheHorizonHides() throws {
        let f = try Fixture()
        let today = LocalDate("2026-12-21")!
        let boards = f.boards.map { f.tasks($0.id) }
        let all = MatrixView.homeList(boards: boards, quadrants: Settings().quadrants, horizon: Horizon(days: nil), today: today)
        let week = MatrixView.homeList(boards: boards, quadrants: Settings().quadrants, horizon: Horizon(days: 7), today: today)
        #expect(all.hidden == 0)
        #expect(all.tasks.count == week.tasks.count + week.hidden)
    }

    // Operator patch CR-11: Home shows only home tasks that are overdue or due today.
    @Test func homeShowsOnlyOverdueOrToday() {
        let today = LocalDate("2026-12-23")!
        func t(_ title: String, _ key: String?, _ due: String?) -> TaskItem {
            TaskItem(id: nil, title: title, due: due.flatMap { LocalDate($0) }, quadrantKey: key, boardId: "w", hash: title)
        }
        let board = [t("late", "#urgent", "2026-12-20"), t("today", "#important", "2026-12-23"), t("later", "#urgent", "2026-12-24"),
                     t("undated", "#urgent", nil), t("low today", "#low", "2026-12-23")]
        let home = MatrixView.homeList(boards: [board], quadrants: Settings().quadrants, horizon: Horizon(days: nil), today: today, dueBy: today)
        #expect(home.tasks.map(\.title) == ["late", "today"])
        #expect(home.hidden == 2)
        let all = MatrixView.homeList(boards: [board], quadrants: Settings().quadrants, horizon: Horizon(days: nil), today: today)
        #expect(all.tasks.count == 4)
    }
}

@Suite("The app's calls of focus (AD-07, US-44 AC12)") struct FocusRunnerTests {
    func script(_ body: String) throws -> String {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-focus-\(UUID().uuidString)")
        try Data(("#!/bin/sh\n" + body).utf8).write(to: url)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
        return url.path
    }

    @Test func theCallIsMarkedAndTheAnswerRead() throws {
        let path = try script(#"[ "$QUADRANT_APP_CALL" = 1 ] || exit 9; [ "$*" = "done abc --json --source app -- x" ] || exit 8; echo '{"schema":1,"gate":"changed","notices":[{"kind":"k","message":"m"}],"effects":[{"kind":"timerStopped"}]}'"#)
        let a = try FocusRunner(command: path, timeout: 10, environment: ["PATH": "/usr/bin:/bin"]).run(["done", "abc", "--", "x"])
        #expect(a.gate == .changed)
        #expect(a.notices.map(\.kind) == ["k"])
        #expect(a.stoppedTimer)
    }

    @Test func aHangingCallIsCutOff() throws {
        let path = try script("exec sleep 30")
        let start = Date()
        #expect(throws: StoreError.timedOut(seconds: 1)) { try FocusRunner(command: path, timeout: 1, environment: ["PATH": "/usr/bin:/bin"]).run(["list"]) }
        #expect(Date().timeIntervalSince(start) < 6)
    }

    @Test func aMissingCommandIsNamed() {
        #expect(throws: StoreError.commandMissing(setting: "focus", notTrusted: false)) { try FocusRunner(command: "/nowhere/focus", timeout: 1, environment: [:]).run([]) }
    }

    @Test(arguments: [("conflict", StoreError.conflict(taskId: "t", hash: "h", writer: "w")), ("quarantined", .quarantined(taskId: "t")), ("invalid", .invalid(field: "f", message: "m")),
                      ("busy", .busy(board: "b")), ("timedOut", .timedOut(seconds: 10)), ("commandMissing", .commandMissing(setting: "kbWriteCommand", notTrusted: false)),
                      ("newerVersion", .newerVersion(file: "b")), ("notFound", .notFound(id: "t")), ("boardGone", .boardGone(taskId: "t", board: "b")),
                      ("restoreWindowPassed", .restoreWindowPassed(taskId: "t", hours: 0)), ("unreadable", .unreadable(board: "b")), ("folderGone", .folderGone(folder: "")),
                      ("boardsListUnreadable", .boardsListUnreadable), ("strange", .writeFailed(errorClass: "strange"))])
    func everyErrorClassComesBack(_ name: String, _ error: StoreError) {
        let line = #"warning"# + "\n" + #"{"schema":1,"error":{"class":"\#(name)","taskId":"t","hash":"h","writer":"w","field":"f","message":"m","board":"b"}}"#
        #expect(FocusRunner.error(stderr: Data(line.utf8), exit: 1, timeout: 5) == error)
    }

    @Test func aCrashIsAFailedWrite() { #expect(FocusRunner.error(stderr: Data(), exit: 9, timeout: 5) == .writeFailed(errorClass: "exit9")) }
}
