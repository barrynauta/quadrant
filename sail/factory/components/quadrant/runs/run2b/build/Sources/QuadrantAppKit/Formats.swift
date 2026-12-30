import Foundation
import QuadrantCore

/// Dates and times in the system locale formats (U9), in the time zone of the clock.
struct Formats {
    let zone: TimeZone
    let today: LocalDate

    private func style() -> Date.FormatStyle {
        var s = Date.FormatStyle(date: .omitted, time: .omitted, locale: .autoupdatingCurrent)
        s.timeZone = zone
        return s
    }

    /// "22 Dec", with the year when it is another year.
    func day(_ date: LocalDate) -> String {
        let instant = TimeMath.instant(date, minute: 720, in: zone)
        let s = style().day().month(.abbreviated)
        return instant.formatted(date.year == today.year ? s : s.year())
    }

    /// "Mon 21 Dec 2026"
    func longDay(_ date: LocalDate) -> String {
        TimeMath.instant(date, minute: 720, in: zone).formatted(style().weekday(.abbreviated).day().month(.abbreviated).year())
    }

    /// The short time of the locale: "09:30". `DateFormatter` keeps the leading zero of 24-hour locales.
    private static func short(_ date: Date, _ zone: TimeZone) -> String {
        let f = DateFormatter()
        f.locale = .autoupdatingCurrent
        f.timeZone = zone
        f.dateStyle = .none
        f.timeStyle = .short
        return f.string(from: date)
    }

    func time(_ date: Date) -> String { Self.short(date, zone) }

    /// A minute of the day; 1440 is the end of the grid.
    func time(minute: Int) -> String {
        if minute >= 1440 { return "24:00" }
        return Self.short(TimeMath.instant(LocalDate(year: 2026, month: 1, day: 15), minute: minute, in: .gmt), .gmt)
    }

    /// "10:30" today, else "20 Dec, 10:30".
    func when(_ date: Date) -> String {
        let d = TimeMath.localDate(date, in: zone)
        return d == today ? time(date) : "\(day(d)), \(time(date))"
    }

    static func temperature(_ celsius: Double) -> String {
        Measurement(value: celsius, unit: UnitTemperature.celsius)
            .formatted(.measurement(width: .abbreviated, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(0))))
    }
}
