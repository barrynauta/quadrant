import AppKit
import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore
@testable import QuadrantSystem

/// The test seams of the decisions E6 to E10 and E13, and the hour rows of FD23, on the model with the real `focus`.
@Suite("Seams of the decisions") @MainActor struct SeamDecisionTests {
    let folder: URL
    init() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-seams-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func path(_ name: String) -> String { folder.appendingPathComponent(name).path }
    func write(_ name: String, _ text: String) throws { try Data(text.utf8).write(to: folder.appendingPathComponent(name)) }
    func lines(_ name: String) -> [[String: Any]] {
        ((try? String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)) ?? "").split(separator: "\n").compactMap { JSONRead.object(Data($0.utf8)) }
    }
    /// A clock of decision E6 that starts at a moment and runs.
    func clock(_ now: String) -> [String: String] {
        ["QUADRANT_NOW_FILE": "", "QUADRANT_NOW": now, "QUADRANT_CLOCK": "running", "QUADRANT_CLOCK_FILE": path("clock.json")]
    }
    func image(_ name: String) throws {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 8, pixelsHigh: 8, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        try rep.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name))
    }
    let weather = #"{"current":{"temperature_2m":6.2,"weather_code":2},"daily":{"weather_code":[3],"temperature_2m_max":[8.1],"temperature_2m_min":[1.9]}}"#

    // MARK: E6

    @Test("E6: the clock jumps when its file is written, runs on, and half a file is read again") func jumpClock() throws {
        try write("clock.json", #"{"now": "2020-01-01T00:00:00Z"}"#) // from an earlier run
        let zone = TimeZone(identifier: "Europe/Brussels")!, start = TimeMath.parseISO("2026-12-21T10:00:00+01:00")!.date
        let c = JumpClock(file: folder.appendingPathComponent("clock.json"), start: start, zone: zone, running: true)
        #expect(!c.sync())
        #expect(abs(c.now.timeIntervalSince(start)) < 2)
        try write("clock.json", #"{"now": "2026-12-21T1"#)
        #expect(!c.sync())
        try write("clock.json", #"{"now": "2026-12-21T12:00:00+01:00"}"#)
        #expect(c.sync())
        #expect(!c.sync())
        let jumped = c.now.timeIntervalSince(start)
        #expect(jumped >= 7200 && jumped < 7202)
        try write("clock.json", #"{"tz": "Europe/London"}"#)
        #expect(c.sync())
        #expect(c.zone.identifier == "Europe/London")
        #expect(c.now.timeIntervalSince(start) >= jumped)
        let still = JumpClock(file: folder.appendingPathComponent("clock.json"), start: start, zone: zone, running: false)
        #expect(still.now == start && still.zone == zone)
    }

    @Test("US-17 AC6, AC21: a jump starts an armed slot, and a zone change keeps its local time") func jumpAndZone() async throws {
        let w = try await AppWorld.started(clock("2026-12-21T10:00:00+01:00"))
        try write("clock.json", #"{"tz": "Europe/London"}"#)
        #expect(await w.until { w.model.zone.identifier == "Europe/London" })
        #expect(TimeMath.minuteOfDay(w.model.now, in: w.model.zone) == 540)
        #expect(w.entry("e1")?.arm == .armed && w.entry("e1")?.startMinute == 630)
        #expect(w.model.seams.childEnvironment()["TZ"] == "Europe/London")
        #expect(w.model.seams.childEnvironment()["QUADRANT_CLOCK_FILE"] == nil)
        #expect(w.model.seams.childEnvironment()["QUADRANT_NOW"]?.hasPrefix("2026-12-21T09:00") == true)
        try write("clock.json", #"{"now": "2026-12-21T10:40:00+00:00"}"#)
        #expect(await w.until { w.entry("e1")?.arm == .running })
        #expect(w.text("standin/stint-requests.jsonl").components(separatedBy: "\n").filter { $0.contains("start") }.count == 1)
    }

    @Test("US-01 AC9: another zone with a later date makes a task overdue") func zoneOverdue() async throws {
        let w = try await AppWorld.started(clock("2026-12-24T23:30:00+01:00"))
        #expect(w.model.today == LocalDate("2026-12-24")!)
        try write("clock.json", #"{"tz": "Asia/Tokyo"}"#)
        #expect(await w.until { w.model.today == LocalDate("2026-12-25")! })
    }

    @Test("E6: the wake notification of a test is a wake") func wake() async throws {
        let w = try await AppWorld.started(clock("2026-12-21T10:00:00+01:00"))
        w.model.extras.weatherFailed = false
        DistributedNotificationCenter.default().postNotificationName(.init("be.nauta.quadrant.test.didWake"), object: nil, userInfo: nil, deliverImmediately: true)
        #expect(await w.until { w.model.extras.weatherFailed }) // the pass of a wake asks for the weather again
    }

    // MARK: E7 and E13

    @Test("US-02 AC2, AC13, AC14: each weather request is recorded once, at the injected time") func networkLog() async throws {
        try write("weather.json", weather)
        let w = try await AppWorld.started(clock("2026-12-21T09:00:00+01:00").merging(["QUADRANT_NETWORK_LOG": path("net.jsonl"), "QUADRANT_WEATHER_FIXTURE": path("weather.json")]) { $1 })
        func asked() -> [[String: Any]] { lines("net.jsonl").filter { $0["service"] as? String == "weather" } }
        #expect(await w.until { w.model.weather != nil })
        #expect(asked().count == 1)
        #expect((asked()[0]["url"] as? String)?.hasPrefix("https://api.open-meteo.com/") == true)
        #expect(asked()[0]["method"] as? String == "GET")
        #expect((asked()[0]["time"] as? String)?.hasPrefix("2026-12-21T09:00") == true)
        try write("clock.json", #"{"now": "2026-12-21T11:00:00+01:00"}"#)
        #expect(await w.until { asked().count == 2 })
        try? await Task.sleep(for: .milliseconds(400))
        #expect(asked().count == 2)
    }

    @Test("US-02 AC14: a jump with the network gone asks once, not once per pass") func failedOnce() async throws {
        let w = try await AppWorld.started(clock("2026-12-21T09:00:00+01:00").merging(["QUADRANT_NETWORK_LOG": path("net.jsonl"), "QUADRANT_NETWORK": "offline"]) { $1 })
        #expect(await w.until { w.model.extras.weatherFailed })
        let before = lines("net.jsonl").count { $0["service"] as? String == "weather" }
        #expect(before == 1)
        try write("clock.json", #"{"now": "2026-12-21T11:00:00+01:00"}"#)
        #expect(await w.until { lines("net.jsonl").count { $0["service"] as? String == "weather" } == 2 })
        try? await Task.sleep(for: .milliseconds(500))
        #expect(lines("net.jsonl").count { $0["service"] as? String == "weather" } == 2)
    }

    @Test("US-02 AC15: an answer of 300 KB counts as unavailable") func largeAnswer() async throws {
        try write("weather.json", weather)
        let w = try await AppWorld.started(clock("2026-12-21T09:30:00+01:00").merging(["QUADRANT_WEATHER_FIXTURE": path("weather.json")]) { $1 })
        #expect(await w.until { w.model.weather != nil })
        try write("weather.json", String(weather.dropLast()) + #","pad":""# + String(repeating: "x", count: 300 * 1024) + #""}"#)
        try write("clock.json", #"{"now": "2026-12-21T10:00:30+01:00"}"#)
        #expect(await w.until { w.model.extras.weatherFailed })
        #expect(w.model.weather?.temperature == 6.2 && w.model.weatherIsOld)
    }

    @Test("E7: offline fails every request and still records it") func offline() async throws {
        try write("weather.json", weather)
        let w = try await AppWorld.started(["QUADRANT_NETWORK_LOG": path("net.jsonl"), "QUADRANT_NETWORK": "offline", "QUADRANT_WEATHER_FIXTURE": path("weather.json")])
        #expect(await w.until { w.model.extras.weatherFailed })
        #expect(w.model.weather == nil)
        #expect(lines("net.jsonl").contains { $0["service"] as? String == "weather" })
    }

    @Test("US-02 AC16: a sidecar plays the Wikimedia answer, and only the image host is asked",
          arguments: [("https://upload.wikimedia.org/a/pond.png", true), ("https://commons.wikimedia.org/wiki/File:Pond.png", true), ("https://example.org/pond.png", false), ("http://upload.wikimedia.org/a/pond.png", false)])
    func sidecar(_ source: String, _ shown: Bool) async throws {
        try image("pond.png")
        try write("pond.json", #"{"title": "Pond", "author": "A", "licence": "CC0", "source": "\#(source)"}"#)
        let w = try await AppWorld.started(["QUADRANT_NETWORK_LOG": path("net.jsonl"), "QUADRANT_PHOTO_FIXTURE": folder.path], settings: ["photoSource": "wikimedia"])
        #expect(await w.until { shown ? w.model.photoCredit : !w.model.extras.photoRetried.isEmpty })
        #expect(w.model.photoCredit == shown)
        let hosts = lines("net.jsonl").filter { $0["service"] as? String == "wikimedia" }.compactMap { ($0["url"] as? String).flatMap(URL.init)?.host }
        #expect(hosts == (shown ? ["api.wikimedia.org", "upload.wikimedia.org"] : ["api.wikimedia.org"]))
    }

    // Operator patch CR-14: NASA's picture of the day from science.nasa.gov, credited; "off" shows none.
    @Test func nasaShowsItsPictureWithItsCredit() async throws {
        try image("nasa.jpg")
        try write("apod.json", #"{"date": "2026-12-21", "media_type": "image", "title": "A nebula", "url": "https://science.nasa.gov/image-article/apod-x/", "hdurl": "https://assets.science.nasa.gov/content/dam/science/cds/apod/apod/2026/december/x.png"}"#)
        let w = try await AppWorld.started(["QUADRANT_NETWORK_LOG": path("net.jsonl"), "QUADRANT_NASA_FIXTURE": path("apod.json")], settings: ["photoSource": "nasa"])
        #expect(await w.until { w.model.photoCredit })
        #expect(w.model.photoCreditText == "NASA Astronomy Picture of the Day")
        // only NASA's two hosts are asked (the feed address itself is checked in NasaPictureTests)
        let hosts = Set(lines("net.jsonl").filter { $0["service"] as? String == "nasa" }.compactMap { ($0["url"] as? String).flatMap(URL.init)?.host })
        #expect(hosts.contains("assets.science.nasa.gov") && hosts.isSubset(of: ["science.nasa.gov", "assets.science.nasa.gov"]))
        await w.model.choosePhotoSource(.off)
        #expect(await w.until { w.model.photo == nil && !w.model.photoCredit })
        #expect(w.model.settings.photoSource == .off)
    }

    @Test("E13: the place search answers from the list, and an unknown place is refused") func places() async throws {
        try write("places.json", #"[{"name": "Ghent", "latitude": 51.05, "longitude": 3.72}]"#)
        let w = try await AppWorld.started(["QUADRANT_PLACES_FIXTURE": path("places.json")])
        await w.model.setPlace("Atlantis")
        #expect(w.model.settingRefusals["weatherPlace"] != nil)
        await w.model.setPlace("ghent")
        #expect(w.model.settings.weatherPlace.name == "Ghent")
    }

    // MARK: E8

    @Test("US-10 AC1, AC2: the handoff is written down step by step, and nothing is done") func handoff() async throws {
        let w = try await AppWorld.started(["QUADRANT_HANDOFF_RECORD": path("handoff.jsonl"), "QUADRANT_HANDOFF_MARKER": "0.3"], settings: ["handoffSettleSeconds": 0.3])
        let before = w.model.handoff.pasteboard.changeCount
        w.model.handoff.send(w.task(budget))
        w.model.handoff.send(w.task(budget)) // a second press does nothing (AC3)
        #expect(w.model.handoffBusy)
        #expect(await w.until { !w.model.handoffBusy })
        let steps = lines("handoff.jsonl")
        #expect(steps.compactMap { $0["step"] as? String } == ["launchConfig", "open", "marker", "pasteboard", "paste"])
        #expect(steps.allSatisfy { $0["time"] is String })
        #expect((steps[0]["text"] as? String)?.contains("trip budget") == false)
        #expect((steps[1]["url"] as? String)?.hasPrefix("warp://launch/") == true)
        #expect((steps[4]["text"] as? String)?.contains("Draft the trip budget") == true)
        #expect(w.model.handoff.pasteboard.changeCount == before)
        #expect(!FileManager.default.fileExists(atPath: w.root.appendingPathComponent("state/warp").path))
        #expect(w.model.handoffError.isEmpty)
        w.model.handoff.pasteboard.releaseGlobally()
    }

    @Test("US-10 AC4, AC5: without a marker, or with a long text, only the pasteboard step follows", arguments: [false, true]) func handoffErrors(_ long: Bool) async throws {
        let w = try await AppWorld.started(["QUADRANT_HANDOFF_RECORD": path("handoff.jsonl"), "QUADRANT_HANDOFF_MARKER": "never"].merging(clock("2026-12-21T10:00:00+01:00")) { $1 },
                                           boards: ["Garden.md": "- [ ] Long <!-- id:r5s6t7v8w9 -->\n  \(String(repeating: "word ", count: long ? 1700 : 1))\n"])
        w.model.handoff.send(w.task("r5s6t7v8w9"))
        if !long { // the limit of 15 s passes by the injected clock
            #expect(await w.until { lines("handoff.jsonl").count == 2 })
            try write("clock.json", #"{"now": "2026-12-21T10:00:30+01:00"}"#)
        }
        #expect(await w.until { !w.model.handoffBusy })
        #expect(lines("handoff.jsonl").compactMap { $0["step"] as? String } == (long ? ["pasteboard"] : ["launchConfig", "open", "pasteboard"]))
        #expect(lines("handoff.jsonl").last?["currentHostOnly"] as? Bool == true)
        let text = long ? TX("handoff.error.length", ["max": 8000.formatted(.number)]) : TX("handoff.error.noStart", ["seconds": "15"])
        #expect(w.model.handoffError[TaskRef(id: "r5s6t7v8w9")]?.hasPrefix(text) == true)
    }

    // MARK: E9 and E10

    @Test("US-12 AC1, AC2, AC7: events carry the name of their calendar, chosen by id, and a rewrite shows at once") func calendars() async throws {
        func body(_ more: String = "") -> String {
            #"{"calendars": [{"id": "cal-home", "name": "Home", "colour": "red"}, {"id": "cal-sport", "name": "Sport"}], "events": [{"calendar": "cal-home", "title": "Dentist", "start": "2026-12-21T09:00:00+01:00", "end": "2026-12-21T09:30:00+01:00", "allDay": false}, {"calendar": "cal-sport", "title": "Run", "start": "2026-12-21T18:00:00+01:00", "end": "2026-12-21T19:00:00+01:00"}\#(more)]}"#
        }
        try write("cal.json", body())
        let w = try await AppWorld.started(["QUADRANT_CALENDAR_FIXTURE": path("cal.json")], settings: ["calendars": ["cal-home"]])
        #expect(await w.until { w.model.dayEvents.map(\.title) == ["Dentist"] })
        #expect(w.model.dayEvents.first?.calendar == "Home")
        try write("cal.json", body(#", {"calendar": "cal-home", "title": "Tea", "start": "2026-12-21T15:00:00+01:00", "end": "2026-12-21T15:30:00+01:00"}"#))
        #expect(await w.until { w.model.dayEvents.map(\.title) == ["Dentist", "Tea"] })
    }

    @Test("E9: events over midnight are cut, all-day events have their dates") func calendarSlots() throws {
        try write("cal.json", #"{"calendars": [], "events": [{"title": "Night", "start": "2026-12-20T22:00:00+01:00", "end": "2026-12-21T06:00:00+01:00"}, {"title": "Fair", "allDay": true, "start": "2026-12-21T00:00:00+01:00", "end": "2026-12-22T00:00:00+01:00"}, {"title": "Trip", "allDay": true, "start": "2026-12-20", "end": "2026-12-22"}]}"#)
        func events(_ day: String) -> [DayEvent] {
            CalendarReader.fixtureEvents(folder.appendingPathComponent("cal.json"), date: LocalDate(day)!, zone: TimeZone(identifier: "Europe/Brussels")!)
        }
        #expect(events("2026-12-20").map(\.title) == ["Night", "Trip"])
        #expect(events("2026-12-20").first?.startMinute == 1320 && events("2026-12-20").first?.endMinute == 1440)
        #expect(events("2026-12-21").map(\.title) == ["Night", "Fair", "Trip"])
        #expect(events("2026-12-21").first?.startMinute == 0 && events("2026-12-21").first?.endMinute == 360)
        #expect(events("2026-12-22").isEmpty)
    }

    @Test("US-03 AC5, US-49 AC10: a posted notification is recorded once, without sound") func notificationLog() async throws {
        let w = try await AppWorld.started(["QUADRANT_NOTIFICATION_LOG": path("notif.jsonl")], settings: ["stintCommand": "/nowhere/stint"])
        w.model.pomodoro()
        #expect(await w.until { !lines("notif.jsonl").isEmpty })
        try? await Task.sleep(for: .milliseconds(300))
        let list = lines("notif.jsonl")
        #expect(list.count == 1)
        #expect(list[0]["sound"] as? Bool == false)
        #expect(["time", "id", "title", "body"].allSatisfy { list[0][$0] is String })
    }

    // MARK: FD23

    @Test("US-13 AC3, AC9: a drop in an hour row starts at that hour, snapped, after the missing hour") func hourRows() async throws {
        #expect(DayGrid.minute(hour: 14, y: 0, step: 15) == 840)
        #expect(DayGrid.minute(hour: 2, y: Token.size.hour / 4, step: 15) == 135)
        #expect(DayGrid.minute(hour: 23, y: Token.size.hour, step: 15) == 1425)
        let w = try await AppWorld.started()
        w.model.sendToDay(w.task(plumber), on: LocalDate("2027-03-28")!, at: 135)
        #expect(await w.until { w.model.plan.entries.contains { $0.taskId == plumber && $0.date == LocalDate("2027-03-28")! && $0.startMinute == 180 } })
    }

    @Test("FD23: the label of an hour row is its hour in 24 hour form") func hourLabels() {
        #expect((0..<24).map(DayGrid.hourLabel).prefix(3) == ["00:00", "01:00", "02:00"])
        #expect(DayGrid.hourLabel(14) == "14:00")
    }
}
