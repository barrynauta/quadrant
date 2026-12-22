import Foundation

/// The arm state machine and request planning (3.4, AD-28). The CLI asks Stint at once for an
/// explicit start and otherwise only arms; the app's scheduler calls `tick`.
public final class ArmEngine {
    public let state: StateStore
    public let service: any TimerService
    public let settings: Settings
    public let clock: any TimeSource
    public private(set) var events: [LogEvent] = []
    public private(set) var notices: [Notice] = []
    /// The answer of the last Stint call, so the app can word what failed (US-33 AC5, US-17 AC13).
    public private(set) var lastAnswer: StintAnswer?
    /// Test seam: runs after an entry was read and before its transition to `requested` (US-31 AC13).
    public var beforeRequest: (() -> Void)?
    let wait: Double
    let source: String

    public init(state: StateStore, service: any TimerService, settings: Settings, clock: any TimeSource, source: String) {
        self.state = state
        self.service = service
        self.settings = settings
        self.clock = clock
        self.wait = settings.stateLockWaitSeconds
        self.source = source
    }

    var zone: TimeZone { clock.zone }
    var now: Date { clock.now }

    // MARK: Stint calls, logged as `stintRequest` events (outcome class and duration)

    /// Every event names the task and board the request was for (US-31 AC5, AC10, I13).
    func call(_ name: String, taskId: String?, boardId: String?, _ body: () -> StintAnswer) -> StintAnswer {
        let t0 = Date()
        let answer = body()
        lastAnswer = answer
        let ms = Int(Date().timeIntervalSince(t0) * 1000)
        let outcome: String
        switch answer {
        case .accepted: outcome = "accepted"
        case .refusedActive: outcome = "refusedActive"
        case .refused: outcome = "refused"
        case .failed(let c, _): outcome = "failed:\(c)"
        case .noAnswer: outcome = "noAnswer"
        case .missing: outcome = "commandMissing"
        }
        events.append(LogEvent(event: "stintRequest", source: source, taskId: taskId, boardId: boardId, error: "\(name):\(outcome):\(ms)ms"))
        if !answer.isAccepted { events.append(LogEvent(event: "stintRequestFailed", source: source, taskId: taskId, boardId: boardId, error: "\(name):\(outcome)")) }
        return answer
    }

    /// The status, with the stale notice of 2-V15.
    public func status() -> StatusRead {
        let read = service.readStatus()
        if let s = read.status, s.activity(now: now, stintProcessRuns: service.stintProcessRuns()) == .stale,
           !notices.contains(where: { $0.kind == "stintStatusStale" }) {
            notices.append(Notice(kind: "stintStatusStale", message: "Stint's status is stale (older than 10 minutes, and Stint is not running), so no timer is counted."))
        }
        return read
    }

    func isActive(_ read: StatusRead) -> Bool {
        read.status?.activity(now: now, stintProcessRuns: service.stintProcessRuns()) == .active
    }

    func shows(_ entry: DayEntry, _ read: StatusRead) -> Bool {
        guard let s = read.status, s.activity(now: now, stintProcessRuns: true) == .active else { return false }
        return TimerOwnership.owns(entry, status: s)
    }

    // MARK: explicit start (2.13)

    public enum StartOutcome: Equatable {
        case started(SlotTimes.Plan)
        case armed
        case alreadyRunning
        case waiting(message: String)
        case refused(message: String)
        case failed(errorClass: String)
        case noAnswer
        case commandMissing(notTrusted: Bool)
        case slotOver
    }

    /// The entry left the state the scheduler read (disarmed or removed meanwhile): plan again.
    public struct EntryChanged: Error, Equatable { public init() {} }

