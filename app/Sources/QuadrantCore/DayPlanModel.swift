import Foundation

/// Arm states of a scheduled task (3.4).
public enum ArmState: String, Sendable, CaseIterable {
    case unarmed, armed, requested, waiting, running, missed, ended

    /// The CLI word (2.17, U58); unarmed prints nothing.
    public var word: String {
        switch self {
        case .unarmed: return ""
        case .requested: return "starting"
        default: return rawValue
        }
    }
}

/// The link between an entry and the timer Quadrant asked for (AD-26, 3.4 lost requests).
public struct TimerLink: Equatable, Sendable {
    public var requestedAt: Date?
    public var from: String
    public var ref: String?
    public var started: Date?
    public init(requestedAt: Date?, from: String = "quadrant", ref: String?, started: Date? = nil) {
        self.requestedAt = requestedAt
        self.from = from
        self.ref = ref
        self.started = started
    }
}

public struct DayEntry: Equatable, Sendable {
    public enum Kind: String, Sendable { case task, quick }
    public var entryId: String
    public var kind: Kind
    public var taskId: String?
    /// Operator patch CR-12 (Barry, 23 Dec 2026): who a timer belongs to. A task by its id (Stint's ref);
    /// a quick item by its own key, since it has no task id. Entry ids are only reused after the
    /// highest one was removed (AD-26).
    public var armRef: String? { kind == .task ? taskId : "quick:\(entryId)" }
    /// The name a notice uses: a quick item's title, a task's id.
    public var noticeName: String { kind == .quick ? (title ?? entryId) : (taskId ?? "") }
    public var boardId: String?
    /// The title of a quick item; for a task the title at completion.
    public var title: String?
    public var date: LocalDate
    public var startMinute: Int
    public var lengthMinutes: Int
    public var arm: ArmState
    public var armedAt: Date?
    public var timer: TimerLink?
    /// A task completed on the day stays as an entry, marked done, with no arm state.
    public var done: Bool
    /// Operator patch CR-09: free text details of a quick item.
    public var notes: String?
    /// Operator patch CR-13 (23 Dec 2026): a notification when the item starts and when it ends.
    public var bell: Bool

    public init(entryId: String, kind: Kind, taskId: String?, boardId: String?, title: String?, date: LocalDate,
                startMinute: Int, lengthMinutes: Int, arm: ArmState = .unarmed, armedAt: Date? = nil,
                timer: TimerLink? = nil, done: Bool = false, notes: String? = nil, bell: Bool = false) {
        self.entryId = entryId
        self.kind = kind
        self.taskId = taskId
        self.boardId = boardId
        self.title = title
        self.date = date
        self.startMinute = startMinute
        self.lengthMinutes = lengthMinutes
        self.arm = arm
        self.armedAt = armedAt
        self.timer = timer
        self.done = done
        self.notes = notes
        self.bell = bell
    }

    public var endMinute: Int { startMinute + lengthMinutes }

    /// Start and end as absolute instants (wall clock of the date in the zone, AD-22).
    public func interval(in zone: TimeZone) -> (start: Date, end: Date) {
        let start = TimeMath.instant(date, minute: startMinute, in: zone)
        let end = TimeMath.instant(date, minute: startMinute, in: zone).addingTimeInterval(Double(lengthMinutes) * 60)
        return (start, end)
    }
}

public struct MoveJournalEntry: Equatable, Sendable {
    public var taskId: String
    public var fromBoard: String
    public var toBoard: String
    public var op: String // "move" or "restore"
    public var at: Date

    public init(taskId: String, fromBoard: String, toBoard: String, op: String, at: Date) {
        self.taskId = taskId
        self.fromBoard = fromBoard
        self.toBoard = toBoard
        self.op = op
        self.at = at
    }
}

/// `day.json` (I4).
public struct DayPlan: @unchecked Sendable {
    public var entries: [DayEntry] = []
    public var moveJournal: [MoveJournalEntry] = []
    /// First-seen times of done tasks without a time (AD-13), by task id.
    public var firstSeen: [String: CompletedAt] = [:]
    public var failedLogAppends = 0
    public var extraTop: [String: Any] = [:]
    public var schema = 1

    public init() {}

    public func entries(on date: LocalDate) -> [DayEntry] {
        entries.filter { $0.date == date }
    }

    public func entry(taskId: String, on date: LocalDate) -> DayEntry? {
        entries.first { $0.kind == .task && $0.taskId == taskId && $0.date == date }
    }

    public mutating func replace(_ entry: DayEntry) {
        if let i = entries.firstIndex(where: { $0.entryId == entry.entryId }) { entries[i] = entry } else { entries.append(entry) }
    }

    public mutating func remove(entryId: String) {
        entries.removeAll { $0.entryId == entryId }
    }

    /// `e<n>`, one more than the highest such id (the transcripts use e1, e2, e3).
    public func nextEntryId() -> String {
        let numbers = entries.compactMap { e -> Int? in
            guard e.entryId.hasPrefix("e") else { return nil }
            return Int(e.entryId.dropFirst())
        }
        return "e\((numbers.max() ?? 0) + 1)"
    }

    // MARK: JSON

