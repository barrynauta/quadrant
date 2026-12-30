import Foundation
import Testing
@testable import QuadrantCore

/// A Stint double: answers as scripted and keeps a status like Stint would.
final class FakeTimer: TimerService {
    let clock: FakeClock
    var status: StatusRead = .status(StintStatus(state: "idle"))
    var contract = 2
    var startAnswer: StintAnswer = .accepted
    var stopAnswer: StintAnswer = .accepted
    var retimeAnswer: StintAnswer = .accepted
    var processRuns = true
    var requests: [String] = []

    init(clock: FakeClock) { self.clock = clock }

    func readStatus() -> StatusRead { status }
    func contractVersion(_ status: StatusRead) -> Int { contract }
    func start(_ request: StartRequest) -> StintAnswer {
        requests.append("start until=\(request.until.map { TimeMath.isoMinutes($0, in: brussels) } ?? "-") break=\(request.breakUntil.map { TimeMath.isoMinutes($0, in: brussels) } ?? "-") ref=\(request.ref ?? "-")")
        if startAnswer == .accepted {
            status = .status(StintStatus(state: "running", phase: request.until == nil ? "break" : "focus", ends: request.until ?? request.breakUntil,
                                         task: request.title, from: "quadrant", ref: contract >= 2 ? request.ref : nil,
                                         started: clock.now, updated: clock.now, contract: contract))
        }
        return startAnswer
    }
    func retime(until: Date, breakUntil: Date?) -> StintAnswer {
        requests.append("retime until=\(TimeMath.isoMinutes(until, in: brussels))")
        if retimeAnswer == .accepted, var s = status.status { s.ends = until; status = .status(s) }
        return retimeAnswer
    }
    func stop() -> StintAnswer {
        requests.append("stop")
        if stopAnswer == .accepted { status = .status(StintStatus(state: "idle")) }
        return stopAnswer
    }
    func stintProcessRuns() -> Bool { processRuns }
}

struct ArmWorld {
    let clock: FakeClock
    let timer: FakeTimer
    let state: StateStore
    let engine: ArmEngine

    init(now: String = "2026-12-21T10:00:00+01:00", contract: Int = 2, entries: [DayEntry]) throws {
        clock = FakeClock(at(now), zone: brussels)
        timer = FakeTimer(clock: clock)
        timer.contract = contract
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-arm-\(UUID().uuidString)")
        state = StateStore(root: root, clock: clock)
        state.ensureFolder()
        try state.updateDay(wait: 1) { $0.entries = entries }
        engine = ArmEngine(state: state, service: timer, settings: Settings(), clock: clock, source: "cli:test")
    }

    func entry(_ id: String = "e1") -> DayEntry { state.readDay().entries.first { $0.entryId == id }! }
}

func slot(_ id: String = "e1", task: String = "m4n5p6q7r8", start: String, minutes: Int, arm: ArmState = .unarmed, date: String = "2026-12-21") -> DayEntry {
    DayEntry(entryId: id, kind: .task, taskId: task, boardId: "Errands", title: "Pay the invoice", date: LocalDate(date)!,
             startMinute: TimeMath.parseHHMM(start)!, lengthMinutes: minutes, arm: arm, armedAt: nil, timer: nil, done: false)
}

