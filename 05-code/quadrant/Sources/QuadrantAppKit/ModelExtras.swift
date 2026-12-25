import AppKit
import ImageIO
import QuadrantCore

/// Bookkeeping that no view shows.
struct ExtrasState {
    var watched: [URL] = []
    var stateHashes: [String] = []
    var clockText = ""
    var downloads: [String: Date] = [:]
    var lastSeen: [TaskRef: TaskItem] = [:]
    var statusUnreadable = false
    var pomodoroBusy = false
    var syncRuns = false
    var checkedMissing = ""
    var lastWrites: [String: LogEvent?] = [:]
    var weatherFailed = false
    var weatherBusy = false
    var weatherRetried = false
    var weatherAsked: Date?
    var photoBusy = false
    var bellChecked = false // CR-13: notifications checked once a bell waits
    var photoKey = ""
    var photoRetried = ""

    func network(_ seams: Seams) -> WebSources { WebSources(seams: seams) }
    func photoLibrary(_ seams: Seams) -> PhotoLibrary { PhotoLibrary(seams: seams) }
}

/// Weather and the photo of the day: loaded after the rows, never in their way (P9).
extension AppModel {
    func startExtras() {
        if let object = try? Data(contentsOf: weatherCache), let o = JSONRead.object(object) { weather = WeatherReport(cached: o) }
        if weather?.place != settings.weatherPlace.name { weather = nil }
        guard phase != .firstRun else { return }
        refreshExtras()
    }

    func refreshExtras() {
        refreshWeather()
        refreshPhoto()
        refreshWaiting()
    }

    // MARK: weather (I9)

    private var weatherCache: URL { seams.cacheFolder.appendingPathComponent("weather.json") }

    /// The As-of line shows when the last answer is not of now (US-02 AC3, AC15).
    var weatherIsOld: Bool { extras.weatherFailed || (weather.map { now.timeIntervalSince($0.fetchedAt) > 1860 } ?? false) }

    func refreshWeather(force: Bool = false) {
        guard phase != .firstRun, !extras.weatherBusy else { return }
        if force { weather = nil }
        if let last = weather, now.timeIntervalSince(last.fetchedAt) < 1800, last.fetchedAt <= now { return planWeather(at: last.fetchedAt.addingTimeInterval(1800)) }
        // a wake is seen by more than one pass: a try that just failed waits for its retry
        if !force, extras.weatherFailed, let asked = extras.weatherAsked, abs(seams.clock.now.timeIntervalSince(asked)) < 5 { return }
        extras.weatherBusy = true
        let place = settings.weatherPlace, started = seams.clock.now
        extras.weatherAsked = started
        Task {
            let body = try? await extras.network(seams).weather(place)
            extras.weatherBusy = false
            guard place == settings.weatherPlace else { return refreshWeather(force: true) }
            if let body, let report = WeatherReport.parse(body, place: place.name, at: started) {
                weather = report
                extras.weatherFailed = false
                extras.weatherRetried = false
                store(JSONRead.data(report.json(zone: zone)), at: weatherCache)
                planWeather(at: started.addingTimeInterval(1800))
            } else {
                extras.weatherFailed = true
                let again = extras.weatherRetried ? 1800.0 : 30 // one retry after 30 s, then the next half hour
                extras.weatherRetried.toggle()
                planWeather(at: started.addingTimeInterval(again))
            }
        }
    }

    private func planWeather(at date: Date) {
        pulse.set(.weather, at: date) { [weak self] in
            self?.timePassed()
            self?.refreshWeather()
        }
    }

