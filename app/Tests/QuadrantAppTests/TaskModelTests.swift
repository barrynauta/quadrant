import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

@Suite("Tasks in the app model") @MainActor struct TaskModelTests {
    @Test func theBoardsLoadAndAChangeIsStoredThroughFocus() async throws {
        let w = try await AppWorld.started()
        #expect(w.model.shownBoards.map(\.id) == ["Errands", "Garden"])
        w.model.moveTo(quadrant: "#low", w.task(plumber))
        #expect(w.task(plumber).quadrantKey == "#low") // shown at once, marked as saving (US-06)
        #expect(w.model.isSaving(w.task(plumber)))
        #expect(await w.idle())
        #expect(w.text("kb/Errands.md").contains("Call the plumber #low"))
        w.model.setDue(w.task(plumber), LocalDate("2026-12-24")!)
        #expect(await w.idle())
        w.model.setDuration(w.task(plumber), 45)
        #expect(await w.idle())
        w.model.setState(w.task(plumber), .inProgress)
        #expect(await w.idle())
        #expect(w.text("kb/Errands.md").contains("- [~] Call the plumber #low (due 2026-12-24) (dur 45m)"))
        w.model.setDue(w.task(plumber), nil)
        #expect(await w.idle())
        #expect(!w.text("kb/Errands.md").contains("Call the plumber #low (due"))
        w.model.moveTo(board: "Garden", w.task(plumber))
        #expect(await w.idle())
        #expect(w.text("kb/Garden.md").contains("Call the plumber"))
        #expect(w.model.notices.isEmpty)
    }

    @Test func doneAndRestoreMoveTheTask() async throws {
        let w = try await AppWorld.started()
        w.model.markDone(w.task(plumber))
        #expect(await w.until { w.text("kb/Errands-done.md").contains("Call the plumber") })
        w.model.openDone()
        #expect(await w.until { w.model.doneTasks.contains { $0.id == card } && w.model.doneTasks.contains { $0.id == plumber } })
        w.model.restore(w.model.doneTasks.first { $0.id == card }!)
        #expect(await w.until { w.text("kb/Errands.md").contains("Renew the library card") })
        w.model.back()
        #expect(w.model.pushed.isEmpty)
    }

