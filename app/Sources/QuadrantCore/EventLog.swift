import Foundation
import os

/// One event of the event log (I13): ids, hashes and error classes, never task text.
public struct LogEvent: Equatable, Sendable {
    public var t: Date?
    public var event: String
    public var source: String?
    public var taskId: String?
    public var boardId: String?
    public var hash: String?
    public var error: String?
    public var version: String?
    /// For events read back: the time as written.
    public var tText: String?

    public init(t: Date? = nil, event: String, source: String? = nil, taskId: String? = nil, boardId: String? = nil,
                hash: String? = nil, error: String? = nil, version: String? = nil) {
        self.t = t
        self.event = event
        self.source = source
        self.taskId = taskId
        self.boardId = boardId
        self.hash = hash
        self.error = error
        self.version = version
    }

    public func json(zone: TimeZone) -> JSONValue {
        var pairs: [(String, JSONValue)] = [
            ("t", .str(tText ?? t.map { TimeMath.iso($0, in: zone) })),
            ("event", .string(event)),
            ("source", .str(source)),
            ("taskId", .str(taskId)),
            ("boardId", .str(boardId)),
            ("hash", .str(hash)),
            ("error", .str(error)),
        ]
        if event == "started" || version != nil { pairs.append(("version", .str(version))) }
        return .object(pairs)
    }

    static func parse(_ line: Substring) -> LogEvent? {
        guard let object = JSONRead.object(Data(line.utf8)), let event = JSONRead.string(object, "event") else { return nil }
        var e = LogEvent(event: event, source: JSONRead.string(object, "source"), taskId: JSONRead.string(object, "taskId"),
                         boardId: JSONRead.string(object, "boardId"), hash: JSONRead.string(object, "hash"),
                         error: JSONRead.string(object, "error"), version: JSONRead.string(object, "version"))
        e.tText = JSONRead.string(object, "t")
        e.t = e.tText.flatMap { TimeMath.parseISO($0)?.date }
        return e
    }
}

/// `log/events.jsonl` with one rotated file, 1 MB each (I13, AD-18).
public struct EventLog: Sendable {
    public static let cap = 1_048_576
    public let folder: URL
    private static let logger = Logger(subsystem: "be.nauta.quadrant", category: "events")

    public init(stateRoot: URL) { folder = stateRoot.appendingPathComponent("log", isDirectory: true) }

    public var current: URL { folder.appendingPathComponent("events.jsonl") }
    public var rotated: URL { folder.appendingPathComponent("events.1.jsonl") }

    /// Appends one event; false when the append failed (it never fails the action).
    public func append(_ event: LogEvent, zone: TimeZone) -> Bool {
        let line = event.json(zone: zone).compact() + "\n"
        let bytes = Data(line.utf8)
        let fm = FileManager.default
        if !fm.fileExists(atPath: folder.path) {
            do { try fm.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700]) } catch { return false }
        }
        let size = (try? fm.attributesOfItem(atPath: current.path)[.size] as? Int) ?? 0
        if size > 0, size + bytes.count > EventLog.cap {
            _ = unlink(rotated.path)
            guard rename(current.path, rotated.path) == 0 else { return false }
        }
        let fd = open(current.path, O_WRONLY | O_APPEND | O_CREAT, 0o600)
        guard fd >= 0 else { return false }
        defer { close(fd) }
        let written = bytes.withUnsafeBytes { write(fd, $0.baseAddress, bytes.count) }
        EventLog.logger.info("event \(event.event, privacy: .public) task \(event.taskId ?? "-", privacy: .public) board \(event.boardId ?? "-", privacy: .public)")
        return written == bytes.count
    }

    /// The newest events first.
    public func read(limit: Int) -> [LogEvent] {
        var result: [LogEvent] = []
        for url in [current, rotated] {
            guard let data = try? Data(contentsOf: url) else { continue }
            let lines = String(decoding: data, as: UTF8.self).split(separator: "\n")
            for line in lines.reversed() {
                if let e = LogEvent.parse(line) { result.append(e) }
                if result.count >= limit { return result }
            }
        }
        return result
    }
}
