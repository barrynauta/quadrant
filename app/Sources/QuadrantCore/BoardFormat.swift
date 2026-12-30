import Foundation

/// One raw line of a board file with its own line end (kept byte for byte, I3).
public struct RawLine: Equatable, Sendable {
    public var text: String
    public var ending: String // "\n", "\r\n" or "" (last line without newline)
    public init(text: String, ending: String) {
        self.text = text
        self.ending = ending
    }
}

public enum BoardDecodeFailure: Error, Equatable {
    case byteOrderMark, invalidUTF8
}

/// A board or done file split into lines.
public struct BoardText: Equatable, Sendable {
    public var lines: [RawLine]

    public init(lines: [RawLine]) { self.lines = lines }

    public static func decode(_ data: Data) -> Result<BoardText, BoardDecodeFailure> {
        if data.starts(with: [0xEF, 0xBB, 0xBF]) || data.starts(with: [0xFE, 0xFF]) || data.starts(with: [0xFF, 0xFE]) {
            return .failure(.byteOrderMark)
        }
        guard let text = String(validating: data, as: UTF8.self) else { return .failure(.invalidUTF8) }
        return .success(BoardText(parsing: text))
    }

    public init(parsing text: String) {
        // Split on bytes: Swift treats CRLF as one Character.
        var lines: [RawLine] = []
        var pieces = text.utf8.split(separator: 0x0A, omittingEmptySubsequences: false)
        let endsWithNewline = pieces.last?.isEmpty == true
        if endsWithNewline { pieces.removeLast() }
        lines.reserveCapacity(pieces.count)
        for (n, piece) in pieces.enumerated() {
            let isLast = n == pieces.count - 1
            if piece.last == 0x0D && !(isLast && !endsWithNewline) {
                lines.append(RawLine(text: String(decoding: piece.dropLast(), as: UTF8.self), ending: "\r\n"))
            } else {
                lines.append(RawLine(text: String(decoding: piece, as: UTF8.self), ending: isLast && !endsWithNewline ? "" : "\n"))
            }
        }
        self.lines = lines
    }

    public func encoded() -> Data {
        var out = ""
        out.reserveCapacity(lines.reduce(0) { $0 + $1.text.utf8.count + 2 })
        for line in lines { out += line.text; out += line.ending }
        return Data(out.utf8)
    }

    /// The line end the file uses (CRLF when its first ended line does).
    public var preferredEnding: String {
        lines.first(where: { !$0.ending.isEmpty })?.ending ?? "\n"
    }

    /// The format version of the optional first line `<!-- quadrant-board-format: N -->`.
    public var formatVersion: Int? {
        guard let first = lines.first?.text.trimmingCharacters(in: .whitespaces),
              first.hasPrefix("<!-- quadrant-board-format:"), first.hasSuffix("-->") else { return nil }
        let inner = first.dropFirst("<!-- quadrant-board-format:".count).dropLast(3).trimmingCharacters(in: .whitespaces)
        return Int(inner)
    }
}

// MARK: - Task line

/// A field or unknown token of a task line, in the order written.
public enum LineToken: Equatable, Sendable {
    case key(String)
    case due(LocalDate)
    case dur(Int)
    case added(LocalDate, via: String?)
    case doneISO(CompletedAt)
    case doneV0(LocalDate)
    case extra(String)

    var rank: Int? {
        switch self {
        case .key: return 0
        case .due: return 1
        case .dur: return 2
        case .added: return 3
        case .doneISO, .doneV0: return 4
        case .extra: return nil
        }
    }

    /// Written as version 1 (I3); `via` of version 0 is kept as its own token.
    func text(zone: TimeZone) -> String {
        switch self {
        case .key(let k): return k
        case .due(let d): return "(due \(d))"
        case .dur(let m): return "(dur \(m)m)"
        case .added(let d, let via): return via.map { "(added \(d)) (via \($0))" } ?? "(added \(d))"
        case .doneISO(let c): return "(done \(c.isoMinutes))"
        case .doneV0(let d):
            let at = TimeMath.startOfDay(d, in: zone)
            return "(done \(TimeMath.isoMinutes(at, in: zone)))"
        case .extra(let e): return e
        }
    }
}

