import Foundation

/// `settings.json` (I4, 6.12). Unknown keys are kept on write (NAT-16); each setting is read
/// with its documented key first and a few spellings after it; a value outside its range
/// counts as the default (STD-03).
public struct Settings: @unchecked Sendable {
    public var raw: [String: Any]

    public init(raw: [String: Any] = [:]) { self.raw = raw }

    public var schema: Int { JSONRead.int(raw, "schema") ?? 1 }

    // MARK: backend

    public var backend: BackendKind? {
        JSONRead.string(raw, "backend").flatMap { BackendKind(rawValue: $0) }
    }

    public var folder: String? { JSONRead.string(raw, "folder", "backendFolder", "path") }

    /// The hidden boards of a backend (AD-17): `hiddenBoards` is an object per backend; a plain
    /// list counts for the active backend.
    public func hiddenBoards(for kind: BackendKind) -> [String] {
        if let perBackend = raw["hiddenBoards"] as? [String: Any] {
            return perBackend[kind.rawValue] as? [String] ?? []
        }
        if let list = raw["hiddenBoards"] as? [String], kind == backend { return list }
        return []
    }

    public mutating func setHidden(_ ids: [String], for kind: BackendKind) {
        var perBackend: [String: Any] = [:]
        if let existing = raw["hiddenBoards"] as? [String: Any] {
            perBackend = existing
        } else if let list = raw["hiddenBoards"] as? [String], let active = backend {
            perBackend[active.rawValue] = list
        }
        perBackend[kind.rawValue] = ids
        raw["hiddenBoards"] = perBackend
    }

    // MARK: quadrants (1 to 6, label 1 to 30, at least one on home)

    public var quadrants: [Quadrant] {
        guard let list = raw["quadrants"] as? [[String: Any]], (1...6).contains(list.count) else { return Quadrant.defaults }
        var result: [Quadrant] = []
        for item in list {
            guard var key = JSONRead.string(item, "key"), let label = JSONRead.string(item, "label"),
                  (1...30).contains(label.count) else { return Quadrant.defaults }
            if !key.hasPrefix("#") { key = "#" + key }
            result.append(Quadrant(key: key, label: label, onHome: JSONRead.bool(item, "onHome", "home") ?? false))
        }
        guard result.contains(where: \.onHome) else { return Quadrant.defaults }
        return result
    }

    // MARK: commands

    /// Operator patch (Barry, 23 Dec 2026): the folder Claude Code starts in for "Send to Claude". Default: the
    /// folder of the current backend (the knowledge base, or the boards folder), else the home folder.
    public var handoffFolder: String? { JSONRead.string(raw, "handoffFolder") }
    public var handoffStart: String { handoffFolder ?? folder ?? NSHomeDirectory() }

    /// CR-18: the file with what waits on the user; none means no card.
    public var waitingFile: String? { JSONRead.string(raw, "waitingFile").flatMap { $0.hasPrefix("/") ? $0 : nil } }

    public var stintCommand: String {
        JSONRead.string(raw, "stintCommand") ?? (NSHomeDirectory() + "/.local/bin/stint")
    }

    public var kbWriteCommand: String? { JSONRead.string(raw, "kbWriteCommand") }

    // MARK: numbers

    func number(_ keys: [String], default value: Double, range: ClosedRange<Double>) -> Double {
        for key in keys {
            if let n = raw[key] as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID() {
                let v = n.doubleValue
                return range.contains(v) ? v : value
            }
        }
        return value
    }

    public var restoreWindowHours: Int {
        Int(number(["restoreWindowHours", "restoreWindow"], default: 24, range: 1...168))
    }

    public var defaultBlockMinutes: Int {
        Int(number(["defaultBlockMinutes", "defaultBlock"], default: 30, range: 5...480))
    }

    public var shortTaskThresholdMinutes: Int {
        Int(number(["shortTaskThresholdMinutes", "shortTaskThreshold"], default: 20, range: 5...120))
    }

