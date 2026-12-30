import Foundation

/// Applies I5 write requests to board files: one lock per board, a re-read, the hash compare of
/// W1 ("apply, then compare"), an atomic write that checks the file did not change since the
/// read (at most 3 redone merges), target before source for move and complete, board before done
/// file for restore. Used in-process by the folder backend and by the KB write stand-in.
public final class BoardEngine: @unchecked Sendable {
    public let boards: [Board]
    public let zone: TimeZone
    public let now: () -> Date
    public let writer: FileWriter
    public let lockWait: Double
    public let lockFolder: URL

    public init(boards: [Board], zone: TimeZone, now: @escaping @Sendable () -> Date, writer: FileWriter = FileWriter(), lockWait: Double = 2,
                lockFolder: URL = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-locks", isDirectory: true)) {
        self.boards = boards
        self.zone = zone
        self.now = now
        self.writer = writer
        self.lockWait = lockWait
        self.lockFolder = lockFolder
    }

    func board(_ id: String) throws(StoreError) -> Board {
        guard let b = boards.first(where: { $0.id == id }) else { throw .boardNotFound(board: id) }
        return b
    }

    /// The board lock, shared by every program that uses this engine (released when its holder dies).
    func lock(_ board: Board) throws(StoreError) -> FileLock {
        try? FileManager.default.createDirectory(at: lockFolder, withIntermediateDirectories: true)
        let name = TaskHash.of(lines: [board.file.standardizedFileURL.path]).prefix(24)
        let lock = FileLock(url: lockFolder.appendingPathComponent("\(name).lock"))
        guard lock.acquire(wait: lockWait) else { throw .busy(board: board.title) }
        return lock
    }

    struct Loaded {
        var text: BoardText
        var parsed: ParsedBoard
        var hash: String?
        var exists: Bool
    }

    func load(_ url: URL, board: Board, mustExist: Bool) throws(StoreError) -> Loaded {
        guard let data = try? Data(contentsOf: url) else {
            // a file that exists but cannot be opened is unreadable, never "missing": it is never replaced (FD16)
            var st = stat()
            if mustExist || lstat(url.path, &st) == 0 { throw .unreadable(board: url == board.file ? board.title : url.lastPathComponent) }
            let empty = BoardText(lines: [])
            return Loaded(text: empty, parsed: ParsedBoard(text: empty), hash: nil, exists: false)
        }
        if data.count > Limits.boardFileBytes && url == board.file { throw .unreadable(board: board.title) }
        guard case .success(let text) = BoardText.decode(data) else { throw .unreadable(board: board.title) }
        if let v = text.formatVersion, v > 1 { throw .newerVersion(file: url.lastPathComponent) }
        return Loaded(text: text, parsed: ParsedBoard(text: text), hash: TaskHash.of(data: data), exists: true)
    }

    func save(_ text: BoardText, to url: URL, expectedHash: String?) throws(StoreError) -> Bool {
        do {
            try writer.write(text.encoded(), to: url, expectedHash: expectedHash)
            return true
        } catch .changedUnderneath {
            return false
        } catch {
            throw .writeFailed(errorClass: error == .diskFull ? "diskFull" : (error == .crashed ? "crashed" : "renameFailed"))
        }
    }

    /// Retries a merge when the file changed between the read and the replace: 4 merges in all.
    func withMerges(_ body: () throws(StoreError) -> WriteResult?) throws(StoreError) -> WriteResult {
        for _ in 0..<4 {
            if let result = try body() { return result }
        }
        throw .writeFailed(errorClass: "changedUnderneath")
    }

    public func perform(_ request: WriteRequest) throws(StoreError) -> WriteResult {
        if request.op == .addBoard { return try addBoard(request) }
        let board = try board(request.board)
        let held = try lock(board)
        defer { held.release() }
        switch request.op {
        case .add: return try add(request, board: board)
        case .update, .setState: return try update(request, board: board)
        case .complete: return try complete(request, board: board)
        case .restore: return try restore(request, board: board)
        case .move:
            let target = try self.board(request.toBoard ?? "")
            if target.id == board.id { return try update(request, board: board) }
            let targetLock = try lock(target)
            defer { targetLock.release() }
            return try move(request, from: board, to: target)
        case .assignIds: return try assignIds(request, board: board)
        case .deleteBoard:
            try BoardAdmin.archiveFiles(board, reader: BoardReader(zone: zone), day: TimeMath.localDate(now(), in: zone))
            return WriteResult(task: nil, boardId: board.id)
        case .addBoard: return try addBoard(request)
        }
    }

