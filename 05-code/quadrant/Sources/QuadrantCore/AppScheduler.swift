import Foundation

/// The timer Stint shows, as the day view and the menu bar need it (FOC-R50).
public enum TimerView: Equatable, Sendable {
    case notInstalled
    case unreadable
    case none
    case active(Active)

    public struct Active: Equatable, Sendable {
        public var isBreak: Bool
        public var paused: Bool
        public var ends: Date?
        public var remaining: Int?
        /// The task of the timer, when Quadrant owns it; nil is a timer without a task.
        public var taskId: String?
        public var title: String?

        /// Minutes left, rounded up.
        public func minutes(now: Date) -> Int {
            let seconds = paused ? Double(remaining ?? 0) : (ends.map { $0.timeIntervalSince(now) } ?? Double(remaining ?? 0))
            return Int((max(0, seconds) / 60).rounded(.up))
        }
    }

    public var active: Active? { if case .active(let a) = self { return a }; return nil }
}

/// The app's side of the arm state machine (3.4, AD-28): one pass at each boundary, status change,
/// launch and wake. The passes are driven by the injected clock (NAT-09).
public final class AppScheduler {
    public enum Reason: Equatable, Sendable { case missing, refused, noAnswer, unreadable }

    public enum Event: Equatable, Sendable {
        /// The slot passed without a start (sticky `missedSlot`).
        case missed(DayEntry)
        /// A start request failed (sticky `stintRequestFailed`, and `stintMissing` when Stint is not there).
        case startFailed(DayEntry, Reason)
        /// The status file cannot be read.
        case statusUnreadable
        case stopFailed(DayEntry?, Reason)
        /// The status is older than 10 minutes and Stint does not run (2-V15).
        case stale
    }

    public struct Pass: Sendable {
        public var plan: DayPlan
        public var timer: TimerView
        public var events: [Event]
        public var log: [LogEvent]
        /// When the next pass is due by the clock, nil when nothing is planned.
        public var next: Date?
        public var hasWaiting: Bool
    }

    let engine: ArmEngine
    let state: StateStore
    let clock: any TimeSource
    var events: [Event] = []

    public init(engine: ArmEngine) {
        self.engine = engine
        self.state = engine.state
        self.clock = engine.clock
    }

    public static func reason(_ answer: StintAnswer?) -> Reason {
        switch answer {
        case .missing: return .missing
        case .noAnswer: return .noAnswer
        default: return .refused
        }
    }

    /// `settling` holds the entries this program started moments ago: a status file that does not
    /// show their timer yet does not end them.
    public func pass(settling: Set<String> = []) -> Pass {
        events = []
        engine.retryPendingStop()
        let read = engine.status()
        if engine.notices.contains(where: { $0.kind == "stintStatusStale" }) { events.append(.stale) }
        if read == .unreadable {
            events.append(.statusUnreadable)
        } else {
            resolveRequests(read)
            endFinished(read, settling: settling)
        }
        missPassedSlots()
        if read != .unreadable { startDue() }
        return result()
    }

    func result() -> Pass {
        let plan = state.readDay()
        let read = engine.status()
        return Pass(plan: plan, timer: timerView(read, plan: plan), events: events, log: engine.events,
                    next: nextBoundary(plan, read: read), hasWaiting: plan.entries.contains { $0.arm == .waiting && !$0.done })
    }

    func resolveRequests(_ read: StatusRead) {
        let before = state.readDay().entries.filter { $0.arm == .requested }
        engine.resolveRequested(read: read)
        let after = state.readDay().entries
        for entry in before where after.contains(where: { $0.entryId == entry.entryId && $0.arm == .missed }) {
            events.append(.startFailed(entry, .noAnswer)) // FD19: missed with a notice, never asked again
        }
    }

    func endFinished(_ read: StatusRead, settling: Set<String>) {
        for entry in state.readDay().entries where entry.arm == .running && !entry.done && !settling.contains(entry.entryId) && !engine.shows(entry, read) {
            _ = try? engine.transition(entry.entryId, onlyIf: [.running]) { $0.arm = .ended }
        }
    }

    func missPassedSlots() {
        for entry in state.readDay().entries where [.armed, .waiting].contains(entry.arm) && !entry.done && clock.now >= entry.interval(in: clock.zone).end {
            miss(entry)
        }
    }

    func miss(_ entry: DayEntry) {
        guard let missed = try? engine.transition(entry.entryId, onlyIf: [.armed, .waiting, .missed], { $0.arm = .missed }) else { return }
        events.append(.missed(missed))
    }

    func dueEntries() -> [DayEntry] {
        state.readDay().entries
            .filter { [.armed, .waiting].contains($0.arm) && !$0.done }
            .filter { let (s, e) = $0.interval(in: clock.zone); return clock.now >= s && clock.now < e }
            .sorted { ($0.armedAt ?? .distantPast) < ($1.armedAt ?? .distantPast) }
    }

