import AppKit
import QuadrantCore
import QuadrantSystem
import ServiceManagement

/// The settings window (SF3): every change is stored at once, refused with a reason, or shown as not saved.
extension AppModel {
    /// Stores one setting; false when it was not stored, and then the old value stays on screen (US-19 AC18).
    @discardableResult
    func saveSetting(_ row: String, label: String, _ change: @escaping @Sendable (inout [String: Any]) -> Void) async -> Bool {
        settingRefusals[row] = nil
        let old = settings
        let result: Result<Settings, any Error> = await stateWorker.run { [seams] in
            let state = StateStore(root: seams.stateRoot, clock: seams.clock)
            do { return .success(try state.updateSettings(wait: 2) { change(&$0.raw) }) } catch { return .failure(error) }
        }
        switch result {
        case .success(let new):
            if let id = settingFailures[row] { dropFailure(id) }
            settings = new
            settingsChanged(from: old)
            return true
        case .failure(let error):
            failSetting(row, label: label, error) { [weak self] in Task { await self?.saveSetting(row, label: label, change) } }
            return false
        }
    }

    func failSetting(_ row: String, label: String, _ error: any Error, retry: @escaping @MainActor () -> Void) {
        if let id = settingFailures[row] { dropFailure(id) }
        var reason = TX("reason.write")
        if case StateError.busy = error { reason = TX("reason.lock") }
        let id = UUID()
        settingFailures[row] = id
        settingsReverted += 1
        keep(FailedAction(id: id, kind: .setting(label: label), retry: retry, discard: { [weak self] in self?.settingFailures[row] = nil }),
             text: TX("notice.failedSettings", ["reason": reason]))
    }

    func failureText(_ row: String) -> String? {
        settingFailures[row].flatMap { id in notices.first { $0.failure == id }?.text }
    }

    func retrySetting(_ row: String) { failures.first { $0.id == settingFailures[row] }?.retry() }

    func refuseSetting(_ row: String, _ text: String) {
        settingRefusals[row] = text
        announce(text)
    }

    func set(_ key: String, _ value: any Sendable, label: String) {
        Task { await saveSetting(key, label: label) { $0[key] = value } }
    }

    /// What follows from a changed setting at once.
    func settingsChanged(from old: Settings) {
        surfaces?.applyTheme(settings.theme)
        if old.hotkey != settings.hotkey { registerHotkey() }
        if old.calendarInclusion != settings.calendarInclusion || old.calendars != settings.calendars { refreshCalendar() }
        if old.weatherPlace != settings.weatherPlace { refreshWeather(force: true) }
        if old.photoSource != settings.photoSource || old.photoAlbum != settings.photoAlbum { refreshPhoto() }
        if old.waitingFile != settings.waitingFile { refreshWaiting() }
        if old.pollIntervalSeconds != settings.pollIntervalSeconds, phase != .firstRun { watchBoards() }
        if old.stintCommand != settings.stintCommand { Task { await refreshDay() } }
        if old.restoreWindowHours != settings.restoreWindowHours, pushed.last == .done { Task { await loadDone() } }
    }

    // MARK: numbers

    func setNumber(_ setting: NumberSetting, _ value: Int?, label: String) {
        guard let value else { return refuseRange(setting, label: label) }
        do throws(NumberSetting.Refusal) {
            try setting.check(value, in: settings)
            set(setting.key, value, label: label)
        } catch {
            switch error {
            case .range: refuseRange(setting, label: label)
            case .breakLength(let threshold): refuseSetting(setting.key, TX("settings.refuse.break", ["threshold": String(threshold)]))
            }
        }
    }

    func refuseRange(_ setting: NumberSetting, label: String) {
        refuseSetting(setting.key, TX("settings.refuse.range", ["setting": label, "min": String(setting.range.lowerBound), "max": String(setting.range.upperBound)]))
    }

    // MARK: quadrants

    func saveQuadrants(_ row: String, _ change: () throws(QuadrantRules.Refusal) -> [Quadrant]) {
        do throws(QuadrantRules.Refusal) {
            let raw = QuadrantRules.raw(try change())
            let json = JSONRead.data(raw, pretty: false) ?? Data()
            Task { await saveSetting(row, label: TX("settings.tab.quadrants")) { $0["quadrants"] = JSONRead.any(json) } }
        } catch {
            switch error {
            case .quadrants: refuseSetting(row, TX("settings.refuse.quadrantMax"))
            case .home: refuseSetting(row, TX("settings.refuse.home"))
            case .label: refuseSetting(row, TX("settings.refuse.quadrantLabel"))
            }
        }
    }