    private func store(_ data: Data?, at url: URL) {
        try? FileManager.default.createDirectory(at: seams.cacheFolder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        try? data?.write(to: url, options: .atomic)
    }

    // MARK: photo (I10)

    private var wikimediaFile: URL { seams.cacheFolder.appendingPathComponent("wikimedia.image") }
    private var albumFile: URL { seams.cacheFolder.appendingPathComponent("album.image") }
    private var nasaFile: URL { seams.cacheFolder.appendingPathComponent("nasa.image") }
    private var pickFile: URL { seams.cacheFolder.appendingPathComponent("photo.json") }

    func refreshPhoto() {
        guard phase != .firstRun else { return }
        let key = "\(today)|\(settings.photoSource.rawValue)|\(settings.photoAlbum ?? "")"
        guard key != extras.photoKey, !extras.photoBusy else { return }
        extras.photoBusy = true
        let date = today
        Task {
            let final: Bool
            switch settings.photoSource {
            case .photos:
                await showAlbumPhoto(date)
                final = true
            case .wikimedia: final = await showWikimedia(date)
            case .nasa: final = await showNasa(date)
            case .off:
                show(nil, credit: nil)
                final = true
            }
            extras.photoBusy = false
            if final || extras.photoRetried == key { extras.photoKey = key } else {
                extras.photoRetried = key // one retry after 60 s, then the next day
                retryPhoto()
            }
            if today != date { refreshPhoto() }
        }
    }

    private func retryPhoto() {
        pulse.set(.photo, at: seams.clock.now.addingTimeInterval(60)) { [weak self] in self?.refreshPhoto() }
    }

    private func kept(_ source: String, _ file: URL, date: LocalDate, album: String?) -> Data? {
        guard let o = (try? Data(contentsOf: pickFile)).flatMap(JSONRead.object), JSONRead.string(o, "source") == source,
              JSONRead.string(o, "date") == date.description, JSONRead.string(o, "album") == album else { return nil }
        return try? Data(contentsOf: file)
    }

    private func keep(_ data: Data, source: String, file: URL, date: LocalDate, album: String?) {
        store(data, at: file)
        var o: [String: Any] = ["schema": 1, "source": source, "date": date.description]
        o["album"] = album
        store(JSONRead.data(o), at: pickFile)
    }

    private func showAlbumPhoto(_ date: LocalDate) async {
        let library = extras.photoLibrary(seams)
        guard let album = settings.photoAlbum, library.access == .granted else { return show(nil, credit: nil) }
        if let data = kept("photos", albumFile, date: date, album: album) { return show(data, credit: nil) }
        let data = await library.photo(on: date, album: album)
        if let data { keep(data, source: "photos", file: albumFile, date: date, album: album) }
        show(data, credit: nil)
    }

    /// False when the picture of this day is still missing, so it is asked again.
    private func showWikimedia(_ date: LocalDate) async -> Bool {
        let credit = TX("home.photo.wikimedia")
        if let data = kept("wikimedia", wikimediaFile, date: date, album: nil) {
            show(data, credit: credit)
            return true
        }
        if let data = try? await extras.network(seams).pictureOfDay(on: date), Self.thumbnail(data) != nil {
            keep(data, source: "wikimedia", file: wikimediaFile, date: date, album: nil)
            show(data, credit: credit)
            return true
        }
        if let old = try? Data(contentsOf: wikimediaFile) { show(old, credit: credit) } else { await showAlbumPhoto(date) }
        return false
    }

    /// CR-14: NASA publishes on US Eastern time, so early in a European morning today's picture is not there
    /// yet: then yesterday's is shown, and today's is asked again. A video day keeps the last picture.
    private func showNasa(_ date: LocalDate) async -> Bool {
        let credit = TX("home.photo.nasa")
        if let data = kept("nasa", nasaFile, date: date, album: nil) {
            show(data, credit: credit)
            return true
        }
        let web = extras.network(seams)
        if let data = try? await web.nasaPicture(on: date), Self.thumbnail(data) != nil {
            keep(data, source: "nasa", file: nasaFile, date: date, album: nil)
            show(data, credit: credit)
            return true
        }
        if let data = try? await web.nasaPicture(on: date.adding(days: -1)), Self.thumbnail(data) != nil {
            store(data, at: nasaFile)
            show(data, credit: credit)
        } else if let old = try? Data(contentsOf: nasaFile) {
            show(old, credit: credit)
        } else {
            show(nil, credit: nil)
        }
        return false
    }

    private func show(_ data: Data?, credit: String?) {
        photo = data.flatMap(Self.thumbnail)
        photoCredit = credit != nil && photo != nil
        photoCreditText = photoCredit ? (credit ?? "") : ""
    }

    /// A small decoded copy: the band never shows more pixels, and the app stays under its memory limit.
    static func thumbnail(_ data: Data) -> NSImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceThumbnailMaxPixelSize: 1400]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary).map { NSImage(cgImage: $0, size: .zero) }
    }
}