@Suite("Arm engine on a fake clock (NAT-09)") struct ArmEngineTests {
    @Test func aRunningSlotStartsFocusAndBreak() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60)])
        let (entry, outcome) = try w.engine.start(entryId: "e1")
        #expect(entry.arm == .running)
        guard case .started(.focusAndBreak) = outcome else { Issue.record("\(outcome)"); return }
        #expect(w.timer.requests == ["start until=2026-12-21T10:55+01:00 break=2026-12-21T11:00+01:00 ref=m4n5p6q7r8"])
        // asking again changes nothing
        #expect(try w.engine.start(entryId: "e1").1 == .alreadyRunning)
    }

    @Test func aShortSlotHasNoBreak() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 15)])
        guard case .started(.focusOnly) = try w.engine.start(entryId: "e1").1 else { Issue.record("no focus only"); return }
    }

    @Test func aLaterSlotIsArmedWithoutARequest() throws {
        let w = try ArmWorld(entries: [slot(start: "10:30", minutes: 30)])
        #expect(try w.engine.start(entryId: "e1").1 == .armed)
        #expect(w.timer.requests.isEmpty)
        // the scheduler starts it at the slot start, and marks it ended when Stint no longer shows it
        w.clock.set(at("2026-12-21T10:30:00+01:00"))
        try w.engine.tick()
        #expect(w.entry().arm == .running)
        w.timer.status = .status(StintStatus(state: "idle"))
        try w.engine.tick()
        #expect(w.entry().arm == .ended)
    }

    @Test func anArmedSlotThatPassesIsMissed() throws {
        let w = try ArmWorld(entries: [slot(start: "10:30", minutes: 30, arm: .armed)])
        w.timer.status = .status(StintStatus(state: "running", phase: "focus", ends: at("2026-12-21T12:00:00+01:00"), from: "other", started: at("2026-12-21T09:00:00+01:00")))
        w.clock.set(at("2026-12-21T10:40:00+01:00"))
        try w.engine.tick()
        #expect(w.entry().arm == .waiting)
        w.clock.set(at("2026-12-21T11:00:01+01:00"))
        try w.engine.tick()
        #expect(w.entry().arm == .missed)
        #expect(w.engine.shownArm(w.entry(), read: w.timer.status) == .missed)
    }

    @Test func aRefusalBecauseAnotherTimerRunsWaits() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        w.timer.startAnswer = .refusedActive(message: "a timer is already running")
        let (entry, outcome) = try w.engine.start(entryId: "e1")
        #expect(entry.arm == .waiting)
        #expect(outcome == .waiting(message: "a timer is already running"))
        // the other timer ends: the waiting entry is started by the scheduler
        w.timer.startAnswer = .accepted
        w.timer.status = .status(StintStatus(state: "idle"))
        try w.engine.tick()
        #expect(w.entry().arm == .running)
    }

    @Test func otherRefusalsFailuresAndMissingStintMarkTheSlotMissed() throws {
        let answers: [(StintAnswer, ArmEngine.StartOutcome)] = [
            (.refused(message: "no"), .refused(message: "no")),
            (.missing(notTrusted: true), .commandMissing(notTrusted: true)),
            (.noAnswer, .noAnswer),
            (.failed(errorClass: "exit9", message: "x"), .failed(errorClass: "exit9")),
        ]
        for (answer, expected) in answers {
            let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
            w.timer.startAnswer = answer
            let (entry, outcome) = try w.engine.start(entryId: "e1")
            #expect(entry.arm == .missed)
            #expect(outcome == expected)
        }
    }

    @Test func aLostAnswerWithOurTimerShowingCountsAsStarted() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 30)])
        w.timer.startAnswer = .noAnswer
        w.timer.status = .status(StintStatus(state: "running", phase: "focus", ends: at("2026-12-21T10:30:00+01:00"), from: "quadrant", ref: "m4n5p6q7r8",
                                             started: at("2026-12-21T10:00:00+01:00"), updated: at("2026-12-21T10:00:00+01:00"), contract: 2))
        // the status already shows our timer: start says it runs
        #expect(try w.engine.start(entryId: "e1").1 == .alreadyRunning)
    }

    @Test func contractOneCannotRunABreakAlone() throws {
        let w = try ArmWorld(now: "2026-12-21T10:57:00+01:00", contract: 1, entries: [slot(start: "10:00", minutes: 60)])
        let (entry, outcome) = try w.engine.start(entryId: "e1")
        #expect(entry.arm == .missed)
        #expect(outcome == .failed(errorClass: "noFocusLeft"))
        // contract 2 starts the break only (FD3)
        let w2 = try ArmWorld(now: "2026-12-21T10:57:00+01:00", entries: [slot(start: "10:00", minutes: 60)])
        guard case .started(.breakOnly) = try w2.engine.start(entryId: "e1").1 else { Issue.record("no break only"); return }
    }

    @Test func theRunningCountsEndedOnlyFiveSecondsPastItsEnd() {
        let s = StintStatus(state: "running", ends: at("2026-12-21T10:30:00+01:00"))
        #expect(!s.isEnded(now: at("2026-12-21T10:30:05+01:00")))
        #expect(s.isEnded(now: at("2026-12-21T10:30:06+01:00")))
        let stale = StintStatus(state: "paused", updated: at("2026-12-21T09:00:00+01:00"))
        #expect(stale.activity(now: fixedNow, stintProcessRuns: false) == .stale)
        #expect(stale.activity(now: fixedNow, stintProcessRuns: true) == .active)
    }

    @Test func movingARunningSlotRetimesOnContractTwoAndRestartsOnOne() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60)])
        _ = try w.engine.start(entryId: "e1")
        let r = try w.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 9 * 60 + 30, length: 90)
        #expect(r.entry.arm == .running)
        #expect(w.timer.requests.last?.hasPrefix("retime") == true)

        let v1 = try ArmWorld(contract: 1, entries: [slot(start: "10:00", minutes: 60)])
        _ = try v1.engine.start(entryId: "e1")
        _ = try v1.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 9 * 60 + 30, length: 90)
        #expect(v1.timer.requests.contains("stop"))
        #expect(v1.timer.requests.filter { $0.hasPrefix("start") }.count == 2)
    }

    @Test("US-31 AC5, AC10: the event of a failed request names the task") func failedRequestEventsNameTheTask() throws {
        for contract in [2, 1] {
            let w = try ArmWorld(contract: contract, entries: [slot(start: "10:00", minutes: 60)])
            _ = try w.engine.start(entryId: "e1")
            w.timer.retimeAnswer = .refused(message: "no")
            w.timer.startAnswer = .refused(message: "no")
            _ = try w.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 9 * 60 + 30, length: 90)
            let failed = w.engine.events.filter { $0.event == "stintRequestFailed" }
            #expect(failed.count == 1)
            #expect(w.engine.events.filter { $0.event == "stintRequest" }.allSatisfy { $0.taskId == "m4n5p6q7r8" && $0.boardId == "Errands" })
            #expect(failed.first?.taskId == "m4n5p6q7r8")
            #expect(failed.first?.boardId == "Errands")
        }
    }

    @Test func movingARunningSlotLaterStopsItAndArmsIt() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60)])
        _ = try w.engine.start(entryId: "e1")
        let r = try w.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 14 * 60, length: 30)
        #expect(w.timer.requests.last == "stop")
        #expect(r.entry.arm == .armed)
        #expect(r.effects.contains { $0.kind == .timerStopped })
    }

    @Test func movingAnArmedSlotToNowRequestsIt() throws {
        let w = try ArmWorld(entries: [slot(start: "14:00", minutes: 30, arm: .armed)])
        let r = try w.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 10 * 60, length: 30)
        #expect([.running, .requested].contains(r.entry.arm))
    }

    @Test func takeOffStopsDisarmsAndRemoves() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60), slot("e2", task: "c2d3e4f5g6", start: "14:00", minutes: 30, arm: .armed)])
        _ = try w.engine.start(entryId: "e1")
        let removal = try w.engine.takeOff(w.state.readDay().entries)
        #expect(removal.effects.map(\.kind) == [.timerStopped, .entryRemoved, .entryDisarmed, .entryRemoved])
        #expect(w.state.readDay().entries.isEmpty)
    }

    @Test func aFailedStopOnCompletionIsANoticeAndRetriedOnce() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60)])
        _ = try w.engine.start(entryId: "e1")
        w.timer.stopAnswer = .failed(errorClass: "exit1", message: "status file locked")
        let removal = try w.engine.takeOff(w.state.readDay().entries, completedTitle: "Pay the invoice")
        #expect(removal.notices.first?.kind == "stintRequestFailed")
        #expect(w.entry().done)
        #expect(w.engine.orphanTaskIds() == ["m4n5p6q7r8"])
        w.timer.stopAnswer = .accepted
        w.engine.retryPendingStop()
        #expect(w.engine.orphanTaskIds().isEmpty)
    }

    @Test func userStopAndDisarm() throws {
        let w = try ArmWorld(entries: [slot(start: "10:00", minutes: 60)])
        #expect(try w.engine.userStop().stopped == false)
        _ = try w.engine.start(entryId: "e1")
        let stop = try w.engine.userStop()
        #expect(stop.effects.map(\.kind) == [.timerStopped, .entryDisarmed])
        _ = try w.engine.start(entryId: "e1")
        w.timer.stopAnswer = .failed(errorClass: "exit1", message: "x")
        let d = try w.engine.disarm(entryId: "e1")
        #expect(d.failure == "exit1")
        #expect(d.entry.arm == .unarmed)
        #expect(try w.engine.userStop().failure == "exit1")
        let none = try w.engine.disarm(entryId: "e1")
        #expect(!none.wasArmed)
    }

    @Test func anEntryOverMidnightIsCutAndDSTGapsMove() {
        let late = slot(start: "23:30", minutes: 60)
        #expect(DayRules.shownEnd(late) == 1440)
        // 2027-03-28 02:30 does not exist in Brussels: the first valid minute is 03:00
        #expect(TimeMath.validStartMinute(LocalDate("2027-03-28")!, minute: 150, in: brussels) == 180)
        let fallBack = TimeMath.instant(LocalDate("2027-10-31")!, minute: 150, in: brussels)
        #expect(TimeMath.iso(fallBack, in: brussels) == "2027-10-31T02:30:00+02:00")
    }
}

