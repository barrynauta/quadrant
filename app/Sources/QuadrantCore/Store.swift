import Foundation

/// Storage errors (I1), with the exit codes of COMMANDS 0.1.
public enum StoreError: Error, Equatable, Sendable {
    case notConfigured
    case folderGone(folder: String)
    case boardsListUnreadable
    case unreadable(board: String)
    case notDownloaded(board: String)
    case notFound(id: String)
    case ambiguousId(prefix: String, matches: [String])
    case boardNotFound(board: String)
    case ambiguousBoard(board: String, matches: [String])
    case conflict(taskId: String, hash: String, writer: String?)
    case invalid(field: String, message: String)
    case quarantined(taskId: String?)
    case writeFailed(errorClass: String)
    case restoreWindowPassed(taskId: String, hours: Int)
    case boardGone(taskId: String, board: String)
    case busy(board: String)
    case timedOut(seconds: Double)
    case commandMissing(setting: String, notTrusted: Bool)
    case newerVersion(file: String)
    case noShownBoard
    case notPlanned(taskId: String)
}

/// The I5 request (5.5), also used in-process by the folder backend.
public struct WriteRequest: @unchecked Sendable {
    public enum Op: String, Sendable { case add, update, setState, complete, restore, move, assignIds, addBoard, deleteBoard }
    public var op: Op
    public var board: String
    public var toBoard: String?
    public var id: String?
    public var expect: String?
    public var fields: [String: Any]
    public var source: String

    public init(op: Op, board: String, toBoard: String? = nil, id: String? = nil, expect: String? = nil,
                fields: [String: Any] = [:], source: String) {
        self.op = op
        self.board = board
        self.toBoard = toBoard
        self.id = id
        self.expect = expect
        self.fields = fields
        self.source = source
    }

    public var jsonObject: [String: Any] {
        var o: [String: Any] = ["version": 1, "op": op.rawValue, "board": board, "fields": fields, "source": source]
        o["toBoard"] = toBoard ?? NSNull()
        o["id"] = id ?? NSNull()
        o["expect"] = expect ?? NSNull()
        return o
    }

    public init?(json: [String: Any]) {
        guard let opText = json["op"] as? String, let op = Op(rawValue: opText), let board = json["board"] as? String else { return nil }
        self.init(op: op, board: board, toBoard: json["toBoard"] as? String, id: json["id"] as? String,
                  expect: json["expect"] as? String, fields: json["fields"] as? [String: Any] ?? [:],
                  source: json["source"] as? String ?? "cli:cli")
    }
}

public enum GateOutcome: String, Sendable { case unchanged, changed }

public struct WriteResult: Sendable {
    public var task: TaskItem?
    public var gate: GateOutcome
    public var ids: [String]
    /// True when nothing had to be written (a repeat, W1).
    public var unchanged: Bool
    /// The id of the board that was added (CR-N1).
    public var boardId: String?

    public init(task: TaskItem?, gate: GateOutcome = .unchanged, ids: [String] = [], unchanged: Bool = false, boardId: String? = nil) {
        self.task = task
        self.gate = gate
        self.ids = ids
        self.unchanged = unchanged
        self.boardId = boardId
    }
}

/// The KB writer seam (6.10): the KB write command in the CLI, a stand-in in tests.
public protocol KBWriter: Sendable {
    func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult
}

/// What reading one board gives.
public struct BoardContent: Sendable {
    public var board: Board
    public var health: BoardHealth
    public var parsed: ParsedBoard?
    public var tasks: [TaskItem]
    public var readOnly: Bool
    public var notices: [Notice]
    public var fileHash: String?
    public var modified: Date?
}

/// File presence seam for iCloud Drive (6.10 FileEvents): download status and conflict versions.
public protocol FileStatusSource: Sendable {
    func isDownloaded(_ url: URL) -> Bool
    func hasConflictVersion(_ url: URL) -> Bool
}

