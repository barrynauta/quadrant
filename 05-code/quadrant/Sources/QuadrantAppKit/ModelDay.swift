import Foundation
import QuadrantCore
import QuadrantSystem
import Synchronization

enum CalendarState: Equatable { case hidden, off, on }

/// The day item editor (SF7): what it changes and what was typed.
struct DayEditor: Equatable {
    enum Kind: Equatable { case add, rename, move, resize }
    var kind: Kind
    var entryId: String?
    var title = ""
    var date: LocalDate
    var start = 0
    var length = 30
    var refusal: String?
    var saving = false
    /// The failed save of this editor: a new try takes its place, so an item is never added twice.
    var failure: UUID?
    /// Operator patch CR-08: opened from a click or a drag on the timeline, so it shows there.
    var fromGrid = false
    /// Operator patch CR-09: the notes of a quick item.
    var notes = ""
}

/// Entries whose timer was asked for moments ago: Stint may not have written its status yet, and that
/// must not end them. Looked at right before each pass, so a pass that waited its turn knows them too.
final class Settling: Sendable {
    private let seen = Mutex<[String: ContinuousClock.Instant]>([:])

    func ids(_ plan: DayPlan, now: Date) -> Set<String> {
        let real = ContinuousClock.now
        return seen.withLock { seen in
            var next: [String: ContinuousClock.Instant] = [:]
            for entry in plan.entries where entry.arm == .running {
                guard let asked = entry.timer?.requestedAt, abs(now.timeIntervalSince(asked)) < 5 else { continue }
                let key = "\(entry.entryId)|\(asked.timeIntervalSince1970)"
                next[key] = seen[key] ?? real
            }
            seen = next
            return Set(next.filter { real - $0.value < .seconds(2) }.keys.map { String($0.prefix { $0 != "|" }) })
        }
    }
}

/// The day plan: changes by the user, and the passes of the arm state machine (3.4, AD-28).
extension AppModel {
    struct DayAnswer: Sendable {
        var pass: AppScheduler.Pass
        var isNew: [MissedNotice]
        var reset: Bool
        var newer: Bool
    }

    /// One pass: starts what is due, ends what stopped, misses what passed; then the views follow.
    func refreshDay() async {
        guard phase != .firstRun else { return }
        let answer = await stateWorker.run { [seams, settling] in
            let ids = settling.ids(StateStore(root: seams.stateRoot, clock: seams.clock).readDay(), now: seams.clock.now)
            return Self.pass(seams) { $0.pass(settling: ids) }
        }
        apply(answer)
    }

    nonisolated static func pass(_ seams: Seams, _ work: (AppScheduler) -> AppScheduler.Pass) -> DayAnswer {
        let tools = DayTools(seams)
        _ = tools.planner.prunedPlan()
        var pass = work(tools.scheduler)
        let missed = pass.events.compactMap { e -> MissedNotice? in if case .missed(let entry) = e { return MissedNotice(entry) }; return nil }
        if !missed.isEmpty, let plan = try? tools.state.updateDay(wait: 2, { (day: inout DayPlan) -> DayPlan in
            for m in missed { day.add(missed: m) }
            return day
        }) { pass.plan = plan }
        return DayAnswer(pass: pass, isNew: missed, reset: tools.state.takeNotices().contains { $0.kind == "stateReset" }, newer: tools.state.dayState == .newer)
    }

    func apply(_ answer: DayAnswer) {
        let pass = answer.pass
        readClock()
        if pass.plan.entries.contains(where: { entry in entry.arm == .running && plan.entries.first(where: { $0.entryId == entry.entryId })?.arm != .running }) {
            pulse.set(.settle, after: 2.2) { [weak self] in Task { await self?.refreshDay() } }
        }
        if plan.entries != pass.plan.entries || plan.missedNotices != pass.plan.missedNotices { plan = pass.plan }
        if timer != pass.timer { timer = pass.timer }
        log(pass.log)
        for missed in pass.plan.missedNotices { noticeMissed(missed, isNew: answer.isNew.contains(missed)) }
        for event in pass.events { notice(event) }
        if !pass.events.contains(.stale) { clearNotices(kind: "stintStatusStale"); dismissed.remove("stale") }
        if pass.timer != .notInstalled { clearNotices(kind: "stintMissing") }
        if pass.timer != .unreadable { extras.statusUnreadable = false }
        if answer.reset {
            raise(NoticeItem(key: "stateReset:day", kind: "stateReset", text: TX("notice.stateReset", ["file": "day.json"]), level: .warning, life: .sticky))
        }
        if answer.newer { noticeNewer(file: "day.json") }
        plan(next: pass)
        ringBells()
    }

