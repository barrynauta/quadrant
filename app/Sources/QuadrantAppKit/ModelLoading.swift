import AppKit
import QuadrantCore
import QuadrantSystem

/// Launch, reading, watching and the storage states.
extension AppModel {
    static let version = "1.0.0"

    public func start() async {
        let (first, reset) = await stateWorker.run { [seams] in
            let state = DayTools(seams).state
            return (state.readSettings(), state.takeNotices().contains { $0.kind == "stateReset" })
        }
        settings = first
        if reset {
            raise(NoticeItem(key: "stateReset:settings", kind: "stateReset", text: TX("notice.stateReset", ["file": "settings.json"]), level: .warning, life: .sticky))
            log([LogEvent(event: "stateReset", error: "settings.json")])
        }
        surfaces?.applyTheme(settings.theme)
        loginItem = LoginItem.isOn(seams)
        log([LogEvent(event: "started", version: Self.version)])
        observeSystem()
        await watchState()
        registerHotkey()
        if settings.backend == nil, !settings.firstRunOpen, await setUpDefaults() {
            await loadAll() // CR-01: ready at once, no first-run questions
        } else if settings.backend == nil || settings.firstRunOpen {
            firstRun.resume(settings)
            phase = .firstRun
            surfaces?.openWindow()
        } else {
            await loadAll()
        }
        startExtras()
    }

    /// Everything read again: launch, wake, manual refresh.
    func loadAll(force: Bool = false) async {
        await reload(force: force)
        await refreshDay()
        refreshCalendar()
    }

    func refresh() {
        Task {
            extras.photoKey = "" // asked for by hand: a missing picture or weather is tried again
            extras.weatherAsked = nil
            await loadAll(force: true)
            if pushed.last == .done { await loadDone() }
            refreshExtras()
        }
    }

    func reload(force: Bool = false) async {
        let started = ContinuousClock.now
        let load = await readWorker.run { [cache] in cache.load(force: force) }
        apply(load)
        if let seen = changeSeenAt, !load.changed.isEmpty {
            changeSeenAt = nil
            Timing.record("outsideChange", since: seen, seams)
        }
        if force { Timing.record("refresh", since: started, seams) }
    }

    func apply(_ load: BoardCache.Load) {
        readClock()
        settings = load.settings
        noticeStateFiles(load)
        if let error = load.error { return storageProblem(error) }
        pulse.cancel(.storage)
        storageRetryStarted = nil
        clearNotices(kind: "boardsListUnreadable")
        dismissed.remove("boardsList")
        boards = load.boards
        contents = load.contents
        if phase != .firstRun { phase = boards.isEmpty ? .noBoards(folder: settings.folder ?? "") : .ready }
        settleOutsideChanges()
        noteCopies()
        noteDownloads()
        settleIds(load)
        watchBoards()
        syncDayWithBoards()
        firstLoadDone()
    }

    func firstLoadDone() {
        guard !firstRowSeen else { return }
        firstRowSeen = true
        Timing.record("launchToLoaded", since: launchedAt, seams)
    }

    func noticeStateFiles(_ load: BoardCache.Load) {
        for n in load.notices where n.kind == "stateReset" {
            raise(NoticeItem(key: "stateReset:settings", kind: "stateReset", text: TX("notice.stateReset", ["file": "settings.json"]), level: .warning, life: .sticky))
        }
        log(load.events)
        for board in load.boards { newer(board.file.lastPathComponent, load.contents[board.id]?.readOnly == true) }
        newer("settings.json", load.settings.schema > 1)
    }

    /// A card for a file of a newer version; it goes when the file is normal again.
    private func newer(_ file: String, _ isNewer: Bool) {
        if isNewer { return noticeNewer(file: file) }
        clearNotice(key: "newer:\(file)")
        dismissed.remove("newer:\(file)")
    }

    func noticeNewer(file: String) {
        let key = "newer:\(file)"
        guard !dismissed.contains(key), !notices.contains(where: { $0.key == key }) else { return }
        raise(NoticeItem(key: key, kind: "newerVersion", text: TX("notice.newerVersion", ["file": file]), level: .warning, life: .sticky))
    }

    // MARK: storage states (V7)