public struct TaskLine: Equatable, Sendable {
    public var state: TaskState
    /// The title as stored (escapes kept).
    public var rawTitle: String
    public var tokens: [LineToken]
    public var id: String?

    /// The title as typed: the escape backslash before `#` or `(` removed.
    public var title: String { TaskLine.unescape(rawTitle) }

    public var quadrantKey: String? {
        for token in tokens.reversed() { if case .key(let k) = token { return k } }
        return nil
    }

    public var due: LocalDate? { tokens.lazy.compactMap { if case .due(let d) = $0 { return d } else { return nil } }.last }
    public var dur: Int? { tokens.lazy.compactMap { if case .dur(let d) = $0 { return d } else { return nil } }.last }
    public var added: LocalDate? { tokens.lazy.compactMap { if case .added(let d, _) = $0 { return d } else { return nil } }.last }

    public func completedAt(zone: TimeZone) -> CompletedAt? {
        for token in tokens.reversed() {
            switch token {
            case .doneISO(let c): return c
            case .doneV0(let d):
                let at = TimeMath.startOfDay(d, in: zone)
                return CompletedAt(date: at, offset: zone.secondsFromGMT(for: at))
            default: continue
            }
        }
        return nil
    }

    public var hasDoneToken: Bool {
        tokens.contains { if case .doneISO = $0 { return true }; if case .doneV0 = $0 { return true }; return false }
    }

    public var isVersion0: Bool {
        tokens.contains {
            if case .added(_, let via) = $0, via != nil { return true }
            if case .doneV0 = $0 { return true }
            return false
        }
    }

    static func unescape(_ raw: String) -> String {
        guard raw.contains("\\") else { return raw }
        var words = raw.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        for i in words.indices where words[i].hasPrefix("\\#") || words[i].hasPrefix("\\(") {
            words[i].removeFirst()
        }
        return words.joined(separator: " ")
    }

    /// Escapes the trailing token of a title that would read as a field (I3 Writing).
    public static func escapeTitle(_ title: String) -> String {
        let chars = Array(title)
        guard let start = TaskLine.lastConsumableTokenStart(chars, end: chars.count) else { return title }
        var out = chars
        out.insert("\\", at: start)
        return String(out)
    }

    /// Start index of a trailing token the reader would take as a field or extra token.
    static func lastConsumableTokenStart(_ chars: [Character], end endIn: Int) -> Int? {
        var e = endIn
        while e > 0 && chars[e - 1] == " " { e -= 1 }
        guard e > 0 else { return nil }
        if chars[e - 1] == ")" {
            var p = e - 2
            while p >= 0 {
                if chars[p] == "(" && (p == 0 || chars[p - 1] == " ") { break }
                p -= 1
            }
            return p > 0 ? p : nil
        }
        var s = e
        while s > 0 && chars[s - 1] != " " { s -= 1 }
        guard s > 0, chars[s] == "#", isKey(chars[s..<e]) else { return nil }
        return s
    }