    func renameQuadrant(_ key: String, _ label: String) {
        let list = settings.quadrants
        saveQuadrants("quadrant:\(key)") { () throws(QuadrantRules.Refusal) in
            guard (1...30).contains(label.count) else { throw .label }
            return list.map { $0.key == key ? Quadrant(key: key, label: label, onHome: $0.onHome) : $0 }
        }
    }

    func setOnHome(_ key: String, _ on: Bool) {
        let list = settings.quadrants
        saveQuadrants("quadrant:\(key)") { () throws(QuadrantRules.Refusal) in try QuadrantRules.setting(home: on, for: key, in: list) }
    }

    func addQuadrant(_ label: String) {
        let list = settings.quadrants
        saveQuadrants("quadrants") { () throws(QuadrantRules.Refusal) in try QuadrantRules.adding(label: label, onHome: false, to: list) }
    }

    func removeQuadrant(_ key: String) {
        let left = settings.quadrants.filter { $0.key != key }
        guard !left.isEmpty else { return }
        saveQuadrants("quadrant:\(key)") { () throws(QuadrantRules.Refusal) in
            guard left.contains(where: \.onHome) else { throw .home }
            return left
        }
    }

    // MARK: storage

    func passingLeft(_ count: Int, _ key: String, _ values: [String: String] = [:]) {
        guard count > 0 else { return }
        passing("entriesLeftDay", TX("\(key).\(count == 1 ? "one" : "other")", values.merging(["count": String(count)]) { a, _ in a }))
    }

    func setShown(_ board: Board, _ shown: Bool) {
        guard let kind = settings.backend else { return }
        let id = board.id, row = "board:\(id)"
        Task {
            let result: Result<(Int, [Notice], AppScheduler.Reason, Settings, [LogEvent]), any Error> = await stateWorker.run { [seams] in
                let tools = DayTools(seams)
                do {
                    let r = try tools.planner.setHidden(!shown, board: id, kind: kind)
                    return .success((r.left, r.removal.notices, AppScheduler.reason(tools.engine.lastAnswer), tools.state.readSettings(), tools.engine.events))
                } catch { return .failure(error) }
            }
            switch result {
            case .success(let (left, notices, reason, new, events)):
                if let failure = settingFailures[row] { dropFailure(failure) }
                settings = new
                log(events + [LogEvent(event: shown ? "boardShown" : "boardHidden", boardId: id)])
                noticeEffects([], notices, reason, request: TX("request.stop"))
                passingLeft(left, "notice.entriesLeft.untick", ["board": board.title])
                await refreshDay()
                if pushed.last == .done { await loadDone() }
            case .failure(let error):
                failSetting(row, label: TX("settings.boards.shown"), error) { self.setShown(board, shown) }
            }
        }
    }

    /// Whether a failed save of a task waits: then the backend stays (AD-39).
    var taskSaveWaits: Bool {
        !pending.isEmpty || capture.saving || capture.failure != nil || failures.contains { if case .task = $0.kind { return true }; return false }
    }

    /// The storage radio group: a KB needs its folder, and its write command when none is set yet.
    func chooseBackend(_ kind: BackendKind) async {
        guard kind != settings.backend else { return }
        guard !taskSaveWaits else { return refuseSetting("backend", TX("settings.refuse.switch")) }
        if kind == .folder {
            guard makeICloudFolder() else { return }
            await switchBackend(.folder, folder: seams.iCloudFolder.path)
        } else {
            await chooseFolder(for: .kb)
        }
    }

    func chooseFolder(for kind: BackendKind) async {
        guard !taskSaveWaits else { return refuseSetting("backend", TX("settings.refuse.switch")) }
        guard let url = await surfaces?.pickFolder(startingAt: nil) else { return }
        if kind == .kb, !isKB(url) { return refuseSetting("backend", TX("first.notKB", ["folder": url.path])) }
        if kind == .kb, settings.kbWriteCommand == nil {
            await chooseCommand("kbWriteCommand")
            guard settings.kbWriteCommand != nil else { return }
        }
        await switchBackend(kind, folder: url.path)
    }