    func storageProblem(_ error: StoreError) {
        switch error {
        case .notConfigured:
            guard phase != .firstRun else { return }
            firstRun.resume(settings)
            phase = .firstRun
            surfaces?.openWindow()
        case .folderGone(let folder): folderGone(folder)
        default:
            // the last good list of boards stays (2-V10)
            if phase == .loading { phase = boards.isEmpty ? .noBoards(folder: settings.folder ?? "") : .ready }
            if !dismissed.contains("boardsList"), !notices.contains(where: { $0.kind == "boardsListUnreadable" }) {
                raise(NoticeItem(key: "boardsList", kind: "boardsListUnreadable", text: TX("notice.boardsListUnreadable"), level: .error, life: .sticky))
            }
            watchBoards()
        }
    }

    /// A saved folder that is gone may still appear (a disk that mounts late): tried every 5 s for 60 s.
    func folderGone(_ folder: String) {
        let started = storageRetryStarted ?? (now, ContinuousClock.now)
        storageRetryStarted = started
        let limit = settings.folderWaitSeconds
        let passed = max(now.timeIntervalSince(started.clock), Double((ContinuousClock.now - started.real).components.seconds))
        if settings.backend == .folder, folder.contains("com~apple~CloudDocs"), FileManager.default.ubiquityIdentityToken == nil {
            phase = .iCloudOff(folder: folder)
        } else if passed >= limit {
            phase = .folderGone(folder: folder)
        } else {
            phase = .loading
        }
        // after the wait only the poll of 5 s goes on: a due time in the past would fire at once, again and again
        pulse.set(.storage, at: passed >= limit ? nil : started.clock.addingTimeInterval(limit), after: min(5, max(0.5, limit / 4))) { [weak self] in
            Task { await self?.reload() }
        }
    }

    func chooseFolderAgain() async {
        guard let url = await surfaces?.pickFolder(startingAt: nil) else { return }
        let kind = settings.backend ?? (isKB(url) ? .kb : .folder)
        // the same rules as in the settings: a KB folder needs boards.json, and no unsaved change waits
        if kind == .kb, !isKB(url) { return passing("refused", TX("first.notKB", ["folder": url.path])) }
        guard !taskSaveWaits else { return passing("refused", TX("settings.refuse.switch")) }
        await switchBackend(kind, folder: url.path)
        storageRetryStarted = nil
        await loadAll(force: true)
    }

    // MARK: outside changes

    /// Applies what other programs changed to failed saves that wait, to typed text and to the open item.
    func settleOutsideChanges() {
        let stored = Dictionary(boards.flatMap { contents[$0.id]?.tasks ?? [] }.compactMap { t in t.id.map { ($0, t) } }, uniquingKeysWith: { a, _ in a })
        for failure in failures {
            guard let id = failure.taskId, let base = failure.baseHash, let task = stored[id], !isSaving(task),
                  ledger.current(base) != task.hash else { continue }
            dropFailure(failure.id)
            guard !failure.isStored(task) else { continue }
            Task { noticeOutsideChange(title: task.title, writer: await seen(task, id), taskId: id) }
        }
        settleDrafts()
        settleOpenItems()
    }

    private func seen(_ task: TaskItem, _ id: String) async -> String? {
        if let name = await writer(of: task) { return name }
        return await newWriter(id)
    }

    func writer(of task: TaskItem) async -> String? {
        guard let id = task.id else { return nil }
        let hash = task.hash
        return await writer(id) { $0 == hash }
    }

    /// The program of the newest write of a task that left the wanted hash. A program logs its write just
    /// after the board file, so the log is read again for half a second.
    func writer(_ id: String, _ wanted: @escaping @Sendable (String?) -> Bool) async -> String? {
        let root = seams.stateRoot
        for _ in 0..<6 {
            let found = await stateWorker.run { EventLog(stateRoot: root).read(limit: 500).first { $0.taskId == id && $0.event == "write" && wanted($0.hash) }?.source }
            if let found { return found }
            try? await Task.sleep(for: .milliseconds(100))
        }
        return nil
    }

    /// The program that logged a write of the task after the user's change was sent, when no logged hash fits.
    func newWriter(_ id: String) async -> String? {
        guard let known = extras.lastWrites[id] else { return nil }
        let root = seams.stateRoot
        return await stateWorker.run { EventLog(stateRoot: root).read(limit: 500).filter { $0.taskId == id && $0.event == "write" }.prefix { $0 != known }.first { $0.source != "app" }?.source }
    }

    func settleIds(_ load: BoardCache.Load) {
        guard load.needsIds, idRunHash != load.idKey else { return }
        idRunHash = load.idKey
        let runner = seams.runner(settings)
        Task {
            let done = await writeWorker.run { (try? runner.run(["list"])) != nil }
            if !done { idRunHash = nil } // busy: asked again at the next poll
            await reload()
        }
    }