    static func isKey(_ word: ArraySlice<Character>) -> Bool {
        guard word.count >= 2, word.first == "#" else { return false }
        return word.dropFirst().allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }
    }

    /// Parses a task line; nil when the line is not a readable task line.
    public static func parse(_ text: String) -> TaskLine? {
        guard text.hasPrefix("- ["), text.count >= 6 else { return nil }
        let chars = Array(text)
        guard chars[4] == "]", chars[5] == " ", let state = TaskState(symbol: chars[3]) else { return nil }
        var body = Array(chars[6...])
        var id: String?
        // id mark at the end
        if let range = idMarkRange(body) {
            id = String(body[(range.lowerBound + 8)..<(range.lowerBound + 18)])
            body.removeSubrange(range)
            while let last = body.last, last == " " { body.removeLast() }
        }
        // operator patch (CR-02 step 2): the KB block id `^t-YYYYMMDD-xxxx`, a word anywhere on the line
        if id == nil, let (range, blockId) = blockIdRange(body) {
            id = blockId
            body.removeSubrange(range)
            while let last = body.last, last == " " { body.removeLast() }
        }
        var tokens: [LineToken] = []
        var end = body.count
        var seenKey = false
        while true {
            while end > 0 && body[end - 1] == " " { end -= 1 }
            guard let start = lastConsumableTokenStart(body, end: end) else { break }
            let word = String(body[start..<end])
            if word.hasPrefix("#") {
                tokens.insert(seenKey ? .extra(word) : .key(word), at: 0)
                seenKey = true
            } else {
                tokens.insert(classify(word), at: 0)
            }
            end = start
        }
        while end > 0 && body[end - 1] == " " { end -= 1 }
        let rawTitle = String(body[0..<end])
        guard !rawTitle.isEmpty else { return nil }
        // Only the rightmost occurrence of a field counts; earlier ones are kept as extra text.
        var seen = Set<Int>()
        for i in tokens.indices.reversed() {
            guard let rank = tokens[i].rank, rank != 0 else { continue }
            if seen.contains(rank) { tokens[i] = .extra(tokens[i].text(zone: .gmt)) } else { seen.insert(rank) }
        }
        return TaskLine(state: state, rawTitle: rawTitle, tokens: tokens, id: id)
    }

    static func idMarkRange(_ body: [Character]) -> Range<Int>? {
        var e = body.count
        while e > 0 && body[e - 1] == " " { e -= 1 }
        let markLength = 22 // "<!-- id:" + 10 + " -->"
        guard e >= markLength else { return nil }
        let s = e - markLength
        let candidate = String(body[s..<e])
        guard candidate.hasPrefix("<!-- id:"), candidate.hasSuffix(" -->") else { return nil }
        let id = candidate.dropFirst(8).prefix(10)
        guard TaskID.isValid(id), s == 0 || body[s - 1] == " " else { return nil }
        return s..<body.count
    }

    /// The last `^t-` word of the line with the space before it, and the id.
    static func blockIdRange(_ body: [Character]) -> (Range<Int>, String)? {
        var e = body.count
        while e >= 16 {
            let s = e - 16
            if body[s] == "^", (s == 0 || body[s - 1] == " "), (e == body.count || body[e] == " ") {
                let word = String(body[s..<e])
                if TaskID.isBlockId(word) {
                    let from = s > 0 ? s - 1 : s
                    return (from..<e, word)
                }
            }
            e -= 1
        }
        return nil
    }

    static func classify(_ token: String) -> LineToken {
        let inner = token.dropFirst().dropLast()
        let parts = inner.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        guard let head = parts.first else { return .extra(token) }
        switch head {
        case "due" where parts.count == 2:
            if let d = LocalDate(parts[1]) { return .due(d) }
        case "dur" where parts.count == 2:
            let v = parts[1]
            if v.hasSuffix("m"), (1...4).contains(v.count - 1), v.dropLast().allSatisfy(\.isASCIIDigit), let m = Int(v.dropLast()) {
                return .dur(m)
            }
        case "added":
            if parts.count == 2, let d = LocalDate(parts[1]) { return .added(d, via: nil) }
            if parts.count >= 4, parts[2] == "via", let d = LocalDate(parts[1]) {
                return .added(d, via: parts[3...].joined(separator: " "))
            }
        case "done":
            if parts.count == 2, let parsed = TimeMath.parseISO(parts[1]) {
                return .doneISO(CompletedAt(date: parsed.date, offset: parsed.offset))
            }
            if parts.count == 4, let d = parseV0Date(parts[1...3].joined(separator: " ")) { return .doneV0(d) }
            if parts.count == 2, let d = LocalDate(parts[1]) { return .doneV0(d) }
        default: break
        }
        return .extra(token)
    }

    static let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    /// `7 Dec 2026`.
    static func parseV0Date(_ text: String) -> LocalDate? {
        let p = text.split(separator: " ")
        guard p.count == 3, let d = Int(p[0]), let m = months.firstIndex(of: String(p[1].prefix(3))), let y = Int(p[2]) else { return nil }
        return LocalDate(String(format: "%04d-%02d-%02d", y, m + 1, d))
    }

    /// The line as version 1 (I3).
    public func text(zone: TimeZone) -> String {
        var out = "- [\(state.symbol)] \(rawTitle)"
        for token in tokens { out += " " + token.text(zone: zone) }
        if let id { out += TaskID.isBlockId(id) ? " \(id)" : " <!-- id:\(id) -->" }
        return out
    }
}

