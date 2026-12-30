import Foundation

public enum ThemeChoice: String, Sendable, CaseIterable { case system, light, dark }
/// Operator patch CR-14 (23 Dec 2026): NASA's Astronomy Picture of the Day, and off (no photo).
public enum PhotoSource: String, Sendable, CaseIterable { case photos, wikimedia, nasa, off }

/// The weather place as it is stored: the name and its coordinates with one decimal (AD-32).
public struct WeatherPlace: Equatable, Sendable {
    public var name: String
    public var latitude: Double
    public var longitude: Double

    public init(name: String, latitude: Double, longitude: Double) {
        self.name = name
        self.latitude = WeatherPlace.rounded(latitude)
        self.longitude = WeatherPlace.rounded(longitude)
    }

    static func rounded(_ v: Double) -> Double { (v * 10).rounded() / 10 }

    public static let brussels = WeatherPlace(name: "Brussels", latitude: 50.9, longitude: 4.4)
}

/// A global key combination: Carbon key code and modifier names.
public struct Hotkey: Equatable, Sendable {
    public var keyCode: Int
    public var modifiers: [String] // of control, option, shift, command, in this order
    public var key: String

    public static let order = ["control", "option", "shift", "command"]
    public static let standard = Hotkey(keyCode: 49, modifiers: ["control", "option", "command"], key: "Space")

    public init(keyCode: Int, modifiers: [String], key: String) {
        self.keyCode = keyCode
        self.modifiers = Hotkey.order.filter(modifiers.contains)
        self.key = key
    }

    /// "Control Option Command Space", as the texts name a hotkey.
    public var label: String { (modifiers.map(\.capitalized) + [key]).joined(separator: " ") }
}

/// The saved frame of the detached window (C57).
public struct WindowFrame: Equatable, Sendable {
    public var x, y, width, height: Double
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// The settings of 6.12 that only the app uses. A value outside its range counts as the default.
extension Settings {
    public var matrixColumns: Int {
        guard let n = JSONRead.int(raw, "matrixColumns"), (1...3).contains(n) else { return 2 }
        return n
    }

    public var theme: ThemeChoice { JSONRead.string(raw, "theme").flatMap { ThemeChoice(rawValue: $0) } ?? .system }

    /// `horizon`: `all`, or 7, 30 or 90 days (also `week`, `month`, `3months`).
    public var horizon: Horizon {
        if let text = JSONRead.string(raw, "horizon"), let h = Horizon(text: text), [nil, 7, 30, 90].contains(h.days) { return h }
        if let days = JSONRead.int(raw, "horizon", "horizonDays"), [7, 30, 90].contains(days) { return Horizon(days: days) }
        return Horizon(days: 30)
    }

    public static func horizonText(_ h: Horizon) -> String {
        switch h.days {
        case 7: return "week"
        case 90: return "3months"
        case nil: return "all"
        default: return "month"
        }
    }

    public var pomodoroFocusMinutes: Int { Int(number(["pomodoroFocusMinutes", "pomodoroFocus"], default: 25, range: 5...120)) }
    public var pomodoroBreakMinutes: Int { Int(number(["pomodoroBreakMinutes", "pomodoroBreak"], default: 5, range: 1...60)) }

    public var snapMinutes: Int {
        guard let n = JSONRead.int(raw, "snapMinutes", "dragSnapMinutes", "snap"), [5, 10, 15, 30].contains(n) else { return 15 }
        return n
    }

    public var photoSource: PhotoSource { JSONRead.string(raw, "photoSource").flatMap { PhotoSource(rawValue: $0) } ?? .photos }
    public var photoAlbum: String? { JSONRead.string(raw, "photoAlbum", "album") }

    /// The ids of the shown calendars; nil means no choice was made yet.
    public var calendars: [String]? { (raw["calendars"] ?? raw["selectedCalendars"]) as? [String] }

    /// The names of the chosen calendars, kept so a calendar that is gone can be named (US-12 AC6).
    public var calendarNames: [String: String] { raw["calendarNames"] as? [String: String] ?? [:] }

    public var weatherPlace: WeatherPlace {
        if let o = raw["weatherPlace"] as? [String: Any], let name = JSONRead.string(o, "name"),
           let lat = JSONRead.double(o, "latitude", "lat"), let lon = JSONRead.double(o, "longitude", "lon") {
            return WeatherPlace(name: name, latitude: lat, longitude: lon)
        }
        return .brussels
    }

