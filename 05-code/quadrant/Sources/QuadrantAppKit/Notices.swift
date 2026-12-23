import AppKit
import QuadrantCore

/// One notice card (pattern P2, ARCHITECTURE 6.9).
struct NoticeItem: Identifiable, Equatable {
    enum Level { case error, warning, info }
    enum Life { case sticky, untilSeen, passing }
    enum Action: Equatable { case retry, discard, showInFinder(URL), openSettings(SettingsTab) }

    let id = UUID()
    /// One notice per cause: a second one with the same key takes its place.
    var key: String
    var kind: String
    var text: String
    var level: Level
    var life: Life
    var actions: [Action] = []
    var failure: UUID?
    var missed: MissedNotice?
    var secondsSeen = 0.0

    static func == (a: NoticeItem, b: NoticeItem) -> Bool { a.id == b.id && a.actions == b.actions && a.text == b.text }
}

/// A change that was not stored: kept in memory only, with its two ways out (P5, AD-39).
struct FailedAction: Identifiable {
    enum Kind: Equatable { case task(title: String), day, setting(label: String) }
    let id: UUID
    var kind: Kind
    var taskId: String?
    /// What the change sets: a newer change of the same field takes its place.
    var field = ""
    var baseHash: String?
    var retryOffered = true
    var retry: @MainActor () -> Void
    var discard: @MainActor () -> Void
    /// True when the stored task already holds the change (a lost answer, US-06 AC10).
    var isStored: (TaskItem) -> Bool = { _ in false }
}

extension AppModel {
    static let passingSeconds = 8.0
    static let seenSeconds = 2.0

    /// Sticky notices that wait, for the mark of the menu bar icon (US-49 AC6).
    var waitingNotices: Int { notices.count { $0.life == .sticky || ($0.life == .untilSeen && $0.secondsSeen < Self.seenSeconds) } }

    func raise(_ notice: NoticeItem) {
        notices.removeAll { $0.key == notice.key }
        notices.insert(notice, at: 0)
        announce(notice.text)
        pulseNotices()
    }