    func isKB(_ url: URL) -> Bool { FileManager.default.fileExists(atPath: url.appendingPathComponent("boards.json").path) }

    func makeICloudFolder() -> Bool {
        (try? FileManager.default.createDirectory(at: seams.iCloudFolder, withIntermediateDirectories: true)) != nil
    }

    func switchBackend(_ kind: BackendKind, folder: String) async {
        let result: Result<(Bool, Int, [Notice], AppScheduler.Reason, Settings, [LogEvent]), any Error> = await stateWorker.run { [seams] in
            let tools = DayTools(seams)
            do {
                let r = try tools.planner.setBackend(kind, folder: folder, writeCommand: nil)
                return .success((r.switched, r.left, r.removal.notices, AppScheduler.reason(tools.engine.lastAnswer), tools.state.readSettings(), tools.engine.events))
            } catch { return .failure(error) }
        }
        switch result {
        case .success(let (switched, left, notices, reason, new, events)):
            settings = new
            settingRefusals["backend"] = nil
            if let failure = settingFailures["backend"] { dropFailure(failure) }
            log(events + (switched ? [LogEvent(event: "backendSwitched", error: kind.rawValue)] : []))
            noticeEffects([], notices, reason, request: TX("request.stop"))
            passingLeft(left, "notice.entriesLeft.backend")
            clearNotices(kind: "newerVersion")
            clearNotices(kind: "boardsListUnreadable")
            boardId = nil
            pushed = []
            await loadAll(force: true)
        case .failure(let error):
            failSetting("backend", label: TX("settings.backend"), error) { [weak self] in Task { await self?.switchBackend(kind, folder: folder) } }
        }
    }

    // MARK: command paths

    /// Operator patch (23 Dec 2026): the folder Claude Code starts in for "Send to Claude".
    func chooseHandoffFolder() async {
        guard let url = await surfaces?.pickFolder(startingAt: URL(fileURLWithPath: settings.handoffStart)) else { return }
        let path = url.path
        _ = await saveSetting("handoffFolder", label: TX("settings.handoffFolder")) { $0["handoffFolder"] = path }
    }

    func chooseCommand(_ key: String) async {
        guard let url = await surfaces?.pickFile() else { return }
        await setCommand(key, url.path)
    }

    func setCommand(_ key: String, _ path: String) async {
        guard CommandTrust.check(path) == .trusted else {
            log([LogEvent(event: "commandUntrusted", error: key)])
            return refuseSetting(key, TX("settings.refuse.untrusted", ["file": path]))
        }
        if await saveSetting(key, label: TX(key == "stintCommand" ? "settings.stintCommand" : "settings.kbCommand"), { $0[key] = path }) {
            log([LogEvent(event: "commandPathSet", error: key)])
            clearNotice(key: "command:\(key)")
        }
    }

    // MARK: home, calendars, capture, login

    func setPlace(_ name: String) async {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name != settings.weatherPlace.name else { return }
        guard let body = try? await extras.network(seams).geocode(name), let place = Geocoding.parse(body) else {
            return refuseSetting("weatherPlace", TX("settings.refuse.place", ["place": name]))
        }
        await saveSetting("weatherPlace", label: TX("settings.weatherPlace")) {
            $0["weatherPlace"] = ["name": place.name, "latitude": place.latitude, "longitude": place.longitude] as [String: Any]
        }
    }

    func loadAlbums() async {
        if seams.isTest || extras.photoLibrary(seams).access == .granted { albums = await extras.photoLibrary(seams).albums() }
    }

    func choosePhotoSource(_ source: PhotoSource) async {
        if source == .photos { _ = await extras.photoLibrary(seams).requestAccess() }
        set("photoSource", source.rawValue, label: TX("settings.photoSource"))
        await loadAlbums()
    }

    func setAlbum(_ name: String) async {
        let now = await extras.photoLibrary(seams).albums()
        guard now.contains(name) else {
            albums = now
            return refuseSetting("photoAlbum", TX("settings.refuse.album", ["album": name]))
        }
        await saveSetting("photoAlbum", label: TX("settings.album")) { $0["photoAlbum"] = name }
    }