    /// The new file of a folder; the caller planned it (`BoardAdmin.planned`) as the last of `boards`.
    func addBoard(_ request: WriteRequest) throws(StoreError) -> WriteResult {
        let board = try board(request.board)
        try BoardAdmin.addFile(board)
        return WriteResult(task: nil, boardId: board.id)
    }

    // MARK: fields

    public static func apply(_ fields: [String: Any], to taskIn: TaskItem) -> TaskItem {
        var task = taskIn
        if let t = fields["title"] as? String { task.title = t }
        if let d = fields["description"] as? [String] { task.description = d }
        if fields.keys.contains("due") { task.due = (fields["due"] as? String).flatMap { LocalDate($0) } }
        if fields.keys.contains("durationMinutes") { task.durationMinutes = (fields["durationMinutes"] as? NSNumber)?.intValue }
        if fields.keys.contains("quadrant") { task.quadrantKey = fields["quadrant"] as? String }
        if let s = fields["state"] as? String, let state = TaskState(input: s) { task.state = state }
        if fields.keys.contains("completedAt") {
            task.completedAt = (fields["completedAt"] as? String).flatMap { TimeMath.parseISO($0) }.map { CompletedAt(date: $0.date, offset: $0.offset) }
        }
        if fields.keys.contains("added") { task.added = (fields["added"] as? String).flatMap { LocalDate($0) } }
        if let n = fields["notes"] as? [String] { task.notes = n }
        if let l = fields["links"] as? [String] { task.links = l }
        if let s = fields["subtasks"] as? [[String: Any]] {
            task.subtasks = s.map { Subtask(text: $0["text"] as? String ?? "", done: ($0["done"] as? Bool) ?? false) }
        }
        if let id = fields["id"] as? String, TaskID.isValid(id) { task.id = id }
        if task.state != .done { task.completedAt = nil }
        return task
    }

    func stored(_ lines: [String], board: Board) -> TaskItem {
        let parsed = ParsedBoard(text: BoardText(lines: lines.map { RawLine(text: $0, ending: "\n") }))
        guard let block = parsed.blocks.first else { return TaskItem(title: "", boardId: board.id) }
        return parsed.task(block, boardId: board.id, zone: zone)
    }

    func find(_ id: String, in loaded: Loaded) -> TaskBlock? {
        loaded.parsed.blocks.first { $0.line.id == id }
    }

    // MARK: operations

    func add(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        guard let id = request.id, TaskID.isValid(id) else { throw .invalid(field: "id", message: "id") }
        return try withMerges { () throws(StoreError) -> WriteResult? in
            var loaded = try load(board.file, board: board, mustExist: true)
            if let block = find(id, in: loaded) {
                return WriteResult(task: loaded.parsed.task(block, boardId: board.id, zone: zone), unchanged: true)
            }
            let done = try load(board.doneFile, board: board, mustExist: false)
            if let block = find(id, in: done) {
                var t = done.parsed.task(block, boardId: board.id, zone: zone)
                t.inDoneFile = true
                return WriteResult(task: t, unchanged: true)
            }
            var task = BoardEngine.apply(request.fields, to: TaskItem(id: id, title: "", boardId: board.id))
            task.id = id
            let lines = BlockWriter.newBlock(task, zone: zone)
            loaded.text.append(lines)
            guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else { return nil }
            return WriteResult(task: stored(lines, board: board))
        }
    }

    func update(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        guard let id = request.id else { throw .notFound(id: "") }
        return try withMerges { () throws(StoreError) -> WriteResult? in
            var loaded = try load(board.file, board: board, mustExist: true)
            var url = board.file
            var block = find(id, in: loaded)
            if block == nil {
                let done = try load(board.doneFile, board: board, mustExist: false)
                if let b = find(id, in: done) { loaded = done; url = board.doneFile; block = b }
            }
            guard let block else { throw .notFound(id: id) }
            let current = loaded.parsed.task(block, boardId: board.id, zone: zone)
            let wanted = BoardEngine.apply(request.fields, to: current)
            let lines = BlockWriter.update(block, current: current, wanted: wanted, zone: zone)
            let currentLines = loaded.text.lines[block.lineIndex..<(block.lineIndex + block.lineCount)].map(\.text)
            if lines == currentLines || wanted.sameContent(as: current) && request.expect != nil && request.expect != current.hash {
                return WriteResult(task: current, unchanged: true)
            }
            if let expect = request.expect, expect != current.hash {
                throw .conflict(taskId: id, hash: current.hash, writer: nil)
            }
            loaded.text.replace(block, with: lines)
            guard try save(loaded.text, to: url, expectedHash: loaded.hash) else { return nil }
            return WriteResult(task: stored(lines, board: board))
        }
    }

