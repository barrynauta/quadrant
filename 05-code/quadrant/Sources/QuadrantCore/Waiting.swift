import Foundation

/// CR-18: what waits on the user, read from one JSON file that another program writes (docs/FILE-FORMAT.md).
/// Quadrant only reads it and knows nothing about where the items come from. Every text in it is untrusted.
public struct WaitingList: Equatable, Sendable {
    public struct Item: Equatable, Sendable, Identifiable {
        public var id: String
        public var title: String
        public var source: String
        public var since: Date?
        public var target: Target?
    }

    /// Where a click goes: a web page, or a file or folder that is shown in Finder and never opened.
    public enum Target: Equatable, Sendable { case web(URL), file(URL) }

    public struct Source: Equatable, Sendable {
        public var name: String
        public var checkedAt: Date?
    }

    public var sources: [Source]
    /// Longest waiting first; an item without a date comes last.
    public var items: [Item]

    public static let maxBytes = 262_144
    public static let maxItems = 100
    public static let titleMax = 200
    /// A source that was not checked for this long is named on the card.
    public static let staleAfter: TimeInterval = 3600

    /// Nil when the file is too large, no JSON object, of a newer version, or without its two lists.
    public static func parse(_ data: Data) -> WaitingList? {
        guard data.count <= maxBytes, let o = JSONRead.object(data), (JSONRead.int(o, "schema") ?? 1) == 1,
              let rawItems = o["items"] as? [[String: Any]], let rawSources = o["sources"] as? [[String: Any]] else { return nil }
        let sources = rawSources.prefix(maxItems).compactMap { s -> Source? in
            guard let name = clean(JSONRead.string(s, "name"), max: 30) else { return nil }
            return Source(name: name, checkedAt: date(s, "checkedAt"))
        }
        var seen: Set<String> = []
        let items = rawItems.prefix(maxItems).compactMap { i -> Item? in
            guard let title = clean(JSONRead.string(i, "title"), max: titleMax), let source = clean(JSONRead.string(i, "source"), max: 30) else { return nil }
            let id = JSONRead.string(i, "id") ?? "\(source)/\(title)"
            guard seen.insert(id).inserted else { return nil }
            return Item(id: id, title: title, source: source, since: date(i, "since"), target: JSONRead.string(i, "target").flatMap(target))
        }
        let order = items.enumerated().sorted { a, b in
            let (x, y) = (a.element.since ?? .distantFuture, b.element.since ?? .distantFuture)
            return x == y ? a.offset < b.offset : x < y
        }
        return WaitingList(sources: sources, items: order.map(\.element))
    }

    /// The sources whose last good check is too old, or never was.
    public func stale(at now: Date) -> [Source] {
        sources.filter { s in s.checkedAt.map { now.timeIntervalSince($0) > Self.staleAfter } ?? true }
    }

    static func target(_ text: String) -> Target? {
        if text.hasPrefix("/") { return .file(URL(fileURLWithPath: text).standardizedFileURL) }
        guard let url = URL(string: text), url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty, url.user == nil else { return nil }
        return .web(url)
    }

    private static func date(_ o: [String: Any], _ key: String) -> Date? { JSONRead.string(o, key).flatMap { TimeMath.parseISO($0)?.date } }

    /// One line of plain text without control or text direction characters; nil when nothing is left.
    static func clean(_ text: String?, max: Int) -> String? {
        guard let text else { return nil }
        let kept = String(String.UnicodeScalarView(text.unicodeScalars.map { s in
            [.control, .format, .lineSeparator, .paragraphSeparator].contains(s.properties.generalCategory) ? " " : s
        }))
        let line = kept.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !line.isEmpty else { return nil }
        return line.count > max ? String(line.prefix(max - 1)) + "…" : line
    }
}