    // MARK: watching

    var watchedFolders: [URL] {
        guard let folder = settings.folder else { return [] }
        return Array(Set([URL(fileURLWithPath: folder, isDirectory: true)] + boards.map { $0.file.deletingLastPathComponent() })).sorted { $0.path < $1.path }
    }

    func watchBoards() {
        pulse.set(.boards, at: now.addingTimeInterval(Double(settings.pollIntervalSeconds)), after: Double(settings.pollIntervalSeconds)) { [weak self] in
            Task { await self?.reload(force: true) }
        }
        let folders = watchedFolders
        guard folders != extras.watched, seams.value("QUADRANT_WATCH") != "off" else { return }
        extras.watched = folders
        let ok = seams.value("QUADRANT_WATCH") != "fail" && folderEvents.start(folders) { [weak self] in
            Task { @MainActor in
                self?.changeSeenAt = self?.changeSeenAt ?? ContinuousClock.now
                await self?.reload()
            }
        }
        if !ok { log([LogEvent(event: "watcherFellBackToPolling")]) }
    }

    /// The calendar of the tests is a file; a change of it is a change in macOS Calendar (US-12 AC7).
    private var calendarFixture: URL? { seams.value("QUADRANT_CALENDAR_FIXTURE").flatMap { $0.hasPrefix("/") ? URL(fileURLWithPath: $0) : nil } }