// MARK: - Child lines

public struct ChildLine: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case description(String)
        case subtask(Subtask)
        case link(String)
        case note(String)
    }

    public var raw: String // the whole line text, indent included
    public var kind: Kind

    var rank: Int {
        switch kind {
        case .description: return 0
        case .subtask: return 1
        case .link: return 2
        case .note: return 3
        }
    }

    public static func parse(_ text: String) -> ChildLine {
        let body = String(text.dropFirst(2))
        if body.hasPrefix("- [ ] ") { return ChildLine(raw: text, kind: .subtask(Subtask(text: String(body.dropFirst(6)), done: false))) }
        if body.hasPrefix("- [x] ") { return ChildLine(raw: text, kind: .subtask(Subtask(text: String(body.dropFirst(6)), done: true))) }
        if body.hasPrefix("link: ") { return ChildLine(raw: text, kind: .link(String(body.dropFirst(6)))) }
        if body.hasPrefix("note: ") { return ChildLine(raw: text, kind: .note(String(body.dropFirst(6)))) }
        var desc = body
        if desc.hasPrefix("\\"), looksLikeAnotherLine(desc) { desc.removeFirst() }
        return ChildLine(raw: text, kind: .description(desc))
    }

    /// A description that would read as a subtask, link or note, or as the escaped form of one. Any
    /// other line keeps its backslashes, so a line reads back as it was typed.
    static func looksLikeAnotherLine(_ text: String) -> Bool {
        let rest = text.drop { $0 == "\\" }
        return rest.hasPrefix("- [") || rest.hasPrefix("link: ") || rest.hasPrefix("note: ")
    }

    public static func make(_ kind: Kind) -> ChildLine {
        switch kind {
        case .description(let d):
            return ChildLine(raw: "  " + (looksLikeAnotherLine(d) ? "\\" : "") + d, kind: kind)
        case .subtask(let s): return ChildLine(raw: "  - [\(s.done ? "x" : " ")] \(s.text)", kind: kind)
        case .link(let l): return ChildLine(raw: "  link: \(l)", kind: kind)
        case .note(let n): return ChildLine(raw: "  note: \(n)", kind: kind)
        }
    }
}

// MARK: - Parsed board

public struct TaskBlock: Equatable, Sendable {
    public var lineIndex: Int // index of the task line in BoardText.lines
    public var line: TaskLine
    public var children: [ChildLine]
    public var heading: String?

    public var lineCount: Int { 1 + children.count }

    public func hash(in text: BoardText) -> String {
        TaskHash.of(lines: text.lines[lineIndex..<(lineIndex + lineCount)].map(\.text))
    }
}

/// A board file read into task blocks; everything else is kept in place.
public struct ParsedBoard: Sendable {
    public var text: BoardText
    public var blocks: [TaskBlock]
    public var unreadableLines: [Int] // 1-based line numbers

    public init(text: BoardText) {
        self.text = text
        var blocks: [TaskBlock] = []
        var unreadable: [Int] = []
        var heading: String?
        var i = 0
        let lines = text.lines
        while i < lines.count {
            let t = lines[i].text
            if t.hasPrefix("- [") {
                if let line = TaskLine.parse(t) {
                    var children: [ChildLine] = []
                    var j = i + 1
                    while j < lines.count, lines[j].text.hasPrefix("  ") {
                        children.append(ChildLine.parse(lines[j].text))
                        j += 1
                    }
                    blocks.append(TaskBlock(lineIndex: i, line: line, children: children, heading: heading))
                    i = j
                    continue
                }
                unreadable.append(i + 1)
            } else if ParsedBoard.isHeading(t) {
                heading = t
            }
            i += 1
        }
        self.blocks = blocks
        self.unreadableLines = unreadable
    }

