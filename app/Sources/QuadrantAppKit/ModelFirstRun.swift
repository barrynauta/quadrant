import Foundation
import QuadrantCore
import QuadrantSystem

/// The steps of the first run (V6): one at a time, Back returns to the step before.
struct FirstRunState {
    enum Step: Equatable {
        case welcome
        case kbFound(folder: String, count: Int)
        case notKB(folder: String)
        case kbCommand(folder: String)
        case calendar, calendars, photo, albums, start
    }
    var step = Step.welcome
    var past: [Step] = []
    var untrusted: String?
    var failure: String?
    var picked: Set<String> = []
    var album: String?
    var busy = false

    /// A first run that was left after the storage was stored goes on at the next step.
    mutating func resume(_ settings: Settings) {
        if step == .welcome, settings.backend != nil, settings.firstRunOpen {
            let noCommand = settings.backend == .kb && settings.kbWriteCommand == nil
            step = noCommand ? .kbCommand(folder: settings.folder ?? "") : .calendar
        }
    }
}

extension AppModel {
    /// CR-01 (Barry, 22 Dec 2026): the app is ready at the first start, without questions. A Mac without a
    /// backend gets a local folder `Boards` in the state folder with the boards Work and Personal, empty and
    /// ready to use. Linking other boards (the KB) is a setting, never a first-start step.
    func setUpDefaults() async -> Bool {
        let folder = seams.stateRoot.appendingPathComponent("Boards", isDirectory: true)
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            let hasBoards = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).contains { $0.hasSuffix(".md") && !$0.hasPrefix(".") }
            if !hasBoards {
                for name in ["Work", "Personal"] {
                    let url = folder.appendingPathComponent("\(name).md")
                    if !fm.fileExists(atPath: url.path) { try Data().write(to: url, options: .withoutOverwriting) }
                }
            }
        } catch {
            return false
        }
        let path = folder.path
        let stored = await saveSetting("firstRun", label: TX("settings.backend")) { raw in
            raw["backend"] = BackendKind.folder.rawValue
            raw["folder"] = path
            raw["firstRunOpen"] = nil
        }
        if stored { log([LogEvent(event: "backendSwitched", error: BackendKind.folder.rawValue)]) }
        return stored
    }

    func firstStep(_ step: FirstRunState.Step) {
        firstRun.past.append(firstRun.step)
        firstRun.step = step
        firstRun.untrusted = nil
        firstRun.failure = nil
    }

    func firstBack() {
        guard let last = firstRun.past.popLast() else { return }
        firstRun.step = last
        firstRun.untrusted = nil
        firstRun.failure = nil
    }

    /// The panel opens where it opens; the app never searches the disk (D35).
    func firstChooseFolder() async {
        guard let url = await surfaces?.pickFolder(startingAt: nil) else { return }
        guard isKB(url) else { return firstStep(.notKB(folder: url.path)) }
        let catalog = BoardCatalog(kind: .kb, folder: url)
        let count = (try? catalog.list(settings: Settings(), now: seams.clock.now))?.boards.count ?? 0
        firstStep(.kbFound(folder: url.path, count: count))
    }

    func firstUseICloud() async {
        guard makeICloudFolder() else { firstRun.failure = TX("notice.failedSettings", ["reason": TX("reason.write")]); return }
        await storeFirst(["backend": BackendKind.folder.rawValue, "folder": seams.iCloudFolder.path])
    }

    /// The confirmed knowledge base is stored at once (US-37 AC1); the write command is the next step.
    func firstConfirmKB(folder: String) async {
        await storeFirst(["backend": BackendKind.kb.rawValue, "folder": folder], then: .kbCommand(folder: folder))
    }

    func firstChooseCommand(folder: String) async {
        guard let url = await surfaces?.pickFile() else { return }
        guard CommandTrust.check(url.path) == .trusted else {
            let text = TX("first.untrusted", ["file": url.path])
            firstRun.untrusted = text
            log([LogEvent(event: "commandUntrusted", error: "kbWriteCommand")])
            return announce(text)
        }
        await storeFirst(["backend": BackendKind.kb.rawValue, "folder": folder, "kbWriteCommand": url.path])
    }

    private func storeFirst(_ values: [String: String], then next: FirstRunState.Step = .calendar) async {
        let stored = await saveSetting("firstRun", label: TX("settings.backend")) { raw in
            for (key, value) in values { raw[key] = value }
            raw["firstRunOpen"] = true
        }
        if stored {
            log([LogEvent(event: values["kbWriteCommand"] == nil ? "backendSwitched" : "commandPathSet", error: values["kbWriteCommand"] == nil ? values["backend"] : "kbWriteCommand")])
            firstStep(next)
        } else { firstRun.failure = failureText("firstRun") }
    }

    func firstCalendars() async {
        firstRun.busy = true
        let access = await calendarSource.requestAccess()
        firstRun.busy = false
        guard access == .granted else {
            log([LogEvent(event: "permissionRefused", error: "calendar")])
            return firstStep(.photo)
        }
        calendarsList = calendarSource.calendars()
        firstRun.picked = Set(settings.calendars ?? [calendarSource.defaultCalendarId()].compactMap(\.self))
        firstStep(calendarsList.isEmpty ? .photo : .calendars)
    }

    func firstCalendarsChosen() async {
        let list = calendarsList, picked = firstRun.picked
        let names = Dictionary(list.filter { picked.contains($0.id) }.map { ($0.id, $0.title) }, uniquingKeysWith: { a, _ in a })
        let ids = list.map(\.id).filter(picked.contains)
        await saveSetting("calendars", label: TX("settings.calendars")) {
            $0["calendars"] = ids
            $0["calendarNames"] = names
        }
        firstStep(.photo)
    }

    func firstPhotos() async {
        firstRun.busy = true
        let access = await extras.photoLibrary(seams).requestAccess()
        if access == .granted { albums = await extras.photoLibrary(seams).albums() }
        firstRun.busy = false
        guard access == .granted, !albums.isEmpty else {
            if access != .granted { log([LogEvent(event: "permissionRefused", error: "photos")]) }
            return firstStep(.start)
        }
        firstStep(.albums)
    }

    /// Start: the app is set up, the window closes and Quadrant is menu bar only (V2).
    func finishFirstRun() async {
        let album = firstRun.album
        let stored = await saveSetting("firstRun", label: TX("settings.backend")) { raw in
            raw["firstRunOpen"] = nil
            if let album { raw["photoAlbum"] = album }
        }
        guard stored else { firstRun.failure = failureText("firstRun"); return }
        phase = .loading
        surfaces?.firstRunEnded()
        await loadAll(force: true)
        refreshExtras()
    }
}