    public static func parse(_ object: [String: Any], zone: TimeZone) -> DayPlan {
        var plan = DayPlan()
        plan.schema = JSONRead.int(object, "schema") ?? 1
        var entryObjects: [[String: Any]] = []
        if let list = object["entries"] as? [[String: Any]] { entryObjects += list }
        for key in ["entries", "days"] {
            if let byDate = object[key] as? [String: Any] {
                for (date, value) in byDate {
                    for var item in value as? [[String: Any]] ?? [] {
                        if item["date"] == nil { item["date"] = date }
                        entryObjects.append(item)
                    }
                }
            }
        }
        var seenIds = Set<String>()
        for item in entryObjects {
            guard var entry = parseEntry(item, zone: zone) else { continue }
            if seenIds.contains(entry.entryId) { entry.entryId = "x" + TaskID.make() }
            seenIds.insert(entry.entryId)
            plan.entries.append(entry)
        }
        for item in object["moveJournal"] as? [[String: Any]] ?? [] {
            guard let id = JSONRead.string(item, "taskId", "id"),
                  let to = JSONRead.string(item, "toBoard", "to", "target") else { continue }
            let at = JSONRead.string(item, "at", "t").flatMap { TimeMath.parseISO($0)?.date } ?? Date(timeIntervalSince1970: 0)
            plan.moveJournal.append(MoveJournalEntry(taskId: id, fromBoard: JSONRead.string(item, "fromBoard", "from") ?? "",
                                                     toBoard: to, op: JSONRead.string(item, "op") ?? "move", at: at))
        }
        for (id, value) in object["firstSeen"] as? [String: Any] ?? [:] {
            if let s = value as? String, let p = TimeMath.parseISO(s) { plan.firstSeen[id] = CompletedAt(date: p.date, offset: p.offset) }
        }
        plan.failedLogAppends = JSONRead.int(object, "failedLogAppends") ?? 0
        let known: Set<String> = ["schema", "entries", "days", "moveJournal", "firstSeen", "failedLogAppends"]
        plan.extraTop = object.filter { !known.contains($0.key) }
        return plan
    }

    static func parseEntry(_ item: [String: Any], zone: TimeZone) -> DayEntry? {
        guard let dateText = JSONRead.string(item, "date"), let date = LocalDate(dateText) else { return nil }
        var start = JSONRead.int(item, "startMinute")
        if start == nil, let s = JSONRead.string(item, "start") { start = TimeMath.parseHHMM(s) }
        guard let startMinute = start, (0..<1440).contains(startMinute) else { return nil }
        var length = JSONRead.int(item, "lengthMinutes", "length")
        if length == nil, let e = JSONRead.string(item, "end") {
            if e == "24:00" { length = 1440 - startMinute } else if let em = TimeMath.parseHHMM(e) { length = em - startMinute }
        }
        guard let lengthMinutes = length, lengthMinutes > 0 else { return nil }
        let taskId = JSONRead.string(item, "taskId")
        let kind = DayEntry.Kind(rawValue: JSONRead.string(item, "kind") ?? "") ?? (taskId == nil ? .quick : .task)
        let arm = ArmState(rawValue: JSONRead.string(item, "arm") ?? "unarmed") ?? .unarmed
        var timer: TimerLink?
        if let t = (item["timer"] ?? item["timerRef"] ?? item["link"]) as? [String: Any] {
            timer = TimerLink(requestedAt: JSONRead.string(t, "requestedAt", "requestTime").flatMap { TimeMath.parseISO($0)?.date },
                              from: JSONRead.string(t, "from") ?? "quadrant",
                              ref: JSONRead.string(t, "ref"),
                              started: JSONRead.string(t, "started").flatMap { TimeMath.parseISO($0)?.date })
        }
        return DayEntry(entryId: JSONRead.string(item, "entryId", "id") ?? ("x" + TaskID.make()), kind: kind, taskId: taskId,
                        boardId: JSONRead.string(item, "boardId", "board"), title: JSONRead.string(item, "title"),
                        date: date, startMinute: startMinute, lengthMinutes: lengthMinutes, arm: arm,
                        armedAt: JSONRead.string(item, "armedAt").flatMap { TimeMath.parseISO($0)?.date },
                        timer: timer, done: JSONRead.bool(item, "done") ?? false, notes: JSONRead.string(item, "notes"),
                        bell: JSONRead.bool(item, "bell") ?? false)
    }

    public func serialized(zone: TimeZone) -> [String: Any] {
        var out = extraTop
        out["schema"] = 1
        out["entries"] = entries.map { e -> [String: Any] in
            var o: [String: Any] = [
                "entryId": e.entryId, "kind": e.kind.rawValue, "date": e.date.description,
                "startMinute": e.startMinute, "lengthMinutes": e.lengthMinutes, "arm": e.arm.rawValue, "done": e.done,
            ]
            o["taskId"] = e.taskId ?? NSNull()
            o["boardId"] = e.boardId ?? NSNull()
            o["title"] = e.title ?? NSNull()
            if let n = e.notes, !n.isEmpty { o["notes"] = n }
            if e.bell { o["bell"] = true }
            o["armedAt"] = e.armedAt.map { TimeMath.iso($0, in: zone) } ?? NSNull()
            if let t = e.timer {
                var link: [String: Any] = ["from": t.from]
                link["requestedAt"] = t.requestedAt.map { TimeMath.iso($0, in: zone) } ?? NSNull()
                link["ref"] = t.ref ?? NSNull()
                link["started"] = t.started.map { TimeMath.iso($0, in: zone) } ?? NSNull()
                o["timer"] = link
            } else {
                o["timer"] = NSNull()
            }
            return o
        }
        out["moveJournal"] = moveJournal.map {
            ["taskId": $0.taskId, "fromBoard": $0.fromBoard, "toBoard": $0.toBoard, "op": $0.op, "at": TimeMath.iso($0.at, in: zone)]
        }
        out["firstSeen"] = firstSeen.mapValues { $0.iso }
        out["failedLogAppends"] = failedLogAppends
        return out
    }
}