    func complete(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        guard let id = request.id else { throw .notFound(id: "") }
        return try withMerges { () throws(StoreError) -> WriteResult? in
            var loaded = try load(board.file, board: board, mustExist: true)
            var done = try load(board.doneFile, board: board, mustExist: false)
            let onBoard = find(id, in: loaded)
            if let doneBlock = find(id, in: done) {
                var t = done.parsed.task(doneBlock, boardId: board.id, zone: zone)
                t.inDoneFile = true
                if let onBoard {
                    // interrupted archive: the done file copy wins (AD-06), but an edit made since
                    // the caller read the board copy is not lost (FD13, FD18)
                    let copy = loaded.parsed.task(onBoard, boardId: board.id, zone: zone)
                    if let expect = request.expect, expect != copy.hash, expect != t.hash, copy.state != .done {
                        throw .conflict(taskId: id, hash: copy.hash, writer: nil)
                    }
                    loaded.text.remove(onBoard)
                    guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else { return nil }
                }
                return WriteResult(task: t, unchanged: onBoard == nil)
            }
            guard let block = onBoard else { throw .notFound(id: id) }
            let current = loaded.parsed.task(block, boardId: board.id, zone: zone)
            if let expect = request.expect, expect != current.hash, current.state != .done {
                throw .conflict(taskId: id, hash: current.hash, writer: nil)
            }
            var wanted = BoardEngine.apply(request.fields, to: current)
            wanted.state = .done
            if wanted.completedAt == nil {
                wanted.completedAt = current.completedAt ?? CompletedAt(date: now(), offset: zone.secondsFromGMT(for: now()))
            }
            let lines = BlockWriter.update(block, current: current, wanted: wanted, zone: zone)
            // target (done file) first, then the source (FOC-R75)
            var add: [String] = []
            if let heading = block.heading, !done.text.lines.contains(where: { $0.text == heading }) { add.append(heading) }
            add += lines
            done.text.append(add)
            guard try save(done.text, to: board.doneFile, expectedHash: done.hash) else { return nil }
            loaded.text.remove(block)
            guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else {
                try settleBetweenWrites(id: id, read: current, source: board.file, sourceBoard: board, target: board.doneFile, targetBoard: board)
                return nil
            }
            var t = stored(lines, board: board)
            t.inDoneFile = true
            return WriteResult(task: t)
        }
    }

    func restore(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        guard let id = request.id else { throw .notFound(id: "") }
        let state = (request.fields["state"] as? String).flatMap { TaskState(input: $0) } ?? .open
        return try withMerges { () throws(StoreError) -> WriteResult? in
            var loaded = try load(board.file, board: board, mustExist: true)
            var done = try load(board.doneFile, board: board, mustExist: false)
            let doneBlock = find(id, in: done)
            if let block = find(id, in: loaded) {
                let current = loaded.parsed.task(block, boardId: board.id, zone: zone)
                if current.state == .done, let expect = request.expect, expect != current.hash {
                    throw .conflict(taskId: id, hash: current.hash, writer: nil) // US-08 AC8
                }
                if current.state != .done {
                    if let doneBlock { // interrupted restore: the board copy wins after a restore
                        done.text.remove(doneBlock)
                        guard try save(done.text, to: board.doneFile, expectedHash: done.hash) else { return nil }
                    }
                    return WriteResult(task: current, unchanged: true)
                }
                var wanted = current
                wanted.state = state == .done ? .open : state
                wanted.completedAt = nil
                let lines = BlockWriter.update(block, current: current, wanted: wanted, zone: zone)
                loaded.text.replace(block, with: lines)
                guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else { return nil }
                return WriteResult(task: stored(lines, board: board))
            }
            guard let block = doneBlock else { throw .notFound(id: id) }
            let current = done.parsed.task(block, boardId: board.id, zone: zone)
            if let expect = request.expect, expect != current.hash {
                throw .conflict(taskId: id, hash: current.hash, writer: nil)
            }
            var wanted = current
            wanted.state = state == .done ? .open : state
            wanted.completedAt = nil
            let lines = BlockWriter.update(block, current: current, wanted: wanted, zone: zone)
            // the board first, then the done file (K20)
            if let heading = block.heading, let end = loaded.text.endOfSection(heading: heading) {
                loaded.text.insert(lines, at: end)
            } else {
                loaded.text.append(lines)
            }
            guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else { return nil }
            done.text.remove(block)
            guard try save(done.text, to: board.doneFile, expectedHash: done.hash) else { return nil }
            return WriteResult(task: stored(lines, board: board))
        }
    }

