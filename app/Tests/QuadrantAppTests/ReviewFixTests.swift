import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

/// What the criteria reviews of run 2 found; each test failed before its fix.
@Suite("Findings of the criteria reviews") @MainActor struct ReviewFixTests {
    func key(_ field: DraftKey.Field, _ id: String = plumber) -> DraftKey { DraftKey(ref: TaskRef(id: id), field: field) }

    @Test("US-09 AC19: text typed while a save runs stays") func typingDuringASave() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.open(TaskRef(id: plumber))
        m.type("Call the baker", into: key(.title), w.task(plumber))
        m.commit(key(.title))
        #expect(m.pending.count == 1)
        m.type("Call the baker today", into: key(.title), w.task(plumber))
        m.commit(key(.title)) // the first save still runs
        #expect(m.pending.count == 1)
        #expect(await w.idle())
        #expect(m.drafts[key(.title)]?.text == "Call the baker today")
        #expect(await w.until { m.storedTask(TaskRef(id: plumber))?.title == "Call the baker" })
        m.commit(key(.title))
        #expect(await w.until { w.text("kb/Errands.md").contains("Call the baker today") && m.drafts.isEmpty })
        #expect(m.conflicts.isEmpty)
    }

    @Test("US-06 AC5: a newer change of the same field ends the failed one") func newerChangeWins() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        try w.kbScript(#"{"fail": "locked"}"#)
        m.moveTo(quadrant: "#low", w.task(plumber))
        #expect(await w.until { m.failures.count == 1 })
        #expect(m.taskSaveWaits)
        try w.kbScript("{}")
        m.moveTo(quadrant: "#important", w.task(plumber))
        #expect(await w.until { w.text("kb/Errands.md").contains("plumber #important") && m.failures.isEmpty && m.notices.isEmpty })
        #expect(!m.taskSaveWaits)
    }

    @Test("US-09 AC17: keep mine finds the entry of a list again") func keepMineOfAList() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        try w.cli("edit", plumber, "--add-note", "first", "--add-note", "second")
        #expect(await w.until { w.task(plumber).notes == ["first", "second"] })
        m.open(TaskRef(id: plumber))
        m.type("second, longer", into: key(.note(1)), w.task(plumber))
        try w.cli("edit", plumber, #"--set-notes=["second"]"#)
        #expect(await w.until { w.task(plumber).notes == ["second"] && !m.conflicts.isEmpty })
        m.keepMine(TaskRef(id: plumber))
        #expect(await w.until { w.task(plumber).notes == ["second, longer"] && m.pending.isEmpty })
    }

    @Test("US-09 AC9: Escape elsewhere never drops a hidden edit") func escapeElsewhere() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.open(TaskRef(id: plumber))
        m.type("Call the baker", into: key(.title), w.task(plumber))
        m.focusedDraft = key(.title)
        m.pushed = []
        #expect(!m.escape())
        #expect(m.drafts.count == 1)
    }

    @Test("US-49 AC15: a hidden notice does not count its time") func hiddenNotices() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        for i in 1...3 { m.raise(NoticeItem(key: "s\(i)", kind: "failedWrite", text: "\(i)", level: .error, life: .sticky, actions: [.retry])) }
        m.raise(NoticeItem(key: "info", kind: "gateChanged", text: "i", level: .info, life: .untilSeen))
        #expect(m.notices.count == 4)
        #expect(Set(m.shownNotices.map(\.key)) == ["s1", "s2", "s3"])
        m.noticesSeen(for: 60)
        #expect(m.notices.first { $0.key == "info" }?.secondsSeen == 0)
    }

    @Test("US-37 AC8: a folder that stays gone is asked for every 5 s, not without a pause") func goneFolder() async throws {
        let w = try await AppWorld.started()
        try FileManager.default.moveItem(at: w.root.appendingPathComponent("kb"), to: w.root.appendingPathComponent("away"))
        await w.model.reload()
        try w.setNow("2026-12-21T10:05:00+01:00")
        #expect(await w.until { if case .folderGone = w.model.phase { return true }; return false }, "\(w.model.phase)")
        let started = ContinuousClock.now
        var turns = 0
        while ContinuousClock.now - started < .milliseconds(600) { w.model.pulse.check(); turns += 1; try await Task.sleep(for: .milliseconds(20)) }
        #expect(w.model.pulse.has(.storage)) // a job due in the past would have run at each turn
        try FileManager.default.moveItem(at: w.root.appendingPathComponent("away"), to: w.root.appendingPathComponent("kb"))
        #expect(await w.until { w.model.phase == .ready })
    }

    @Test("US-32 AC13: an entry whose task is on no board leaves the day") func goneTask() async throws {
        let w = try await AppWorld.started()
        #expect(w.entry("e1")?.taskId == pay)
        let lines = w.text("kb/Errands.md").components(separatedBy: "\n")
        try Data(lines.filter { !$0.contains(pay) }.joined(separator: "\n").utf8).write(to: w.root.appendingPathComponent("kb/Errands.md"))
        #expect(await w.until { w.entry("e1") == nil })
    }

    @Test("US-09: a second try in the editor adds a quick item once") func editorRetry() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        let state = w.root.appendingPathComponent("state").path
        m.editDay(.add)
        m.editor?.title = "Tea"
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: state)
        m.submitEditor()
        #expect(await w.until { m.failures.count == 1 })
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: state)
        m.submitEditor()
        #expect(await w.until { m.editor == nil && m.plan.entries.contains { $0.title == "Tea" } })
        #expect(m.failures.isEmpty)
        #expect(m.notices.isEmpty)
        #expect(m.plan.entries.count { $0.title == "Tea" } == 1)
    }

    @Test("US-19 AC18: a theme that was not saved is not kept, and its row is drawn again") func failedTheme() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        let state = w.root.appendingPathComponent("state").path
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: state)
        let before = m.settingsReverted
        m.set("theme", "dark", label: "Theme")
        #expect(await w.until { m.failureText("theme") != nil })
        #expect(m.settings.theme == .system)
        #expect(m.settingsReverted == before + 1)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: state)
        m.retrySetting("theme")
        #expect(await w.until { m.settings.theme == .dark && m.failureText("theme") == nil })
    }

    @Test("US-26 AC5: the box says when the default board is unticked, chosen or not", arguments: [nil, "Errands"] as [String?])
    func defaultBoardUnticked(_ chosen: String?) async throws {
        var settings: [String: Any] = ["hiddenBoards": ["kb": ["Errands"]]]
        if let chosen { settings["captureBoard"] = chosen }
        let w = try await AppWorld.started(settings: settings)
        #expect(w.model.captureTarget == .board(id: "Garden", title: "Garden", quadrant: "Unsorted", key: nil, defaultGone: true))
    }

    @Test("FD13: a task completed elsewhere while a copy stays on the board leaves the matrix") func doubleState() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        #expect(m.tasks(of: "Errands").contains { $0.id == "c2d3e4f5g6" })
        let url = w.root.appendingPathComponent("kb/Errands-done.md")
        try (String(contentsOf: url, encoding: .utf8) + "- [x] Call the plumber (done 2026-12-21T09:30+01:00) <!-- id:c2d3e4f5g6 -->\n").write(to: url, atomically: true, encoding: .utf8)
        #expect(await w.until { !m.tasks(of: "Errands").contains { $0.id == "c2d3e4f5g6" } })
    }

    @Test("US-11 AC5: a change of another program wins over a save that waits, and its writer is named", arguments: [false, true])
    func outsideChangeWhileASaveWaits(_ sameDate: Bool) async throws {
        let w = try await AppWorld.started()
        let m = w.model, id = "c2d3e4f5g6"
        let script = w.root.appendingPathComponent("standin/kb-script.json")
        try Data(#"{"delaySeconds": 1.5}"#.utf8).write(to: script)
        let task = try #require(m.tasks(of: "Errands").first { $0.id == id })
        m.setDue(task, LocalDate("2026-12-24")!)
        try? await Task.sleep(for: .milliseconds(700))
        try FileManager.default.removeItem(at: script)
        #expect(try w.cli("edit", id, "--title", "Call by nightly", "--source", "nightly") == 0)
        if sameDate { #expect(try w.cli("due", id, "2026-12-24", "--source", "nightly") == 0) }
        #expect(await w.idle())
        #expect(await w.until { m.notices.contains { $0.kind == "outsideChangeWon" && $0.text.contains("cli:nightly") } })
        #expect(m.storedTask(TaskRef(id: id))?.title == "Call by nightly")
    }

    @Test("US-26 AC9: after a lost answer the typed change reaches the stored task") func lostAnswer() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.openCapture()
        m.typeCapture("Buy milk")
        m.capture.triedTitle = "Buy milk" // an earlier try was stored, its answer was lost
        #expect(try w.cli("add", "--id", m.capture.id, "--board", "Errands", "--", "Buy milk") == 0)
        m.typeCapture("Buy oat milk")
        m.submitCapture()
        #expect(await w.until { !m.capture.isOpen })
        #expect(w.text("kb/Errands.md").contains("Buy oat milk"))
        #expect(!w.text("kb/Errands.md").contains("Buy milk"))
    }

    @Test("US-46 AC3: a damaged settings file is reported") func damagedSettings() async throws {
        let w = try AppWorld()
        try Data("{ not json".utf8).write(to: w.root.appendingPathComponent("state/settings.json"))
        await w.model.start()
        #expect(w.model.notices.contains { $0.kind == "stateReset" })
    }

    @Test("US-20 AC13: every symbol name comes from the token table") func symbolNames() throws {
        let folder = AppWorld.package.appendingPathComponent("Sources/QuadrantAppKit")
        for file in try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) where file.pathExtension == "swift" && file.lastPathComponent != "Tokens.swift" {
            let text = try String(contentsOf: file, encoding: .utf8)
            #expect(!text.contains(#/system(Name|Image|SymbolName): "/#), "\(file.lastPathComponent)")
        }
    }

    @Test("a timer asked for moments ago settles, an old one does not") func settling() {
        let now = Date(timeIntervalSince1970: 1_797_843_600)
        var fresh = DayEntry(entryId: "e1", kind: .task, taskId: pay, boardId: nil, title: nil, date: LocalDate("2026-12-21")!, startMinute: 600, lengthMinutes: 30)
        fresh.arm = .running
        fresh.timer = TimerLink(requestedAt: now, ref: nil)
        var old = fresh
        old.entryId = "e2"
        old.timer = TimerLink(requestedAt: now.addingTimeInterval(-60), ref: nil)
        var plan = DayPlan()
        plan.entries = [fresh, old]
        #expect(Settling().ids(plan, now: now) == ["e1"])
    }
}
