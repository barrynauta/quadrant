import Foundation
import Testing
@testable import QuadrantCore

@Suite("App scheduler on a fake clock (US-31, US-32, US-33, NAT-09)") struct SchedulerTests {
    func pass(_ w: ArmWorld, settling: Set<String> = []) -> AppScheduler.Pass { AppScheduler(engine: w.engine).pass(settling: settling) }
    let focusUntilNoon = StintStatus(state: "running", phase: "focus", ends: at("2026-12-21T12:00:00+01:00"), from: "other", started: at("2026-12-21T09:00:00+01:00"))

    @Test func theNextPassIsTheSlotStartThenMidnight() throws {
        let w = try ArmWorld(entries: [slot(start: "10:30", minutes: 30, arm: .armed)])
        let before = pass(w)
        #expect(before.next == at("2026-12-21T10:30:00+01:00"))
        #expect(before.timer == .none)
        #expect(w.timer.requests.isEmpty)
        w.clock.set(at("2026-12-21T10:30:00+01:00"))
        let started = pass(w)
        #expect(w.entry().arm == .running)
        #expect(started.timer.active?.taskId == "m4n5p6q7r8")
        #expect(started.timer.active?.minutes(now: w.clock.now) == 25)
        #expect(started.events.isEmpty)
        #expect(started.next == at("2026-12-21T10:55:01+01:00"))
        #expect(try pass(ArmWorld(entries: [])).next == at("2026-12-22T00:00:00+01:00"))
    }

    @Test func anEndedTimerEndsItsEntryButNotWhileItSettles() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        w.timer.status = .status(StintStatus(state: "idle"))
        _ = pass(w, settling: ["e1"])
        #expect(w.entry().arm == .running)
        _ = pass(w)
        #expect(w.entry().arm == .ended)
    }

    @Test func aPassedSlotIsMissedOnce() throws {
        let w = try ArmWorld(now: "2026-12-21T11:00:00+01:00", entries: [slot(start: "10:30", minutes: 30, arm: .armed)])
        guard case .missed(let e)? = pass(w).events.first else { Issue.record("not missed"); return }
        #expect(e.arm == .missed)
        #expect(pass(w).events.isEmpty)
        #expect(w.timer.requests.isEmpty)
    }

    @Test func aSlotThatBeganWhileTheMacSleptStartsLate() throws {
        let w = try ArmWorld(now: "2026-12-21T10:45:00+01:00", entries: [slot(start: "10:30", minutes: 30, arm: .armed)])
        #expect(pass(w).events.isEmpty)
        #expect(w.entry().arm == .running)
        #expect(w.timer.requests.count == 1)
    }

    @Test func theEntryArmedFirstGoesFirstAndTheOtherWaits() throws {
        var a = slot("e1", start: "10:00", minutes: 60, arm: .armed), b = slot("e2", task: "c2d3e4f5g6", start: "10:00", minutes: 60, arm: .armed)
        a.armedAt = at("2026-12-21T09:30:00+01:00")
        b.armedAt = at("2026-12-21T09:20:00+01:00")
        let w = try ArmWorld(entries: [a, b])
        let p = pass(w)
        #expect(w.entry("e2").arm == .running)
        #expect(w.entry("e1").arm == .waiting)
        #expect(p.hasWaiting)
        #expect(w.timer.requests.count == 1)
    }

    @Test func aFailedStartIsReportedAndNotRepeated() throws {
        let cases: [(StintAnswer, AppScheduler.Reason)] = [(.missing(notTrusted: false), .missing), (.refused(message: "no"), .refused), (.noAnswer, .noAnswer)]
        for (answer, reason) in cases {
            let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30, arm: .armed)])
            w.timer.startAnswer = answer
            guard case .startFailed(let e, let r)? = pass(w).events.first else { Issue.record("no event for \(reason)"); continue }
            #expect(e.entryId == "e1")
            #expect(r == reason)
            let asked = w.timer.requests.count
            _ = pass(w)
            #expect(w.timer.requests.count == asked)
        }
    }

    @Test func anUnreadableStatusStartsAndEndsNothing() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30, arm: .armed), slot("e2", task: "x", start: "10:00", minutes: 30, arm: .running)])
        w.timer.status = .unreadable
        let p = pass(w)
        #expect(p.events == [.statusUnreadable])
        #expect(p.timer == .unreadable)
        #expect(w.entry("e1").arm == .armed)
        #expect(w.entry("e2").arm == .running)
        #expect(w.timer.requests.isEmpty)
    }

    @Test func aTaskDoneOutsideStopsItsTimer() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        let p = AppScheduler(engine: w.engine).completeOutside(["m4n5p6q7r8": "Pay the invoice", "other": "Not on the day"])
        #expect(w.timer.requests.last == "stop")
        #expect(p.events.isEmpty)
        #expect(p.timer == .none)
        #expect(!w.state.readDay().entries.contains { $0.taskId == "m4n5p6q7r8" && !$0.done })
    }

    @Test func aStopThatFailsIsReported() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        w.timer.stopAnswer = .noAnswer
        #expect(try AppScheduler(engine: w.engine).stopTimer() == .noAnswer)
        guard case .stopFailed? = AppScheduler(engine: w.engine).completeOutside(["m4n5p6q7r8": "Pay"]).events.first else { Issue.record("no event"); return }
    }

    @Test func stopWorksForAnyTimerAndSaysWhenStintIsMissing() throws {
        let w = try ArmWorld(entries: [])
        w.timer.status = .status(focusUntilNoon)
        #expect(try AppScheduler(engine: w.engine).stopTimer() == nil)
        #expect(w.timer.requests == ["stop"])
        w.timer.status = .notInstalled
        #expect(try AppScheduler(engine: w.engine).stopTimer() == .missing)
    }

    @Test func theTomatoArmsDisarmsAndStartsInsideTheSlot() throws {
        let w = try ArmWorld(entries: [slot(start: "10:30", minutes: 30), slot("e2", task: "x", start: "10:00", minutes: 30)])
        let s = AppScheduler(engine: w.engine)
        #expect(try s.toggleArm(entryId: "e1") == nil)
        #expect(w.entry().arm == .armed)
        #expect(w.entry().armedAt == w.clock.now)
        #expect(try s.toggleArm(entryId: "e1") == nil)
        #expect(w.entry().arm == .unarmed)
        #expect(try s.toggleArm(entryId: "e2") == nil)
        #expect(w.entry("e2").arm == .running)
        #expect(try s.toggleArm(entryId: "e2") == nil)
        #expect(w.timer.requests.count == 1)
        #expect(try s.toggleArm(entryId: "gone") == nil)
    }

    @Test func armingInsideTheSlotWaitsForAnotherTimer() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30), slot("e2", task: "x", start: "09:00", minutes: 30)])
        w.timer.status = .status(focusUntilNoon)
        let s = AppScheduler(engine: w.engine)
        _ = try s.toggleArm(entryId: "e1")
        #expect(w.entry().arm == .waiting)
        _ = try s.toggleArm(entryId: "e2") // its slot is over
        #expect(w.entry("e2").arm == .missed)
        #expect(w.timer.requests.isEmpty)
        guard case .missed? = try { () -> AppScheduler.Event? in w.timer.status = .status(StintStatus(state: "idle")); return try s.toggleArm(entryId: "e2") }() else { Issue.record("no event"); return }
    }

    @Test func thePomodoroIsSentAndItsAnswersAreSorted() throws {
        let w = try ArmWorld(entries: [])
        let s = AppScheduler(engine: w.engine)
        #expect(s.pomodoro() == .started)
        #expect(w.timer.requests == ["start until=2026-12-21T10:25+01:00 break=2026-12-21T10:30+01:00 ref=-"])
        w.timer.startAnswer = .refused(message: "a timer is already running")
        #expect(s.pomodoro() == .refused(message: "a timer is already running"))
        w.timer.startAnswer = .missing(notTrusted: false)
        #expect(s.pomodoro() == .failed(.missing))
        // no answer, but Stint shows the timer that was asked for
        w.timer.startAnswer = .noAnswer
        #expect(s.pomodoro() == .started)
        w.timer.status = .status(StintStatus(state: "idle"))
        #expect(s.pomodoro() == .failed(.noAnswer))
    }

    @Test func theTimerViewCountsUpAndShowsPauses() throws {
        let w = try ArmWorld(entries: [])
        let s = AppScheduler(engine: w.engine)
        let empty = DayPlan()
        #expect(s.timerView(.notInstalled, plan: empty) == .notInstalled)
        #expect(TimerView.notInstalled.active == nil)
        var status = focusUntilNoon
        status.ends = at("2026-12-21T10:01:01+01:00")
        #expect(s.timerView(.status(status), plan: empty).active?.minutes(now: w.clock.now) == 2)
        status.ends = nil
        status.state = "paused"
        status.remaining = 90
        status.phase = "break"
        let view = s.timerView(.status(status), plan: empty).active
        #expect(view?.paused == true)
        #expect(view?.isBreak == true)
        #expect(view?.minutes(now: w.clock.now) == 2)
        #expect(view?.title == nil)
    }

    @Test func missedNoticesSurviveInTheDayFile() throws {
        let w = try ArmWorld(entries: [slot(start: "23:45", minutes: 30)])
        let n = MissedNotice(w.entry())
        #expect(n.end == 1440)
        try w.state.updateDay(wait: 1) { $0.add(missed: n); $0.add(missed: n) }
        #expect(w.state.readDay().missedNotices == [n])
        try w.state.updateDay(wait: 1) { $0.dismiss(missed: n) }
        #expect(w.state.readDay().missedNotices.isEmpty)
    }
}

