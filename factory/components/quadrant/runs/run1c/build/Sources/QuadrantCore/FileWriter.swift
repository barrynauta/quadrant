import Foundation

/// Named fault points of the FileWriter seam (6.10).
public enum WriteFault: Sendable, Equatable {
    case none
    /// Stop after the temporary file is written, before the replace (a crash).
    case crashBeforeReplace
    /// The temporary write fails (a full disk).
    case diskFull
    /// The rename fails.
    case renameFails
    /// Something else changes the target between the merge and the replace (once or every time).
    case changeBeforeReplace(newContent: Data, everyTime: Bool)
    /// Stop the program after this many whole file writes (for target-then-source tests).
    case stopAfterWrites(Int)
    /// Another program writes `file` just before write attempt number `attempt` (1-based) replaces it:
    /// an outside edit between the two writes of a move or completion (FD18).
    case changeFileBeforeAttempt(attempt: Int, file: URL, newContent: Data)
}

public enum FileWriteError: Error, Equatable {
    case diskFull, renameFailed, crashed, changedUnderneath, permission
}

/// Atomic writes: a temporary file in the same folder, then a rename (NAT-06).
public final class FileWriter: @unchecked Sendable {
    private let lock = NSLock()
    private var fault: WriteFault
    private var writes = 0
    private var changeInjected = false
    private var injections = 0
    private var attempts = 0

    public init(fault: WriteFault = .none) { self.fault = fault }

    public static func temporaryURL(for url: URL) -> URL {
        let stem = url.deletingPathExtension().lastPathComponent
        let name = url.pathExtension == "md" ? ".\(stem).quadrant-tmp" : ".\(url.lastPathComponent).quadrant-tmp"
        return url.deletingLastPathComponent().appendingPathComponent(name)
    }

    /// Writes `data` to `url` atomically. `expectedHash` is the content hash the caller merged on;
    /// when the file changed since, nothing is replaced and `changedUnderneath` is thrown.
    public func write(_ data: Data, to url: URL, expectedHash: String? = nil, mode: Int = 0o644) throws(FileWriteError) {
        let currentFault = lock.withLock { fault }
        if case .stopAfterWrites(let n) = currentFault, lock.withLock({ writes }) >= n { throw .crashed }
        let tmp = FileWriter.temporaryURL(for: url)
        if currentFault == .diskFull { throw .diskFull }
        do {
            try data.write(to: tmp, options: [])
            _ = chmod(tmp.path, mode_t(mode))
        } catch {
            try? FileManager.default.removeItem(at: tmp)
            let code = (error as NSError).code
            throw code == NSFileWriteNoPermissionError || code == NSFileWriteVolumeReadOnlyError ? .permission : .diskFull
        }
        if currentFault == .crashBeforeReplace { throw .crashed }
        let attempt = lock.withLock { () -> Int in attempts += 1; return attempts }
        if case .changeFileBeforeAttempt(let n, let file, let content) = currentFault, n == attempt, file.standardizedFileURL == url.standardizedFileURL {
            try? content.write(to: url)
        }
        if case .changeBeforeReplace(let content, let everyTime) = currentFault {
            let count = lock.withLock { () -> Int? in
                if everyTime || !changeInjected { changeInjected = true; injections += 1; return injections }
                return nil
            }
            // every injection is a new change: a comment line with its number after the content
            if let count { try? (everyTime ? content + Data("<!-- change \(count) -->\n".utf8) : content).write(to: url) }
        }
        if let expectedHash {
            let now = (try? Data(contentsOf: url)).map(TaskHash.of(data:)) ?? ""
            if now != expectedHash {
                try? FileManager.default.removeItem(at: tmp)
                throw .changedUnderneath
            }
        }
        if currentFault == .renameFails {
            try? FileManager.default.removeItem(at: tmp)
            throw .renameFailed
        }
        if rename(tmp.path, url.path) != 0 {
            try? FileManager.default.removeItem(at: tmp)
            throw .renameFailed
        }
        lock.withLock { writes += 1 }
    }
}

/// An exclusive `flock` on a lock file, waited for at most a given time.
public final class FileLock: @unchecked Sendable {
    private var fd: Int32 = -1
    public let url: URL

    public init(url: URL) { self.url = url }

    /// Takes the lock; false when it is not free within `wait` seconds.
    public func acquire(wait: Double) -> Bool {
        if fd >= 0 { return true }
        let handle = open(url.path, O_RDWR | O_CREAT, 0o600)
        guard handle >= 0 else { return false }
        let deadline = Date().addingTimeInterval(max(0, wait))
        while true {
            if flock(handle, LOCK_EX | LOCK_NB) == 0 {
                fd = handle
                return true
            }
            if Date() >= deadline {
                close(handle)
                return false
            }
            usleep(20_000)
        }
    }

    public func release() {
        guard fd >= 0 else { return }
        flock(fd, LOCK_UN)
        close(fd)
        fd = -1
    }

    public var isHeld: Bool { fd >= 0 }

    deinit { release() }
}