    func move(_ request: WriteRequest, from source: Board, to target: Board) throws(StoreError) -> WriteResult {
        guard let id = request.id else { throw .notFound(id: "") }
        return try withMerges { () throws(StoreError) -> WriteResult? in
            var src = try load(source.file, board: source, mustExist: true)
            var dst = try load(target.file, board: target, mustExist: true)
            let srcBlock = find(id, in: src)
            if let existing = find(id, in: dst) {
                // already moved (a retry, W1, or an interrupted move): drop the source copy
                if let srcBlock {
                    src.text.remove(srcBlock)
                    guard try save(src.text, to: source.file, expectedHash: src.hash) else { return nil }
                }
                return WriteResult(task: dst.parsed.task(existing, boardId: target.id, zone: zone), unchanged: srcBlock == nil)
            }
            guard let block = srcBlock else { throw .notFound(id: id) }
            let current = src.parsed.task(block, boardId: source.id, zone: zone)
            if let expect = request.expect, expect != current.hash {
                throw .conflict(taskId: id, hash: current.hash, writer: nil)
            }
            let wanted = BoardEngine.apply(request.fields, to: current)
            let lines = BlockWriter.update(block, current: current, wanted: wanted, zone: zone)
            dst.text.append(lines)
            guard try save(dst.text, to: target.file, expectedHash: dst.hash) else { return nil }
            src.text.remove(block)
            guard try save(src.text, to: source.file, expectedHash: src.hash) else {
                try settleBetweenWrites(id: id, read: current, source: source.file, sourceBoard: source, target: target.file, targetBoard: target)
                return nil
            }
            return WriteResult(task: stored(lines, board: target))
        }
    }

    /// The source changed after the target was written (FD18, FOC-R75). When the task itself is
    /// unchanged, the next merge round finishes the move. When the task was edited or removed, the
    /// copy just written to the target is taken out again and the write is a conflict: nothing is lost,
    /// and the user runs the command again.
    func settleBetweenWrites(id: String, read: TaskItem, source: URL, sourceBoard: Board, target: URL, targetBoard: Board) throws(StoreError) {
        let src = try load(source, board: sourceBoard, mustExist: true)
        let now = find(id, in: src).map { src.parsed.task($0, boardId: sourceBoard.id, zone: zone) }
        if let now, now.hash == read.hash { return }
        for _ in 0..<4 {
            var dst = try load(target, board: targetBoard, mustExist: target == targetBoard.file)
            guard let copy = find(id, in: dst) else { break }
            dst.text.remove(copy)
            if try save(dst.text, to: target, expectedHash: dst.hash) { break }
        }
        throw .conflict(taskId: id, hash: now?.hash ?? "", writer: nil)
    }

    func assignIds(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult {
        try withMerges { () throws(StoreError) -> WriteResult? in
            var loaded = try load(board.file, board: board, mustExist: true)
            var ids: [String] = []
            for block in loaded.parsed.blocks.reversed() where block.line.id == nil {
                let id = TaskID.make()
                ids.append(id)
                // the id mark is added to the line as it stands; nothing else changes
                var raw = loaded.text.lines[block.lineIndex].text
                while raw.hasSuffix(" ") { raw.removeLast() }
                let replacement = [raw + " <!-- id:\(id) -->"] + block.children.map(\.raw)
                loaded.text.replace(block, with: replacement)
            }
            if ids.isEmpty { return WriteResult(task: nil, unchanged: true) }
            guard try save(loaded.text, to: board.file, expectedHash: loaded.hash) else { return nil }
            return WriteResult(task: nil, ids: ids.reversed())
        }
    }
}

