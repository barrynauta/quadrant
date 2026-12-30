import Foundation
import CryptoKit

// MARK: - Local calendar date

/// A local calendar date (no time, no zone), as `YYYY-MM-DD` (I3 `date`).
public struct LocalDate: Hashable, Comparable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Parses `YYYY-MM-DD` strictly; returns nil for anything else or an impossible date.
    public init?(_ text: some StringProtocol) {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              parts.allSatisfy({ $0.allSatisfy(\.isASCIIDigit) }),
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
              (1...12).contains(m), d >= 1, d <= LocalDate.daysIn(month: m, year: y) else { return nil }
        self.init(year: y, month: m, day: d)
    }

    static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    public static func < (lhs: LocalDate, rhs: LocalDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    /// Days since 1970-01-01 in the proleptic Gregorian calendar (zone free).
    public var dayNumber: Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    public init(dayNumber z0: Int) {
        let z = z0 + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let d = doy - (153 * mp + 2) / 5 + 1
        let m = mp < 10 ? mp + 3 : mp - 9
        self.init(year: yoe + era * 400 + (m <= 2 ? 1 : 0), month: m, day: d)
    }

    public func adding(days: Int) -> LocalDate { LocalDate(dayNumber: dayNumber + days) }
    public func days(until other: LocalDate) -> Int { other.dayNumber - dayNumber }

    /// 1 = Monday ... 7 = Sunday.
    public var isoWeekday: Int {
        let w = (dayNumber + 3) % 7 // 1970-01-01 was a Thursday (index 3 from Monday)
        return (w < 0 ? w + 7 : w) + 1
    }
}

extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}

// MARK: - Time helpers bound to a zone