    /// One request at a time: the entry armed first goes first, the others wait (FOC-R47, FD20).
    func startDue() {
        for _ in 0..<20 {
            guard let first = dueEntries().first else { return }
            let inFlight = state.readDay().entries.contains { $0.arm == .requested && !$0.done }
            if inFlight || engine.isActive(engine.service.readStatus()) { return waitAll() }
            do {
                let (entry, outcome) = try engine.start(entryId: first.entryId, onlyIf: [.armed, .waiting])
                if !handle(outcome, of: entry) { return waitAll() }
            } catch is ArmEngine.EntryChanged {
                continue // disarmed meanwhile: re-read the day and plan again (US-31 AC13)
            } catch {
                return
            }
        }
    }

    func waitAll() {
        for entry in dueEntries() where entry.arm == .armed {
            _ = try? engine.transition(entry.entryId, onlyIf: [.armed]) { $0.arm = .waiting }
        }
    }

    /// True when the next due entry may be tried: this one took no timer.
    func handle(_ outcome: ArmEngine.StartOutcome, of entry: DayEntry) -> Bool {
        switch outcome {
        case .started, .alreadyRunning, .waiting, .armed: return false
        case .refused: events.append(.startFailed(entry, .refused))
        case .noAnswer: events.append(.startFailed(entry, .noAnswer))
        case .commandMissing: events.append(.startFailed(entry, .missing))
        case .failed(let c) where c == "noFocusLeft": events.append(.missed(entry))
        case .failed: events.append(.startFailed(entry, .refused))
        case .slotOver: miss(entry)
        }
        return true
    }

    public func timerView(_ read: StatusRead, plan: DayPlan) -> TimerView {
        switch read {
        case .notInstalled: return .notInstalled
        case .unreadable: return .unreadable
        case .status(let s):
            guard engine.isActive(read) else { return .none }
            let owner = TimerOwnership.owner(in: plan.entries, status: s)
            return .active(.init(isBreak: s.phase == "break", paused: s.state != "running", ends: s.ends, remaining: s.remaining,
                                 taskId: owner?.taskId, title: owner?.title))
        }
    }

    func nextBoundary(_ plan: DayPlan, read: StatusRead) -> Date? {
        var dates: [Date] = [TimeMath.startOfDay(clock.today.adding(days: 1), in: clock.zone)]
        for entry in plan.entries where [.armed, .waiting].contains(entry.arm) && !entry.done {
            let (start, end) = entry.interval(in: clock.zone)
            dates += [start, end]
        }
        if let s = read.status, s.state == "running", let ends = s.ends { dates += [ends.addingTimeInterval(1), ends.addingTimeInterval(6)] }
        return dates.filter { $0 > clock.now }.min()
    }

    /// Entries whose task another program completed: marked done, disarmed, their timer stopped (US-32 AC13).
    public func completeOutside(_ tasks: [String: String]) -> Pass {
        events = []
        for (id, title) in tasks {
            let entries = state.readDay().entries.filter { $0.taskId == id && $0.kind == .task && !$0.done }
            guard !entries.isEmpty, let removal = try? engine.takeOff(entries, completedTitle: title) else { continue }
            if removal.notices.contains(where: { $0.kind == "stintRequestFailed" }) {
                events.append(.stopFailed(entries.first, AppScheduler.reason(engine.lastAnswer)))
            }
        }
        return result()
    }

    /// Entries whose task is in no board file any more leave the day like an unplanned one (US-32 AC13).
    public func removeGone(_ ids: Set<String>) -> Pass {
        events = []
        let entries = state.readDay().entries.filter { $0.kind == .task && !$0.done && $0.taskId.map(ids.contains) ?? false }
        if !entries.isEmpty, let removal = try? engine.takeOff(entries), removal.notices.contains(where: { $0.kind == "stintRequestFailed" }) {
            events.append(.stopFailed(entries.first, AppScheduler.reason(engine.lastAnswer)))
        }
        return result()
    }
}

/// A missed-slot notice kept in `day.json`, so it survives a restart (I4, US-49 AC3).
public struct MissedNotice: Equatable, Sendable {
    public var entryId: String
    public var title: String
    public var date: LocalDate
    public var start: Int
    public var end: Int

    public init(_ entry: DayEntry) {
        entryId = entry.entryId
        title = entry.title ?? entry.taskId ?? ""
        date = entry.date
        start = entry.startMinute
        end = DayRules.shownEnd(entry)
    }

    init?(_ o: [String: Any]) {
        guard JSONRead.string(o, "kind") == "missedSlot", let id = JSONRead.string(o, "entryId"), let title = JSONRead.string(o, "title"),
              let date = JSONRead.string(o, "date").flatMap({ LocalDate($0) }), let start = JSONRead.int(o, "startMinute"),
              let end = JSONRead.int(o, "endMinute") else { return nil }
        self.entryId = id
        self.title = title
        self.date = date
        self.start = start
        self.end = end
    }