public struct SystemFileStatus: FileStatusSource {
    public init() {}
    public func isDownloaded(_ url: URL) -> Bool {
        guard let values = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey]),
              let status = values.ubiquitousItemDownloadingStatus else { return true }
        return status == .current
    }

    public func hasConflictVersion(_ url: URL) -> Bool {
        !(NSFileVersion.unresolvedConflictVersionsOfItem(at: url) ?? []).isEmpty
    }
}

public enum Limits {
    public static let boardFileBytes = 20 * 1024 * 1024
    public static let doneFileBytes = 64 * 1024 * 1024
    public static let tasksPerBoard = 500
    public static let boards = 10
    public static let doneTasks = 20_000
}

/// Reads board and done files (shared by both backends: the core reads, KB writes go through I5).
public struct BoardReader: Sendable {
    public let zone: TimeZone
    public let status: any FileStatusSource

    public init(zone: TimeZone, status: any FileStatusSource = SystemFileStatus()) {
        self.zone = zone
        self.status = status
    }

    public func read(_ board: Board, checkDownload: Bool) -> BoardContent {
        var content = BoardContent(board: board, health: .ok, parsed: nil, tasks: [], readOnly: false, notices: [], fileHash: nil, modified: nil)
        if checkDownload && !status.isDownloaded(board.file) {
            content.health = .downloading
            return content
        }
        let attributes = try? FileManager.default.attributesOfItem(atPath: board.file.path)
        guard let attributes, (attributes[.type] as? FileAttributeType) == .typeRegular else {
            content.health = .unreadable
            return content
        }
        content.modified = attributes[.modificationDate] as? Date
        if let size = attributes[.size] as? Int, size > Limits.boardFileBytes {
            content.health = .unreadable
            return content
        }
        guard let data = try? Data(contentsOf: board.file), case .success(let text) = BoardText.decode(data) else {
            content.health = .unreadable
            return content
        }
        content.fileHash = TaskHash.of(data: data)
        let parsed = ParsedBoard(text: text)
        content.parsed = parsed
        if let version = text.formatVersion, version > 1 {
            content.readOnly = true
            content.notices.append(Notice(kind: "newerVersion", message: "\(board.title) uses a newer board format. It is read only here; update focus to change it."))
        }
        content.tasks = parsed.blocks.map { parsed.task($0, boardId: board.id, zone: zone) }
        for line in parsed.unreadableLines {
            content.notices.append(Notice(kind: "unreadableLine", message: "\(board.title), line \(line): this line cannot be read. It is kept as it is."))
        }
        if content.tasks.count > Limits.tasksPerBoard {
            content.health = .overCapacity
            content.notices.append(Notice(kind: "capacity", message: "\(board.title) holds \(content.tasks.count) tasks, more than 500. It works, but may be slow."))
        } else if !parsed.unreadableLines.isEmpty {
            content.health = .warningUnreadableLines
        }
        return content
    }

    /// A done file that exists but is not valid UTF-8 (or starts with a byte order mark) is unreadable,
    /// never an empty list (I3, FOC-R87). A done file over 64 MB is not unreadable: it is read only (AD-20).
    public func doneFileUnreadable(_ board: Board) -> Bool {
        let attributes = try? FileManager.default.attributesOfItem(atPath: board.doneFile.path)
        guard let attributes else { return false }
        guard (attributes[.type] as? FileAttributeType) == .typeRegular else { return true }
        if let size = attributes[.size] as? Int, size > Limits.doneFileBytes { return false }
        guard let data = try? Data(contentsOf: board.doneFile) else { return true }
        if case .success = BoardText.decode(data) { return false }
        return true
    }

