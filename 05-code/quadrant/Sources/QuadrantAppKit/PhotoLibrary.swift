import AppKit
import Photos
import QuadrantCore
import QuadrantSystem

/// The albums and photos of Apple Photos (I10), or the image folder of the tests.
struct PhotoLibrary: Sendable {
    enum Access: Sendable { case granted, refused, notDetermined }
    let seams: Seams

    private var fixture: String? { seams.value("QUADRANT_PHOTO_FIXTURE") }

    var access: Access {
        if let fixture { return fixture == "refused" ? .refused : .granted }
        guard !seams.isTest else { return .notDetermined }
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited: return .granted
        case .notDetermined: return .notDetermined
        default: return .refused
        }
    }

    func requestAccess() async -> Access {
        guard fixture == nil, !seams.isTest, access == .notDetermined else { return access }
        _ = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        return access
    }

    // MARK: the fixture folder: its subfolders are the albums; without subfolders the folder is the one album

    private var fixtureFolder: URL? { fixture.flatMap { ["refused", "empty"].contains($0) ? nil : URL(fileURLWithPath: $0, isDirectory: true) } }

    private func subfolders(_ folder: URL) -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isDirectoryKey])) ?? [])
            .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true }.sorted { $0.path < $1.path }
    }

    /// The images of a folder by creation date; `all` with the ones that play Wikimedia.
    static func images(_ folder: URL, all: Bool = false) -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        return files.filter { ["jpg", "jpeg", "png", "heic", "tiff", "gif"].contains($0.pathExtension.lowercased()) && (all || !$0.lastPathComponent.hasPrefix("wikimedia")) }
            .map { ($0, (try? $0.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? .distantPast) }
            .sorted { ($0.1, $0.0.lastPathComponent) < ($1.1, $1.0.lastPathComponent) }.map(\.0)
    }

    func albums() async -> [String] {
        if let fixture {
            guard fixture != "refused" else { return [] }
            guard let folder = fixtureFolder else { return ["Empty"] }
            let names = subfolders(folder).map(\.lastPathComponent)
            return names.isEmpty ? [folder.lastPathComponent] : names
        }
        guard access == .granted else { return [] }
        return await Task.detached { PhotoLibrary.collections().map { $0.localizedTitle ?? "" }.filter { !$0.isEmpty } }.value
    }

    private static func collections() -> [PHAssetCollection] {
        var list: [PHAssetCollection] = []
        PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: nil).enumerateObjects { c, _, _ in list.append(c) }
        return list
    }

    /// The photo of the day of an album, by creation date (AD-33); nil without access, album or photos.
    func photo(on date: LocalDate, album: String) async -> Data? {
        guard access == .granted else { return nil }
        if fixture != nil {
            guard let folder = fixtureFolder else { return nil }
            let named = subfolders(folder)
            let source = named.isEmpty ? folder : named.first { $0.lastPathComponent == album }
            guard let files = source.map({ Self.images($0) }), let n = PhotoOfDay.index(on: date, count: files.count) else { return nil }
            seams.record("photo-requests.jsonl", ["kind": "photo", "file": files[n].lastPathComponent, "date": date.description])
            return try? Data(contentsOf: files[n])
        }
        return await Task.detached { await PhotoLibrary.systemPhoto(on: date, album: album) }.value
    }

    private static func systemPhoto(on date: LocalDate, album: String) async -> Data? {
        guard let collection = collections().first(where: { $0.localizedTitle == album }) else { return nil }
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        let assets = PHAsset.fetchAssets(in: collection, options: options)
        guard let n = PhotoOfDay.index(on: date, count: assets.count) else { return nil }
        let request = PHImageRequestOptions()
        request.deliveryMode = .highQualityFormat
        request.isNetworkAccessAllowed = true
        return await withCheckedContinuation { done in
            PHImageManager.default().requestImageDataAndOrientation(for: assets.object(at: n), options: request) { data, _, _, _ in done.resume(returning: data) }
        }
    }
}

/// The two web sources, or their fixtures (E7, E13). In test mode, and while requests are recorded, nothing leaves the Mac.
struct WebSources: Sendable {
    enum Service: String { case weather, geocoding, wikimedia, nasa }
    let seams: Seams

    private var isFixed: Bool { seams.isTest || seams.value("QUADRANT_NETWORK_LOG") != nil }
    private var isOffline: Bool { seams.value("QUADRANT_NETWORK")?.lowercased() == "offline" }

    private func get(_ service: Service, _ url: URL, maxBytes: Int, timeout: Double, fixture: () -> Data?) async throws -> Data {
        seams.record(in: "QUADRANT_NETWORK_LOG", ["service": service.rawValue, "method": "GET", "url": url.absoluteString])
        seams.record("network-requests.jsonl", ["kind": "request", "url": url.absoluteString, "host": url.host ?? "", "at": seams.stamp])
        guard !isOffline else { throw HTTPFetcher.Problem.unavailable }
        guard isFixed else { return try await HTTPFetcher().fetch(url, maxBytes: maxBytes, timeout: timeout) }
        guard let data = fixture(), data.count <= maxBytes else { throw HTTPFetcher.Problem.unavailable }
        return data
    }

    private func file(_ variable: String) -> Data? {
        seams.value(variable).flatMap { $0 == "timeout" ? nil : try? Data(contentsOf: URL(fileURLWithPath: $0)) }
    }

