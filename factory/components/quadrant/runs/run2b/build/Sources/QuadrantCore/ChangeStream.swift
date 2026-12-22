import Foundation

/// The file events seam (6.10): tells that something in the watched folders changed.
public protocol FileEvents: AnyObject {
    /// Starts watching; false when the system refuses, and then the poll does the work (AD-10).
    func start(_ folders: [URL], onChange: @escaping @Sendable () -> Void) -> Bool
    func stop()
}

public enum BoardChange: Equatable, Sendable {
    case board(id: String)
    case boardsList
}

/// Finds which boards changed by the content hash of their files, so several events for one write
/// give one change and a touch without a change gives none.
public final class BoardChangeDetector: @unchecked Sendable {
    private let lock = NSLock()
    private var known: [String: Stamp] = [:]
    private var listHash: String?

    struct Stamp: Equatable {
        var modified: Date?
        var size: Int
        var inode: Int
        var hash: String
    }

    public init() {}

    static func stamp(_ url: URL, old: Stamp?, force: Bool) -> Stamp {
        let a = (try? FileManager.default.attributesOfItem(atPath: url.path)) ?? [:]
        let modified = a[.modificationDate] as? Date
        let size = (a[.size] as? NSNumber)?.intValue ?? -1
        let inode = (a[.systemFileNumber] as? NSNumber)?.intValue ?? 0
        if !force, let old, old.modified == modified, old.size == size, old.inode == inode { return old }
        return Stamp(modified: modified, size: size, inode: inode, hash: (try? Data(contentsOf: url)).map(TaskHash.of(data:)) ?? "missing")
    }

    /// The changes since the last call. `force` compares the content even when date and size are equal (the poll).
    public func changes(boards: [Board], listFile: URL?, force: Bool = false) -> [BoardChange] {
        lock.withLock {
            var result: [BoardChange] = []
            if let listFile {
                let hash = (try? Data(contentsOf: listFile)).map(TaskHash.of(data:)) ?? "missing"
                if let old = listHash, old != hash { result.append(.boardsList) }
                listHash = hash
            }
            for board in boards {
                var changed = false
                for url in [board.file, board.doneFile] {
                    let old = known[url.path]
                    let new = Self.stamp(url, old: old, force: force)
                    if let old, old.hash != new.hash { changed = true }
                    known[url.path] = new
                }
                if changed { result.append(.board(id: board.id)) }
            }
            return result
        }
    }
}

/// The change stream of the store (US-43 AC12): one event per changed board.
public final class BoardChangeStream: @unchecked Sendable {
    public let changes: AsyncStream<BoardChange>
    private let continuation: AsyncStream<BoardChange>.Continuation
    private let detector = BoardChangeDetector()
    private let events: any FileEvents
    private let boards: [Board]
    private let listFile: URL?

    public init(boards: [Board], listFile: URL? = nil, events: any FileEvents) {
        (changes, continuation) = AsyncStream.makeStream(of: BoardChange.self)
        self.events = events
        self.boards = boards
        self.listFile = listFile
    }

    @discardableResult
    public func start() -> Bool {
        _ = detector.changes(boards: boards, listFile: listFile)
        let folders = Array(Set(boards.map { $0.file.deletingLastPathComponent() }))
        return events.start(folders) { [weak self] in self?.check() }
    }

    /// Looks for changes now: after a file event, at a poll or on a manual refresh.
    public func check() {
        for change in detector.changes(boards: boards, listFile: listFile) { continuation.yield(change) }
    }

    public func stop() {
        events.stop()
        continuation.finish()
    }
}
