import Foundation
import Testing
@testable import QuadrantCore

func settings(_ raw: [String: Any]) -> Settings {
    var s = Settings()
    for (k, v) in raw { s.raw[k] = v }
    return s
}

@Suite("Settings of the app (US-19, 6.12)") struct AppSettingsTests {
    @Test func theDefaultsHold() {
        let s = Settings()
        #expect(s.matrixColumns == 2)
        #expect(s.theme == .system)
        #expect(s.horizon.days == 30)
        #expect(s.pomodoroFocusMinutes == 25)
        #expect(s.pomodoroBreakMinutes == 5)
        #expect(s.snapMinutes == 15)
        #expect(s.photoSource == .photos)
        #expect(s.photoAlbum == nil)
        #expect(s.calendars == nil)
        #expect(s.calendarNames.isEmpty)
        #expect(s.weatherPlace == .brussels)
        #expect(s.hotkey == .standard)
        #expect(s.hotkey.label == "Control Option Command Space")
        #expect(s.handoffSettleSeconds == 2)
        #expect(s.handoffTimeLimitSeconds == 15)
        #expect(s.handoffTextLimit == 8000)
        #expect(s.folderWaitSeconds == 60)
        #expect(!s.firstRunOpen)
        #expect(s.windowFrame == nil)
        #expect(s.captureQuadrant == nil)
    }

    @Test func goodValuesAreReadAndBadOnesCountAsTheDefault() {
        let good = settings(["matrixColumns": 3, "theme": "dark", "horizon": "week", "snapMinutes": 5, "photoSource": "wikimedia", "photoAlbum": "A",
                             "calendars": ["x"], "calendarNames": ["x": "Work"], "captureQuadrant": "low", "firstRunOpen": true,
                             "weatherPlace": ["name": "Ghent", "latitude": 51.0543, "longitude": 3.7174],
                             "captureHotkey": ["keyCode": 40, "modifiers": ["command", "control"], "key": "K"],
                             "windowFrame": ["x": 1, "y": 2, "width": 300, "height": 400]])
        #expect(good.matrixColumns == 3)
        #expect(good.theme == .dark)
        #expect(good.horizon.days == 7)
        #expect(good.snapMinutes == 5)
        #expect(good.photoSource == .wikimedia)
        #expect(good.photoAlbum == "A")
        #expect(good.calendars == ["x"])
        #expect(good.calendarNames == ["x": "Work"])
        #expect(good.captureQuadrant == "#low")
        #expect(good.firstRunOpen)
        #expect(good.weatherPlace.latitude == 51.1)
        #expect(good.weatherPlace.longitude == 3.7)
        #expect(good.hotkey.label == "Control Command K")
        #expect(good.windowFrame == WindowFrame(x: 1, y: 2, width: 300, height: 400))
        let bad = settings(["matrixColumns": 4, "theme": "pink", "horizon": 12, "snapMinutes": 7, "photoSource": "x", "captureQuadrant": "nope",
                            "captureHotkey": ["keyCode": 40, "modifiers": [String](), "key": "K"], "windowFrame": ["x": 1, "y": 2, "width": 0, "height": 4],
                            "folderWaitSeconds": 600, "weatherPlace": ["name": "X"]])
        #expect(bad.matrixColumns == 2)
        #expect(bad.theme == .system)
        #expect(bad.horizon.days == 30)
        #expect(bad.snapMinutes == 15)
        #expect(bad.photoSource == .photos)
        #expect(bad.captureQuadrant == nil)
        #expect(bad.hotkey == .standard)
        #expect(bad.windowFrame == nil)
        #expect(bad.folderWaitSeconds == 60)
        #expect(bad.weatherPlace == .brussels)
        #expect(settings(["horizon": 90]).horizon.days == 90)
        #expect(settings(["horizon": "all"]).horizon.days == nil)
    }

    @Test(arguments: [7, 30, 90, nil] as [Int?]) func aHorizonTextReadsBack(_ days: Int?) {
        #expect(settings(["horizon": Settings.horizonText(Horizon(days: days))]).horizon.days == days)
    }

    @Test func aCaptureGoesToTheDefaultOrTheFirstShownBoard() throws {
        let f = try Fixture()
        let s = settings(["captureBoard": "Garden", "captureQuadrant": "low"])
        let t = s.captureTarget(shown: f.boards, all: f.boards)
        #expect(t?.board.id == "Garden")
        #expect(t?.quadrant == "#low")
        #expect(t?.defaultGone == false)
        let gone = s.captureTarget(shown: [f.boards[0]], all: f.boards)
        #expect(gone?.board.id == "Errands")
        #expect(gone?.quadrant == nil)
        #expect(gone?.defaultGone == true)
        #expect(Settings().captureTarget(shown: f.boards, all: f.boards)?.board.id == "Errands")
        #expect(Settings().captureTarget(shown: f.boards, all: f.boards)?.defaultGone == false)
        // no board was ever chosen: the first board is the default, and unticking it is said (US-26 AC5)
        let unticked = settings(["captureQuadrant": "low"]).captureTarget(shown: [f.boards[1]], all: f.boards)
        #expect(unticked?.board.id == "Garden")
        #expect(unticked?.quadrant == nil)
        #expect(unticked?.defaultGone == true)
        #expect(s.captureTarget(shown: [], all: f.boards) == nil)
    }

    @Test func numbersAreCheckedAgainstTheirRangeAndEachOther() throws {
        #expect(throws: NumberSetting.Refusal.range(min: 5, max: 480)) { try NumberSetting.defaultBlock.check(481, in: Settings()) }
        #expect(throws: NumberSetting.Refusal.range(min: 5, max: 480)) { try NumberSetting.defaultBlock.check(4, in: Settings()) }
        try NumberSetting.defaultBlock.check(5, in: Settings())
        try NumberSetting.defaultBlock.check(480, in: Settings())
        let s = settings(["shortTaskThresholdMinutes": 20, "breakLengthMinutes": 5])
        #expect(throws: NumberSetting.Refusal.breakLength(threshold: 20)) { try NumberSetting.breakLength.check(20, in: s) }
        try NumberSetting.breakLength.check(19, in: s)
        #expect(throws: NumberSetting.Refusal.breakLength(threshold: 5)) { try NumberSetting.threshold.check(5, in: s) }
        try NumberSetting.threshold.check(6, in: s)
    }

    @Test func refusalsNameTheRule() {
        #expect(FieldRefusal.title(" ", fieldName: "Title")?.key == "refuse.title.empty")
        #expect(FieldRefusal.title("a\nb", fieldName: "Title")?.key == "refuse.title.lineBreak")
        #expect(FieldRefusal.title("a\u{7}b", fieldName: "Title") == FieldRefusal("refuse.control", ["field": "Title"]))
        #expect(FieldRefusal.title(String(repeating: "a", count: TaskValidation.titleMax + 1), fieldName: "Title")?.key == "refuse.title.length")
        #expect(FieldRefusal.title(String(repeating: "a", count: TaskValidation.titleMax), fieldName: "Title") == nil)
        #expect(FieldRefusal.description("a\nb", fieldName: "D") == nil)
        #expect(FieldRefusal.description("a\u{0}b", fieldName: "D")?.key == "refuse.control")
        #expect(FieldRefusal.description(String(repeating: "a", count: TaskValidation.descriptionMax + 1), fieldName: "D")?.key == "refuse.description.length")
        #expect(FieldRefusal.link("ftp://x", count: 1)?.key == "refuse.links.scheme")
        #expect(FieldRefusal.link("https://x.org", count: TaskValidation.linksMax) == nil)
        #expect(FieldRefusal.link("https://x.org", count: TaskValidation.linksMax + 1)?.key == "refuse.links.length")
        #expect(FieldRefusal.note("a\nb", count: 1, fieldName: "N")?.key == "refuse.control")
        #expect(FieldRefusal.note("a", count: TaskValidation.notesMax + 1, fieldName: "N")?.key == "refuse.notes.length")
        #expect(FieldRefusal.note("a", count: TaskValidation.notesMax, fieldName: "N") == nil)
        #expect(FieldRefusal.subtask("a", count: TaskValidation.subtasksMax + 1, fieldName: "S")?.key == "refuse.subtasks.length")
        #expect(FieldRefusal.subtask("a\u{7}", count: 1, fieldName: "S")?.key == "refuse.control")
        #expect(FieldRefusal.duration(0) != nil)
        #expect(FieldRefusal.duration(1) == nil)
        #expect(FieldRefusal.duration(1440) == nil)
        #expect(FieldRefusal.duration(1441) != nil)
    }
}

