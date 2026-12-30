import Foundation

/// The horizon (`--within`, D39): tasks due later than today plus n days are hidden; overdue and
/// undated tasks always show; in progress counts as open (D37).
public struct Horizon: Equatable, Sendable {
    public var days: Int? // nil = all

    public init(days: Int?) { self.days = days }

    /// `<n>d` (1 to 3650), `week`, `month`, `3months`, `all`.
    public init?(text: String) {
        switch text {
        case "week": days = 7
        case "month": days = 30
        case "3months": days = 90
        case "all": days = nil
        default:
            guard text.hasSuffix("d"), let n = Int(text.dropLast()), text.dropLast().allSatisfy(\.isASCIIDigit), (1...3650).contains(n) else { return nil }
            days = n
        }
    }

    public func hides(_ task: TaskItem, today: LocalDate) -> Bool {
        guard let days, task.state != .done, let due = task.due else { return false }
        return due > today.adding(days: days)
    }
}

public enum TaskOrder {
    /// Due date ascending, undated last, then the given tie order (US-05).
    public static func byDue(_ tasks: [(task: TaskItem, tie: Int)]) -> [TaskItem] {
        tasks.sorted { a, b in
            switch (a.task.due, b.task.due) {
            case let (x?, y?) where x != y: return x < y
            case (_?, nil): return true
            case (nil, _?): return false
            default: return a.tie < b.tie
            }
        }.map(\.task)
    }

    /// Whole calendar days a task is overdue on the clock's date, or nil (never for done tasks).
    public static func overdueDays(_ task: TaskItem, today: LocalDate) -> Int? {
        guard task.state != .done, let due = task.due, due < today else { return nil }
        return due.days(until: today)
    }
}

/// The matrix of one board (2.4) and the home list (2.5).
public struct MatrixView: Sendable {
    public var quadrants: [(quadrant: Quadrant, tasks: [TaskItem])]
    public var unsorted: [TaskItem]
    public var hiddenCount: Int

    public static func build(tasks: [TaskItem], quadrants: [Quadrant], horizon: Horizon, today: LocalDate) -> MatrixView {
        var hidden = 0
        var buckets: [String: [(task: TaskItem, tie: Int)]] = [:]
        var unsorted: [(task: TaskItem, tie: Int)] = []
        let keys = Set(quadrants.map(\.key))
        for (n, task) in tasks.enumerated() where task.state != .done {
            if horizon.hides(task, today: today) { hidden += 1; continue }
            if let k = task.quadrantKey, keys.contains(k) { buckets[k, default: []].append((task, n)) } else { unsorted.append((task, n)) }
        }
        return MatrixView(quadrants: quadrants.map { ($0, TaskOrder.byDue(buckets[$0.key] ?? [])) },
                          unsorted: TaskOrder.byDue(unsorted), hiddenCount: hidden)
    }

    /// Home: the home quadrants of the given (shown) boards, in board order then file order.
    public static func home(boards: [[TaskItem]], quadrants: [Quadrant], horizon: Horizon, today: LocalDate) -> MatrixView {
        var hidden = 0
        var buckets: [String: [(task: TaskItem, tie: Int)]] = [:]
        let home = quadrants.filter(\.onHome)
        let keys = Set(home.map(\.key))
        var tie = 0
        for tasks in boards {
            for task in tasks where task.state != .done {
                tie += 1
                guard let k = task.quadrantKey, keys.contains(k) else { continue }
                if horizon.hides(task, today: today) { hidden += 1; continue }
                buckets[k, default: []].append((task, tie))
            }
        }
        return MatrixView(quadrants: home.map { ($0, TaskOrder.byDue(buckets[$0.key] ?? [])) }, unsorted: [], hiddenCount: hidden)
    }
}

/// `focus list` filters (2.6), combined with AND.
public struct ListFilter: Sendable {
    public var quadrant: String?? // .some(nil) = unsorted
    public var state: TaskState?
    public var dueBefore: LocalDate?
    public var horizon: Horizon
    public var limit: Int?

    public init(quadrant: String?? = .none, state: TaskState? = nil, dueBefore: LocalDate? = nil, horizon: Horizon = Horizon(days: nil), limit: Int? = nil) {
        self.quadrant = quadrant
        self.state = state
        self.dueBefore = dueBefore
        self.horizon = horizon
        self.limit = limit
    }

    public struct Result: Sendable {
        public var tasks: [TaskItem]
        public var hiddenCount: Int
        public var total: Int
        public var truncated: Bool
    }

    public func apply(_ tasks: [TaskItem], quadrants: [Quadrant], today: LocalDate) -> Result {
        let keys = Set(quadrants.map(\.key))
        var hidden = 0
        var kept: [TaskItem] = []
        for task in tasks {
            if let q = quadrant {
                if let key = q {
                    if task.quadrantKey != key { continue }
                } else if let k = task.quadrantKey, keys.contains(k) { continue }
            }
            if let state, task.state != state { continue }
            if let dueBefore {
                guard let due = task.due, due < dueBefore else { continue }
            }
            if horizon.hides(task, today: today) { hidden += 1; continue }
            kept.append(task)
        }
        let total = kept.count
        if let limit, kept.count > limit {
            return Result(tasks: Array(kept.prefix(limit)), hiddenCount: hidden, total: total, truncated: true)
        }
        return Result(tasks: kept, hiddenCount: hidden, total: total, truncated: false)
    }
}

/// The Done list (2.9): completed within the restore window, each once, newest first.
public enum DoneList {
    public static func build(_ tasks: [TaskItem], now: Date, windowHours: Int) -> [TaskItem] {
        var seen = Set<String>()
        var result: [TaskItem] = []
        let ordered = tasks.filter { $0.state == .done }.sorted { a, b in
            // the done file copy first, so an interrupted archive lists the archived copy
            a.inDoneFile && !b.inDoneFile
        }
        for task in ordered {
            guard let c = task.completedAt, now.timeIntervalSince(c.date) <= Double(windowHours) * 3600 else { continue }
            if let id = task.id {
                if seen.contains(id) { continue }
                seen.insert(id)
            }
            result.append(task)
        }
        return result.sorted { ($0.completedAt?.date ?? .distantPast) > ($1.completedAt?.date ?? .distantPast) }
    }

    public static func withinWindow(_ completed: CompletedAt, now: Date, windowHours: Int) -> Bool {
        now.timeIntervalSince(completed.date) <= Double(windowHours) * 3600
    }
}

extension MatrixView {
    /// The home view of the app: the same tasks as `home`, in one list by date; board order, then file
    /// order, breaks ties (US-01 AC2, AC11).
    /// Operator patch CR-11 (Barry, 23 Dec 2026): with `dueBy`, only tasks due on or before that day (overdue or
    /// today); the others count as hidden, and "Show" (all dates) lists them again.
    public static func homeList(boards: [[TaskItem]], quadrants: [Quadrant], horizon: Horizon, today: LocalDate, dueBy: LocalDate? = nil) -> (tasks: [TaskItem], hidden: Int) {
        let keys = Set(quadrants.filter(\.onHome).map(\.key))
        let all = boards.flatMap(\.self).filter { $0.state != .done && $0.quadrantKey.map(keys.contains) ?? false }
        let shown = all.filter { t in !horizon.hides(t, today: today) && (dueBy.map { day in t.due.map { $0 <= day } ?? false } ?? true) }
        return (TaskOrder.byDue(shown.enumerated().map { ($0.element, $0.offset) }), all.count - shown.count)
    }
}
