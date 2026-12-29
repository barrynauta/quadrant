import AppKit
import Observation
import QuadrantCore
import QuadrantSystem

enum MainView: String, CaseIterable, Sendable { case home, matrix, day }
enum SettingsTab: String, CaseIterable, Sendable { case general, boards, quadrants, home, day, capture }

/// Names one task on screen: by id, or by board and hash while it has none.
struct TaskRef: Hashable, Sendable {
    var id: String?
    var board: String
    var hash: String

    init(_ t: TaskItem) {
        id = t.id
        board = t.id == nil ? t.boardId : ""
        hash = t.id == nil ? t.hash : ""
    }

    init(id: String) {
        self.id = id
        board = ""
        hash = ""
    }

    func matches(_ t: TaskItem) -> Bool { id != nil ? t.id == id : (t.id == nil && t.boardId == board && t.hash == hash) }
}

enum Pushed: Hashable { case item(TaskRef), done }

/// A change on its way to the KB: shown at its new place with the saving marker (P5).
struct PendingChange: Identifiable {
    var id = UUID()
    var ref: TaskRef
    var title: String
    var boards: [String]
    /// The `focus` arguments without `--expect`.
    var arguments: [String]
    var baseHash: String?
    /// What the view shows meanwhile; nil keeps the task as it is (done, restore).
    var shown: @Sendable (TaskItem) -> TaskItem
    /// The typed field this change came from, so a refused write keeps the typed text.
    var draft: DraftKey?
    /// The typed text that is being saved: text typed after it stays (US-09 AC19).
    var draftText: String?

    /// What the change sets; the newest change of one field of a task counts.
    var field: String {
        switch arguments.first ?? "" {
        case "done", "restore", "state": return "state"
        case "edit", "move": return arguments.first { $0.hasPrefix("--") } ?? ""
        case let other: return other
        }
    }
}

/// The window side of the app, set by the delegate.
@MainActor protocol Surfaces: AnyObject {
    func openSettings(_ tab: SettingsTab)
    func openWindow()
    func closePopover()
    func firstRunEnded()
    func quit()
    func pickFolder(startingAt: URL?) async -> URL?
    func pickFile() async -> URL?
    func askCopyQuestion(board: String, file: String) async -> Bool
    func askDeleteBoard(title: String) async -> Bool
    func hotkeyRegister(_ hotkey: Hotkey) -> Bool
    func showCapture()
    func closeCapture()
    func applyTheme(_ theme: ThemeChoice)
}

/// The one model of the app (P8): both surfaces show it, so closing or detaching keeps every edit.
@MainActor @Observable
public final class AppModel {
    enum Phase: Equatable { case loading, firstRun, ready, noBoards(folder: String), folderGone(folder: String), iCloudOff(folder: String) }

    let seams: Seams
    @ObservationIgnored weak var surfaces: (any Surfaces)?
    @ObservationIgnored let stateWorker = Worker("quadrant.state")
    @ObservationIgnored let writeWorker = Worker("quadrant.write")
    @ObservationIgnored let readWorker = Worker("quadrant.read")
    @ObservationIgnored let ledger = HashLedger()
    @ObservationIgnored let cache: BoardCache
    @ObservationIgnored let notifier: Notifier
    @ObservationIgnored let calendarSource: CalendarSource
    @ObservationIgnored var folderEvents: any FileEvents = FolderEvents()
    @ObservationIgnored var stateEvents: any FileEvents = FolderEvents()
    @ObservationIgnored let detector = BoardChangeDetector()
    @ObservationIgnored let pulse: Pulse
    @ObservationIgnored let launchedAt = ContinuousClock.now
    @ObservationIgnored var observers: [any NSObjectProtocol] = []