@Suite("A task planned twice (US-32 AC4, AC13)") struct TwiceTests {
    func world() throws -> ArmWorld {
        var other = slot(start: "14:00", minutes: 30, arm: .armed)
        other.entryId = "e2"
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30), other])
        _ = try w.engine.start(entryId: "e1")
        return w
    }

    @Test func theTimerStopsOnlyForItsOwnEntry() throws {
        let w = try world()
        let before = w.timer.requests.count
        let plan = w.engine.state.readDay()
        _ = try w.engine.takeOff(plan.entries.filter { $0.entryId == "e2" })
        #expect(w.timer.requests.count == before)
        #expect(w.entry().arm == .running)
    }

    @Test func completingStopsTheTimerOnce() throws {
        let w = try world()
        let r = try w.engine.takeOff(w.engine.state.readDay().entries, completedTitle: "Pay")
        #expect(r.effects.count { $0.kind == .timerStopped } == 1)
        #expect(w.engine.state.readDay().entries.allSatisfy { $0.done && $0.arm == .unarmed })
    }

    @Test func entriesOfATaskThatIsGoneLeave() throws {
        let w = try world()
        let p = AppScheduler(engine: w.engine).removeGone(["m4n5p6q7r8"])
        #expect(p.plan.entries.isEmpty)
        #expect(AppScheduler(engine: w.engine).removeGone(["zzz"]).events.isEmpty)
    }
}