    /// Operator patch CR-13: ring the bell of an item at its start and its end. A boundary passed
    /// more than two minutes ago (the Mac slept, Quadrant was closed) is not rung late.
    /// A bell is no use when macOS drops Quadrant's notifications: say so once, with the way to fix it.
    func checkNotificationsAllowed() {
        Task { if await !notifier.allowed() { noticeNotificationsOff() } }
    }

    func noticeNotificationsOff() {
        guard !notices.contains(where: { $0.key == "notificationsOff" }) else { return }
        raise(NoticeItem(key: "notificationsOff", kind: "notificationsOff", text: TX("notice.notificationsOff"), level: .warning, life: .sticky))
    }

    func ringBells() {
        let now = self.now
        var next: Date?
        for e in plan.entries where e.bell && !e.done {
            let span = e.interval(in: zone)
            let name = title(of: e)
            let times = ["title": name, "start": formats.time(minute: e.startMinute), "end": formats.time(minute: e.endMinute % 1440)]
            for (edge, at) in [("start", span.start), ("end", span.end)] {
                if at > now { next = min(next ?? at, at); continue }
                guard now.timeIntervalSince(at) < 120 else { continue }
                notify(key: "bell:\(edge):\(e.entryId):\(e.date):\(e.startMinute):\(e.lengthMinutes)",
                       title: TX("notif.bell.\(edge).title", times), body: TX("notif.bell.\(edge).body", times), sound: true)
            }
        }
        if next != nil, !extras.bellChecked { extras.bellChecked = true; checkNotificationsAllowed() }
        if let next {
            pulse.set(.bell, at: next) { [weak self] in self?.ringBells() }
        } else {
            pulse.cancel(.bell)
        }
    }

    func toggleBell(_ entry: DayEntry) {
        let id = entry.entryId
        if !entry.bell { checkNotificationsAllowed() }
        Task {
            _ = await stateWorker.run { [seams] in
                try? DayTools(seams).state.updateDay(wait: 2) { (day: inout DayPlan) -> Void in
                    if let i = day.entries.firstIndex(where: { $0.entryId == id }) { day.entries[i].bell.toggle() }
                }
            }
            await refreshDay()
        }
    }

    func notice(_ event: AppScheduler.Event) {
        switch event {
        case .missed: break // kept in day.json and shown from there
        case .startFailed(let entry, let reason):
            let title = entry.title ?? entry.taskId ?? ""
            noticeStintFailed(request: TX("request.startTask", ["title": title]), reason: reason, title: title,
                              key: "start:\(entry.entryId):\(entry.date):\(entry.startMinute)")
        case .stopFailed(let entry, let reason):
            noticeStintFailed(request: TX("request.stop"), reason: reason, title: entry?.title, key: "stop:\(entry?.entryId ?? ""):\(now.timeIntervalSince1970)")
        case .statusUnreadable:
            guard !extras.statusUnreadable else { return }
            extras.statusUnreadable = true
            raise(NoticeItem(key: "status", kind: "stintRequestFailed", text: TX("notice.stintFailed", ["request": TX("request.status"), "reason": TX("reason.unreadable")]), level: .error, life: .sticky))
        case .stale:
            guard !dismissed.contains("stale"), !notices.contains(where: { $0.key == "stale" }) else { return }
            raise(NoticeItem(key: "stale", kind: "stintStatusStale", text: TX("notice.stintStatusStale"), level: .warning, life: .sticky))
        }
    }

    /// The next pass at the next boundary, the poll of Stint's status, and the minute of the shown time.
    func plan(next pass: AppScheduler.Pass) {
        if let next = pass.next {
            pulse.set(.scheduler, at: next) { [weak self] in
                self?.timePassed()
                Task { await self?.refreshDay() }
            }
        } else {
            pulse.cancel(.scheduler)
        }
        pulse.set(.stint, after: pass.hasWaiting ? 5 : 30) { [weak self] in Task { await self?.refreshDay() } }
        minuteTick()
    }