    static func isHeading(_ t: String) -> Bool {
        guard t.hasPrefix("#") else { return false }
        let hashes = t.prefix { $0 == "#" }
        return hashes.count <= 6 && t.dropFirst(hashes.count).hasPrefix(" ")
    }

    public func task(_ block: TaskBlock, boardId: String, zone: TimeZone) -> TaskItem {
        var description: [String] = []
        var notes: [String] = []
        var links: [String] = []
        var subtasks: [Subtask] = []
        for child in block.children {
            switch child.kind {
            case .description(let d): description.append(d)
            case .note(let n): notes.append(n)
            case .link(let l): links.append(l)
            case .subtask(let s): subtasks.append(s)
            }
        }
        let line = block.line
        // operator patch (CR-02 step 2b): a leading "Mon 4 Jan: " is the due date when there is no (due ...)
        var title = line.title
        var due = line.due
        if let lead = LeadDate.parse(title, today: TimeMath.localDate(Date(), in: zone)) {
            title = lead.rest
            if due == nil { due = lead.date }
        }
        return TaskItem(id: line.id, title: title, description: description, due: due,
                        durationMinutes: line.dur, quadrantKey: line.quadrantKey, state: line.state,
                        added: line.added, completedAt: line.state == .done ? line.completedAt(zone: zone) : nil,
                        notes: notes, links: links, subtasks: subtasks, boardId: boardId,
                        hash: block.hash(in: text))
    }

    public func blockIndex(id: String) -> Int? {
        blocks.firstIndex { $0.line.id == id }
    }
}

// MARK: - Writing a task block

public enum BlockWriter {
    /// The lines of a new task (I3 Writing).
    public static func newBlock(_ task: TaskItem, zone: TimeZone) -> [String] {
        var tokens: [LineToken] = []
        if let k = task.quadrantKey { tokens.append(.key(k)) }
        if let d = task.due { tokens.append(.due(d)) }
        if let m = task.durationMinutes { tokens.append(.dur(m)) }
        if let a = task.added { tokens.append(.added(a, via: nil)) }
        if task.state == .done, let c = task.completedAt { tokens.append(.doneISO(c)) }
        let line = TaskLine(state: task.state, rawTitle: TaskLine.escapeTitle(task.title), tokens: tokens, id: task.id)
        var lines = [line.text(zone: zone)]
        lines += task.description.map { ChildLine.make(.description($0)).raw }
        lines += task.subtasks.map { ChildLine.make(.subtask($0)).raw }
        lines += task.links.map { ChildLine.make(.link($0)).raw }
        lines += task.notes.map { ChildLine.make(.note($0)).raw }
        return lines
    }

    /// Applies the wanted task to a stored block, changing only what differs and keeping unknown
    /// tokens and child lines in place. Version 0 tokens are written as version 1.
    public static func update(_ block: TaskBlock, current: TaskItem, wanted: TaskItem, zone: TimeZone) -> [String] {
        var line = block.line
        line.state = wanted.state
        if wanted.title != current.title { line.rawTitle = TaskLine.escapeTitle(wanted.title) }
        if wanted.id != current.id { line.id = wanted.id }
        line.tokens = updatedTokens(line.tokens, current: current, wanted: wanted)
        var children = block.children
        children = merge(children, rank: 0, current: current.description.map { .description($0) }, wanted: wanted.description.map { .description($0) })
        children = mergeSubtasks(children, current: current.subtasks, wanted: wanted.subtasks)
        children = merge(children, rank: 2, current: current.links.map { .link($0) }, wanted: wanted.links.map { .link($0) })
        children = merge(children, rank: 3, current: current.notes.map { .note($0) }, wanted: wanted.notes.map { .note($0) })
        return [line.text(zone: zone)] + children.map(\.raw)
    }