    /// The done file of a board: missing is empty; over 64 MB or not decodable is empty and read only.
    /// True when an `id:` mark in the done file names one of these ids; a scan of the bytes, no parsing.
    static func doneFile(_ board: Board, mentions ids: Set<String>) -> Bool {
        guard let data = try? Data(contentsOf: board.doneFile, options: .mappedIfSafe) else { return false }
        // operator patch (CR-02 step 2): KB block ids are found as they are written
        for id in ids where TaskID.isBlockId(id) {
            if data.range(of: Data(id.utf8)) != nil { return true }
        }
        return data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
            let mark = Array("id:".utf8)
            var at = 0
            while at < raw.count, let base = raw.baseAddress, let hit = memmem(base + at, raw.count - at, mark, mark.count) {
                let start = base.distance(to: hit) + mark.count
                var from = start
                while from < raw.count, raw[from] == 0x20 { from += 1 }
                let end = min(from + 10, raw.count)
                if ids.contains(String(decoding: raw[from..<end], as: UTF8.self)) { return true }
                at = start
            }
            return false
        }
    }

    public func readDone(_ board: Board) -> (tasks: [TaskItem], parsed: ParsedBoard?, notices: [Notice]) {
        guard let data = try? Data(contentsOf: board.doneFile), data.count <= Limits.doneFileBytes,
              case .success(let text) = BoardText.decode(data) else { return ([], nil, []) }
        let parsed = ParsedBoard(text: text)
        var tasks = parsed.blocks.map { parsed.task($0, boardId: board.id, zone: zone) }
        for i in tasks.indices { tasks[i].inDoneFile = true }
        var notices: [Notice] = []
        if tasks.count > Limits.doneTasks {
            notices.append(Notice(kind: "capacity", message: "The done file of \(board.title) holds \(tasks.count) tasks, more than 20,000. It works, but may be slow."))
        }
        return (tasks, parsed, notices)
    }
}

/// The boards of a backend (KB: `boards.json`; folder: the `.md` files).
public struct BoardCatalog: Sendable {
    public let kind: BackendKind
    public let folder: URL
    public let status: any FileStatusSource

    public init(kind: BackendKind, folder: URL, status: any FileStatusSource = SystemFileStatus()) {
        self.kind = kind
        self.folder = folder
        self.status = status
    }

    public struct Listing: Sendable {
        public var boards: [Board]
        public var notices: [Notice]
        public var events: [LogEvent]
    }