    /// `onlyIf` is the compare-and-set of the app's scheduler: under `state.lock` the entry must still
    /// be in one of these states, else nothing is sent and `EntryChanged` is thrown (US-31 AC13).
    public func start(entryId: String, onlyIf: Set<ArmState>? = nil) throws -> (DayEntry, StartOutcome) {
        let plan = state.readDay()
        guard var entry = plan.entries.first(where: { $0.entryId == entryId }) else { throw StateError.writeFailed("entryGone") }
        let (slotStart, slotEnd) = entry.interval(in: zone)
        if now < slotStart {
            entry = try transition(entryId) { e in e.arm = .armed; e.armedAt = self.now; e.timer = nil }
            return (entry, .armed)
        }
        if now >= slotEnd { return (entry, .slotOver) }
        let read = status()
        if read == .unreadable {
            entry = try transition(entryId) { $0.arm = .missed }
            return (entry, .failed(errorClass: "unreadableStatus"))
        }
        if entry.arm == .running && shows(entry, read) { return (entry, .alreadyRunning) }
        if let s = read.status, s.state == "running", TimerOwnership.owns(entry, status: s), !s.isEnded(now: now) {
            entry = try transition(entryId) { $0.arm = .running }
            return (entry, .alreadyRunning)
        }
        let contract = service.contractVersion(read)
        let slotPlan = SlotTimes.plan(start: slotStart, end: slotEnd, now: now, thresholdMinutes: settings.shortTaskThresholdMinutes, breakMinutes: settings.breakMinutes)
        if case .breakOnly = slotPlan, contract < 2 {
            entry = try transition(entryId) { $0.arm = .missed }
            notices.append(Notice(kind: "missedSlot", taskId: entry.taskId, message: "\(entry.taskId ?? "") has no focus time left; Stint contract v1 cannot run the break alone."))
            return (entry, .failed(errorClass: "noFocusLeft"))
        }
        let request = startRequest(for: entry, plan: slotPlan, contract: contract)
        // the intent is written before the request (3.4)
        let requestedAt = now
        beforeRequest?()
        entry = try transition(entryId, onlyIf: onlyIf) { e in
            e.arm = .requested
            e.timer = TimerLink(requestedAt: requestedAt, ref: contract >= 2 ? e.taskId : nil)
        }
        // while the request waits for Stint's answer, an flock marks it in flight; it is released
        // when this process ends, so a request left by a process that died is not in flight (FD19)
        let marker = requestMarker(entryId)
        _ = marker.acquire(wait: 0.5)
        defer {
            marker.release()
            try? FileManager.default.removeItem(at: marker.url)
        }
        let answer = call("start", taskId: entry.taskId, boardId: entry.boardId) { service.start(request) }
        return try settle(entryId: entryId, answer: answer, plan: slotPlan)
    }