    public var breakMinutes: Int {
        let b = Int(number(["breakLengthMinutes", "breakLength", "breakMinutes"], default: 5, range: 1...30))
        return b < shortTaskThresholdMinutes ? b : 5
    }

    public var minimumItemMinutes: Int {
        Int(number(["minimumDayItemMinutes", "minimumDayItemLength", "minDayItemMinutes", "minimumItemMinutes"], default: 15, range: 15...60))
    }

    public var kbWriteTimeoutSeconds: Double {
        number(["kbWriteTimeoutSeconds", "kbWriteTimeout", "kbWriteCommandTimeoutSeconds", "kbCommandTimeoutSeconds"], default: 10, range: 1...60)
    }

    public var focusCallTimeoutSeconds: Double {
        number(["focusCallTimeoutSeconds", "focusTimeoutSeconds", "focusCallTimeout"], default: 15, range: 1...60)
    }

    public var boardLockWaitSeconds: Double {
        number(["boardLockWaitSeconds", "boardLockWait"], default: 2, range: 0.5...10)
    }

    public var stateLockWaitSeconds: Double {
        number(["stateLockWaitSeconds", "stateLockWait"], default: 2, range: 0.5...10)
    }

    public var pollIntervalSeconds: Int { Int(number(["pollInterval", "pollIntervalSeconds"], default: 60, range: 15...3600)) }

    public var calendarInclusion: Bool {
        JSONRead.bool(raw, "calendarInclusion", "calendarEnabled", "includeCalendar") ?? true
    }

    /// Answers about files named like copies (`<stem> <n>.md`): "copy" or "board" per file name.
    public func copyAnswer(for fileName: String) -> String? {
        let answers = raw["copyAnswers"] as? [String: Any] ?? [:]
        return answers[fileName] as? String ?? answers[(fileName as NSString).deletingPathExtension] as? String
    }

    public static func defaultsRaw() -> [String: Any] {
        ["schema": 1]
    }
}

/// Adding a quadrant through the core settings (AD-40, US-41 AC6 to AC10).
public enum QuadrantRules {
    public enum Refusal: Error, Equatable { case quadrants, home, label }

    /// `#` plus the label in lower case, spaces as hyphens, letters, digits and hyphens only;
    /// `-2`, `-3` when taken.
    public static func key(forLabel label: String, taken: [String]) -> String {
        var base = ""
        for ch in label.lowercased() {
            if ch == " " { base.append("-") } else if ch.isASCII && (ch.isLetter || ch.isNumber || ch == "-") { base.append(ch) }
        }
        while base.contains("--") { base = base.replacingOccurrences(of: "--", with: "-") }
        base = base.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        if base.isEmpty { base = "quadrant" }
        var key = "#" + base
        var n = 2
        while taken.contains(key) { key = "#\(base)-\(n)"; n += 1 }
        return key
    }

    public static func adding(label: String, onHome: Bool, to quadrants: [Quadrant]) throws(Refusal) -> [Quadrant] {
        guard quadrants.count < 6 else { throw .quadrants }
        guard (1...30).contains(label.count) else { throw .label }
        let key = self.key(forLabel: label, taken: quadrants.map(\.key))
        return quadrants + [Quadrant(key: key, label: label, onHome: onHome)]
    }

    public static func setting(home: Bool, for key: String, in quadrants: [Quadrant]) throws(Refusal) -> [Quadrant] {
        var result = quadrants
        guard let index = result.firstIndex(where: { $0.key == key }) else { return result }
        result[index].onHome = home
        guard result.contains(where: \.onHome) else { throw .home }
        return result
    }

    public static func raw(_ quadrants: [Quadrant]) -> [[String: Any]] {
        quadrants.map { ["key": $0.key, "label": $0.label, "onHome": $0.onHome] }
    }
}