    static func updatedTokens(_ tokensIn: [LineToken], current: TaskItem, wanted: TaskItem) -> [LineToken] {
        var tokens = tokensIn
        func set(rank: Int, to token: LineToken?, isQuadrant: Bool = false) {
            let index: Int?
            if isQuadrant {
                index = tokens.lastIndex { if case .key = $0 { return true }; return false }
            } else {
                index = tokens.lastIndex { $0.rank == rank }
            }
            if let index {
                if let token { tokens[index] = token } else { tokens.remove(at: index) }
            } else if let token {
                let at = tokens.firstIndex { ($0.rank ?? -1) > rank } ?? tokens.count
                tokens.insert(token, at: at)
            }
        }
        if wanted.quadrantKey != current.quadrantKey { set(rank: 0, to: wanted.quadrantKey.map { .key($0) }, isQuadrant: true) }
        if wanted.due != current.due { set(rank: 1, to: wanted.due.map { .due($0) }) }
        if wanted.durationMinutes != current.durationMinutes { set(rank: 2, to: wanted.durationMinutes.map { .dur($0) }) }
        if wanted.added != current.added { set(rank: 3, to: wanted.added.map { .added($0, via: nil) }) }
        if wanted.state == .done {
            if let c = wanted.completedAt, c.date != current.completedAt?.date || !tokens.contains(where: { $0.rank == 4 }) {
                set(rank: 4, to: .doneISO(c))
            }
        } else {
            tokens.removeAll { $0.rank == 4 }
        }
        // version 0 tokens are written as version 1
        for i in tokens.indices {
            if case .doneV0 = tokens[i], let c = wanted.completedAt { tokens[i] = .doneISO(c) }
        }
        return tokens
    }

    static func merge(_ children: [ChildLine], rank: Int, current: [ChildLine.Kind], wanted: [ChildLine.Kind]) -> [ChildLine] {
        if current == wanted { return children }
        var result = children
        if wanted.count > current.count, Array(wanted.prefix(current.count)) == current {
            let extra = wanted.dropFirst(current.count).map { ChildLine.make($0) }
            let at = (result.lastIndex { $0.rank <= rank }).map { $0 + 1 } ?? 0
            result.insert(contentsOf: extra, at: at)
            return result
        }
        let firstOld = result.firstIndex { $0.rank == rank }
        result.removeAll { $0.rank == rank }
        let at: Int
        if let firstOld {
            at = min(firstOld, result.count)
        } else {
            at = (result.lastIndex { $0.rank <= rank }).map { $0 + 1 } ?? 0
        }
        result.insert(contentsOf: wanted.map { ChildLine.make($0) }, at: at)
        return result
    }

    static func mergeSubtasks(_ children: [ChildLine], current: [Subtask], wanted: [Subtask]) -> [ChildLine] {
        if current == wanted { return children }
        if current.count <= wanted.count, zip(current, wanted).allSatisfy({ $0.text == $1.text }) {
            var result = children
            var n = 0
            for i in result.indices {
                if case .subtask = result[i].kind {
                    if current[n] != wanted[n] { result[i] = ChildLine.make(.subtask(wanted[n])) }
                    n += 1
                }
            }
            if wanted.count > current.count {
                let extra = wanted.dropFirst(current.count).map { ChildLine.make(.subtask($0)) }
                let at = (result.lastIndex { $0.rank <= 1 }).map { $0 + 1 } ?? 0
                result.insert(contentsOf: extra, at: at)
            }
            return result
        }
        return merge(children, rank: 1, current: current.map { .subtask($0) }, wanted: wanted.map { .subtask($0) })
    }
}

// MARK: - Editing the text of a board

extension BoardText {
    /// Replaces the lines of a block, keeping the line ends of the file.
    public mutating func replace(_ block: TaskBlock, with newLines: [String]) {
        let range = block.lineIndex..<(block.lineIndex + block.lineCount)
        let lastEnding = lines[range.upperBound - 1].ending
        let ending = preferredEnding
        var replacement = newLines.map { RawLine(text: $0, ending: ending) }
        if !replacement.isEmpty { replacement[replacement.count - 1].ending = lastEnding.isEmpty ? "" : ending }
        lines.replaceSubrange(range, with: replacement)
    }