    func isShown(_ calendar: CalendarInfo) -> Bool { settings.calendars.map { $0.contains(calendar.id) || $0.contains(calendar.title) } ?? true }

    func setCalendar(_ calendar: CalendarInfo, _ on: Bool) {
        let list = calendarSource.calendars()
        guard list.contains(calendar) else {
            calendarsList = list
            return refuseSetting("calendars", TX("settings.refuse.calendar", ["calendar": calendar.title]))
        }
        var ids = list.filter(isShown).map(\.id).filter { $0 != calendar.id }
        if on { ids.append(calendar.id) }
        saveCalendars(ids, from: list)
    }

    func saveCalendars(_ ids: [String], from list: [CalendarInfo]) {
        let names = Dictionary(list.filter { ids.contains($0.id) }.map { ($0.id, $0.title) }, uniquingKeysWith: { a, _ in a })
        Task {
            await saveSetting("calendars", label: TX("settings.calendars")) {
                $0["calendars"] = ids
                $0["calendarNames"] = names
            }
        }
    }

    func setInclusion(_ on: Bool) {
        Task {
            if on { _ = await calendarSource.requestAccess() }
            // no choice yet: the default calendar of macOS is the first choice (FD of the first run)
            let first = on && settings.calendars == nil ? calendarSource.defaultCalendarId() : nil
            let name = first.flatMap { id in calendarSource.calendars().first { $0.id == id }?.title }
            await saveSetting("calendarInclusion", label: TX("settings.calendar")) {
                $0["calendarInclusion"] = on
                if let first {
                    $0["calendars"] = [first]
                    if let name { $0["calendarNames"] = [first: name] }
                }
            }
            refreshCalendar()
        }
    }

    /// A combination another app holds is refused and the old one stays (US-19 AC2).
    func setHotkey(_ hotkey: Hotkey) async {
        guard hotkey != settings.hotkey || !hotkeyActive else { return }
        guard surfaces?.hotkeyRegister(hotkey) ?? false else {
            _ = surfaces?.hotkeyRegister(settings.hotkey)
            return refuseSetting("captureHotkey", TX("settings.refuse.hotkey", ["hotkey": hotkey.label]))
        }
        hotkeyActive = true
        clearNotices(kind: "hotkeyNotRegistered")
        await saveSetting("captureHotkey", label: TX("settings.hotkey")) {
            $0["captureHotkey"] = ["keyCode": hotkey.keyCode, "modifiers": hotkey.modifiers, "key": hotkey.key] as [String: Any]
        }
    }

    func registerHotkey() {
        hotkeyActive = surfaces?.hotkeyRegister(settings.hotkey) ?? true
        clearNotices(kind: "hotkeyNotRegistered")
        if !hotkeyActive {
            raise(NoticeItem(key: "hotkey", kind: "hotkeyNotRegistered", text: TX("notice.hotkey", ["hotkey": settings.hotkey.label]), level: .warning, life: .sticky,
                             actions: [.openSettings(.capture)]))
        }
    }

    func setLoginItem(_ on: Bool) {
        if LoginItem.set(on, seams) {
            loginItem = on
            set("loginItem", on, label: TX("settings.loginItem"))
        } else {
            loginItem = LoginItem.isOn(seams)
            failSetting("loginItem", label: TX("settings.loginItem"), StateError.writeFailed("loginItem")) { [weak self] in self?.setLoginItem(on) }
        }
    }
}

/// Launch at login (AD-37). In test mode it is a line in the stand-in folder and a flag of the state folder.
enum LoginItem {
    static func flag(_ seams: Seams) -> URL { seams.stateRoot.appendingPathComponent("login-item") }

    static func isOn(_ seams: Seams) -> Bool {
        seams.isTest ? FileManager.default.fileExists(atPath: flag(seams).path) : SMAppService.mainApp.status == .enabled
    }

    static func set(_ on: Bool, _ seams: Seams) -> Bool {
        if seams.isTest {
            seams.record("login-item.jsonl", ["kind": "loginItem", "on": on])
            if on { return FileManager.default.createFile(atPath: flag(seams).path, contents: Data()) }
            try? FileManager.default.removeItem(at: flag(seams))
            return true
        }
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            return true
        } catch { return false }
    }
}