    public var hotkey: Hotkey {
        guard let o = raw["captureHotkey"] as? [String: Any], let code = JSONRead.int(o, "keyCode"), let key = JSONRead.string(o, "key"),
              let modifiers = o["modifiers"] as? [String], !modifiers.isEmpty else { return .standard }
        return Hotkey(keyCode: code, modifiers: modifiers, key: key)
    }

    public var captureBoard: String? { JSONRead.string(raw, "captureBoard") }

    public var captureQuadrant: String? {
        guard let key = JSONRead.string(raw, "captureQuadrant") else { return nil }
        let full = TaskValidation.quadrantKey(key)
        return quadrants.contains { $0.key == full } ? full : nil
    }

    public var windowFrame: WindowFrame? {
        guard let o = raw["windowFrame"] as? [String: Any], let x = JSONRead.double(o, "x"), let y = JSONRead.double(o, "y"),
              let w = JSONRead.double(o, "width"), let h = JSONRead.double(o, "height"), w > 0, h > 0 else { return nil }
        return WindowFrame(x: x, y: y, width: w, height: h)
    }

    public var handoffSettleSeconds: Double { number(["handoffSettleSeconds", "handoffSettleDelay"], default: 2, range: 0...10) }
    public var handoffTimeLimitSeconds: Double { number(["handoffTimeLimitSeconds", "handoffTimeLimit"], default: 15, range: 5...60) }
    public var handoffTextLimit: Int { Int(number(["handoffTextLimit"], default: 8000, range: 1000...32000)) }

    /// How long a saved folder that is gone at launch may still appear (US-37 AC8, AC16).
    public var folderWaitSeconds: Double { number(["folderWaitSeconds"], default: 60, range: 1...60) }

    /// The step a first run stopped at; absent once Start was pressed or the settings came from elsewhere.
    public var firstRunOpen: Bool { JSONRead.bool(raw, "firstRunOpen") ?? false }

    /// Where a captured task goes: the default board and quadrant, or the first shown board and
    /// Unsorted when the default board is not shown (US-26 AC5). Nil when no board is shown.
    /// Before a board was chosen the default is the first board of the backend; once that board is
    /// unticked the box says that the task goes elsewhere (FOC-R56).
    public func captureTarget(shown: [Board], all: [Board]) -> (board: Board, quadrant: String?, defaultGone: Bool)? {
        guard let first = shown.first else { return nil }
        guard let wanted = captureBoard ?? all.first?.id else { return (first, captureQuadrant, false) }
        if let board = shown.first(where: { $0.id == wanted }) { return (board, captureQuadrant, false) }
        return (first, nil, true)
    }
}

/// A whole-number setting with its range (US-19 AC11, AC13); the message is worded by the surface.
public struct NumberSetting: Sendable {
    public enum Refusal: Error, Equatable { case range(min: Int, max: Int), breakLength(threshold: Int) }
    public let key: String
    public let range: ClosedRange<Int>

    public static let restoreWindow = NumberSetting(key: "restoreWindowHours", range: 1...168)
    public static let poll = NumberSetting(key: "pollInterval", range: 15...3600)
    public static let defaultBlock = NumberSetting(key: "defaultBlockMinutes", range: 5...480)
    public static let pomodoroFocus = NumberSetting(key: "pomodoroFocusMinutes", range: 5...120)
    public static let pomodoroBreak = NumberSetting(key: "pomodoroBreakMinutes", range: 1...60)
    public static let threshold = NumberSetting(key: "shortTaskThresholdMinutes", range: 5...120)
    public static let breakLength = NumberSetting(key: "breakLengthMinutes", range: 1...30)
    public static let minimumItem = NumberSetting(key: "minimumDayItemMinutes", range: 15...60)

    public func check(_ value: Int, in settings: Settings) throws(Refusal) {
        guard range.contains(value) else { throw .range(min: range.lowerBound, max: range.upperBound) }
        if key == NumberSetting.breakLength.key, value >= settings.shortTaskThresholdMinutes {
            throw .breakLength(threshold: settings.shortTaskThresholdMinutes)
        }
        if key == NumberSetting.threshold.key, value <= settings.breakMinutes { throw .breakLength(threshold: value) }
    }
}
