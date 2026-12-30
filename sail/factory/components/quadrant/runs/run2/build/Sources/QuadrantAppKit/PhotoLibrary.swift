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

    private func images(_ folder: URL) -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        return files.filter { ["jpg", "jpeg", "png", "heic", "tiff", "gif"].contains($0.pathExtension.lowercased()) && !$0.lastPathComponent.hasPrefix("wikimedia") }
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
            guard let files = source.map(images), let n = PhotoOfDay.index(on: date, count: files.count) else { return nil }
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

/// The two web sources, or their fixtures. In test mode without a fixture there is no network.
struct WebSources: Sendable {
    let seams: Seams

    private func get(_ url: URL, fixture: String?, maxBytes: Int, timeout: Double) async throws -> Data {
        if seams.isTest {
            seams.record("network-requests.jsonl", ["kind": "request", "url": url.absoluteString, "host": url.host ?? "", "at": TimeMath.iso(seams.clock.now, in: seams.clock.zone)])
            guard let fixture, fixture != "timeout", let data = try? Data(contentsOf: URL(fileURLWithPath: fixture)) else { throw HTTPFetcher.Problem.unavailable }
            return data
        }
        return try await HTTPFetcher().fetch(url, maxBytes: maxBytes, timeout: timeout)
    }

    func weather(_ place: WeatherPlace) async throws -> Data {
        try await get(WeatherReport.url(for: place), fixture: seams.value("QUADRANT_WEATHER_FIXTURE"), maxBytes: WeatherReport.maxBytes, timeout: 5)
    }

    func geocode(_ name: String) async throws -> Data {
        try await get(Geocoding.url(for: name), fixture: seams.value("QUADRANT_GEOCODING_FIXTURE") ?? seams.value("QUADRANT_WEATHER_FIXTURE"), maxBytes: WeatherReport.maxBytes, timeout: 5)
    }

    private var photoFolder: URL? { seams.value("QUADRANT_PHOTO_FIXTURE").map { URL(fileURLWithPath: $0, isDirectory: true) } }

    /// The picture of the day. The image comes from one host only (US-02 AC16).
    func pictureOfDay(on date: LocalDate) async throws -> Data {
        let feedFixture = seams.value("QUADRANT_WIKIMEDIA_FIXTURE") ?? photoFolder?.appendingPathComponent("wikimedia.json").path
        let feed = try await get(PhotoOfDay.feedURL(on: date), fixture: feedFixture, maxBytes: PhotoOfDay.maxBytes, timeout: 10)
        guard let url = PhotoOfDay.imageURL(feed: feed) else { throw HTTPFetcher.Problem.unavailable }
        let near = feedFixture.map { URL(fileURLWithPath: $0).deletingLastPathComponent() }
        let image = near.flatMap { folder in ["wikimedia.jpg", "wikimedia.png"].map { folder.appendingPathComponent($0).path }.first { FileManager.default.fileExists(atPath: $0) } }
        return try await get(url, fixture: image, maxBytes: PhotoOfDay.maxBytes, timeout: 10)
    }
}