    @Test func aRefusedWriteIsKeptAndTriedAgain() async throws {
        let w = try await AppWorld.started()
        try w.kbScript(#"{"fail": "locked"}"#)
        w.model.moveTo(quadrant: "#low", w.task(plumber))
        #expect(await w.until { w.model.notices.contains { $0.kind == "failedWrite" } })
        #expect(w.model.pending.isEmpty)
        #expect(w.model.waitingNotices == 1)
        #expect(!w.text("kb/Errands.md").contains("plumber #low"))
        try w.kbScript("{}")
        let notice = w.model.notices[0]
        #expect(notice.actions == [.retry, .discard])
        w.model.act(.retry, on: notice)
        #expect(await w.until { w.text("kb/Errands.md").contains("plumber #low") })
        #expect(await w.until { w.model.notices.isEmpty && w.model.failures.isEmpty })
    }

    @Test func discardPutsTheStoredTaskBack() async throws {
        let w = try await AppWorld.started()
        try w.kbScript(#"{"fail": "locked"}"#)
        w.model.moveTo(quadrant: "#low", w.task(plumber))
        #expect(await w.until { !w.model.notices.isEmpty })
        w.model.act(.discard, on: w.model.notices[0])
        #expect(w.model.failures.isEmpty)
        #expect(w.model.notices.isEmpty)
        #expect(w.task(plumber).quadrantKey == nil)
    }

    @Test func aQuarantinedTitleNamesTheReason() async throws {
        let w = try await AppWorld.started()
        try w.kbScript(#"{"quarantineWords": ["secret"]}"#)
        w.model.setTitle(w.task(plumber), "A secret plan", draft: DraftKey(ref: TaskRef(id: plumber), field: .title))
        #expect(await w.until { w.model.notices.contains { $0.kind.hasPrefix("quarantined") || $0.kind == "failedWrite" } })
        #expect(!w.text("kb/Errands.md").contains("secret"))
    }

    @Test func anOutsideChangeShowsAndTheOutsideVersionWins() async throws {
        let w = try await AppWorld.started()
        try w.cli("edit", plumber, "--title", "Call the baker")
        #expect(await w.until { w.model.storedTask(TaskRef(id: plumber))?.title == "Call the baker" })
        // a change made on an old version loses, and a notice names the task (FOC-R30)
        let old = w.task(pay)
        #expect(try w.cli("edit", pay, "--title", "Pay the bill") == 0)
        var stale = PendingChange(ref: TaskRef(old), title: old.title, boards: ["Errands"], arguments: ["move", pay, "--quadrant", "low"], baseHash: old.hash, shown: { $0 })
        stale.draft = nil
        await w.model.perform(stale)
        #expect(await w.until { w.model.notices.contains { $0.kind == "outsideChangeWon" } }, "\(w.model.notices.map(\.text)) \(w.model.failures.count)")
        #expect(w.text("kb/Errands.md").contains("Pay the bill #urgent"))
    }
}

@Suite("The item view (US-09, US-10)") @MainActor struct ItemModelTests {
    func key(_ field: DraftKey.Field, _ id: String = plumber) -> DraftKey { DraftKey(ref: TaskRef(id: id), field: field) }

    @Test func typedTextIsSavedRevertedAndRefused() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.open(TaskRef(id: plumber))
        m.type("Call the baker", into: key(.title), w.task(plumber))
        #expect(m.drafts.count == 1)
        #expect(m.revert(key(.title)))
        #expect(!m.revert(key(.title)))
        m.type("Call\u{7}", into: key(.title), w.task(plumber))
        m.commit(key(.title))
        #expect(m.refusals[key(.title)] == TX("refuse.control", ["field": TX("item.title")]))
        #expect(m.text(key(.title), w.task(plumber)) == "Call\u{7}") // the typed text stays
        m.type("Call the baker", into: key(.title), w.task(plumber))
        m.commit(key(.title))
        #expect(await w.until { w.text("kb/Errands.md").contains("Call the baker") && m.drafts.isEmpty })
        m.type("First line\nSecond line", into: key(.description), w.task(plumber))
        m.commit(key(.description))
        #expect(await w.until { w.text("kb/Errands.md").contains("  First line\n  Second line") })
    }

    @Test func listsGrowChangeAndShrink() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.type("Ring twice", into: key(.newSubtask), w.task(plumber))
        m.commit(key(.newSubtask))
        #expect(await w.until { w.task(plumber).subtasks.map(\.text) == ["Ring twice"] && m.pending.isEmpty })
        m.type("Ring once", into: key(.subtask(0)), w.task(plumber))
        m.commit(key(.subtask(0)))
        #expect(await w.until { w.text("kb/Errands.md").contains("- [ ] Ring once") && m.pending.isEmpty })
        m.type("ftp://x", into: key(.newLink), w.task(plumber))
        m.commit(key(.newLink))
        #expect(m.refusals[key(.newLink)] == TX("refuse.links.scheme"))
        m.type("https://example.org", into: key(.newLink), w.task(plumber))
        m.commit(key(.newLink))
        #expect(await w.until { w.text("kb/Errands.md").contains("link: https://example.org\n") && m.pending.isEmpty })
        m.type("A note", into: key(.newNote), w.task(plumber))
        m.commit(key(.newNote))
        #expect(await w.until { w.text("kb/Errands.md").contains("note: A note") && m.pending.isEmpty })
        m.setNotes(w.task(plumber), [])
        #expect(await w.until { !w.text("kb/Errands.md").contains("note: A note") })
    }

    @Test(arguments: [true, false]) func anOutsideChangeWhileTypingAsksWhichStays(_ mine: Bool) async throws {
        let w = try await AppWorld.started()
        let m = w.model, ref = TaskRef(id: plumber)
        m.open(ref)
        m.type("My title", into: key(.title), w.task(plumber))
        try w.cli("edit", plumber, "--title", "Their title")
        #expect(await w.until { m.conflicts[ref] != nil })
        #expect(m.text(key(.title), w.task(plumber)) == "My title")
        if mine { m.keepMine(ref) } else { m.useTheirs(ref) }
        #expect(await w.until { m.conflicts[ref] == nil && m.pending.isEmpty && m.drafts.isEmpty })
        #expect(await w.until { w.text("kb/Errands.md").contains(mine ? "My title" : "Their title") })
    }

    @Test func aTaskDoneOutsideStaysReadableAndNamesTheWriter() async throws {
        let w = try await AppWorld.started()
        let ref = TaskRef(id: plumber)
        w.model.open(ref)
        try w.cli("done", plumber)
        #expect(await w.until { w.model.goneItems[ref]?.writer == "cli:other" })
        #expect(w.model.goneText(w.model.goneItems[ref]!) == "Call the plumber was completed by cli:other.")
        w.model.back()
        #expect(w.model.goneItems.isEmpty)
    }
}