    /// The minutes left change once a minute, exactly when the shown number changes (US-21 AC8).
    func minuteTick() {
        guard let active = timer.active, !active.paused, let ends = active.ends, ends > now else { return pulse.cancel(.minute) }
        let left = ends.timeIntervalSince(now)
        let whole = (left / 60).rounded(.up) - 1
        pulse.set(.minute, at: ends.addingTimeInterval(-whole * 60 + 0.05)) { [weak self] in
            self?.timePassed()
            self?.minuteTick()
        }
    }

    // MARK: what the day view shows

    /// The entries of the shown day with a move or resize on its way applied.
    var dayEntries: [DayEntry] {
        plan.entries.map { entry in
            guard let m = movedEntries[entry.entryId] else { return entry }
            var e = entry
            (e.date, e.startMinute, e.lengthMinutes) = (m.date, m.start, m.length)
            return e
        }.filter { $0.date == dayDate }.sorted { ($0.startMinute, $0.entryId) < ($1.startMinute, $1.entryId) }
    }

    func title(of entry: DayEntry) -> String {
        if !entry.done, let id = entry.taskId, let task = storedTask(TaskRef(id: id)) { return shown(task).title }
        return entry.title ?? entry.taskId ?? ""
    }

    func boardOf(_ entry: DayEntry) -> String? {
        entry.taskId.flatMap { storedTask(TaskRef(id: $0))?.boardId } ?? entry.boardId
    }

    func isReadOnly(_ entry: DayEntry) -> Bool { entry.kind == .task && boardOf(entry).map(isReadOnly(board:)) ?? false }

    func go(to date: LocalDate) {
        dayDate = date
        followsToday = date == today
        viewChanged()
        refreshCalendar()
    }

    func refreshCalendar() {
        let on = settings.calendarInclusion
        guard on else {
            calendarState = .hidden
            dayEvents = []
            goneCalendars = []
            return
        }
        guard calendarSource.access == .granted else {
            calendarState = .off
            dayEvents = []
            goneCalendars = []
            return
        }
        calendarState = .on
        let list = calendarSource.calendars()
        if calendarsList != list { calendarsList = list }
        let chosen = settings.calendars
        let ids = Set(list.map(\.id) + list.map(\.title))
        goneCalendars = (chosen ?? []).filter { !ids.contains($0) }.map { settings.calendarNames[$0] ?? $0 }
        let events = eventsOf(dayDate)
        if events != dayEvents { dayEvents = events }
    }

    func eventsOf(_ date: LocalDate) -> [DayEvent] {
        guard settings.calendarInclusion, calendarSource.access == .granted else { return [] }
        return calendarSource.events(on: date, zone: zone, selected: settings.calendars)
    }

    // MARK: changes by the user

    typealias DayWork = @Sendable (DayTools) throws -> (effects: [Effect], notices: [Notice], refused: AppScheduler.Reason?)