@Suite("Weather and photo (US-02, US-04)") struct HomeExtrasTests {
    let body = Data(#"{"current":{"temperature_2m":6.2,"weather_code":2},"daily":{"weather_code":[3],"temperature_2m_max":[8.1],"temperature_2m_min":[1.9]}}"#.utf8)

    @Test func theRequestHoldsOnlyRoundedCoordinates() {
        let url = WeatherReport.url(for: WeatherPlace(name: "Ghent", latitude: 51.0543, longitude: 3.7174)).absoluteString
        #expect(url.hasPrefix("https://api.open-meteo.com/v1/forecast?latitude=51.1&longitude=3.7&"))
        #expect(!url.contains("Ghent"))
    }

    @Test func aReportIsParsedCachedAndBounded() throws {
        let now = fixedNow
        let r = try #require(WeatherReport.parse(body, place: "Brussels", at: now))
        #expect(r.temperature == 6.2)
        #expect(r.low == 1.9)
        #expect(r.high == 8.1)
        #expect(r.conditions == "partly cloudy")
        #expect(WeatherReport(cached: r.json(zone: brussels)) == r)
        #expect(WeatherReport.parse(Data("{}".utf8), place: "B", at: now) == nil)
        #expect(WeatherReport.parse(body + Data(repeating: 32, count: WeatherReport.maxBytes), place: "B", at: now) == nil)
        #expect(WeatherReport(cached: ["place": "B"]) == nil)
    }

    @Test(arguments: [(0, "clear sky"), (3, "cloudy"), (45, "fog"), (55, "drizzle"), (61, "rain"), (82, "rain"), (73, "snow"), (86, "snow"), (95, "thunderstorm"), (40, "unknown conditions")])
    func codesHaveWords(_ code: Int, _ words: String) {
        #expect(WeatherReport(place: "B", temperature: 1, code: code, low: 0, high: 2, fetchedAt: fixedNow).conditions == words)
    }

    @Test func aPlaceIsLookedUpByName() {
        #expect(Geocoding.url(for: "Sint Niklaas").absoluteString.contains("name=Sint%20Niklaas&count=1"))
        #expect(Geocoding.parse(Data(#"{"results":[{"name":"Ghent","latitude":51.05,"longitude":3.72}]}"#.utf8))?.name == "Ghent")
        #expect(Geocoding.parse(Data("{}".utf8)) == nil)
    }

    @Test func thePhotoTurnsEachDayAndComesFromOneHost() {
        let d = LocalDate("2026-12-21")!
        let i = PhotoOfDay.index(on: d, count: 7)!
        #expect(PhotoOfDay.index(on: d.adding(days: 1), count: 7) == (i + 1) % 7)
        #expect(PhotoOfDay.index(on: d.adding(days: 7), count: 7) == i)
        #expect(PhotoOfDay.index(on: LocalDate("1999-12-31")!, count: 7) == 6)
        #expect(PhotoOfDay.index(on: d, count: 0) == nil)
        #expect(PhotoOfDay.feedURL(on: LocalDate("2026-01-05")!).path.hasSuffix("/2026/01/05"))
        func feed(_ source: String) -> Data { Data(#"{"image":{"thumbnail":{"source":"\#(source)"}}}"#.utf8) }
        #expect(PhotoOfDay.imageURL(feed: feed("https://upload.wikimedia.org/a.jpg")) != nil)
        #expect(PhotoOfDay.imageURL(feed: feed("http://upload.wikimedia.org/a.jpg")) == nil)
        #expect(PhotoOfDay.imageURL(feed: feed("https://upload.wikimedia.org.evil.example/a.jpg")) == nil)
        #expect(PhotoOfDay.imageURL(feed: Data("{}".utf8)) == nil)
    }

}

// Operator patch CR-14: NASA's answers as science.nasa.gov gives them (an image day and a video day).
@Suite("NASA picture of the day") struct NasaPictureTests {
    @Test func theFeedIsAskedByDay() {
        #expect(NasaPicture.feedURL(on: LocalDate("2027-01-05")!).absoluteString == "https://science.nasa.gov/wp-json/wp/v2/apod-basic/270105")
    }

    @Test func anImageDayAndAVideoDayBothGiveTheImage() {
        let image = #"{"date":"2026-12-23","media_type":"image","url":"https://science.nasa.gov/image-article/apod-2026-december-23/","hdurl":"https://assets.science.nasa.gov/content/dam/science/cds/apod/apod/2026/december/SNR_G1562_57.png"}"#
        let video = #"[{"date":"2026-12-22","media_type":"video","url":"https://science.nasa.gov/image-article/apod-2026-december-22/","hdurl":"https://assets.science.nasa.gov/content/dam/science/cds/apod/apod/2026/december/gaia-frame.png"}]"#
        #expect(NasaPicture.imageURL(feed: Data(image.utf8))?.lastPathComponent == "SNR_G1562_57.png")
        #expect(NasaPicture.imageURL(feed: Data(video.utf8))?.lastPathComponent == "gaia-frame.png")
    }

    @Test func anotherHostOrPlainHTTPIsRefused() {
        #expect(NasaPicture.imageURL(feed: Data(#"{"hdurl":"https://example.org/x.png","url":"https://science.nasa.gov/page/"}"#.utf8)) == nil)
        #expect(NasaPicture.imageURL(feed: Data(#"{"hdurl":"http://assets.science.nasa.gov/x.png"}"#.utf8)) == nil)
    }

    @Test func offAndNasaAreSettings() {
        #expect(PhotoSource(rawValue: "nasa") == .nasa && PhotoSource(rawValue: "off") == .off)
    }
}