public enum TimeMath {
    public static func calendar(_ zone: TimeZone) -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        return cal
    }

    public static func localDate(_ date: Date, in zone: TimeZone) -> LocalDate {
        let c = calendar(zone).dateComponents([.year, .month, .day], from: date)
        return LocalDate(year: c.year!, month: c.month!, day: c.day!)
    }

    /// Minutes since local midnight of the wall clock.
    public static func minuteOfDay(_ date: Date, in zone: TimeZone) -> Int {
        let c = calendar(zone).dateComponents([.hour, .minute], from: date)
        return c.hour! * 60 + c.minute!
    }

    /// The absolute instant of a wall-clock time. A time inside a DST gap moves to the first
    /// valid minute after the gap; a repeated hour takes the first (AD-22).
    public static func instant(_ date: LocalDate, minute: Int, in zone: TimeZone) -> Date {
        let cal = calendar(zone)
        if minute >= 1440 {
            return instant(date.adding(days: minute / 1440), minute: minute % 1440, in: zone)
        }
        var comps = DateComponents()
        comps.year = date.year; comps.month = date.month; comps.day = date.day
        comps.hour = minute / 60; comps.minute = minute % 60
        guard let candidate = cal.date(from: comps) else { return Date(timeIntervalSince1970: 0) }
        if localDate(candidate, in: zone) == date && minuteOfDay(candidate, in: zone) == minute {
            // First of a repeated hour: check one hour earlier gives the same wall time.
            let earlier = candidate.addingTimeInterval(-3600)
            if minuteOfDay(earlier, in: zone) == minute && localDate(earlier, in: zone) == date {
                return earlier
            }
            return candidate
        }
        // In a gap: the transition instant is the first valid minute.
        let dayStart = cal.startOfDay(for: candidate.addingTimeInterval(-6 * 3600))
        if let transition = zone.nextDaylightSavingTimeTransition(after: dayStart), transition <= candidate.addingTimeInterval(3600) {
            return transition
        }
        return candidate
    }

    /// The wall-clock minute a requested start becomes on that date (the DST gap rule).
    public static func validStartMinute(_ date: LocalDate, minute: Int, in zone: TimeZone) -> Int {
        let at = instant(date, minute: minute, in: zone)
        if localDate(at, in: zone) != date { return minute }
        return minuteOfDay(at, in: zone)
    }

    public static func startOfDay(_ date: LocalDate, in zone: TimeZone) -> Date {
        instant(date, minute: 0, in: zone)
    }

    /// ISO 8601 with seconds and the offset: `2026-12-21T10:00:00+01:00`.
    public static func iso(_ date: Date, offsetSeconds: Int) -> String {
        let zone = TimeZone(secondsFromGMT: offsetSeconds) ?? .gmt
        let cal = calendar(zone)
        let c = cal.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        return String(format: "%04d-%02d-%02dT%02d:%02d:%02d", c.year!, c.month!, c.day!, c.hour!, c.minute!, c.second!) + offsetText(offsetSeconds)
    }

    public static func iso(_ date: Date, in zone: TimeZone) -> String {
        iso(date, offsetSeconds: zone.secondsFromGMT(for: date))
    }

    /// ISO 8601 without seconds: `2026-12-21T10:55+01:00` (I3 `done`, Stint requests).
    public static func isoMinutes(_ date: Date, in zone: TimeZone) -> String {
        let offset = zone.secondsFromGMT(for: date)
        let c = calendar(TimeZone(secondsFromGMT: offset) ?? .gmt).dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return String(format: "%04d-%02d-%02dT%02d:%02d", c.year!, c.month!, c.day!, c.hour!, c.minute!) + offsetText(offset)
    }

    public static func offsetText(_ seconds: Int) -> String {
        let sign = seconds < 0 ? "-" : "+"
        let a = abs(seconds)
        return String(format: "%@%02d:%02d", sign, a / 3600, (a % 3600) / 60)
    }

    /// Parses ISO 8601 date-times with or without seconds and fraction, with an offset or `Z`.
    /// Returns the instant and the offset written.
    public static func parseISO(_ text: String) -> (date: Date, offset: Int)? {
        let s = text.trimmingCharacters(in: .whitespaces)
        guard s.count >= 16 else { return nil }
        let chars = Array(s)
        guard let date = LocalDate(String(chars[0..<10])), chars[10] == "T" || chars[10] == " " else { return nil }
        var i = 11
        func num(_ n: Int) -> Int? {
            guard i + n <= chars.count else { return nil }
            let part = String(chars[i..<(i + n)])
            guard part.allSatisfy(\.isASCIIDigit) else { return nil }
            i += n
            return Int(part)
        }
        guard let hh = num(2), i < chars.count, chars[i] == ":" else { return nil }
        i += 1
        guard let mm = num(2) else { return nil }
        var ss = 0.0
        if i < chars.count, chars[i] == ":" {
            i += 1
            guard let sec = num(2) else { return nil }
            ss = Double(sec)
            if i < chars.count, chars[i] == "." {
                i += 1
                var frac = ""
                while i < chars.count, chars[i].isASCIIDigit { frac.append(chars[i]); i += 1 }
                ss += Double("0." + (frac.isEmpty ? "0" : frac)) ?? 0
            }
        }
        var offset = 0
        if i < chars.count {
            if chars[i] == "Z" { i += 1 } else if chars[i] == "+" || chars[i] == "-" {
                let sign = chars[i] == "-" ? -1 : 1
                i += 1
                guard let oh = num(2) else { return nil }
                var om = 0
                if i < chars.count, chars[i] == ":" { i += 1 }
                if i < chars.count { guard let m = num(2) else { return nil }; om = m }
                offset = sign * (oh * 3600 + om * 60)
            } else { return nil }
        } else {
            return nil
        }
        guard i == chars.count, hh < 24, mm < 60 else { return nil }
        let base = Double(date.dayNumber) * 86400 + Double(hh * 3600 + mm * 60) + ss - Double(offset)
        return (Date(timeIntervalSince1970: base), offset)
    }

    public static func hhmm(_ minute: Int) -> String {
        String(format: "%02d:%02d", minute / 60, minute % 60)
    }

    /// Parses `HH:MM` from 00:00 to 23:59.
    public static func parseHHMM(_ text: String) -> Int? {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2, parts[0].count == 2, parts[1].count == 2,
              parts.allSatisfy({ $0.allSatisfy(\.isASCIIDigit) }),
              let h = Int(parts[0]), let m = Int(parts[1]), h < 24, m < 60 else { return nil }
        return h * 60 + m
    }
}