    // what is shown
    var phase = Phase.loading
    var now: Date
    var zone: TimeZone // kept, so a view redraws when only the time zone changed (US-01 AC9)
    var settings = Settings()
    var boards: [Board] = []
    var contents: [String: BoardContent] = [:]
    var plan = DayPlan()
    var timer = TimerView.none
    var view = MainView.home
    var pushed: [Pushed] = []
    var boardId: String?
    /// The settings row of a board that is being added or deleted (CR-N1).
    var boardChange: String?
    var showAllDates = false
    var collapsed: Set<String> = []
    var surfaceVisible = false
    var detached = false

    // changes and notices
    var pending: [PendingChange] = []
    var failures: [FailedAction] = []
    var notices: [NoticeItem] = []
    var noticesExpanded = false
    @ObservationIgnored var dismissed: Set<String> = []
    @ObservationIgnored var notified: Set<String> = []
    @ObservationIgnored var noticeClock: Task<Void, Never>?
    @ObservationIgnored let settling = Settling()

    // the item view
    var drafts: [DraftKey: Draft] = [:]
    var refusals: [DraftKey: String] = [:]
    var conflicts: [TaskRef: String] = [:]
    var goneItems: [TaskRef: GoneItem] = [:]
    var focusedDraft: DraftKey?
    var handoffBusy = false
    var handoffError: [TaskRef: String] = [:]
    @ObservationIgnored lazy var handoff = HandoffRunner(model: self)

    // the day view
    var dayDate: LocalDate
    var followsToday = true
    var dayEvents: [DayEvent] = []
    var calendarState = CalendarState.off
    var goneCalendars: [String] = []
    var savingEntries: Set<String> = []
    var movedEntries: [String: (date: LocalDate, start: Int, length: Int)] = [:]
    var editor: DayEditor?

    // the done view, home extras, settings, capture, first run
    var doneTasks: [TaskItem] = []
    var weather: WeatherReport?
    var weatherFailed = false // the tile shows it, so it is not in ExtrasState (US-02 AC15)
    var photo: NSImage?
    var photoCredit = false
    var photoCreditText = "" // CR-14: which source, under the photo
    var waiting: WaitingList? // CR-18
    var waitingUnreadable = false
    var waitingDone = WaitingDone()
    var waitingUndo: WaitingList.Item? // just ticked off: can be put back for a few seconds
    @ObservationIgnored var extras = ExtrasState()
    var settingRefusals: [String: String] = [:]
    var settingsReverted = 0 // counts the failed saves of a setting
    var settingFailures: [String: UUID] = [:]
    var settingsTab = SettingsTab.general
    var calendarsList: [CalendarInfo] = []
    var albums: [String] = []
    var hotkeyActive = true
    var loginItem = false
    var capture = CaptureState()
    var firstRun = FirstRunState()
    @ObservationIgnored var storageRetryStarted: (clock: Date, real: ContinuousClock.Instant)?
    @ObservationIgnored var idRunHash: String?
    @ObservationIgnored var askedCopies: Set<String> = []
    @ObservationIgnored var copyQuestions: [(board: String, file: String)] = []
    @ObservationIgnored var popoverOpenedAt: ContinuousClock.Instant?
    @ObservationIgnored var firstRowSeen = false
    @ObservationIgnored var changeSeenAt: ContinuousClock.Instant?

    public init(seams: Seams) {
        self.seams = seams
        now = seams.clock.now
        zone = seams.clock.zone
        dayDate = seams.clock.today
        cache = BoardCache(seams: seams)
        notifier = Notifier(seams: seams)
        calendarSource = CalendarSource(environment: seams.environment, allowSystem: !seams.isTest)
        pulse = Pulse(clock: seams.clock)
    }

    func readClock() {
        now = seams.clock.now
        if zone != seams.clock.zone { zone = seams.clock.zone }
    }
    var today: LocalDate { TimeMath.localDate(now, in: zone) }
    var formats: Formats { Formats(zone: zone, today: today) }
    var horizon: Horizon { showAllDates ? Horizon(days: nil) : settings.horizon }