    public func list(settings: Settings, now: Date) throws(StoreError) -> Listing {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDir), isDir.boolValue else {
            throw .folderGone(folder: folder.path)
        }
        switch kind {
        case .kb: return Listing(boards: try kbBoards(), notices: [], events: [])
        case .folder: return folderBoards(settings: settings, now: now)
        }
    }

    // MARK: KB

    func kbBoards() throws(StoreError) -> [Board] {
        let url = folder.appendingPathComponent("boards.json")
        guard let data = try? Data(contentsOf: url), let json = OrderedJSON.parse(data) else { throw .boardsListUnreadable }
        var entries: [(key: String, value: JSONValue)] = []
        switch json {
        case .object(let pairs):
            if let inner = json["boards"] {
                if case .object(let p) = inner { entries = p.map { ($0.0, $0.1) } }
                if case .array(let items) = inner { entries = items.enumerated().map { (String($0.offset), $0.element) } }
            } else {
                entries = pairs.filter { !["version", "schema"].contains($0.0) }.map { ($0.0, $0.1) }
            }
        case .array(let items):
            entries = items.enumerated().map { (String($0.offset), $0.element) }
        default: break
        }
        var boards: [Board] = []
        for (n, entry) in entries.enumerated() {
            var key = entry.key
            var title: String?
            var file: String?
            switch entry.value {
            case .string(let s):
                if s.hasSuffix(".md") { file = s } else { title = s }
            case .object:
                if case .string(let k) = entry.value["key"] ?? entry.value["id"] ?? .null { key = k }
                if case .string(let t) = entry.value["title"] ?? entry.value["name"] ?? .null { title = t }
                if case .string(let f) = entry.value["file"] ?? entry.value["path"] ?? .null { file = f }
            default: continue
            }
            if Int(key) != nil, case .array = json, title != nil { key = title! }
            if Int(key) != nil, let t = title, case .object = json, json["boards"] != nil { key = t }
            let fileURL: URL
            if let file {
                let path = (file as NSString).expandingTildeInPath // CR-02: the KB's boards.json uses ~/ paths
                fileURL = path.hasPrefix("/") ? URL(fileURLWithPath: path) : folder.appendingPathComponent(file)
            } else {
                let byKey = folder.appendingPathComponent(key + ".md")
                let byTitle = folder.appendingPathComponent((title ?? key) + ".md")
                fileURL = FileManager.default.fileExists(atPath: byKey.path) || title == nil ? byKey : byTitle
            }
            boards.append(Board(id: key, title: title ?? key, file: fileURL, doneFile: BoardCatalog.doneURL(fileURL), order: n))
        }
        guard !boards.isEmpty else { throw .boardsListUnreadable }
        return boards
    }

    public static func doneURL(_ file: URL) -> URL {
        let stem = file.deletingPathExtension().lastPathComponent
        return file.deletingLastPathComponent().appendingPathComponent(stem + "-done.md")
    }

    // MARK: folder

    func folderBoards(settings: Settings, now: Date) -> Listing {
        let fm = FileManager.default
        let names = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        var notices: [Notice] = []
        var events: [LogEvent] = []
        // leftover temporary files older than 1 minute are removed (6.1)
        for name in names where name.hasSuffix(".quadrant-tmp") {
            let url = folder.appendingPathComponent(name)
            if let m = (try? fm.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date, now.timeIntervalSince(m) > 60 {
                try? fm.removeItem(at: url)
            }
        }
        let mdNames = names.filter { $0.hasSuffix(".md") && !$0.hasPrefix(".") && !$0.hasSuffix("-done.md") && !BoardCatalog.isDoneCopy($0) }
        let stems = Set(mdNames.map { String($0.dropLast(3)) })
        var boards: [Board] = []
        for name in mdNames {
            let url = folder.appendingPathComponent(name)
            let stem = String(name.dropLast(3))
            if status.hasConflictVersion(url) {
                notices.append(Notice(kind: "conflictCopy", message: "\(stem) has a conflict copy from iCloud Drive (\(name)). It is not listed; resolve it in Finder."))
                events.append(LogEvent(event: "conflictCopy", boardId: stem))
            }
            if let original = BoardCatalog.copyOriginal(stem), stems.contains(original) {
                switch settings.copyAnswer(for: name) {
                case "copy": continue
                case "board": break
                default:
                    notices.append(Notice(kind: "maybeCopy", message: "\(stem) may be a copy of \(original). Confirm in the Quadrant app whether it is a board or a copy."))
                }
            }
            boards.append(Board(id: stem, title: stem, file: url, doneFile: BoardCatalog.doneURL(url), order: boards.count))
        }
        return Listing(boards: boards, notices: notices, events: events)
    }

    /// A file named like a copy next to its original, with the user's answer: "copy", "board" or none (AD-14).
    public struct CopyFile: Equatable, Sendable {
        public var board: String
        public var file: String
        public var answer: String?
    }

    public func copyFiles(settings: Settings) -> [CopyFile] {
        guard kind == .folder else { return [] }
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).sorted()
            .filter { $0.hasSuffix(".md") && !$0.hasPrefix(".") && !$0.hasSuffix("-done.md") }
        let stems = Set(names.map { String($0.dropLast(3)) })
        return names.compactMap { name in
            guard let original = BoardCatalog.copyOriginal(String(name.dropLast(3))), stems.contains(original) else { return nil }
            return CopyFile(board: original, file: name, answer: settings.copyAnswer(for: name))
        }
    }

    /// `<stem> <n>` names the original `<stem>`.
    static func copyOriginal(_ stem: String) -> String? {
        guard let space = stem.lastIndex(of: " ") else { return nil }
        let suffix = stem[stem.index(after: space)...]
        guard !suffix.isEmpty, suffix.allSatisfy(\.isASCIIDigit) else { return nil }
        return String(stem[..<space])
    }

    static func isDoneCopy(_ name: String) -> Bool {
        let stem = String(name.dropLast(3))
        return copyOriginal(stem).map { $0.hasSuffix("-done") } ?? false
    }
}
