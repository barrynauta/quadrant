import Foundation
import Testing
@testable import QuadrantCore

@Suite("CR-18: the waiting-on-me list") struct WaitingTests {
    func parse(_ items: String, sources: String = "[]") -> WaitingList? { WaitingList.parse(Data("{\"schema\":1,\"sources\":\(sources),\"items\":\(items)}".utf8)) }

    @Test func longestWaitingFirstAndNoDateLast() {
        let l = parse(#"[{"title":"none","source":"A"},{"title":"new","source":"A","since":"2026-12-25T10:00:00Z"},{"title":"old","source":"B","since":"2026-12-20T10:00:00+01:00"}]"#)
        #expect(l?.items.map(\.title) == ["old", "new", "none"])
    }

    @Test func onlyWebPagesAndPathsAreTargets() {
        #expect(WaitingList.target("https://github.com/a/b/pull/1") == .web(URL(string: "https://github.com/a/b/pull/1")!))
        #expect(WaitingList.target("/tmp/a/../run") == .file(URL(fileURLWithPath: "/tmp/run")))
        for bad in ["http://a.be", "javascript:alert(1)", "file:///etc/passwd", "stint://start", "https://", "https://x@evil.example", "run", ""] { #expect(WaitingList.target(bad) == nil, "\(bad)") }
    }

    @Test func titlesAreOnePlainLine() {
        #expect(WaitingList.clean("a\nb\u{202E}c\u{0007}  d", max: 200) == "a b c d")
        #expect(WaitingList.clean(" \n ", max: 200) == nil)
        #expect(WaitingList.clean(String(repeating: "x", count: 300), max: 200)?.count == 200)
    }

    @Test func brokenFilesAndItems() {
        #expect(WaitingList.parse(Data("no".utf8)) == nil)
        #expect(WaitingList.parse(Data(#"{"schema":2,"sources":[],"items":[]}"#.utf8)) == nil)
        #expect(WaitingList.parse(Data(#"{"schema":1,"items":[]}"#.utf8)) == nil)
        #expect(WaitingList.parse(Data(count: WaitingList.maxBytes + 1)) == nil)
        #expect(parse(#"[{"source":"A"},{"title":"x"},{"id":"1","title":"ok","source":"A"},{"id":"1","title":"again","source":"A"}]"#)?.items.map(\.title) == ["ok"])
    }

    @Test func doneHidesForADayAndNotWhenItWaitsAgain() {
        let t = TimeMath.parseISO("2026-12-25T12:00:00Z")!.date
        let item = WaitingList.Item(id: "1", title: "x", source: "A", since: t.addingTimeInterval(-60), target: nil)
        var done = WaitingDone()
        #expect(!done.hides(item, at: t))
        done.add("1", at: t)
        #expect(done.hides(item, at: t.addingTimeInterval(86_399)) && !done.hides(item, at: t.addingTimeInterval(86_400)))
        var again = item
        again.since = t.addingTimeInterval(60)
        #expect(!done.hides(again, at: t.addingTimeInterval(120)))
        #expect(WaitingDone(done.data(zone: .gmt)) == done)
        #expect(WaitingDone(Data("no".utf8)).at.isEmpty)
        done.add("2", at: t.addingTimeInterval(90_000))
        #expect(Array(done.at.keys) == ["2"])
        done.remove("2")
        #expect(done.at.isEmpty)
    }

    @Test func aSourceNotCheckedForAnHourIsStale() {
        let now = TimeMath.parseISO("2026-12-25T12:00:00Z")!.date
        let l = parse("[]", sources: #"[{"name":"fresh","checkedAt":"2026-12-25T11:30:00Z"},{"name":"old","checkedAt":"2026-12-25T10:59:00Z"},{"name":"never"}]"#)
        #expect(l?.stale(at: now).map(\.name) == ["old", "never"])
    }
}
