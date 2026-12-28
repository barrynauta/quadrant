import Foundation

/// Changes to the day plan shared by the CLI and the app (NAT-04): placing, moving, quick items,
/// and what leaves the day when a board is hidden or the backend changes.
public struct DayPlanner {
    public enum Refusal: Error, Equatable { case quickLimit }
    /// The notice of a plan that left a done entry alone (FD9).
    public static let doneEntryKept = "doneEntryKept"
    public static let quickItemsPerDay = 50

    public struct Change: Sendable {
        public var entry: DayEntry?
        public var effects: [Effect] = []
        public var notices: [Notice] = []
    }

    public let state: StateStore
    public let engine: ArmEngine
    public let clock: any TimeSource
    let wait: Double

    public init(state: StateStore, engine: ArmEngine, clock: any TimeSource) {
        self.state = state
        self.engine = engine
        self.clock = clock
        self.wait = engine.settings.stateLockWaitSeconds
    }

    /// Quick items of earlier days and entries older than 30 days leave `day.json` (AD-22).
    public func prunedPlan() -> DayPlan {
        let plan = state.readDay()
        guard DayRules.pruned(plan, today: clock.today).entries.count != plan.entries.count else { return plan }
        let today = clock.today
        let after = try? state.updateDay(wait: wait) { (day: inout DayPlan) -> DayPlan in
            day = DayRules.pruned(day, today: today)
            return day
        }
        return after ?? DayRules.pruned(plan, today: today)
    }

    /// Puts a task on a day, at `start` or in the next free quarter hour; a task already on that
    /// day moves, so the day holds one entry for it (FOC-R40).
    public func place(taskId: String, boardId: String, title: String, on date: LocalDate, start wanted: Int?, length: Int, events: [DayEvent]) throws -> Change {
        let plan = state.readDay()
        if let existing = plan.entry(taskId: taskId, on: date), existing.done {
            // FD9: a done entry stays as it is; `focus unplan` first, then plan again
            return Change(entry: existing, notices: [Notice(kind: DayPlanner.doneEntryKept, taskId: taskId,
                message: "\(taskId) was already done on \(date.description), so that entry stays as it is. Take it off the day first to plan it again.")])
        }
        let start: Int
        if let wanted {
            start = TimeMath.validStartMinute(date, minute: wanted, in: clock.zone)
        } else {
            let from = date == clock.today ? clock.minuteNow : 0
            start = DayRules.nextFreeQuarter(now: from, entries: plan.entries(on: date).filter { $0.taskId != taskId }, events: events)
        }
        if let existing = plan.entry(taskId: taskId, on: date) {
            let r = try engine.replan(entryId: existing.entryId, to: date, start: start, length: max(1, length))
            return Change(entry: r.entry, effects: r.effects, notices: r.notices)
        }
        let today = clock.today
        let entry = try state.updateDay(wait: wait) { day in
            day = DayRules.pruned(day, today: today)
            let e = DayEntry(entryId: day.nextEntryId(), kind: .task, taskId: taskId, boardId: boardId, title: title,
                             date: date, startMinute: start, lengthMinutes: max(1, length))
            day.entries.append(e)
            return e
        }
        return Change(entry: entry)
    }

    /// Moves or resizes an entry; the start follows the DST gap rule (AD-22).
    public func move(entryId: String, to date: LocalDate, start: Int, length: Int) throws -> Change {
        let valid = TimeMath.validStartMinute(date, minute: start, in: clock.zone)
        let r = try engine.replan(entryId: entryId, to: date, start: valid, length: length)
        return Change(entry: r.entry, effects: r.effects, notices: r.notices)
    }

    public func addQuick(title: String, on date: LocalDate, start: Int, length: Int, notes: String? = nil) throws -> DayEntry {
        try TaskValidation.title(title)
        let valid = TimeMath.validStartMinute(date, minute: start, in: clock.zone)
        let today = clock.today
        return try state.updateDay(wait: wait) { day in
            day = DayRules.pruned(day, today: today)
            guard day.entries(on: date).filter({ $0.kind == .quick }).count < DayPlanner.quickItemsPerDay else { throw Refusal.quickLimit }
            let e = DayEntry(entryId: day.nextEntryId(), kind: .quick, taskId: nil, boardId: nil, title: title,
                             date: date, startMinute: valid, lengthMinutes: length, notes: DayPlanner.cleanNotes(notes))
            day.entries.append(e)
            return e
        }
    }

