import Foundation

public enum TaskState: String, Sendable, CaseIterable {
    case open
    case inProgress = "in_progress"
    case done

    var symbol: Character {
        switch self {
        case .open: return " "
        case .inProgress: return "~"
        case .done: return "x"
        }
    }

    init?(symbol: Character) {
        switch symbol {
        case " ": self = .open
        case "~": self = .inProgress
        case "x": self = .done
        default: return nil
        }
    }

    /// CLI input: `open`, `in-progress`, `in_progress`, `done`.
    public init?(input: String) {
        switch input {
        case "open": self = .open
        case "in-progress", "in_progress": self = .inProgress
        case "done": self = .done
        default: return nil
        }
    }
}

public struct Subtask: Equatable, Sendable {
    public var text: String
    public var done: Bool
    public init(text: String, done: Bool) {
        self.text = text
        self.done = done
    }
}

/// A completion time with the offset it was written with.
public struct CompletedAt: Equatable, Sendable {
    public var date: Date
    public var offset: Int
    public init(date: Date, offset: Int) {
        self.date = date
        self.offset = offset
    }

    public var iso: String { TimeMath.iso(date, offsetSeconds: offset) }
    public var isoMinutes: String { TimeMath.isoMinutes(date, in: TimeZone(secondsFromGMT: offset) ?? .gmt) }
}

/// One task (3.2). Named `TaskItem` so it does not hide Swift's `Task`.
public struct TaskItem: Equatable, Sendable {
    public var id: String?
    public var title: String
    public var description: [String]
    public var due: LocalDate?
    public var durationMinutes: Int?
    public var quadrantKey: String?
    public var state: TaskState
    public var added: LocalDate?
    public var completedAt: CompletedAt?
    public var notes: [String]
    public var links: [String]
    public var subtasks: [Subtask]
    public var boardId: String
    public var hash: String
    /// True when read from the done file of the board.
    public var inDoneFile: Bool = false
    /// True when the task is done but no time was written (AD-13).
    public var completedAtFromFirstSeen: Bool = false

    public init(id: String? = nil, title: String, description: [String] = [], due: LocalDate? = nil,
                durationMinutes: Int? = nil, quadrantKey: String? = nil, state: TaskState = .open,
                added: LocalDate? = nil, completedAt: CompletedAt? = nil, notes: [String] = [],
                links: [String] = [], subtasks: [Subtask] = [], boardId: String = "", hash: String = "") {
        self.id = id
        self.title = title
        self.description = description
        self.due = due
        self.durationMinutes = durationMinutes
        self.quadrantKey = quadrantKey
        self.state = state
        self.added = added
        self.completedAt = completedAt
        self.notes = notes
        self.links = links
        self.subtasks = subtasks
        self.boardId = boardId
        self.hash = hash
    }

    /// The I2 JSON task object: always the 14 fields, in order.
    public func json(completedAtText: String? = nil) -> JSONValue {
        .object([
            ("id", .str(id)),
            ("title", .string(title)),
            ("description", .strings(description)),
            ("due", .str(due?.description)),
            ("durationMinutes", .num(durationMinutes)),
            ("quadrant", .str(quadrantKey)),
            ("state", .string(state.rawValue)),
            ("added", .str(added?.description)),
            ("completedAt", .str(completedAtText ?? completedAt?.iso)),
            ("board", .string(boardId)),
            ("notes", .strings(notes)),
            ("links", .strings(links)),
            ("subtasks", .array(subtasks.map { .object([("text", .string($0.text)), ("done", .bool($0.done))]) })),
            ("hash", .string(hash)),
        ])
    }

    /// Field values for an I5 request.
    public func fieldsObject() -> [String: Any] {
        [
            "title": title,
            "description": description,
            "due": due?.description as Any? ?? NSNull(),
            "durationMinutes": durationMinutes as Any? ?? NSNull(),
            "quadrant": quadrantKey as Any? ?? NSNull(),
            "state": state.rawValue,
            "completedAt": completedAt.map { $0.isoMinutes } as Any? ?? NSNull(),
            "notes": notes,
            "links": links,
            "subtasks": subtasks.map { ["text": $0.text, "done": $0.done] as [String: Any] },
        ]
    }

    /// Same content (ignores board, hash and bookkeeping).
    public func sameContent(as other: TaskItem) -> Bool {
        id == other.id && title == other.title && description == other.description && due == other.due
            && durationMinutes == other.durationMinutes && quadrantKey == other.quadrantKey && state == other.state
            && added == other.added && notes == other.notes && links == other.links && subtasks == other.subtasks
            && completedAt?.date == other.completedAt?.date
    }
}

public enum BoardHealth: String, Sendable {
    case ok, warningUnreadableLines, unreadable, downloading, notAvailableOffline, overCapacity
}

public enum BackendKind: String, Sendable {
    case kb, folder
}

/// A board of the backend (3.2).
public struct Board: Equatable, Sendable {
    public var id: String
    public var title: String
    public var file: URL
    public var doneFile: URL
    public var order: Int

    public init(id: String, title: String, file: URL, doneFile: URL, order: Int) {
        self.id = id
        self.title = title
        self.file = file
        self.doneFile = doneFile
        self.order = order
    }
}

public struct Quadrant: Equatable, Sendable {
    public var key: String
    public var label: String
    public var onHome: Bool
    public init(key: String, label: String, onHome: Bool) {
        self.key = key
        self.label = label
        self.onHome = onHome
    }

    public static let defaults: [Quadrant] = [
        Quadrant(key: "#urgent", label: "Urgent", onHome: true),
        Quadrant(key: "#important", label: "Important", onHome: true),
        Quadrant(key: "#followup", label: "Follow-up", onHome: false),
        Quadrant(key: "#low", label: "Low", onHome: false),
    ]

    public static let eisenhower: [Quadrant] = [
        Quadrant(key: "#do", label: "Do first", onHome: true),
        Quadrant(key: "#schedule", label: "Schedule", onHome: true),
        Quadrant(key: "#delegate", label: "Delegate", onHome: true),
        Quadrant(key: "#eliminate", label: "Eliminate", onHome: true),
    ]
}

/// A notice (3.2, COMMANDS 0.3).
public struct Notice: Equatable, Sendable {
    public var kind: String
    public var taskId: String?
    public var message: String
    public init(kind: String, taskId: String? = nil, message: String) {
        self.kind = kind
        self.taskId = taskId
        self.message = message
    }

    public var json: JSONValue {
        .object([("kind", .string(kind)), ("taskId", .str(taskId)), ("message", .string(message))])
    }
}

/// What a command also did (U59).
public struct Effect: Equatable, Sendable {
    public enum Kind: String, Sendable { case entryDisarmed, entryRemoved, timerStopped }
    public var kind: Kind
    public var taskId: String?
    public var date: LocalDate
    public init(kind: Kind, taskId: String?, date: LocalDate) {
        self.kind = kind
        self.taskId = taskId
        self.date = date
    }

    public var json: JSONValue {
        .object([("kind", .string(kind.rawValue)), ("taskId", .str(taskId)), ("date", .string(date.description))])
    }
}