    func weather(_ place: WeatherPlace) async throws -> Data {
        try await get(.weather, WeatherReport.url(for: place), maxBytes: WeatherReport.maxBytes, timeout: 5) { file("QUADRANT_WEATHER_FIXTURE") }
    }

    func geocode(_ name: String) async throws -> Data {
        try await get(.geocoding, Geocoding.url(for: name), maxBytes: WeatherReport.maxBytes, timeout: 5) {
            if let places = file("QUADRANT_PLACES_FIXTURE") { return Self.answer(name, places) }
            return file("QUADRANT_GEOCODING_FIXTURE") ?? file("QUADRANT_WEATHER_FIXTURE")
        }
    }

    /// The answer of the place search for a list of places; a name that is not on it is not found.
    static func answer(_ name: String, _ places: Data) -> Data? {
        let list = JSONRead.any(places) as? [[String: Any]] ?? []
        return JSONRead.data(["results": list.filter { JSONRead.string($0, "name")?.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }])
    }

    private var photoFolder: URL? { seams.value("QUADRANT_PHOTO_FIXTURE").map { URL(fileURLWithPath: $0, isDirectory: true) } }

    /// The picture of the day. The image comes from one host only (US-02 AC16).
    /// CR-14: NASA's picture of the day; in test mode the answer of QUADRANT_NASA_FIXTURE (with nasa.jpg next to it).
    func nasaPicture(on date: LocalDate) async throws -> Data {
        let feedFile = seams.value("QUADRANT_NASA_FIXTURE").map { URL(fileURLWithPath: $0) }
        let feed = try await get(.nasa, NasaPicture.feedURL(on: date), maxBytes: PhotoOfDay.maxBytes, timeout: 10) { feedFile.flatMap { try? Data(contentsOf: $0) } }
        guard let url = NasaPicture.imageURL(feed: feed) else { throw HTTPFetcher.Problem.unavailable }
        return try await get(.nasa, url, maxBytes: PhotoOfDay.maxBytes, timeout: 10) {
            feedFile.flatMap { try? Data(contentsOf: $0.deletingLastPathComponent().appendingPathComponent("nasa.jpg")) }
        }
    }

    func pictureOfDay(on date: LocalDate) async throws -> Data {
        let picture = isFixed ? fixedPicture(on: date) : nil
        let feed = try await get(.wikimedia, PhotoOfDay.feedURL(on: date), maxBytes: PhotoOfDay.maxBytes, timeout: 10) { picture?.feed }
        guard let url = PhotoOfDay.imageURL(feed: feed) else { throw HTTPFetcher.Problem.unavailable }
        return try await get(.wikimedia, url, maxBytes: PhotoOfDay.maxBytes, timeout: 10) { picture?.image.flatMap { try? Data(contentsOf: $0) } }
    }

    /// The Wikimedia answer of the fixtures: a whole answer in `wikimedia.json`, else an image of the photo
    /// folder with the source address of its sidecar.
    private func fixedPicture(on date: LocalDate) -> (feed: Data, image: URL?)? {
        let whole = seams.value("QUADRANT_WIKIMEDIA_FIXTURE").map { URL(fileURLWithPath: $0) } ?? photoFolder?.appendingPathComponent("wikimedia.json")
        if let whole, let feed = try? Data(contentsOf: whole), JSONRead.object(feed)?["image"] is [String: Any] {
            let images = ["wikimedia.jpg", "wikimedia.png"].map { whole.deletingLastPathComponent().appendingPathComponent($0) }
            return (feed, images.first { FileManager.default.fileExists(atPath: $0.path) })
        }
        guard let photoFolder else { return nil }
        let images = PhotoLibrary.images(photoFolder, all: true).map { ($0, Self.sidecar($0)) }
        let named = images.filter { $0.1 != nil }
        let choice = named.isEmpty ? images : named
        guard let n = PhotoOfDay.index(on: date, count: choice.count) else { return nil }
        let (image, sidecar) = choice[n]
        guard let feed = JSONRead.data(["image": ["image": ["source": Self.source(sidecar ?? [:], image: image)]]]) else { return nil }
        return (feed, image)
    }

    private static func sidecar(_ image: URL) -> [String: Any]? {
        [image.deletingPathExtension(), image].lazy.compactMap { (try? Data(contentsOf: $0.appendingPathExtension("json"))).flatMap(JSONRead.object) }.first
    }

    /// The address the image would come from. The page of a file on Wikimedia names an image of the image host;
    /// any other address stays as it is, so another host counts as unavailable.
    private static func source(_ sidecar: [String: Any], image: URL) -> String {
        let inner = sidecar["image"] as? [String: Any]
        let address = JSONRead.string(sidecar, "source", "sourceURL", "sourceUrl", "source_url", "url")
            ?? (inner?["thumbnail"] as? [String: Any] ?? inner?["image"] as? [String: Any]).flatMap { JSONRead.string($0, "source") }
        let own = URL(string: "https://\(PhotoOfDay.imageHost)/wikipedia/commons/")!.appendingPathComponent(image.lastPathComponent).absoluteString
        guard let address else { return own }
        guard let url = URL(string: address), url.scheme == "https", url.host == "commons.wikimedia.org" else { return address }
        return own
    }
}
