import Foundation
import Testing
@testable import QuadrantCore

private let monday = LocalDate("2026-12-21")!

private func planner(_ w: ArmWorld) -> DayPlanner { DayPlanner(state: w.state, engine: w.engine, clock: w.clock) }

@Suite("Day planner (NAT-04, US-12 to US-16)") struct PlannerTests {
    @Test func aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        let p = planner(w)
        let first = try p.place(taskId: "c2d3e4f5g6", boardId: "Errands", title: "Call", on: monday, start: nil, length: 30, events: [])
        #expect(first.entry?.startMinute == 630)
        let again = try p.place(taskId: "c2d3e4f5g6", boardId: "Errands", title: "Call", on: monday, start: 900, length: 45, events: [])
        #expect(again.entry?.startMinute == 900)
        #expect(again.entry?.lengthMinutes == 45)
        #expect(w.state.readDay().entries.filter { $0.taskId == "c2d3e4f5g6" }.count == 1)
    }

    @Test func aTaskOnAnotherDayStartsAtTheFirstFreeQuarterOfThatDay() throws {
        let w = try ArmWorld(entries: [])
        let c = try planner(w).place(taskId: "c2d3e4f5g6", boardId: "Errands", title: "Call", on: monday.adding(days: 1), start: nil, length: 30, events: [])
        #expect(c.entry?.startMinute == DayRules.nextFreeQuarter(now: 0, entries: [], events: []))
        #expect(c.entry?.date == monday.adding(days: 1))
    }

    @Test func quickItemsHaveALimitPerDayAndNeedATitle() throws {
        let w = try ArmWorld(entries: [])
        let p = planner(w)
        for n in 0..<DayPlanner.quickItemsPerDay { _ = try p.addQuick(title: "Item \(n)", on: monday, start: 600, length: 15) }
        #expect(throws: DayPlanner.Refusal.quickLimit) { try p.addQuick(title: "One more", on: monday, start: 600, length: 15) }
        #expect(try p.addQuick(title: "Next day", on: monday.adding(days: 1), start: 600, length: 15).title == "Next day")
        #expect(throws: StoreError.self) { try p.addQuick(title: "  ", on: monday, start: 600, length: 15) }
    }

    // Operator patch CR-09: a quick item has notes; they survive a save and a rename without notes.
    @Test func aQuickItemKeepsItsNotes() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        let p = planner(w)
        let e = try p.addQuick(title: "Call the garage", on: monday, start: 960, length: 15, notes: "  Ask about the tyres.\nBefore Friday.  ")
        #expect(w.entry(e.entryId).notes == "Ask about the tyres.\nBefore Friday.")
        try p.renameQuick(entryId: e.entryId, title: "Call the garage now")
        #expect(w.entry(e.entryId).notes == "Ask about the tyres.\nBefore Friday.")
        try p.renameQuick(entryId: e.entryId, title: "Call the garage now", notes: "")
        #expect(w.entry(e.entryId).notes == nil)
    }

    @Test func aQuickItemIsRenamedAndRemoved() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        let p = planner(w)
        let e = try p.addQuick(title: "Tea", on: monday, start: 960, length: 15)
        try p.renameQuick(entryId: e.entryId, title: "Coffee")
        #expect(w.entry(e.entryId).title == "Coffee")
        try p.renameQuick(entryId: "e1", title: "Not a quick item")
        #expect(w.entry().title == "Pay the invoice")
        #expect(try p.remove(entryId: e.entryId).entry?.title == "Coffee")
        #expect(w.state.readDay().entries.map(\.entryId) == ["e1"])
        #expect(try p.remove(entryId: "gone").entry == nil)
        #expect(try p.remove(entryId: "e1").entry?.entryId == "e1")
        #expect(w.state.readDay().entries.isEmpty)
    }

    @Test func movingFollowsTheDstGap() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        let c = try planner(w).move(entryId: "e1", to: LocalDate("2027-03-28")!, start: 150, length: 30)
        #expect(c.entry?.startMinute == 180)
    }

    @Test func aRunningTaskThatLeavesTheDayStopsItsTimer() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        let c = try planner(w).remove(entryId: "e1")
        #expect(w.timer.requests.last == "stop")
        #expect(c.effects.contains { $0.kind == .timerStopped })
    }

    @Test func hidingABoardTakesItsOpenEntriesOffTheDay() throws {
        var done = slot("e2", task: "d2", start: "09:00", minutes: 30)
        done.done = true
        let w = try ArmWorld(entries: [slot(start: "11:00", minutes: 30, arm: .armed), done])
        let r = try planner(w).setHidden(true, board: "Errands", kind: .kb)
        #expect(r.left == 1)
        #expect(w.state.readSettings().hiddenBoards(for: .kb) == ["Errands"])
        #expect(w.state.readDay().entries.map(\.entryId) == ["e2"])
        #expect(try planner(w).setHidden(false, board: "Errands", kind: .kb).left == 0)
        #expect(w.state.readSettings().hiddenBoards(for: .kb).isEmpty)
    }

    @Test func aBackendSwitchKeepsOnlyQuickItems() throws {
        let w = try ArmWorld(entries: [slot(start: "11:00", minutes: 30)])
        let p = planner(w)
        #expect(try p.setBackend(.kb, folder: "/tmp/kb", writeCommand: "/tmp/w").left == 0) // the first choice is no switch
        #expect(w.state.readDay().entries.count == 1)
        _ = try p.addQuick(title: "Tea", on: monday, start: 960, length: 15)
        #expect(try !p.setBackend(.kb, folder: "/tmp/kb", writeCommand: nil).switched)
        let r = try p.setBackend(.folder, folder: "/tmp/icloud", writeCommand: nil)
        #expect(r.switched)
        #expect(r.left == 1)
        #expect(w.state.readDay().entries.map(\.kind) == [.quick])
        #expect(w.state.readSettings().raw["kbWriteCommand"] as? String == "/tmp/w")
    }

    @Test func titlesFollowTheTaskAndOldEntriesGo() throws {
        let w = try ArmWorld(entries: [slot(start: "11:00", minutes: 30), slot("e2", start: "11:00", minutes: 30, date: "2026-10-01")])
        let p = planner(w)
        p.updateTitles(taskId: "m4n5p6q7r8", title: "Pay the bill")
        #expect(w.entry().title == "Pay the bill")
        #expect(p.prunedPlan().entries.map(\.entryId) == ["e1"])
        #expect(w.state.readDay().entries.map(\.entryId) == ["e1"])
        #expect(p.prunedPlan().entries.count == 1)
    }

    @Test func dragSnapsAndKeepsTheMinimum() {
        #expect(DayPlanner.snapped(607, step: 15) == 600)
        #expect(DayPlanner.snapped(608, step: 15) == 615)
        #expect(DayPlanner.snapped(-20, step: 15) == 0)
        #expect(DayPlanner.snapped(1439, step: 15) == 1425)
        #expect(DayPlanner.resized(start: 600, end: 652, step: 15, minimum: 15) == 45)
        #expect(DayPlanner.resized(start: 600, end: 590, step: 15, minimum: 15) == 15)
    }
}