    public mutating func remove(_ block: TaskBlock) {
        let range = block.lineIndex..<(block.lineIndex + block.lineCount)
        let removedLastEnding = lines[range.upperBound - 1].ending
        lines.removeSubrange(range)
        if removedLastEnding.isEmpty, !lines.isEmpty, range.lowerBound == lines.count {
            lines[lines.count - 1].ending = ""
        }
    }

    /// Appends lines at the end of the file, keeping a missing final newline missing.
    public mutating func append(_ newLines: [String]) {
        insert(newLines, at: lines.count)
    }

    public mutating func insert(_ newLines: [String], at index: Int) {
        guard !newLines.isEmpty else { return }
        let ending = preferredEnding
        var keepNoFinalNewline = false
        if index == lines.count, let last = lines.last, last.ending.isEmpty {
            lines[lines.count - 1].ending = ending
            keepNoFinalNewline = true
        }
        var added = newLines.map { RawLine(text: $0, ending: ending) }
        if keepNoFinalNewline { added[added.count - 1].ending = "" }
        lines.insert(contentsOf: added, at: index)
    }

    /// The index after the last line of the section that starts with this heading, or nil.
    public func endOfSection(heading: String) -> Int? {
        guard let start = lines.firstIndex(where: { $0.text == heading }) else { return nil }
        let level = heading.prefix { $0 == "#" }.count
        var i = start + 1
        while i < lines.count {
            let t = lines[i].text
            if ParsedBoard.isHeading(t), t.prefix(while: { $0 == "#" }).count <= level { break }
            i += 1
        }
        // step back over trailing blank lines of the section
        while i > start + 1, lines[i - 1].text.trimmingCharacters(in: .whitespaces).isEmpty { i -= 1 }
        return i
    }
}

// MARK: - Leading date (operator patch, CR-02 step 2b)

/// Boards written by kb-write may put a date in front of an item: "Mon 4 Jan: call Dummy" or "Mon 4 Jan 2027: ...",
/// written by kb-write reschedule_todo and the Focus Board. Without a year, the nearest of last year,
/// this year and next year.
public enum LeadDate {
    static let days = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]

    public static func parse(_ title: String, today: LocalDate) -> (date: LocalDate, rest: String)? {
        guard let colon = title.range(of: ": ") else { return nil }
        let head = title[..<colon.lowerBound].split(separator: " ").map(String.init)
        let rest = String(title[colon.upperBound...])
        guard (3...4).contains(head.count), !rest.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        var word = head[0].lowercased()
        if word.hasSuffix(".") { word.removeLast() }
        guard word.count >= 3, word.allSatisfy(\.isLetter), let weekday = days.firstIndex(of: String(word.prefix(3))),
              let d = Int(head[1]), head[1].count <= 2,
              let m = TaskLine.months.firstIndex(of: head[2]) else { return nil }
        let month = m + 1
        if head.count == 4 {
            guard head[3].count == 4, let y = Int(head[3]), d >= 1, d <= LocalDate.daysIn(month: month, year: y) else { return nil }
            return (LocalDate(year: y, month: month, day: d), rest)
        }
        let candidates = [today.year - 1, today.year, today.year + 1]
            .filter { d >= 1 && d <= LocalDate.daysIn(month: month, year: $0) }
            .map { LocalDate(year: $0, month: month, day: d) }
        guard !candidates.isEmpty else { return nil }
        // the nearest date wins (a wrong weekday, "Mon 29 Dec" for a Tuesday, never moves it a year);
        // the weekday only settles a tie
        func distance(_ x: LocalDate) -> Int { abs(x.dayNumber - today.dayNumber) }
        func fits(_ x: LocalDate) -> Bool { ((x.dayNumber % 7) + 11) % 7 == weekday }
        let best = candidates.min { distance($0) != distance($1) ? distance($0) < distance($1) : fits($0) && !fits($1) }!
        return (best, rest)
    }
}