    /// Runs one change of the day plan. When it cannot be written the old plan stays and a notice offers it again (US-15 AC13).
    func changeDay(saving entryId: String? = nil, request: String = TX("request.stop"), moved: String? = nil, _ work: @escaping DayWork,
                   done: @escaping @MainActor () -> Void = {}) {
        if let entryId { savingEntries.insert(entryId) }
        Task {
            let result: Result<(effects: [Effect], notices: [Notice], refused: AppScheduler.Reason?, log: [LogEvent]), any Error> = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                do {
                    let r = try work(tools)
                    return .success((r.effects, r.notices, r.refused, tools.engine.events))
                } catch {
                    return .failure(error)
                }
            }
            switch result {
            case .success(let r):
                done()
                log(r.log)
                noticeEffects(r.effects, r.notices, r.refused, request: request)
                if let moved, r.effects.contains(where: { $0.kind == .timerStopped }) { passing("timerStopped", TX("notice.timerStopped", ["title": moved])) }
            case .failure(let error):
                keepFailedDay(error) { self.changeDay(saving: entryId, request: request, moved: moved, work, done: done) }
                if editor?.saving == true { editor?.failure = failures.last?.id }
                editor?.saving = false
            }
            await refreshDay()
            if let entryId {
                savingEntries.remove(entryId)
                movedEntries[entryId] = nil
            }
        }
    }

    /// A slot that a change of the plan let pass is kept in `day.json`, as one that passed by itself (US-31 AC10).
    nonisolated static func keepMissed(_ notices: [Notice], of entry: DayEntry?, _ tools: DayTools) {
        guard let entry, notices.contains(where: { $0.kind == "missedSlot" }) else { return }
        _ = try? tools.state.updateDay(wait: 2) { $0.add(missed: MissedNotice(entry)) }
    }

    func noticeEffects(_ effects: [Effect], _ notices: [Notice], _ refused: AppScheduler.Reason?, request: String) {
        for notice in notices where notice.kind == "stintRequestFailed" {
            let title = notice.taskId.flatMap { storedTask(TaskRef(id: $0))?.title }
            noticeStintFailed(request: request, reason: refused ?? .refused, title: title, key: "request:\(request):\(notice.taskId ?? ""):\(now.timeIntervalSince1970)")
        }
    }

    func keepFailedDay(_ error: any Error, retry: @escaping @MainActor () -> Void) {
        let reason: String
        switch error {
        case StateError.busy: reason = TX("reason.lock")
        default: reason = TX("reason.write")
        }
        let id = UUID()
        keep(FailedAction(id: id, kind: .day, retry: { [weak self] in self?.dropFailure(id); retry() }, discard: {}), text: TX("notice.failedDay", ["reason": reason]))
    }

    /// Sends a task to today at the next free quarter hour, or to the slot it was dropped on (US-13).
    func sendToDay(_ task: TaskItem, on date: LocalDate? = nil, at start: Int? = nil) {
        guard let id = task.id, !isReadOnly(board: task.boardId) else { return }
        let day = date ?? today
        let events = eventsOf(day)
        let length = task.durationMinutes ?? settings.defaultBlockMinutes
        let board = task.boardId, title = task.title
        changeDay { tools in
            let c = try tools.planner.place(taskId: id, boardId: board, title: title, on: day, start: start, length: length, events: events)
            AppModel.keepMissed(c.notices, of: c.entry, tools)
            return (c.effects, c.notices, AppScheduler.reason(tools.engine.lastAnswer))
        }
    }

    /// CR-15: the task's next slot on My day, today or later and not done.
    func dayEntry(of taskId: String) -> DayEntry? {
        plan.entries
            .filter { $0.kind == .task && $0.taskId == taskId && !$0.done && $0.date >= today }
            .min { ($0.date, $0.startMinute) < ($1.date, $1.startMinute) }
    }

    func takeOffDay(_ task: TaskItem) {
        guard let id = task.id, let entry = plan.entry(taskId: id, on: today) else { return }
        removeEntry(entry)
    }

    func removeEntry(_ entry: DayEntry) {
        let id = entry.entryId
        changeDay(saving: id) { tools in
            let c = try tools.planner.remove(entryId: id)
            return (c.effects, c.notices, AppScheduler.reason(tools.engine.lastAnswer))
        }
    }

    func moveEntry(_ entry: DayEntry, to date: LocalDate, start: Int, length: Int, done: @escaping @MainActor () -> Void = {}) {
        guard entry.date != date || entry.startMinute != start || entry.lengthMinutes != length else { return done() }
        let id = entry.entryId, title = title(of: entry)
        movedEntries[id] = (date, start, length)
        // operator patch CR-17: an entry that leaves the shown day says where it went
        let otherDay = date != entry.date ? TX("notice.movedToDay", ["title": title, "day": formats.longDay(date)]) : nil
        changeDay(saving: id, request: TX("request.retime", ["title": title]), moved: title, { tools in
            let c = try tools.planner.move(entryId: id, to: date, start: start, length: length)
            AppModel.keepMissed(c.notices, of: c.entry ?? entry, tools)
            return (c.effects, c.notices, AppScheduler.reason(tools.engine.lastAnswer))
        }, done: { [weak self] in
            if let otherDay { self?.passing("movedToDay", otherDay) }
            done()
        })
    }

    /// The tomato: arms, starts at once inside the slot, disarms, or arms again (US-17, US-33).
    func toggleArm(_ entry: DayEntry) {
        guard !entry.done, !isReadOnly(entry), ![.requested, .running].contains(entry.arm) else { return } // CR-12: quick items too
        let id = entry.entryId
        Task {
            let result: Result<(AppScheduler.Event?, [LogEvent]), any Error> = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                do {
                    let event = try tools.scheduler.toggleArm(entryId: id)
                    if case .missed(let e)? = event { _ = try? tools.state.updateDay(wait: 2) { $0.add(missed: MissedNotice(e)) } }
                    return .success((event, tools.engine.events))
                } catch {
                    return .failure(error)
                }
            }
            switch result {
            case .success(let (event, events)):
                log(events)
                if let event { notice(event) }
            case .failure(let error): keepFailedDay(error) { self.toggleArm(entry) }
            }
            await refreshDay()
        }
    }

    func stopTimer() {
        Task {
            let result: Result<(AppScheduler.Reason?, [LogEvent]), any Error> = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                do { return .success((try tools.scheduler.stopTimer(), tools.engine.events)) } catch { return .failure(error) }
            }
            switch result {
            case .success(let (reason, events)):
                log(events)
                if let reason { noticeStintFailed(request: TX("request.stop"), reason: reason, title: nil, key: "stop:\(seams.clock.now)") }
            case .failure(let error): keepFailedDay(error) { self.stopTimer() }
            }
            await refreshDay()
        }
    }

    func pomodoro() {
        guard !extras.pomodoroBusy else { return }
        extras.pomodoroBusy = true
        Task {
            let (outcome, events) = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                return (tools.scheduler.pomodoro(), tools.engine.events)
            }
            extras.pomodoroBusy = false
            log(events)
            switch outcome {
            case .started: break
            case .refused(let message): passing("stintSays", TX("notice.stintSays", ["message": message]))
            case .failed(let reason): noticeStintFailed(request: TX("request.start"), reason: reason, title: nil, key: "pomodoro:\(seams.clock.now)")
            }
            await refreshDay()
        }
    }

    /// Operator patch CR-10: "Start focus now" on a task.
    func focusNow(_ task: TaskItem) {
        guard let id = task.id, !extras.pomodoroBusy else { return }
        extras.pomodoroBusy = true
        let board = task.boardId, title = task.title
        Task {
            let (outcome, events) = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                return (tools.scheduler.focusNow(taskId: id, boardId: board, title: title), tools.engine.events)
            }
            extras.pomodoroBusy = false
            log(events)
            switch outcome {
            case .started: break
            case .refused(let message): passing("stintSays", TX("notice.stintSays", ["message": message]))
            case .failed(let reason): noticeStintFailed(request: TX("request.startTask", ["title": title]), reason: reason, title: title, key: "focusNow:\(seams.clock.now)")
            }
            await refreshDay()
        }
    }

    // MARK: the editor (SF7)

    func editDay(_ kind: DayEditor.Kind, _ entry: DayEntry? = nil) {
        var e = DayEditor(kind: kind, entryId: entry?.entryId, date: dayDate)
        if let entry {
            e.title = title(of: entry)
            e.notes = entry.notes ?? ""
            e.start = entry.startMinute
            e.length = entry.lengthMinutes
        } else {
            let from = dayDate == today ? seams.clock.minuteNow : 0
            e.start = DayRules.nextFreeQuarter(now: from, entries: dayEntries, events: dayEvents)
            e.length = settings.defaultBlockMinutes
        }
        editor = e
    }

    /// Operator patch CR-08 (Barry, 23 Dec 2026): a click on an empty slot, or a drag over a stretch of the
    /// timeline, opens the quick item editor with that start and length.
    func addOnGrid(start: Int, length: Int) {
        var e = DayEditor(kind: .add, entryId: nil, date: dayDate)
        e.start = start
        e.length = max(length, settings.minimumItemMinutes)
        e.fromGrid = true
        editor = e
    }

    func submitEditor() {
        guard var e = editor, !e.saving else { return }
        if e.kind == .add || e.kind == .rename {
            if e.title.trimmingCharacters(in: .whitespaces).isEmpty { return }
            if let r = FieldRefusal.title(e.title, fieldName: TX("editor.field.title")) { return refuseEditor(TX(r.key, r.values)) }
        }
        if e.kind == .add, dayEntries.count(where: { $0.kind == .quick }) >= DayPlanner.quickItemsPerDay { return refuseEditor(TX("refuse.quick.limit")) }
        if let failure = e.failure { dropFailure(failure) }
        e.failure = nil
        e.saving = true
        e.refusal = nil
        editor = e
        let close: @MainActor () -> Void = { [weak self] in self?.editor = nil }
        let title = e.title, start = e.start, length = max(settings.minimumItemMinutes, e.length), notes = e.notes
        if e.kind == .add {
            let date = e.date
            changeDay({ tools in _ = try tools.planner.addQuick(title: title, on: date, start: start, length: length, notes: notes); return ([], [], nil) }, done: close)
        } else if let entry = plan.entries.first(where: { $0.entryId == e.entryId }) {
            let id = entry.entryId
            if e.kind == .rename {
                // CR-16: the title and notes first, then the time when it changed
                let date = e.date
                let retime: @MainActor () -> Void = { [weak self] in
                    guard let self, let now = self.plan.entries.first(where: { $0.entryId == id }) else { return close() }
                    self.moveEntry(now, to: date, start: start, length: length, done: close)
                }
                changeDay(saving: id, { tools in try tools.planner.renameQuick(entryId: id, title: title, notes: notes); return ([], [], nil) }, done: retime)
            } else {
                moveEntry(entry, to: e.date, start: start, length: e.kind == .resize ? length : entry.lengthMinutes, done: close)
            }
        } else {
            close()
        }
    }

    func refuseEditor(_ text: String) {
        editor?.refusal = text
        announce(text)
    }

    // MARK: tasks that left the boards

    /// Marks the entries of tasks another program completed (US-32 AC13). `focus done` marks its own
    /// entries right after the board write, so this waits a moment and looks again.
    func syncDayWithBoards() {
        guard !missingEntryTasks.isEmpty, !extras.syncRuns else { return }
        extras.syncRuns = true
        Task {
            try? await Task.sleep(for: .milliseconds(1500))
            defer { extras.syncRuns = false }
            guard pending.isEmpty else { return }
            await refreshPlanOnly()
            let ids = missingEntryTasks
            guard !ids.isEmpty else { return }
            let all = boards
            let key = ids.sorted().joined(separator: ",") + all.map { "\((try? FileManager.default.attributesOfItem(atPath: $0.doneFile.path))?[.modificationDate] as? Date ?? .distantPast)" }.joined()
            guard key != extras.checkedMissing else { return }
            extras.checkedMissing = key
            let found = await readWorker.run { [cache] in cache.completed(ids, boards: all) }
            if !found.isEmpty {
                let answer = await stateWorker.run { [seams] in Self.pass(seams) { $0.completeOutside(found) } }
                apply(answer)
            }
            // on no board and in no done file: read once more from disk, then the entry leaves the day (US-32 AC13)
            await reload(force: true)
            let gone = missingEntryTasks.subtracting(found.keys)
            guard !gone.isEmpty, pending.isEmpty, all == boards, await readWorker.run({ [cache] in cache.completed(gone, boards: all) }).isEmpty else { return }
            let answer = await stateWorker.run { [seams] in Self.pass(seams) { $0.removeGone(gone) } }
            apply(answer)
        }
    }

    var missingEntryTasks: Set<String> {
        guard phase == .ready, !boards.contains(where: { isReadOnly(board: $0.id) }), !boards.isEmpty else { return [] }
        let open = Set(boards.flatMap { contents[$0.id]?.tasks ?? [] }.filter { $0.state != .done }.compactMap(\.id))
        return Set(plan.entries.filter { $0.kind == .task && !$0.done }.compactMap(\.taskId)).subtracting(open)
    }

    func refreshPlanOnly() async {
        let fresh = await readWorker.run { [seams] in StateStore(root: seams.stateRoot, clock: seams.clock).readDay() }
        if fresh.entries != plan.entries { plan = fresh }
    }
}