    var json: [String: Any] {
        ["kind": "missedSlot", "entryId": entryId, "title": title, "date": date.description, "startMinute": start, "endMinute": end]
    }
}

extension DayPlan {
    public var missedNotices: [MissedNotice] { (extraTop["notices"] as? [[String: Any]] ?? []).compactMap { MissedNotice($0) } }

    public mutating func add(missed: MissedNotice) {
        var list = extraTop["notices"] as? [[String: Any]] ?? []
        guard !missedNotices.contains(missed) else { return }
        list.append(missed.json)
        extraTop["notices"] = Array(list.suffix(50))
    }

    public mutating func dismiss(missed: MissedNotice) {
        let list = extraTop["notices"] as? [[String: Any]] ?? []
        extraTop["notices"] = list.filter { MissedNotice($0) != missed }
    }
}

extension AppScheduler {
    public enum PomodoroOutcome: Equatable, Sendable {
        case started
        /// Stint said no; its cleaned words (US-03 AC4).
        case refused(message: String)
        case failed(Reason)
    }

    /// The classic Pomodoro: always sent, also while a timer shows (2-V6); after no answer the status
    /// is read once more and a timer of Quadrant started within 5 s of the request is adopted.
    public func pomodoro() -> PomodoroOutcome {
        let read = engine.service.readStatus()
        let contract = engine.service.contractVersion(read)
        let requestedAt = clock.now
        let request = StartRequest.pomodoro(now: requestedAt, focusMinutes: engine.settings.pomodoroFocusMinutes,
                                            breakMinutes: engine.settings.pomodoroBreakMinutes, contract: contract)
        switch engine.call("pomodoro", taskId: nil, boardId: nil, { engine.service.start(request) }) {
        case .accepted: return .started
        case .refused(let m), .refusedActive(let m): return .refused(message: m)
        case .missing: return .failed(.missing)
        case .failed, .noAnswer:
            if let s = engine.service.readStatus().status, s.state == "running", s.from == "quadrant", let started = s.started,
               abs(started.timeIntervalSince(requestedAt)) <= 5 { return .started }
            return .failed(AppScheduler.reason(engine.lastAnswer))
        }
    }

    /// Operator patch CR-10 (Barry, 23 Dec 2026, "start focus now"): a Pomodoro on one task, from now, linked to
    /// the task (Stint's ref, contract 2) so its focus time counts for it. No day plan entry is needed.
    public func focusNow(taskId: String, boardId: String, title: String) -> PomodoroOutcome {
        let read = engine.service.readStatus()
        let contract = engine.service.contractVersion(read)
        let requestedAt = clock.now
        var request = StartRequest.pomodoro(now: requestedAt, focusMinutes: engine.settings.pomodoroFocusMinutes,
                                            breakMinutes: engine.settings.pomodoroBreakMinutes, contract: contract)
        request.ref = contract >= 2 ? taskId : nil
        request.title = title
        switch engine.call("focusNow", taskId: taskId, boardId: boardId, { engine.service.start(request) }) {
        case .accepted: return .started
        case .refused(let m), .refusedActive(let m): return .refused(message: m)
        case .missing: return .failed(.missing)
        case .failed, .noAnswer:
            if let s = engine.service.readStatus().status, s.state == "running", s.from == "quadrant", let started = s.started,
               abs(started.timeIntervalSince(requestedAt)) <= 5 { return .started }
            return .failed(AppScheduler.reason(engine.lastAnswer))
        }
    }

    /// The Stop control: stops whatever runs; nil when it worked or nothing ran.
    public func stopTimer() throws -> Reason? {
        if engine.status() == .notInstalled { return .missing }
        let r = try engine.userStop()
        return r.failure == nil ? nil : AppScheduler.reason(engine.lastAnswer)
    }

    /// The tomato control: arms, starts at once inside the slot, or disarms (US-17, US-33).
    public func toggleArm(entryId: String) throws -> Event? {
        guard let entry = state.readDay().entries.first(where: { $0.entryId == entryId }) else { return nil }
        if [.armed, .waiting].contains(entry.arm) {
            _ = try engine.disarm(entryId: entryId)
            return nil
        }
        guard ![.requested, .running].contains(entry.arm) else { return nil }
        if clock.now >= entry.interval(in: clock.zone).start, engine.isActive(engine.service.readStatus()) {
            // a timer runs: no request, the entry waits its turn (AD-27)
            let zone = clock.zone, now = clock.now
            _ = try engine.transition(entryId) { e in
                e.arm = now < e.interval(in: zone).end ? .waiting : .missed
                e.armedAt = now
            }
            return nil
        }
        events = []
        let now = clock.now
        _ = try engine.transition(entryId) { $0.arm = .armed; $0.armedAt = now; $0.timer = nil }
        guard now >= entry.interval(in: clock.zone).start else { return nil }
        let (after, outcome) = try engine.start(entryId: entryId)
        _ = handle(outcome, of: after)
        return events.first
    }
}