// MARK: - Ids (AD-05)

public enum TaskID {
    /// Crockford base32, lower case, without i, l, o and u.
    public static let alphabet: [Character] = Array("0123456789abcdefghjkmnpqrstvwxyz")
    static let alphabetSet = Set(alphabet)

    public static func isValid(_ text: some StringProtocol) -> Bool {
        (text.count == 10 && text.allSatisfy { alphabetSet.contains($0) }) || isBlockId(text)
    }

    /// Operator patch (CR-02 step 2): the KB's block id `^t-YYYYMMDD-xxxx` (kb-write todo_ids.py),
    /// the day the task was added and 4 characters from 0-9a-z.
    public static func isBlockId(_ text: some StringProtocol) -> Bool {
        let c = Array(text)
        guard c.count == 16, c[0] == "^", c[1] == "t", c[2] == "-", c[11] == "-" else { return false }
        return c[3..<11].allSatisfy(\.isASCIIDigit) && c[12..<16].allSatisfy { $0.isASCII && ($0.isNumber || $0.isLowercase) }
    }

    /// A new task id in the KB block id form, dated today (local time).
    public static func makeBlockId(now: Date = Date(), zone: TimeZone = .current) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let d = cal.dateComponents([.year, .month, .day], from: now)
        let chars = Array("0123456789abcdefghijklmnopqrstuvwxyz")
        var generator = SystemRandomNumberGenerator()
        let tail = String((0..<4).map { _ in chars[Int(generator.next(upperBound: UInt32(36)))] })
        return String(format: "^t-%04d%02d%02d-", d.year ?? 1970, d.month ?? 1, d.day ?? 1) + tail
    }

    /// A full id or a start of at least 4 characters (the id grammar of I2).
    public static func isValidPrefix(_ text: some StringProtocol) -> Bool {
        (4...10).contains(text.count) && text.allSatisfy { alphabetSet.contains($0) }
    }

    /// 10 characters from the system random generator (50 bits).
    public static func make() -> String {
        var generator = SystemRandomNumberGenerator()
        return String((0..<10).map { _ in alphabet[Int(generator.next(upperBound: UInt32(32)))] })
    }
}

// MARK: - Hash (5.3)

public enum TaskHash {
    /// Lower-case hex sha256 of the given lines, each ending in LF.
    public static func of(lines: [String]) -> String {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(lines.reduce(0) { $0 + $1.utf8.count + 1 })
        for line in lines {
            bytes.append(contentsOf: line.utf8)
            bytes.append(0x0A)
        }
        return hex(SHA256.hash(data: bytes))
    }

    public static func of(data: Data) -> String { hex(SHA256.hash(data: data)) }

    static let digits = Array("0123456789abcdef".utf8)

    static func hex(_ digest: SHA256.Digest) -> String {
        var out: [UInt8] = []
        out.reserveCapacity(64)
        for b in digest {
            out.append(digits[Int(b >> 4)])
            out.append(digits[Int(b & 0x0F)])
        }
        return String(decoding: out, as: UTF8.self)
    }
}

// MARK: - Ordered JSON value (output in the field order of I2)