    func requestMarker(_ entryId: String) -> FileLock {
        let safe = entryId.filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }
        return FileLock(url: state.root.appendingPathComponent("request-\(safe).lock"))
    }

    /// True while another process waits for Stint's answer to the start request of this entry.
    func requestInFlight(_ entryId: String) -> Bool {
        let marker = requestMarker(entryId)
        guard FileManager.default.fileExists(atPath: marker.url.path) else { return false }
        if marker.acquire(wait: 0) { marker.release(); return false }
        return true
    }

    func startRequest(for entry: DayEntry, plan: SlotTimes.Plan, contract: Int) -> StartRequest {
        var until: Date?
        var breakUntil: Date?
        switch plan {
        case .focusAndBreak(let f, let b): until = f; breakUntil = contract >= 2 ? b : nil
        case .focusOnly(let e): until = e
        case .breakOnly(let e): breakUntil = e
        case .over: break
        }
        return StartRequest(until: until, breakUntil: breakUntil, ref: contract >= 2 ? entry.taskId : nil,
                            title: entry.title ?? entry.taskId, contract: contract)
    }

    /// Applies Stint's answer with compare-and-set: when the entry left `requested` meanwhile
    /// (disarmed, done, removed), an accepted timer is stopped after the answer (2-V9).
    func settle(entryId: String, answer: StintAnswer, plan: SlotTimes.Plan) throws -> (DayEntry, StartOutcome) {
        var outcome: StartOutcome
        var newArm: ArmState
        switch answer {
        case .accepted: newArm = .running; outcome = .started(plan)
        case .refusedActive(let m): newArm = .waiting; outcome = .waiting(message: m)
        case .refused(let m): newArm = .missed; outcome = .refused(message: m)
        case .missing(let notTrusted): newArm = .missed; outcome = .commandMissing(notTrusted: notTrusted)
        case .failed, .noAnswer:
            // one more read of the status before the request counts as failed (3.4)
            let plan2 = state.readDay()
            if let e = plan2.entries.first(where: { $0.entryId == entryId }), let s = service.readStatus().status,
               s.state == "running", TimerOwnership.owns(e, status: s) {
                newArm = .running; outcome = .started(plan)
            } else if case .failed(let c, _) = answer {
                newArm = .missed; outcome = .failed(errorClass: c)
            } else {
                newArm = .missed; outcome = .noAnswer
            }
        }
        var stopAfter = false
        let entry: DayEntry = try state.updateDay(wait: wait) { plan in
            guard let i = plan.entries.firstIndex(where: { $0.entryId == entryId }) else {
                stopAfter = newArm == .running
                return DayEntry(entryId: entryId, kind: .task, taskId: nil, boardId: nil, title: nil, date: clock.today, startMinute: 0, lengthMinutes: 1)
            }
            if plan.entries[i].arm != .requested {
                stopAfter = newArm == .running
                return plan.entries[i]
            }
            plan.entries[i].arm = newArm
            if newArm == .running, plan.entries[i].timer?.started == nil {
                plan.entries[i].timer?.started = service.readStatus().status?.started
            }
            return plan.entries[i]
        }
        if stopAfter {
            _ = call("stop", taskId: entry.taskId, boardId: entry.boardId) { service.stop() }
            return (entry, outcome)
        }
        return (entry, outcome)
    }

    func transition(_ entryId: String, onlyIf: Set<ArmState>? = nil, _ change: @escaping (inout DayEntry) -> Void) throws -> DayEntry {
        try state.updateDay(wait: wait) { plan in
            guard let i = plan.entries.firstIndex(where: { $0.entryId == entryId }) else {
                if onlyIf != nil { throw EntryChanged() }
                throw StateError.writeFailed("entryGone")
            }
            if let onlyIf, !onlyIf.contains(plan.entries[i].arm) { throw EntryChanged() }
            change(&plan.entries[i])
            return plan.entries[i]
        }
    }

    // MARK: stops (FOC-R85, FOC-R91)

    public enum StopResult: Equatable {
        case notRunning
        case stopped
        case failed(errorClass: String, message: String)
    }

    /// Stops the timer of an entry when the status shows it as this entry's timer.
    public func stopTimer(of entry: DayEntry, read: StatusRead) -> StopResult {
        // v2: a status `ref` equal to the task id proves ownership whatever the entry's arm says (AD-26)
        let refOwned = entry.taskId != nil && read.status?.ref == entry.taskId
        if refOwned, ownedByAnother(entry) { return .notRunning }
        guard refOwned || entry.arm == .running || entry.arm == .requested || entry.arm == .waiting || entry.arm == .ended || entry.arm == .missed || entry.arm == .armed,
              shows(entry, read) else { return .notRunning }
        switch call("stop", taskId: entry.taskId, boardId: entry.boardId, { service.stop() }) {
        case .accepted: return .stopped
        case .failed(let c, let m): return .failed(errorClass: c, message: m)
        case .refused(let m), .refusedActive(let m): return .failed(errorClass: "refused", message: m)
        case .noAnswer: return .failed(errorClass: "noAnswer", message: "no answer")
        case .missing: return .failed(errorClass: "commandMissing", message: "Stint is not installed")
        }
    }

    /// The task is planned more than once and the timer belongs to its other entry: the one that runs,
    /// else the one of today (US-32 AC4).
    func ownedByAnother(_ entry: DayEntry) -> Bool {
        guard ![.running, .requested].contains(entry.arm) else { return false }
        let others = state.readDay().entries.filter { $0.entryId != entry.entryId && $0.kind == .task && $0.taskId == entry.taskId && !$0.done }
        if others.contains(where: { [.running, .requested].contains($0.arm) }) { return true }
        return entry.date != clock.today && others.contains { $0.date == clock.today }
    }

    public struct Removal: Sendable {
        public var effects: [Effect] = []
        public var notices: [Notice] = []
    }

    /// Takes entries off the day with the disarm rules of FOC-R85: a running timer is stopped,
    /// armed and waiting entries are disarmed; each removal is an effect. `keep` marks the entry
    /// done instead of removing it (completion).
    public func takeOff(_ entries: [DayEntry], completedTitle: String? = nil, doneMessage: ((String) -> String)? = nil) throws -> Removal {
        var removal = Removal()
        guard !entries.isEmpty else { return removal }
        let read = status()
        var failedStop: (DayEntry, String)?
        var asked = false // there is one timer: it is stopped at most once (US-32 AC4)
        for entry in entries {
            let stop = asked ? StopResult.notRunning : stopTimer(of: entry, read: read)
            if stop != .notRunning { asked = true }
            switch stop {
            case .stopped:
                removal.effects.append(Effect(kind: .timerStopped, taskId: entry.taskId, date: entry.date))
            case .failed(_, let message):
                failedStop = (entry, message)
                let text = doneMessage?(message) ?? "\(entry.taskId ?? "") is done, but Stint did not stop its timer: \(message)"
                removal.notices.append(Notice(kind: "stintRequestFailed", taskId: entry.taskId, message: text))
            case .notRunning:
                if [.armed, .waiting, .requested].contains(entry.arm) {
                    removal.effects.append(Effect(kind: .entryDisarmed, taskId: entry.taskId, date: entry.date))
                } else if entry.arm == .running && completedTitle != nil {
                    removal.effects.append(Effect(kind: .entryDisarmed, taskId: entry.taskId, date: entry.date))
                }
            }
            if completedTitle == nil { removal.effects.append(Effect(kind: .entryRemoved, taskId: entry.taskId, date: entry.date)) }
        }
        let ids = Set(entries.map(\.entryId))
        try state.updateDay(wait: wait) { plan in
            if let completedTitle {
                for i in plan.entries.indices where ids.contains(plan.entries[i].entryId) {
                    plan.entries[i].done = true
                    plan.entries[i].arm = .unarmed
                    plan.entries[i].timer = nil
                    plan.entries[i].title = completedTitle
                }
            } else {
                plan.entries.removeAll { ids.contains($0.entryId) }
            }
            if let (entry, _) = failedStop, let s = read.status {
                plan.extraTop["pendingStop"] = ArmEngine.pendingStop(taskId: entry.taskId, status: s)
            }
        }
        return removal
    }

    /// A completed task whose timer Stint still runs under its v2 `ref`, with no entry on the plan
    /// that owns it: the timer is stopped all the same (AD-26, FOC-R85).
    public func stopTimerOfTask(_ taskId: String, date: LocalDate) -> Removal {
        var removal = Removal()
        let read = status()
        guard isActive(read), let s = read.status, s.ref == taskId else { return removal }
        switch call("stop", taskId: taskId, boardId: nil, { service.stop() }) {
        case .accepted: removal.effects.append(Effect(kind: .timerStopped, taskId: taskId, date: date))
        case .failed(_, let m), .refused(let m), .refusedActive(let m):
            removal.notices.append(Notice(kind: "stintRequestFailed", taskId: taskId, message: "\(taskId) is done, but Stint did not stop its timer: \(m)"))
        case .noAnswer:
            removal.notices.append(Notice(kind: "stintRequestFailed", taskId: taskId, message: "\(taskId) is done, but Stint did not stop its timer: no answer"))
        case .missing: break
        }
        return removal
    }

    /// `focus stop`: stops whatever runs (2.14).
    public func userStop() throws -> (stopped: Bool, effects: [Effect], failure: String?) {
        let read = status()
        guard isActive(read), let s = read.status else { return (false, [], nil) }
        let plan = state.readDay()
        let owner = plan.entries.first { TimerOwnership.owns($0, status: s) && $0.arm == .running }
            ?? plan.entries.first { TimerOwnership.owns($0, status: s) }
        switch call("stop", taskId: owner?.taskId, boardId: owner?.boardId, { service.stop() }) {
        case .accepted:
            var effects = [Effect(kind: .timerStopped, taskId: owner?.taskId, date: owner?.date ?? clock.today)]
            if let owner {
                _ = try transition(owner.entryId) { $0.arm = .unarmed; $0.timer = nil }
                effects.append(Effect(kind: .entryDisarmed, taskId: owner.taskId, date: owner.date))
            }
            return (true, effects, nil)
        case .failed(let c, _): return (false, [], c)
        case .refused, .refusedActive: return (false, [], "refused")
        case .noAnswer: return (false, [], "noAnswer")
        case .missing: return (false, [], "commandMissing")
        }
    }

    /// `focus disarm` (2.15): armed, waiting, requested or running become unarmed.
    public func disarm(entryId: String) throws -> (entry: DayEntry, wasArmed: Bool, effects: [Effect], failure: String?) {
        let plan = state.readDay()
        guard let entry = plan.entries.first(where: { $0.entryId == entryId }) else { throw StateError.writeFailed("entryGone") }
        guard [.armed, .waiting, .requested, .running].contains(entry.arm) else { return (entry, false, [], nil) }
        var effects: [Effect] = []
        var failure: String?
        let read = status()
        if entry.arm == .running {
            switch stopTimer(of: entry, read: read) {
            case .stopped: effects.append(Effect(kind: .timerStopped, taskId: entry.taskId, date: entry.date))
            case .failed(let c, _): failure = c
            case .notRunning: break
            }
        }
        let updated = try transition(entryId) { $0.arm = .unarmed; if failure == nil { $0.timer = nil } }
        if failure != nil {
            try state.updateDay(wait: wait) { plan in
                plan.extraTop["pendingStop"] = ArmEngine.pendingStop(taskId: entry.taskId, status: read.status)
            }
        }
        return (updated, true, effects, failure)
    }

    /// An entry left in `requested` (a request whose answer was lost, FOC-R93) becomes `running` when
    /// Stint's status shows the timer of that task (3.4: requested to running when Stint accepts).
    @discardableResult
    public func resolveRequested(read: StatusRead) -> [String] {
        // an unreadable status says nothing about the request: leave the entry as it is
        if read == .unreadable { return [] }
        let plan = state.readDay()
        // a request still waiting for Stint's answer is left as it is (US-32 AC11, AC12)
        let requested = plan.entries.filter { $0.arm == .requested && !$0.done && !requestInFlight($0.entryId) }
        guard !requested.isEmpty else { return [] }
        let s = isActive(read) ? read.status : nil
        let running = Set(requested.filter { e in s.map { TimerOwnership.owns(e, status: $0) } ?? false }.map(\.entryId))
        // FD19: a request Stint never saw (its status does not show the timer of that task) is marked
        // missed with a notice, and is never requested again on its own
        let missed = requested.filter { !running.contains($0.entryId) }
        _ = try? state.updateDay(wait: wait) { plan in
            for i in plan.entries.indices where plan.entries[i].arm == .requested && !plan.entries[i].done
                && requested.contains(where: { $0.entryId == plan.entries[i].entryId }) {
                if running.contains(plan.entries[i].entryId), let s {
                    plan.entries[i].arm = .running
                    var link = plan.entries[i].timer ?? TimerLink(requestedAt: nil, ref: s.ref)
                    link.started = s.started ?? link.started
                    if link.ref == nil { link.ref = s.ref }
                    plan.entries[i].timer = link
                } else if missed.contains(where: { $0.entryId == plan.entries[i].entryId }) {
                    plan.entries[i].arm = .missed
                    plan.entries[i].timer = nil
                }
            }
        }
        for e in missed {
            let id = e.taskId ?? ""
            notices.append(Notice(kind: "requestNotSeen", taskId: e.taskId,
                                  message: "Stint never received the start request for \(id); the slot on \(e.date) is marked missed. Start it again with: focus start \(id)"))
            events.append(LogEvent(event: "slotMissed", source: source, taskId: e.taskId, boardId: e.boardId, error: "requestNotSeen"))
        }
        return requested.map(\.entryId)
    }

    /// A stop that failed after a completion or removal is retried once at the next status read (2-V9).
    public func retryPendingStop() {
        let plan = state.readDay()
        guard let pending = plan.extraTop["pendingStop"] as? [String: Any] else { return }
        let read = service.readStatus()
        // only the timer the failed stop was meant for: a timer of another app, or of another task,
        // that runs by now is never stopped (FOC-R49, FOC-R85)
        if isActive(read), let s = read.status, ArmEngine.isPendingTimer(pending, status: s) {
            _ = call("stop", taskId: (pending["taskId"] as? String).flatMap { $0.isEmpty ? nil : $0 }, boardId: nil) { service.stop() }
        }
        _ = try? state.updateDay(wait: wait) { $0.extraTop["pendingStop"] = nil }
    }

    /// What a failed stop remembers to recognise its timer again: the task, Stint's `ref` and `started`.
    static func pendingStop(taskId: String?, status: StintStatus?) -> [String: Any] {
        var o: [String: Any] = ["taskId": taskId ?? "", "ref": status?.ref ?? NSNull(), "retried": false]
        if let started = status?.started { o["started"] = started.timeIntervalSince1970 }
        return o
    }

    static func isPendingTimer(_ pending: [String: Any], status s: StintStatus) -> Bool {
        let taskId = pending["taskId"] as? String ?? ""
        if let ref = s.ref { return !taskId.isEmpty && ref == taskId }
        // v1: no ref; the timer must be Quadrant's and the same one (its start time)
        guard s.from == "quadrant", let started = s.started, let was = (pending["started"] as? NSNumber)?.doubleValue else { return false }
        return abs(started.timeIntervalSince1970 - was) < 1
    }

    /// Task ids whose timer Stint still runs although Quadrant let go of it.
    public func orphanTaskIds() -> Set<String> {
        let plan = state.readDay()
        guard let pending = plan.extraTop["pendingStop"] as? [String: Any], let id = pending["taskId"] as? String else { return [] }
        return [id]
    }

    // MARK: move and resize (FOC-R48, the table of 3.4)

    public struct ReplanResult {
        public var entry: DayEntry
        public var effects: [Effect] = []
        public var notices: [Notice] = []
    }

    public func replan(entryId: String, to date: LocalDate, start: Int, length: Int) throws -> ReplanResult {
        let plan = state.readDay()
        guard let old = plan.entries.first(where: { $0.entryId == entryId }) else { throw StateError.writeFailed("entryGone") }
        var moved = old
        moved.date = date
        moved.startMinute = start
        moved.lengthMinutes = length
        let (newStart, newEnd) = moved.interval(in: zone)
        var result = ReplanResult(entry: moved)
        switch old.arm {
        case .running:
            let read = status()
            guard shows(old, read) else {
                result.entry = try save(moved) { $0.arm = .ended }
                return result
            }
            if date != old.date || now < newStart {
                switch call("stop", taskId: old.taskId, boardId: old.boardId, { service.stop() }) {
                case .accepted:
                    result.effects.append(Effect(kind: .timerStopped, taskId: old.taskId, date: old.date))
                    result.entry = try save(moved) { $0.arm = .armed; $0.timer = nil; $0.armedAt = self.now }
                default:
                    result.notices.append(failedRequest(old))
                    result.entry = try save(moved) { _ in }
                }
                return result
            }
            if now >= newEnd {
                switch call("stop", taskId: old.taskId, boardId: old.boardId, { service.stop() }) {
                case .accepted:
                    result.effects.append(Effect(kind: .timerStopped, taskId: old.taskId, date: old.date))
                    result.entry = try save(moved) { $0.arm = .unarmed; $0.timer = nil }
                default:
                    result.notices.append(failedRequest(old))
                    result.entry = try save(moved) { _ in }
                }
                return result
            }
            let contract = service.contractVersion(read)
            let slotPlan = SlotTimes.plan(start: newStart, end: newEnd, now: now, thresholdMinutes: settings.shortTaskThresholdMinutes, breakMinutes: settings.breakMinutes)
            var until: Date
            var breakUntil: Date?
            switch slotPlan {
            case .focusAndBreak(let f, let b): until = f; breakUntil = b
            case .focusOnly(let e): until = e
            case .breakOnly(let e): until = now; breakUntil = e
            case .over: until = newEnd
            }
            if contract >= 2 {
                if call("retime", taskId: old.taskId, boardId: old.boardId, { service.retime(until: until, breakUntil: breakUntil) }).isAccepted {
                    result.entry = try save(moved) { _ in }
                } else {
                    result.notices.append(failedRequest(old))
                    result.entry = try save(moved) { _ in }
                }
                return result
            }
            // v1: stop, then start again with the new ends
            guard call("stop", taskId: old.taskId, boardId: old.boardId, { service.stop() }).isAccepted else {
                result.notices.append(failedRequest(old))
                result.entry = try save(moved) { _ in }
                return result
            }
            let request = StartRequest(until: until, breakUntil: nil, ref: nil, title: old.title ?? old.taskId, contract: 1)
            let requestedAt = now
            if call("start", taskId: old.taskId, boardId: old.boardId, { service.start(request) }).isAccepted {
                result.entry = try save(moved) { $0.arm = .running; $0.timer = TimerLink(requestedAt: requestedAt, ref: nil) }
            } else {
                result.notices.append(Notice(kind: "missedSlot", taskId: old.taskId, message: "\(old.taskId ?? "") missed its slot: Stint did not start the timer again."))
                result.entry = try save(moved) { $0.arm = .missed; $0.timer = nil }
            }
            return result
        case .armed, .missed, .waiting:
            if now < newStart {
                result.entry = try save(moved) { $0.arm = .armed; $0.armedAt = self.now }
                return result
            }
            if now >= newEnd {
                result.entry = try save(moved) { $0.arm = .missed }
                return result
            }
            _ = try save(moved) { $0.arm = .armed; $0.armedAt = self.now }
            let read = status()
            if isActive(read) {
                result.entry = try transition(entryId) { $0.arm = .waiting }
                return result
            }
            let (entry, outcome) = try self.start(entryId: entryId)
            result.entry = entry
            switch outcome { // every failed request gives a notice (FOC-R97)
            case .refused, .noAnswer, .commandMissing, .failed:
                result.notices.append(Notice(kind: "stintRequestFailed", taskId: entry.taskId, message: "\(entry.taskId ?? "") was moved, but Stint did not start its timer."))
            default: break
            }
            return result
        default:
            result.entry = try save(moved) { _ in }
            return result
        }
    }

    func failedRequest(_ entry: DayEntry) -> Notice {
        Notice(kind: "stintRequestFailed", taskId: entry.taskId, message: "Stint did not change the timer of \(entry.taskId ?? ""); it keeps its old end times.")
    }

    func save(_ entry: DayEntry, _ change: @escaping (inout DayEntry) -> Void) throws -> DayEntry {
        try state.updateDay(wait: wait) { plan in
            var e = entry
            if let i = plan.entries.firstIndex(where: { $0.entryId == entry.entryId }) {
                e.arm = plan.entries[i].arm == entry.arm ? e.arm : plan.entries[i].arm
                change(&e)
                plan.entries[i] = e
            } else {
                change(&e)
                plan.entries.append(e)
            }
            return e
        }
    }

    // MARK: the scheduler (app), driven by the injected clock

    /// One pass of the scheduler: arm transitions at slot starts and ends, waiting entries
    /// requested when no timer shows, ended timers noticed (FOC-R45, FOC-R47). One request at a
    /// time: the entry armed first goes first.
    public func tick() throws {
        let plan = state.readDay()
        let read = status()
        let today = clock.today
        for entry in plan.entries where entry.kind == .task && !entry.done {
            let (s, e) = entry.interval(in: zone)
            switch entry.arm {
            case .running where !shows(entry, read):
                _ = try transition(entry.entryId) { $0.arm = .ended }
            case .armed where now >= e, .waiting where now >= e:
                _ = try transition(entry.entryId) { $0.arm = .missed }
            default: break
            }
            _ = (s, today)
        }
        let due = state.readDay().entries
            .filter { [.armed, .waiting].contains($0.arm) && !$0.done }
            .filter { let (s, e) = $0.interval(in: zone); return now >= s && now < e }
            .sorted { ($0.armedAt ?? .distantPast) < ($1.armedAt ?? .distantPast) }
        guard let first = due.first else { return }
        if isActive(service.readStatus()) || state.readDay().entries.contains(where: { $0.arm == .requested }) {
            for entry in due where entry.arm == .armed { _ = try transition(entry.entryId) { $0.arm = .waiting } }
            return
        }
        _ = try start(entryId: first.entryId)
        if isActive(service.readStatus()) {
            for entry in due.dropFirst() where entry.arm == .armed { _ = try transition(entry.entryId) { $0.arm = .waiting } }
        }
    }

    /// The arm state shown for an entry: a running entry whose timer Stint no longer shows has
    /// ended; an armed or waiting entry whose slot is over was missed.
    public func shownArm(_ entry: DayEntry, read: StatusRead) -> ArmState {
        if entry.done { return .unarmed }
        switch entry.arm {
        case .requested:
            return shows(entry, read) ? .running : .requested
        case .running:
            if read == .unreadable { return .running }
            return shows(entry, read) ? .running : .ended
        case .armed, .waiting:
            return now >= entry.interval(in: zone).end ? .missed : entry.arm
        default:
            return entry.arm
        }
    }
}
