import Foundation

/// The weather of the home view (I9): current conditions and today's low and high.
public struct WeatherReport: Equatable, Sendable {
    public var place: String
    public var temperature: Double
    public var code: Int
    public var low: Double
    public var high: Double
    public var fetchedAt: Date

    public static let maxBytes = 262_144

    /// The request of AD-32: coordinates with one decimal and nothing personal.
    public static func url(for place: WeatherPlace) -> URL {
        var c = URLComponents()
        c.scheme = "https"
        c.host = "api.open-meteo.com"
        c.path = "/v1/forecast"
        c.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.1f", place.latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.1f", place.longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "forecast_days", value: "1"),
            URLQueryItem(name: "timezone", value: "auto"),
        ]
        return c.url!
    }

    /// Nil for a body over 256 KB (FD7) or without the asked fields.
    public static func parse(_ body: Data, place: String, at now: Date) -> WeatherReport? {
        guard body.count <= maxBytes, let o = JSONRead.object(body), let current = o["current"] as? [String: Any], let daily = o["daily"] as? [String: Any],
              let t = JSONRead.double(current, "temperature_2m", "temperature"),
              let high = first(daily["temperature_2m_max"]), let low = first(daily["temperature_2m_min"]) else { return nil }
        let code = JSONRead.int(current, "weather_code", "weathercode") ?? first(daily["weather_code"]).map { Int($0) } ?? 0
        return WeatherReport(place: place, temperature: t, code: code, low: low, high: high, fetchedAt: now)
    }

    static func first(_ any: Any?) -> Double? { ((any as? [Any])?.first as? NSNumber)?.doubleValue }

    /// The WMO weather code in words.
    public var conditions: String {
        switch code {
        case 0: return "clear sky"
        case 1, 2: return "partly cloudy"
        case 3: return "cloudy"
        case 45, 48: return "fog"
        case 51...57: return "drizzle"
        case 61...67, 80...82: return "rain"
        case 71...77, 85, 86: return "snow"
        case 95...99: return "thunderstorm"
        default: return "unknown conditions"
        }
    }

    public func json(zone: TimeZone) -> [String: Any] {
        ["schema": 1, "place": place, "temperature": temperature, "code": code, "low": low, "high": high, "fetchedAt": TimeMath.iso(fetchedAt, in: zone)]
    }

    public init(place: String, temperature: Double, code: Int, low: Double, high: Double, fetchedAt: Date) {
        self.place = place
        self.temperature = temperature
        self.code = code
        self.low = low
        self.high = high
        self.fetchedAt = fetchedAt
    }

    /// The last weather as kept in `cache/`.
    public init?(cached o: [String: Any]) {
        guard let place = JSONRead.string(o, "place"), let t = JSONRead.double(o, "temperature"), let low = JSONRead.double(o, "low"),
              let high = JSONRead.double(o, "high"), let at = JSONRead.string(o, "fetchedAt").flatMap({ TimeMath.parseISO($0)?.date }) else { return nil }
        self.init(place: place, temperature: t, code: JSONRead.int(o, "code") ?? 0, low: low, high: high, fetchedAt: at)
    }
}

/// The geocoding answer of Open-Meteo, asked once when the place is set.
public enum Geocoding {
    public static func url(for name: String) -> URL {
        var c = URLComponents()
        c.scheme = "https"
        c.host = "geocoding-api.open-meteo.com"
        c.path = "/v1/search"
        c.queryItems = [URLQueryItem(name: "name", value: name), URLQueryItem(name: "count", value: "1"), URLQueryItem(name: "format", value: "json")]
        return c.url!
    }

    public static func parse(_ body: Data) -> WeatherPlace? {
        guard body.count <= WeatherReport.maxBytes, let o = JSONRead.object(body), let r = (o["results"] as? [[String: Any]])?.first,
              let name = JSONRead.string(r, "name"), let lat = JSONRead.double(r, "latitude"), let lon = JSONRead.double(r, "longitude") else { return nil }
        return WeatherPlace(name: name, latitude: lat, longitude: lon)
    }
}

/// The photo of the day (I10, AD-33).
/// Operator patch CR-14: NASA's Astronomy Picture of the Day. api.nasa.gov/planetary/apod was retired in
/// December 2026; NASA's science site serves it now, without a key, one day by YYMMDD. A video day comes with
/// a still frame in hdurl, so every day has an image. Only images on assets.science.nasa.gov are shown.
public enum NasaPicture {
    public static let imageHost = "assets.science.nasa.gov"

    public static func feedURL(on date: LocalDate) -> URL {
        URL(string: String(format: "https://science.nasa.gov/wp-json/wp/v2/apod-basic/%02d%02d%02d", date.year % 100, date.month, date.day))!
    }

    public static func imageURL(feed body: Data) -> URL? {
        guard body.count <= PhotoOfDay.maxBytes, let any = JSONRead.any(body) else { return nil }
        guard let o = (any as? [String: Any]) ?? (any as? [[String: Any]])?.first else { return nil }
        for key in ["hdurl", "url"] {
            if let text = JSONRead.string(o, key), let url = URL(string: text), allowed(url) { return url }
        }
        return nil
    }

    public static func allowed(_ url: URL) -> Bool { url.scheme == "https" && url.host == imageHost }
}

public enum PhotoOfDay {
    public static let maxBytes = 10 * 1024 * 1024
    public static let imageHost = "upload.wikimedia.org"

    /// The position in the album by creation date: local days since 1 January 2000, modulo the count.
    public static func index(on date: LocalDate, count: Int) -> Int? {
        guard count > 0 else { return nil }
        let days = LocalDate(year: 2000, month: 1, day: 1).days(until: date)
        return ((days % count) + count) % count
    }

    public static func feedURL(on date: LocalDate) -> URL {
        URL(string: String(format: "https://api.wikimedia.org/feed/v1/wikipedia/en/featured/%04d/%02d/%02d", date.year, date.month, date.day))!
    }

    /// The image of the picture of the day; nil when the answer names another host or no HTTPS address (US-02 AC16).
    public static func imageURL(feed body: Data) -> URL? {
        guard body.count <= maxBytes, let o = JSONRead.object(body), let image = o["image"] as? [String: Any] else { return nil }
        let sources = [image["thumbnail"], image["image"]].compactMap { ($0 as? [String: Any]).flatMap { JSONRead.string($0, "source") } }
        guard let text = sources.first, let url = URL(string: text), allowed(url) else { return nil }
        return url
    }

    public static func allowed(_ url: URL) -> Bool { url.scheme == "https" && url.host == imageHost }
}