public indirect enum JSONValue: Equatable, Sendable {
    case null
    case bool(Bool)
    case int(Int)
    case string(String)
    case array([JSONValue])
    case object([(String, JSONValue)])

    public static func == (lhs: JSONValue, rhs: JSONValue) -> Bool {
        lhs.compact() == rhs.compact()
    }

    public static func str(_ s: String?) -> JSONValue { s.map { .string($0) } ?? .null }
    public static func num(_ i: Int?) -> JSONValue { i.map { .int($0) } ?? .null }
    public static func strings(_ list: [String]) -> JSONValue { .array(list.map { .string($0) }) }

    public subscript(key: String) -> JSONValue? {
        if case .object(let pairs) = self { return pairs.first { $0.0 == key }?.1 }
        return nil
    }

    /// One compact line.
    public func compact() -> String {
        var out = ""
        write(&out, indent: nil, level: 0)
        return out
    }

    /// Two-space indent, `"key": value`.
    public func pretty() -> String {
        var out = ""
        write(&out, indent: "  ", level: 0)
        return out
    }

    private func write(_ out: inout String, indent: String?, level: Int) {
        switch self {
        case .null: out += "null"
        case .bool(let b): out += b ? "true" : "false"
        case .int(let i): out += String(i)
        case .string(let s): JSONValue.escape(s, into: &out)
        case .array(let items):
            if items.isEmpty { out += "[]"; return }
            out += "["
            for (n, item) in items.enumerated() {
                if n > 0 { out += "," }
                if let indent { out += "\n" + String(repeating: indent, count: level + 1) }
                item.write(&out, indent: indent, level: level + 1)
            }
            if let indent { out += "\n" + String(repeating: indent, count: level) }
            out += "]"
        case .object(let pairs):
            if pairs.isEmpty { out += "{}"; return }
            out += "{"
            for (n, pair) in pairs.enumerated() {
                if n > 0 { out += "," }
                if let indent { out += "\n" + String(repeating: indent, count: level + 1) }
                JSONValue.escape(pair.0, into: &out)
                out += indent == nil ? ":" : ": "
                pair.1.write(&out, indent: indent, level: level + 1)
            }
            if let indent { out += "\n" + String(repeating: indent, count: level) }
            out += "}"
        }
    }

    static func escape(_ s: String, into out: inout String) {
        out += "\""
        for scalar in s.unicodeScalars {
            switch scalar {
            case "\"": out += "\\\""
            case "\\": out += "\\\\"
            case "\n": out += "\\n"
            case "\r": out += "\\r"
            case "\t": out += "\\t"
            default:
                if scalar.value < 0x20 || scalar.value == 0x2028 || scalar.value == 0x2029 {
                    out += String(format: "\\u%04x", scalar.value)
                } else {
                    out.unicodeScalars.append(scalar)
                }
            }
        }
        out += "\""
    }

    /// Converts a value from JSONSerialization (object key order is not kept there).
    public static func from(any value: Any) -> JSONValue {
        switch value {
        case is NSNull: return .null
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return .bool(n.boolValue) }
            return .int(n.intValue)
        case let s as String: return .string(s)
        case let a as [Any]: return .array(a.map { from(any: $0) })
        case let d as [String: Any]: return .object(d.keys.sorted().map { ($0, from(any: d[$0]!)) })
        default: return .null
        }
    }
}

// MARK: - Small JSON reading helpers over JSONSerialization

public enum JSONRead {
    public static func object(_ data: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])) as? [String: Any]
    }

    public static func any(_ data: Data) -> Any? {
        try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
    }

    public static func string(_ dict: [String: Any], _ keys: String...) -> String? {
        for key in keys { if let s = dict[key] as? String { return s } }
        return nil
    }

    public static func int(_ dict: [String: Any], _ keys: String...) -> Int? {
        for key in keys {
            if let n = dict[key] as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID() { return n.intValue }
            if let s = dict[key] as? String, let n = Int(s) { return n }
        }
        return nil
    }

    public static func double(_ dict: [String: Any], _ keys: String...) -> Double? {
        for key in keys {
            if let n = dict[key] as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID() { return n.doubleValue }
        }
        return nil
    }

    public static func bool(_ dict: [String: Any], _ keys: String...) -> Bool? {
        for key in keys { if let n = dict[key] as? NSNumber, CFGetTypeID(n) == CFBooleanGetTypeID() { return n.boolValue } }
        return nil
    }

    /// Serialises a JSONSerialization-compatible dictionary with sorted keys.
    public static func data(_ object: Any, pretty: Bool = true) -> Data? {
        var options: JSONSerialization.WritingOptions = [.sortedKeys, .withoutEscapingSlashes]
        if pretty { options.insert(.prettyPrinted) }
        return try? JSONSerialization.data(withJSONObject: object, options: options)
    }
}