    func isHidden(_ board: Board) -> Bool { settings.backend.map { settings.hiddenBoards(for: $0).contains(board.id) } ?? false }
    var shownBoards: [Board] { boards.filter { !isHidden($0) } }
    func title(ofBoard id: String) -> String { boards.first { $0.id == id }?.title ?? id }

    /// The board the matrix shows: the last choice, else the first shown board.
    var matrixBoard: Board? { shownBoards.first { $0.id == boardId } ?? shownBoards.first }

    /// Whether the app may write to a board (US-04 AC11).
    func isReadOnly(board id: String) -> Bool {
        guard let c = contents[id] else { return false }
        return c.readOnly || [.unreadable, .downloading, .notAvailableOffline].contains(c.health)
    }

    /// The open tasks of a board with the changes on their way applied.
    func tasks(of id: String) -> [TaskItem] {
        let stored = contents[id]?.tasks.filter { $0.state != .done } ?? []
        guard !pending.isEmpty else { return stored }
        var result = stored.map(shown).filter { $0.boardId == id }
        for change in pending where change.boards.count > 1 && change.boards.last == id && !result.contains(where: change.ref.matches) {
            if let task = storedTask(change.ref) { result.append(shown(task)) }
        }
        return result
    }

    func shown(_ task: TaskItem) -> TaskItem {
        pending.filter { $0.ref.matches(task) }.reduce(task) { $1.shown($0) }
    }

    func isSaving(_ task: TaskItem) -> Bool { pending.contains { $0.ref.matches(task) } }

    func storedTask(_ ref: TaskRef) -> TaskItem? {
        for board in boards { if let t = contents[board.id]?.tasks.first(where: ref.matches) { return t } }
        return nil
    }

    func task(_ ref: TaskRef) -> TaskItem? { storedTask(ref).map(shown) }

    /// Start of the task's entry on today's day, for the on-day chip (US-13 AC1).
    func onDayStart(_ task: TaskItem) -> Int? {
        guard let id = task.id else { return nil }
        return plan.entry(taskId: id, on: today)?.startMinute
    }

    // MARK: navigation

    func show(_ next: MainView) {
        guard view != next || !pushed.isEmpty else { return }
        view = next
        pushed = []
        viewChanged()
        if next == .day { refreshCalendar() }
    }

    func open(_ ref: TaskRef) {
        pushed.append(.item(ref))
        if let task = storedTask(ref) { extras.lastSeen[ref] = task }
        viewChanged()
    }

    func back() {
        if case .item(let ref)? = pushed.last {
            handoffError[ref] = nil
            if goneItems[ref] != nil { dropDrafts(of: ref); goneItems[ref] = nil }
        }
        _ = pushed.popLast()
        viewChanged()
    }

    func openDone() {
        if pushed.last != .done { pushed = [.done] }
        viewChanged()
        Task { await loadDone() }
    }

    func follow(_ link: DeepLink) {
        switch link {
        case .task(let id) where storedTask(TaskRef(id: id)) != nil: pushed = [.item(TaskRef(id: id))]
        default:
            view = .home
            pushed = []
        }
    }
}

/// Reads boards off the main actor and parses only files that changed.
final class BoardCache: @unchecked Sendable {
    struct Load: Sendable {
        var settings: Settings
        var boards: [Board] = []
        var contents: [String: BoardContent] = [:]
        var error: StoreError?
        var changed: [String] = []
        var events: [LogEvent] = []
        var notices: [Notice] = []
        var needsIds = false
        var idKey = ""
    }

    private struct Entry {
        var size: Int
        var modified: Date?
        var inode: Int
        var done: [Int] // size, time and inode of the done file: a task in both files shows its done copy (FD13)
        var content: BoardContent
    }

    private let seams: Seams
    private var entries: [String: Entry] = [:] // used on the read worker only

    init(seams: Seams) { self.seams = seams }