    func watchState() async {
        try? FileManager.default.createDirectory(at: seams.stateRoot, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let folders = Array(Set([seams.stateRoot, seams.stintStatus.deletingLastPathComponent()] + [calendarFixture?.deletingLastPathComponent()].compactMap(\.self)))
        extras.stateHashes = await stateHashes() // read before the watch starts: the first change after the launch counts too
        _ = stateEvents.start(folders) { [weak self] in Task { @MainActor in await self?.stateChanged() } }
        if let file = seams.clockFile { watchClockFile(file) }
        if let clock = seams.clock as? JumpClock { watch(clock) }
    }

    private func stateHashes() async -> [String] {
        let files = [seams.stateRoot.appendingPathComponent("settings.json"), seams.stateRoot.appendingPathComponent("day.json"), seams.stintStatus]
            + [calendarFixture].compactMap(\.self)
        return await readWorker.run { files.map { (try? Data(contentsOf: $0)).map(TaskHash.of(data:)) ?? "" } }
    }

    /// Only a real change of the three files counts; this app's own log and cache writes do not.
    func stateChanged() async {
        let hashes = await stateHashes()
        let old = extras.stateHashes
        extras.stateHashes = hashes
        guard !old.isEmpty, old != hashes else { return }
        if old[0] != hashes[0], phase != .firstRun { await reload() }
        if old.count > 3, old[3] != hashes[3] { refreshCalendar() }
        if old[1] != hashes[1] || old[2] != hashes[2] { await refreshDay() }
    }

    /// The test clock is a file: a change of it is a clock change of the Mac.
    func watchClockFile(_ path: String) {
        extras.clockText = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
        Task { [weak self] in
            while let self {
                try? await Task.sleep(for: .milliseconds(200))
                let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
                if text != self.extras.clockText, !text.isEmpty {
                    self.extras.clockText = text
                    self.clockChanged()
                }
            }
        }
    }

    /// The clock of a test jumps when its file is written (E6): the same as a moved clock or zone of the Mac.
    func watch(_ clock: JumpClock) {
        Task { [weak self] in
            while self != nil {
                try? await Task.sleep(for: .milliseconds(100))
                if clock.sync() { self?.clockChanged() }
            }
        }
    }

    func observeSystem() {
        let changed: @Sendable (Notification) -> Void = { [weak self] _ in
            Task { @MainActor in
                (self?.seams.clock as? JumpClock)?.sync()
                NSTimeZone.resetSystemTimeZone()
                self?.clockChanged()
            }
        }
        observers.append(NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main, using: changed))
        if seams.isTest { // a test plays sleep and wake (E6); going to sleep needs no work, as with the real one
            observers.append(DistributedRelay("be.nauta.quadrant.test.didWake", changed))
        }
        for name in [Notification.Name.NSSystemClockDidChange, .NSSystemTimeZoneDidChange, .NSCalendarDayChanged] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main, using: changed))
        }
        observers += calendarSource.watch { [weak self] in Task { @MainActor in self?.refreshCalendar() } }
    }

    /// Wake, a new day, another zone or a moved clock: the same pass as at launch (3.4, P7).
    func clockChanged() {
        timePassed()
        pulse.check()
        guard phase != .firstRun else { return }
        Task {
            await loadAll()
            refreshExtras()
        }
    }

    /// The views redraw with the new time; the day view follows today when it showed today.
    func timePassed() {
        readClock()
        if followsToday, dayDate != today {
            dayDate = today
            refreshPhoto()
            refreshCalendar()
        }
    }

    // MARK: files that look like copies (SF6)

    func noteCopies() {
        guard settings.backend == .folder, let folder = settings.folder else { return clearNotices(kind: "conflictCopy") }
        let url = URL(fileURLWithPath: folder, isDirectory: true)
        let files = BoardCatalog(kind: .folder, folder: url).copyFiles(settings: settings)
        let copies = files.filter { $0.answer == "copy" }
        notices.removeAll { n in n.kind == "conflictCopy" && !copies.contains { n.key == "copy:\($0.file)" } }
        for c in copies where !dismissed.contains("copy:\(c.file)") && !notices.contains(where: { $0.key == "copy:\(c.file)" }) {
            raise(NoticeItem(key: "copy:\(c.file)", kind: "conflictCopy", text: TX("notice.conflictCopy", ["board": c.board, "file": c.file]),
                             level: .warning, life: .sticky, actions: [.showInFinder(url.appendingPathComponent(c.file))]))
        }
        for c in files where c.answer == nil && !askedCopies.contains(c.file) {
            askedCopies.insert(c.file)
            copyQuestions.append((c.board, c.file))
        }
        if surfaceVisible { askCopies() }
    }

    /// Asked when a surface is open, once per file; the answer is a setting.
    func askCopies() {
        guard let question = copyQuestions.first else { return }
        copyQuestions.removeFirst()
        Task {
            guard let isCopy = await surfaces?.askCopyQuestion(board: question.board, file: question.file) else { return }
            await saveSetting("copyAnswers", label: question.file) { raw in
                var answers = raw["copyAnswers"] as? [String: Any] ?? [:]
                answers[question.file] = isCopy ? "copy" : "board"
                raw["copyAnswers"] = answers
            }
            await reload(force: true)
            askCopies()
        }
    }

    // MARK: iCloud downloads

    func noteDownloads() {
        for board in boards {
            guard contents[board.id]?.health == .downloading else { extras.downloads[board.id] = nil; continue }
            if extras.downloads[board.id] == nil { startDownload(board) }
            if isOffline(board.id) { contents[board.id]?.health = .notAvailableOffline }
        }
        if !extras.downloads.isEmpty { pulse.set(.downloads, at: now.addingTimeInterval(30), after: 5) { [weak self] in Task { await self?.reload() } } }
    }

    func startDownload(_ board: Board) {
        extras.downloads[board.id] = now
        try? FileManager.default.startDownloadingUbiquitousItem(at: board.file)
    }

    func isOffline(_ id: String) -> Bool { extras.downloads[id].map { now.timeIntervalSince($0) >= 30 } ?? false }

    func retryDownload(_ board: Board) {
        startDownload(board)
        contents[board.id]?.health = .downloading
    }

    // MARK: the event log

    func log(_ events: [LogEvent]) {
        guard !events.isEmpty else { return }
        Task { await logNow(events) }
    }

    func logNow(_ events: [LogEvent]) async {
        await stateWorker.run { [seams] in
            let state = StateStore(root: seams.stateRoot, clock: seams.clock)
            let log = EventLog(stateRoot: seams.stateRoot)
            var failed = 0
            defer { if failed > 0 { _ = try? state.updateDay(wait: 2) { [failed] in $0.failedLogAppends += failed } } }
            let locked: Void? = try? state.withLock(wait: 2) {
                for var e in events {
                    e.t = e.t ?? seams.clock.now
                    e.source = e.source ?? "app"
                    if !log.append(e, zone: seams.clock.zone) { failed += 1 }
                }
            }
            if locked == nil { failed = events.count }
        }
    }
}

/// A distributed notification that also arrives while the app is not the active one.
final class DistributedRelay: NSObject {
    private let body: @Sendable (Notification) -> Void

    init(_ name: String, _ body: @escaping @Sendable (Notification) -> Void) {
        self.body = body
        super.init()
        DistributedNotificationCenter.default().addObserver(self, selector: #selector(arrived), name: .init(name), object: nil, suspensionBehavior: .deliverImmediately)
    }

    @objc private func arrived(_ note: Notification) { body(note) }
}
