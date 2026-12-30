import Foundation

/// The field limits of Q2 and AD-19, checked before any write (FD1 step 6: the title first).
public enum TaskValidation {
    public static let titleMax = 200
    public static let descriptionMax = 4000
    public static let noteMax = 1000
    public static let notesMax = 50
    public static let linkMax = 2048
    public static let linksMax = 20
    public static let subtaskMax = 200
    public static let subtasksMax = 50
    public static let blockMaxBytes = 16 * 1024

    public static func title(_ title: String) throws(StoreError) {
        if title.trimmingCharacters(in: .whitespaces).isEmpty { throw .invalid(field: "title", message: "The title is empty.") }
        if title.contains(where: { $0.isNewline }) { throw .invalid(field: "title", message: "The title holds a line break; a title is one line.") }
        if title.unicodeScalars.contains(where: { $0.properties.generalCategory == .control }) {
            throw .invalid(field: "title", message: "The title holds a control character.")
        }
        if title.count > titleMax { throw .invalid(field: "title", message: "The title is too long: at most 200 characters.") }
    }

    public static func isLink(_ text: String) -> Bool {
        guard text.count <= linkMax, !text.contains(where: { $0.isWhitespace }),
              let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https", let host = url.host, !host.isEmpty else { return false }
        return true
    }

    /// Checks a whole task as it would be stored.
    public static func task(_ task: TaskItem, quadrants: [Quadrant]) throws(StoreError) {
        try title(task.title)
        let description = task.description.joined(separator: "\n")
        if description.count > descriptionMax {
            throw .invalid(field: "description", message: "The description is too long: at most 4000 characters.")
        }
        if let d = task.durationMinutes, !(1...1440).contains(d) {
            throw .invalid(field: "duration", message: "The duration must be from 1 to 1,440 minutes.")
        }
        if let key = task.quadrantKey, !quadrants.contains(where: { $0.key == key }) {
            throw .invalid(field: "quadrant", message: "The quadrant \(key) is not configured. Configured: \(quadrants.map(\.key).joined(separator: ", ")).")
        }
        if task.notes.count > notesMax { throw .invalid(field: "notes", message: "Too many notes: at most 50.") }
        for n in task.notes where n.count > noteMax || n.contains(where: { $0.isNewline }) {
            throw .invalid(field: "notes", message: "The note is too long: at most 1000 characters.")
        }
        if task.links.count > linksMax { throw .invalid(field: "links", message: "Too many links: at most 20.") }
        for l in task.links where !isLink(l) {
            throw .invalid(field: "links", message: "The link \(l) is not an http or https address of at most 2,048 characters.")
        }
        if task.subtasks.count > subtasksMax { throw .invalid(field: "subtasks", message: "Too many subtasks: at most 50.") }
        for s in task.subtasks where s.text.count > subtaskMax || s.text.isEmpty || s.text.contains(where: { $0.isNewline }) {
            throw .invalid(field: "subtasks", message: "The subtask is too long: at most 200 characters.")
        }
        // a task block at most 16 KB as written (AD-19)
        var probe = task
        if probe.id == nil { probe.id = "0000000000" }
        let bytes = BlockWriter.newBlock(probe, zone: .gmt).reduce(0) { $0 + $1.utf8.count + 1 }
        if bytes > blockMaxBytes {
            throw .invalid(field: "task", message: "The task is too large: a task block is at most 16 KB, this one is \(bytes) bytes.")
        }
    }

    /// A quadrant typed by the user: with or without `#`, lower case.
    public static func quadrantKey(_ text: String) -> String {
        let t = text.lowercased()
        return t.hasPrefix("#") ? t : "#" + t
    }
}

/// Values typed on the command line (C-grammar of COMMANDS.md).
public enum InputGrammar {
    /// `YYYY-MM-DD`, `today` or `tomorrow`.
    public static func date(_ text: String, today: LocalDate) -> LocalDate? {
        switch text.lowercased() {
        case "today": return today
        case "tomorrow": return today.adding(days: 1)
        default: return LocalDate(text)
        }
    }

    /// Minutes, or `25m`, `1h`, `1h30m`.
    public static func duration(_ text: String) -> Int? {
        if let n = Int(text), n >= 0 { return n }
        var rest = Substring(text.lowercased())
        var total = 0
        var any = false
        if let h = rest.firstIndex(of: "h") {
            guard let n = Int(rest[..<h]), n >= 0 else { return nil }
            total += n * 60
            rest = rest[rest.index(after: h)...]
            any = true
        }
        if rest.hasSuffix("m") {
            guard let n = Int(rest.dropLast()), n >= 0 else { return nil }
            total += n
            rest = ""
            any = true
        }
        return any && rest.isEmpty ? total : nil
    }

    /// `HH:MM` from 00:00 to 23:59.
    public static func time(_ text: String) -> Int? {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2, parts[0].count == 2, parts[1].count == 2,
              let h = Int(parts[0]), let m = Int(parts[1]), (0...23).contains(h), (0...59).contains(m) else { return nil }
        return h * 60 + m
    }
}