    func load(force: Bool) -> Load {
        let ws = seams.readingWorkspace()
        var load = Load(settings: ws.settings)
        do throws(StoreError) {
            load.boards = try ws.boards()
        } catch {
            load.error = error
            return load
        }
        load.notices = ws.notices
        for board in load.boards {
            let a = (try? FileManager.default.attributesOfItem(atPath: board.file.path)) ?? [:]
            let size = (a[.size] as? NSNumber)?.intValue ?? -1
            let modified = a[.modificationDate] as? Date
            let inode = (a[.systemFileNumber] as? NSNumber)?.intValue ?? 0
            let d = (try? FileManager.default.attributesOfItem(atPath: board.doneFile.path)) ?? [:]
            let done = [(d[.size] as? NSNumber)?.intValue ?? -1, (d[.systemFileNumber] as? NSNumber)?.intValue ?? 0,
                        Int(((d[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0) * 1000)]
            if !force, let old = entries[board.id], old.done == done, old.size == size, old.modified == modified, old.inode == inode, old.content.board == board,
               old.content.health != .downloading {
                load.contents[board.id] = old.content
                continue
            }
            let content = ws.content(of: board)
            if entries[board.id]?.content.fileHash != content.fileHash || entries[board.id] == nil { load.changed.append(board.id) }
            entries[board.id] = Entry(size: size, modified: modified, inode: inode, done: done, content: content)
            load.contents[board.id] = content
        }
        entries = entries.filter { key, _ in load.boards.contains { $0.id == key } }
        ws.flushFirstSeen() // a done line without a date keeps the time it was first seen (AD-13)
        load.events = ws.events // reported by the app: this workspace writes no log itself
        load.notices = ws.notices
        findMissingIds(&load)
        return load
    }

    /// Tasks without an id, or one id on two boards, are settled by one call to `focus` (AD-05, AD-06).
    private func findMissingIds(_ load: inout Load) {
        var seen: [String: String] = [:]
        for board in load.boards {
            // never for a board that is not shown: the app does not write there (US-34 AC2)
            guard let c = load.contents[board.id], !c.readOnly, !(load.settings.backend.map { load.settings.hiddenBoards(for: $0).contains(board.id) } ?? false) else { continue }
            for t in c.tasks where t.state != .done {
                guard let id = t.id else { load.needsIds = true; continue }
                if let other = seen[id], other != board.id { load.needsIds = true }
                seen[id] = board.id
            }
        }
        load.idKey = load.boards.compactMap { load.contents[$0.id]?.fileHash }.joined()
    }

    /// The tasks completed within the restore window on the shown boards, each once (US-08).
    func done(boards: [Board], windowHours: Int) -> [TaskItem] {
        let reader = BoardReader(zone: seams.clock.zone)
        var tasks: [TaskItem] = []
        for board in boards {
            let onBoard = entries[board.id]?.content.tasks ?? []
            let open = Set(onBoard.filter { $0.state != .done }.compactMap(\.id)) // a restore that stopped halfway (AD-06)
            tasks += onBoard.filter { $0.state == .done }
            tasks += reader.readDone(board).tasks.filter { !open.contains($0.id ?? "") }
        }
        return DoneList.build(tasks, now: seams.clock.now, windowHours: windowHours)
    }

    /// Which of these task ids a done file or a done line holds, with their titles.
    func completed(_ ids: Set<String>, boards: [Board]) -> [String: String] {
        let reader = BoardReader(zone: seams.clock.zone)
        var found: [String: String] = [:]
        for board in boards {
            for t in (entries[board.id]?.content.tasks ?? []) where t.state == .done { if let id = t.id, ids.contains(id) { found[id] = t.title } }
            guard found.count < ids.count else { break }
            for t in reader.readDone(board).tasks { if let id = t.id, ids.contains(id) { found[id] = t.title } }
        }
        return found
    }
}