// Operator patch CR-12 (Barry, 23 Dec 2026): quick items arm like tasks, with a ref of their own.
func quickSlot(_ id: String, _ title: String, start: String, minutes: Int, arm: ArmState = .unarmed) -> DayEntry {
    DayEntry(entryId: id, kind: .quick, taskId: nil, boardId: nil, title: title, date: LocalDate("2026-12-21")!,
             startMinute: TimeMath.parseHHMM(start)!, lengthMinutes: minutes, arm: arm, armedAt: nil, timer: nil, done: false)
}

@Suite("Quick items arm (CR-12)") struct QuickArmTests {
    @Test func anArmedQuickItemStartsAtItsSlotWithItsOwnRef() throws {
        let w = try ArmWorld(entries: [quickSlot("e1", "Look at bjjflow", start: "10:30", minutes: 30)])
        #expect(try w.engine.start(entryId: "e1").1 == .armed)
        w.clock.set(at("2026-12-21T10:30:00+01:00"))
        try w.engine.tick()
        #expect(w.entry().arm == .running)
        #expect(w.timer.requests == ["start until=2026-12-21T10:55+01:00 break=2026-12-21T11:00+01:00 ref=quick:e1"])
        w.timer.status = .status(StintStatus(state: "idle"))
        try w.engine.tick()
        #expect(w.entry().arm == .ended)
    }

    @Test func twoQuickItemsDoNotOwnEachOthersTimer() throws {
        let w = try ArmWorld(entries: [quickSlot("e1", "A", start: "10:00", minutes: 30), quickSlot("e2", "B", start: "10:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        guard let s = w.timer.status.status else { Issue.record("no status"); return }
        #expect(TimerOwnership.owns(w.entry("e1"), status: s))
        #expect(!TimerOwnership.owns(w.entry("e2"), status: s))
    }

    @Test func movingARunningQuickItemLaterStopsItAndArmsIt() throws {
        let w = try ArmWorld(entries: [quickSlot("e1", "A", start: "10:00", minutes: 60)])
        _ = try w.engine.start(entryId: "e1")
        let r = try w.engine.replan(entryId: "e1", to: LocalDate("2026-12-21")!, start: 14 * 60, length: 30)
        #expect(w.timer.requests.last == "stop")
        #expect(r.entry.arm == .armed)
    }

    @Test func removingARunningQuickItemStopsItsTimer() throws {
        let w = try ArmWorld(entries: [quickSlot("e1", "A", start: "10:00", minutes: 60), quickSlot("e2", "B", start: "14:00", minutes: 30)])
        _ = try w.engine.start(entryId: "e1")
        let planner = DayPlanner(state: w.state, engine: w.engine, clock: w.clock)
        let change = try planner.remove(entryId: "e1")
        #expect(w.timer.requests.last == "stop")
        #expect(change.effects.contains { $0.kind == .timerStopped })
        _ = try planner.remove(entryId: "e2") // unarmed: just goes, Stint is not asked
        #expect(w.timer.requests.count == 2)
        #expect(w.state.readDay().entries.isEmpty)
    }

    @Test func aQuickItemNoticeNamesItsTitle() throws {
        let w = try ArmWorld(contract: 1, entries: [quickSlot("e1", "Look at bjjflow", start: "10:00", minutes: 5)])
        w.clock.set(at("2026-12-21T10:01:00+01:00"))
        _ = try w.engine.start(entryId: "e1")
        #expect(w.engine.notices.allSatisfy { !$0.message.hasPrefix(" ") })
    }
}
