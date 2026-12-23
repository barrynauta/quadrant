import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

@Suite("My day in the app model") @MainActor struct DayModelTests {
    @Test func aTaskGoesToTheDayMovesAndLeaves() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.sendToDay(w.task(plumber))
        #expect(await w.until { m.onDayStart(w.task(plumber)) != nil && m.savingEntries.isEmpty })
        let e = m.plan.entry(taskId: plumber, on: m.today)!
        m.moveEntry(e, to: m.today, start: 900, length: 45)
        #expect(await w.until { w.entry(e.entryId)?.startMinute == 900 && w.entry(e.entryId)?.lengthMinutes == 45 && m.savingEntries.isEmpty })
        m.takeOffDay(w.task(plumber))
        #expect(await w.until { m.onDayStart(w.task(plumber)) == nil })
    }

    // Operator patch CR-08: a click or a drag on an empty stretch of the timeline adds a quick item there.
    /// CR-15: the task page finds the task's slot on My day and changes its timing.
    @Test func theTaskPageChangesTheTimingOnMyDay() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        #expect(m.dayEntry(of: plumber) == nil)
        m.sendToDay(w.task(plumber))
        #expect(await w.until { m.dayEntry(of: plumber) != nil && m.savingEntries.isEmpty })
        let e = m.dayEntry(of: plumber)!
        m.moveEntry(e, to: m.today, start: 960, length: e.lengthMinutes)
        #expect(await w.until { m.dayEntry(of: plumber)?.startMinute == 960 && m.savingEntries.isEmpty })
        m.moveEntry(m.dayEntry(of: plumber)!, to: m.today, start: 960, length: 50)
        #expect(await w.until { m.dayEntry(of: plumber)?.lengthMinutes == 50 && m.savingEntries.isEmpty })
        #expect(m.dayEntry(of: pay)?.entryId == "e1")
    }

    /// CR-16: opening a quick item changes its time as well as its title.
    @Test func anOpenedQuickItemChangesItsTime() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        let lunch = m.plan.entries.first { $0.kind == .quick }!
        m.editDay(.rename, lunch)
        m.editor?.title = "Long lunch"
        m.editor?.start = 13 * 60
        m.editor?.length = 60
        m.submitEditor()
        #expect(await w.until { m.editor == nil && w.entry(lunch.entryId)?.title == "Long lunch" && w.entry(lunch.entryId)?.startMinute == 780 && w.entry(lunch.entryId)?.lengthMinutes == 60 })
    }

    // operator patch CR-17: an entry moved to another day says where it went
    @Test func anEntryMovedToAnotherDaySaysWhere() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        let lunch = m.plan.entries.first { $0.kind == .quick }!
        let later = TimeMath.localDate(TimeMath.instant(lunch.date, minute: 720, in: m.zone).addingTimeInterval(6 * 86_400), in: m.zone)
        m.moveEntry(lunch, to: later, start: lunch.startMinute, length: lunch.lengthMinutes)
        #expect(await w.until { m.notices.contains { $0.kind == "movedToDay" && $0.text.contains(m.formats.longDay(later)) } })
    }

    @Test func aDragOnTheTimelineAddsAQuickItem() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.addOnGrid(start: 14 * 60, length: 5)
        #expect(m.editor?.fromGrid == true && m.editor?.start == 840 && m.editor?.length == 15)
        m.addOnGrid(start: 15 * 60, length: 45)
        #expect(m.editor?.start == 900 && m.editor?.length == 45)
        m.editor?.title = "Call the garage"
        m.submitEditor()
        #expect(await w.until { m.editor == nil && m.plan.entries.contains { $0.title == "Call the garage" && $0.startMinute == 900 && $0.lengthMinutes == 45 } })
    }

    @Test func quickItemsAreEditedInTheEditor() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.editDay(.add)
        #expect(m.editor?.start == 600)
        m.submitEditor() // an empty title does nothing
        #expect(m.editor?.saving == false)
        m.editor?.title = "Tea\u{7}"
        m.submitEditor()
        #expect(m.editor?.refusal != nil)
        m.editor?.title = "Tea"
        m.submitEditor()
        #expect(await w.until { m.editor == nil && m.plan.entries.contains { $0.title == "Tea" } })
        var tea: DayEntry { m.plan.entries.first { $0.title == "Tea" || $0.title == "Coffee" }! }
        m.editDay(.rename, tea)
        m.editor?.title = "Coffee"
        m.submitEditor()
        #expect(await w.until { m.editor == nil && tea.title == "Coffee" })
        m.editDay(.resize, tea)
        m.editor?.length = 60
        m.submitEditor()
        #expect(await w.until { m.editor == nil && tea.lengthMinutes == 60 })
        m.removeEntry(tea)
        #expect(await w.until { !m.plan.entries.contains { $0.title == "Coffee" } })
    }

    @Test func anArmedSlotStartsOnTimeAndStops() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        try w.setNow("2026-12-21T10:30:00+01:00")
        #expect(await w.until { w.entry("e1")?.arm == .running && m.timer.active != nil })
        #expect(m.timer.active?.title == "Pay the invoice")
        #expect(StatusItem.state(timer: m.timer, now: m.now, notices: 0).label == "Quadrant, Focus, 25 min left")
        m.stopTimer()
        #expect(await w.until { m.timer.active == nil && w.entry("e1")?.arm != .running })
    }

    // Operator patch CR-13: the bell rings once at the start and once at the end, with a sound, never late.
    @Test func theBellRingsAtStartAndEnd() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.toggleBell(w.entry("e1")!)
        #expect(await w.until { w.entry("e1")?.bell == true && w.text("state/day.json").contains("\"bell\"") })
        try w.setNow("2026-12-21T10:30:20+01:00")
        #expect(await w.until { w.text("standin/notifications.jsonl").contains("Pay the invoice starts") })
        try w.setNow("2026-12-21T11:00:10+01:00")
        #expect(await w.until { w.text("standin/notifications.jsonl").contains("Pay the invoice ends") })
        let lines = w.text("standin/notifications.jsonl").components(separatedBy: "\n").filter { $0.contains("bell:") }
        #expect(lines.count == 2)
        #expect(lines.allSatisfy { $0.contains("\"sound\":true") })
        m.toggleBell(w.entry("e1")!)
        #expect(await w.until { w.entry("e1")?.bell == false && !w.text("state/day.json").contains("\"bell\"") })
    }

    @Test func aBellIsNotRungLate() async throws {
        let w = try await AppWorld.started()
        w.model.toggleBell(w.entry("e1")!)
        #expect(await w.until { w.entry("e1")?.bell == true })
        try w.setNow("2026-12-21T12:00:00+01:00")
        try? await Task.sleep(for: .milliseconds(800))
        #expect(!w.text("standin/notifications.jsonl").contains("bell:"))
    }

    @Test func aMissedSlotLeavesOneNoticeThatSurvivesARestart() async throws {
        let w = try await AppWorld.started()
        try w.setNow("2026-12-21T11:30:00+01:00")
        #expect(await w.until { w.model.notices.contains { $0.kind == "missedSlot" } })
        #expect(w.text("standin/notifications.jsonl").components(separatedBy: "\n").count == 2)
        let again = AppModel(seams: w.model.seams)
        await again.start()
        #expect(await w.until { again.notices.contains { $0.kind == "missedSlot" } })
        again.dismiss(again.notices.first { $0.kind == "missedSlot" }!)
        #expect(await w.until { !w.text("state/day.json").contains("missedSlot") })
    }

    @Test func theTomatoArmsAndDisarms() async throws {
        let w = try await AppWorld.started()
        w.model.toggleArm(w.entry("e1")!)
        #expect(await w.until { w.entry("e1")?.arm == .unarmed && w.model.savingEntries.isEmpty })
        w.model.toggleArm(w.entry("e1")!)
        #expect(await w.until { w.entry("e1")?.arm == .armed })
    }

    @Test func aPomodoroRunsWithoutATask() async throws {
        let w = try await AppWorld.started()
        w.model.pomodoro()
        #expect(await w.until { w.model.timer.active != nil })
        #expect(w.model.timer.active?.taskId == nil)
    }

    @Test func stintThatIsMissingIsNamed() async throws {
        let w = try await AppWorld.started(settings: ["stintCommand": "/nowhere/stint"])
        w.model.pomodoro()
        #expect(await w.until { !w.model.notices.isEmpty })
        #expect(w.model.timer.active == nil)
    }

    @Test func midnightTurnsTheDayAndAChosenDayStays() async throws {
        let w = try await AppWorld.started()
        #expect(w.model.dayDate == LocalDate("2026-12-21")!)
        try w.setNow("2026-12-22T00:00:01+01:00")
        #expect(await w.until { w.model.dayDate == LocalDate("2026-12-22")! })
        w.model.go(to: LocalDate("2026-12-30")!)
        try w.setNow("2026-12-23T00:00:01+01:00")
        #expect(await w.until { w.model.today == LocalDate("2026-12-23")! })
        #expect(w.model.dayDate == LocalDate("2026-12-30")!)
    }

    @Test func theCalendarShowsWhenItMay() async throws {
        let on = try await AppWorld.started()
        #expect(await on.until { on.model.dayEvents.map(\.title) == ["Dentist"] })
        #expect(on.model.calendarState == .on)
        let off = try await AppWorld.started(["QUADRANT_CALENDAR_FIXTURE": "refused"])
        #expect(await off.until { off.model.calendarState == .off })
        #expect(off.model.dayEvents.isEmpty)
    }

    @Test func aTaskDoneOutsideLeavesTheDayPlanInStep() async throws {
        let w = try await AppWorld.started()
        try w.cli("done", pay)
        #expect(await w.until { w.entry("e1").map { $0.done || $0.arm == .unarmed } ?? true })
    }
}