    /// `notes` nil keeps the notes; "" removes them (operator patch CR-09).
    public func renameQuick(entryId: String, title: String, notes: String? = nil) throws {
        try TaskValidation.title(title)
        try state.updateDay(wait: wait) { day in
            for i in day.entries.indices where day.entries[i].entryId == entryId && day.entries[i].kind == .quick {
                day.entries[i].title = title
                if let notes { day.entries[i].notes = DayPlanner.cleanNotes(notes) }
            }
        }
    }

    /// Notes of a quick item: trimmed, at most 4000 characters, nil when empty.
    static func cleanNotes(_ notes: String?) -> String? {
        guard let t = notes?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        return String(t.prefix(4000))
    }

    /// Takes an entry off the day; a quick item just goes, a task follows the disarm rules (FOC-R85).
    public func remove(entryId: String) throws -> Change {
        guard let entry = state.readDay().entries.first(where: { $0.entryId == entryId }) else { return Change() }
        if entry.kind == .quick, [.unarmed, .ended, .missed].contains(entry.arm) { // CR-12: an armed one follows the disarm rules
            try state.updateDay(wait: wait) { $0.remove(entryId: entryId) }
            return Change(entry: entry)
        }
        let removal = try engine.takeOff([entry])
        return Change(entry: entry, effects: removal.effects, notices: removal.notices)
    }

    /// Entries that leave the day when a board is hidden (AD-17).
    public func entries(ofBoard id: String) -> [DayEntry] {
        state.readDay().entries.filter { $0.kind == .task && $0.boardId == id && !$0.done }
    }

    /// Hides or shows a board of a backend; the entries of a hidden board leave the day.
    public func setHidden(_ hidden: Bool, board id: String, kind: BackendKind) throws -> (left: Int, removal: ArmEngine.Removal) {
        try state.updateSettings(wait: wait) { s in
            var ids = s.hiddenBoards(for: kind).filter { $0 != id }
            if hidden { ids.append(id) }
            s.setHidden(ids, for: kind)
        }
        guard hidden else { return (0, ArmEngine.Removal()) }
        let leaving = entries(ofBoard: id)
        return (leaving.count, try engine.takeOff(leaving))
    }

    /// A deleted board leaves nothing behind: not on the day, not among the hidden boards, not as the board for
    /// new tasks. A later board with the same id starts fresh.
    public func forget(board id: String, kind: BackendKind) throws -> ArmEngine.Removal {
        let removal = try setHidden(true, board: id, kind: kind).removal
        _ = try state.updateSettings(wait: wait) { s in
            s.setHidden(s.hiddenBoards(for: kind).filter { $0 != id }, for: kind)
            if s.captureBoard == id { s.raw["captureBoard"] = nil }
        }
        return removal
    }

    /// Sets the backend. When it differs from the old one every task entry leaves the day; quick
    /// items stay (FOC-R31).
    public func setBackend(_ kind: BackendKind, folder: String, writeCommand: String?) throws -> (switched: Bool, left: Int, removal: ArmEngine.Removal) {
        let old = state.readSettings()
        try state.updateSettings(wait: wait) { s in
            s.raw["backend"] = kind.rawValue
            s.raw["folder"] = folder
            if let writeCommand { s.raw["kbWriteCommand"] = writeCommand }
        }
        let switched = old.backend != kind || old.folder != folder
        guard switched, old.backend != nil else { return (switched, 0, ArmEngine.Removal()) }
        let leaving = state.readDay().entries.filter { $0.kind == .task && !$0.done }
        let removal = try engine.takeOff(leaving)
        try state.updateDay(wait: wait) { plan in plan.entries.removeAll { $0.kind == .task } }
        return (true, leaving.count, removal)
    }

    /// The title of a task's open entries follows the task.
    public func updateTitles(taskId: String, title: String) {
        _ = try? state.updateDay(wait: wait) { plan in
            for i in plan.entries.indices where plan.entries[i].taskId == taskId && !plan.entries[i].done { plan.entries[i].title = title }
        }
    }

    /// Drag rules of the day grid (FOC-R42): the start snaps to the step.
    public static func snapped(_ minute: Int, step: Int) -> Int {
        let s = Int((Double(minute) / Double(step)).rounded(.toNearestOrAwayFromZero)) * step
        return min(max(0, s), 1440 - step)
    }

    /// The length after the bottom edge was dropped at `end`: snapped, never under the minimum.
    public static func resized(start: Int, end: Int, step: Int, minimum: Int) -> Int {
        let snappedEnd = Int((Double(end) / Double(step)).rounded(.toNearestOrAwayFromZero)) * step
        return max(minimum, snappedEnd - start)
    }
}