    func announce(_ text: String) {
        seams.record("announcements.jsonl", ["kind": "announcement", "length": text.count])
        NSAccessibility.post(element: NSApp.mainWindow ?? NSApp as Any, notification: .announcementRequested,
                             userInfo: [.announcement: text, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }

    func clearNotices(kind: String) { notices.removeAll { $0.kind == kind } }
    func clearNotice(key: String) { notices.removeAll { $0.key == key } }

    func dismiss(_ notice: NoticeItem) {
        notices.removeAll { $0.id == notice.id }
        dismissed.insert(notice.key)
        if let missed = notice.missed {
            Task { _ = try? await stateWorker.run { [seams] in try DayTools(seams).state.updateDay(wait: 2) { $0.dismiss(missed: missed) } } }
        }
    }

    func act(_ action: NoticeItem.Action, on notice: NoticeItem) {
        switch action {
        case .retry: failures.first { $0.id == notice.failure }?.retry()
        case .discard: discardFailure(notice.failure)
        case .showInFinder(let url): NSWorkspace.shared.activateFileViewerSelecting([url])
        case .openSettings(let tab): surfaces?.openSettings(tab)
        }
    }

    func discardFailure(_ id: UUID?) {
        guard let failure = failures.first(where: { $0.id == id }) else { return }
        dropFailure(failure.id)
        failure.discard()
    }

    func dropFailure(_ id: UUID) {
        failures.removeAll { $0.id == id }
        notices.removeAll { $0.failure == id }
        settingFailures = settingFailures.filter { $0.value != id }
    }

    /// Keeps a failed change and shows its card.
    func keep(_ failure: FailedAction, text: String) {
        failures.removeAll { $0.id == failure.id }
        failures.append(failure)
        let kind: String
        switch failure.kind {
        case .task: kind = "failedWrite"
        case .day: kind = "failedDay"
        case .setting: kind = "failedSettings"
        }
        raise(NoticeItem(key: "failure:\(failure.id)", kind: kind, text: text, level: .error, life: .sticky,
                         actions: failure.retryOffered ? [.retry, .discard] : [.discard], failure: failure.id))
    }

    /// Up to three cards; a sticky one with actions is never the one that waits below the line.
    var shownNotices: [NoticeItem] {
        guard !noticesExpanded, notices.count > 3 else { return notices }
        let sticky = notices.filter { $0.life == .sticky && !$0.actions.isEmpty }
        let picked = Set((sticky + notices.filter { a in !sticky.contains { $0.id == a.id } }).prefix(3).map(\.id))
        return notices.filter { picked.contains($0.id) }
    }

    /// Counts the time cards are on screen: 2 s makes a card seen, 8 s ends a passing one (U10).
    func noticesSeen(for seconds: Double) {
        guard surfaceVisible else { return }
        let seen = Set(shownNotices.map(\.id))
        for i in notices.indices where seen.contains(notices[i].id) { notices[i].secondsSeen += seconds }
        notices.removeAll {
            // a card that must be seen was seen after 2 s; it stays readable as long as a passing one
            $0.life != .sticky && $0.secondsSeen >= Self.passingSeconds
        }
    }

    /// A passing card that was seen goes at the next view change.
    func viewChanged() { notices.removeAll { $0.life == .passing && $0.secondsSeen > 0 } }

    func pulseNotices() {
        guard noticeClock == nil, surfaceVisible, notices.contains(where: { $0.life != .sticky }) else { return }
        noticeClock = Task { [weak self] in
            while let self, self.surfaceVisible, self.notices.contains(where: { $0.life != .sticky }) {
                try? await Task.sleep(for: .milliseconds(500))
                self.noticesSeen(for: 0.5)
            }
            self?.noticeClock = nil
        }
    }

    // MARK: the notices by kind

    func noticeOutsideChange(title: String, writer: String?, taskId: String) {
        raise(NoticeItem(key: "outside:\(taskId)", kind: "outsideChangeWon",
                         text: TX("notice.outsideChange", ["title": title, "writer": writer ?? TX("notice.writer.unknown")]), level: .warning, life: .untilSeen))
    }

    func noticeStintFailed(request: String, reason: AppScheduler.Reason, title: String?, key: String) {
        let word: String
        switch reason {
        case .missing: word = TX("reason.missing")
        case .refused: word = TX("reason.refused")
        case .noAnswer: word = TX("reason.noAnswer")
        case .unreadable: word = TX("reason.unreadable")
        }
        raise(NoticeItem(key: key, kind: "stintRequestFailed", text: TX("notice.stintFailed", ["request": request, "reason": word]), level: .error, life: .sticky))
        if reason == .missing {
            raise(NoticeItem(key: "stintMissing", kind: "stintMissing", text: TX("notice.stintMissing"), level: .warning, life: .sticky))
            notify(key: key, title: TX("notif.stintMissing.title"), body: title.map { TX("notif.stintMissing.body", ["title": $0]) } ?? TX("notif.stintFailed.body", ["request": request]))
        } else {
            notify(key: key, title: TX("notif.stintFailed.title"), body: TX("notif.stintFailed.body", ["request": request]))
        }
    }

    func noticeMissed(_ missed: MissedNotice, isNew: Bool) {
        let times = ["title": missed.title, "start": formats.time(minute: missed.start), "end": formats.time(minute: missed.end)]
        let key = "missed:\(missed.entryId):\(missed.date):\(missed.start)"
        guard !notices.contains(where: { $0.key == key }) else { return }
        raise(NoticeItem(key: key, kind: "missedSlot", text: TX("notice.missedSlot", times), level: .warning, life: .sticky, missed: missed))
        if isNew { notify(key: key, title: TX("notif.missed.title"), body: TX("notif.missed.body", times)) }
    }

    func noticeCommandMissing(setting: String, path: String, notTrusted: Bool) {
        let name = setting == "stintCommand" ? "Stint" : setting == "focus" ? "focus" : "KB write"
        raise(NoticeItem(key: "command:\(setting)", kind: "commandMissing",
                         text: TX(notTrusted ? "notice.commandNotTrusted" : "notice.commandMissing", ["command": name, "path": path]),
                         level: .error, life: .sticky, actions: [.openSettings(.boards)]))
    }

    func passing(_ kind: String, _ text: String) {
        raise(NoticeItem(key: "passing:\(text)", kind: kind, text: text, level: .info, life: .passing))
    }

    /// One quiet system notification per cause (D36, US-49 AC10).
    func notify(key: String, title: String, body: String, sound: Bool = false) {
        guard !notified.contains(key) else { return }
        notified.insert(key)
        notifier.send(title: title, body: body, key: key, sound: sound)
    }
}