@Suite("Menu bar item (US-20, US-21)") @MainActor struct StatusItemTests {
    let now = Date(timeIntervalSince1970: 0)
    func timer(_ minutes: Int, isBreak: Bool = false, paused: Bool = false) -> TimerView {
        .active(.init(isBreak: isBreak, paused: paused, ends: paused ? nil : now.addingTimeInterval(Double(minutes) * 60), remaining: minutes * 60))
    }

    @Test func everyStateHasItsNameAndMark() {
        func state(_ t: TimerView, _ n: Int) -> StatusItem.State { StatusItem.state(timer: t, now: now, notices: n) }
        #expect(state(.none, 0) == .init(icon: Token.icon.menubar, title: "", label: "Quadrant", mark: false))
        #expect(state(.none, 1).label == TX("menubar.notices.one.aria"))
        #expect(state(.none, 1).mark)
        #expect(state(.notInstalled, 3).label == TX("menubar.notices.other.aria", ["count": "3"]))
        #expect(state(timer(12), 0).title.contains("12"))
        #expect(state(timer(5, isBreak: true), 0).label.contains(TX("timer.break")))
        #expect(state(timer(12), 2).label == TX("menubar.timerNotices.aria", ["minutes": "12", "phase": TX("timer.focus"), "count": "2"]))
        #expect(state(timer(12, paused: true), 0).label == TX("menubar.timer.paused.aria"))
        #expect(StatusItem.image(Token.icon.menubar, mark: true).isTemplate)
        #expect(StatusItem.image(Token.icon.menubar, mark: false).isTemplate)
    }
}
