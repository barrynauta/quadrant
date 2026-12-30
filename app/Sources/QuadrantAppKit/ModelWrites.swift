import Foundation
import QuadrantCore
import QuadrantSystem

/// Changes to tasks: shown at once with the saving marker, stored by `focus`, never shown as saved before.
extension AppModel {
    func submit(_ wanted: PendingChange) {
        var change = wanted
        if let key = change.draft { change.draftText = drafts[key]?.text }
        pending.append(change)
        run(change)
    }

    private func run(_ change: PendingChange) {
        Task { await perform(change) }
    }

    func perform(_ change: PendingChange) async {
        let runner = seams.runner(settings)
        let ledger = ledger
        await rememberWrites(change)
        let triedBefore = failures.contains { $0.id == change.id }
        let (result, expected): (Result<FocusAnswer, StoreError>, String?) = await writeWorker.run {
            var arguments = change.arguments
            let expected = change.baseHash.map(ledger.current)
            if let expected { arguments.insert(contentsOf: ["--expect", expected], at: arguments.firstIndex(of: "--") ?? arguments.count) }
            do throws(StoreError) {
                let answer = try runner.run(arguments)
                ledger.add(old: change.baseHash.map(ledger.current), new: answer.task?.hash)
                return (.success(answer), expected)
            } catch {
                return (.failure(error), expected)
            }
        }
        switch result {
        case .success(let answer):
            await reload()
            pending.removeAll { $0.id == change.id }
            saved(change, answer)
            settleOutsideChanges()
            noticeEqualChange(change, answer, unlogged: answer.unchanged && !triedBefore && expected != answer.task?.hash)
        case .failure(let error):
            pending.removeAll { $0.id == change.id }
            failed(change, error)
        }
    }

    /// Where the event log stood for a task when its change was sent: what comes after it is new.
    private func rememberWrites(_ change: PendingChange) async {
        guard let id = change.ref.id else { return }
        let root = seams.stateRoot
        // not on a worker: a write must not wait for a slow pass there, nor be looked at after its turn came
        extras.lastWrites[id] = .some(await Task.detached { EventLog(stateRoot: root).read(limit: 500).first { $0.taskId == id && $0.event == "write" } }.value)
    }

    /// The change was stored already, as part of what another program wrote while the save waited: that program's
    /// version is the one that counts, and the user hears whose it is (US-11 AC5). unlogged: `focus` found the change
    /// stored already and this app did not do it, so without a log line it was another program (US-11 AC6).
    private func noticeEqualChange(_ change: PendingChange, _ answer: FocusAnswer, unlogged: Bool) {
        guard change.baseHash != nil, let id = change.ref.id, let hash = answer.task?.hash, let known = extras.lastWrites[id] else { return }
        let root = seams.stateRoot
        Task {
            for _ in 0..<6 { // a program logs its write just after the board file
                let new = await stateWorker.run { EventLog(stateRoot: root).read(limit: 500).filter { $0.taskId == id && $0.event == "write" }.prefix { $0 != known } }
                if new.contains(where: { $0.source == "app" }) { return } // this app's own write went through
                if let other = new.first(where: { $0.hash == hash }) { return noticeOutsideChange(title: answer.task?.title ?? change.title, writer: other.source, taskId: id) }
                try? await Task.sleep(for: .milliseconds(100))
            }
            if unlogged { noticeOutsideChange(title: answer.task?.title ?? change.title, writer: nil, taskId: id) }
        }
    }

    func saved(_ change: PendingChange, _ answer: FocusAnswer) {
        for failure in failures where failure.id == change.id || (failure.taskId != nil && failure.taskId == change.ref.id && failure.field == change.field) { dropFailure(failure.id) }
        clearNotice(key: "command:kbWriteCommand")
        clearNotice(key: "command:focus")
        if let key = change.draft {
            if drafts[key]?.text == change.draftText { drafts[key] = nil } else if let hash = storedTask(change.ref)?.hash { drafts[key]?.baseHash = hash }
        }
        if answer.gate == .changed, let task = answer.task {
            raise(NoticeItem(key: "gate:\(change.ref.id ?? change.title)", kind: "gateChanged", text: TX("notice.gateChanged", ["text": task.title]), level: .info, life: .untilSeen))
        }
        for n in answer.notices where n.kind == "stintRequestFailed" {
            noticeStintFailed(request: TX("request.stop"), reason: .refused, title: change.title, key: "stop:\(n.taskId ?? "")")
        }
        Task {
            await refreshDay()
            if pushed.last == .done { await loadDone() }
        }
    }

    func failed(_ change: PendingChange, _ error: StoreError) {
        dropFailure(change.id) // a second try that fails gets its own card again
        switch error {
        case .invalid(_, let message) where change.draft != nil:
            if let key = change.draft { refusals[key] = message }
            announce(message)
        case .conflict(_, _, let writer):
            conflicted(change, writer: writer)
        case .notFound, .boardNotFound:
            conflicted(change, writer: nil)
        case .boardGone(_, let board):
            passing("boardGone", TX("notice.boardGone", ["board": board, "title": change.title]))
        case .restoreWindowPassed:
            Task { await loadDone() }
        default:
            if case .commandMissing(let setting, let notTrusted) = error {
                noticeCommandMissing(setting: setting, path: setting == "focus" ? seams.focusCommand : settings.kbWriteCommand ?? "", notTrusted: notTrusted)
            }
            keepFailed(change, error)
        }
    }

    /// The outside change won: the view shows the stored task, typed text stays with the choice (US-06 AC6, US-09 AC15).
    func conflicted(_ change: PendingChange, writer: String?) {
        if let failure = failures.first(where: { $0.id == change.id }) { dropFailure(failure.id) }
        if change.draft != nil { conflicts[change.ref] = writer ?? TX("notice.writer.unknown") }
        if writer == nil, let id = change.ref.id {
            Task {
                let found = await newWriter(id)
                if let found, conflicts[change.ref] != nil { conflicts[change.ref] = found }
                noticeOutsideChange(title: change.title, writer: found, taskId: id)
            }
        } else {
            noticeOutsideChange(title: change.title, writer: writer, taskId: change.ref.id ?? change.title)
        }
        Task {
            await reload(force: true)
            if pushed.last == .done { await loadDone() }
        }
    }

    func reasonText(_ error: StoreError) -> String {
        switch error {
        case .timedOut(let seconds):
            let shown = seconds == settings.focusCallTimeoutSeconds ? seconds : settings.kbWriteTimeoutSeconds
            return TX("reason.timeout", ["seconds": String(Int(shown.rounded()))])
        case .busy: return TX("reason.lock")
        case .quarantined: return TX("reason.quarantined")
        case .writeFailed(let c) where ["writeFailed", "diskFull", "renameFailed", "ioError"].contains(c): return TX("reason.write")
        default: return TX("reason.command")
        }
    }

    func keepFailed(_ change: PendingChange, _ error: StoreError) {
        var retryOffered = true
        if case .quarantined = error { retryOffered = false }
        let command = change.arguments.first
        let failure = FailedAction(id: change.id, kind: .task(title: change.title), taskId: change.ref.id, field: change.field, baseHash: change.baseHash, retryOffered: retryOffered,
                                   retry: { [weak self] in self?.retry(change) },
                                   discard: { [weak self] in self?.discard(change) },
                                   isStored: {
                                       if command == "done" { return $0.state == .done }
                                       if command == "restore" { return $0.state != .done }
                                       return $0.sameContent(as: change.shown($0)) && $0.boardId == change.boards.last
                                   })
        keep(failure, text: TX("notice.failedWrite", ["title": change.title, "reason": reasonText(error)]))
    }

    func retry(_ change: PendingChange) {
        guard !pending.contains(where: { $0.id == change.id }) else { return }
        submit(change)
    }

    func discard(_ change: PendingChange) {
        if let key = change.draft { drafts[key] = nil; refusals[key] = nil }
        clearNotice(key: "command:kbWriteCommand")
        clearNotice(key: "command:focus")
        Task { await reload(force: true) }
    }

    // MARK: the changes

    private func update(_ task: TaskItem, _ arguments: [String], draft: DraftKey? = nil, shown: @escaping @Sendable (TaskItem) -> TaskItem) {
        guard let id = task.id, !isReadOnly(board: task.boardId) else { return }
        submit(PendingChange(ref: TaskRef(task), title: task.title, boards: [task.boardId], arguments: arguments.map { $0 == "<id>" ? id : $0 },
                             baseHash: storedHash(task), shown: shown, draft: draft))
    }

    /// The hash as it was read, not the one of a task with changes applied.
    func storedHash(_ task: TaskItem) -> String { storedTask(TaskRef(task))?.hash ?? task.hash }

    func setDue(_ task: TaskItem, _ due: LocalDate?) {
        guard task.due != due else { return }
        update(task, due.map { ["due", "<id>", $0.description] } ?? ["due", "<id>", "--clear-due"]) { var t = $0; t.due = due; return t }
    }

    /// A drop on the task's own quadrant writes nothing (US-07 AC6).
    func moveTo(quadrant key: String?, _ task: TaskItem) {
        let keys = settings.quadrants.map(\.key)
        let now = task.quadrantKey.flatMap { keys.contains($0) ? $0 : nil }
        guard now != key || (key == nil && now != nil) else { return }
        update(task, ["move", "<id>", "--quadrant", key ?? "none"]) { var t = $0; t.quadrantKey = key; return t }
    }

    func moveTo(board id: String, _ task: TaskItem) {
        guard id != task.boardId, let taskId = task.id, !isReadOnly(board: task.boardId), !isReadOnly(board: id) else { return }
        submit(PendingChange(ref: TaskRef(task), title: task.title, boards: [task.boardId, id], arguments: ["move", taskId, "--board", id],
                             baseHash: storedHash(task), shown: { var t = $0; t.boardId = id; return t }))
    }

    func setState(_ task: TaskItem, _ state: TaskState) {
        guard task.state != state else { return }
        if state == .done { return markDone(task) }
        update(task, ["state", "<id>", state == .open ? "open" : "in-progress"]) { var t = $0; t.state = state; return t }
    }

    func markDone(_ task: TaskItem) {
        guard task.id != nil else { return } // its id is on its way
        guard !isSaving(task) else { return }
        update(task, ["done", "<id>"]) { $0 }
        if case .item(let ref)? = pushed.last, ref.matches(task) { back() }
    }

    func restore(_ task: TaskItem) {
        guard let id = task.id else { return }
        submit(PendingChange(ref: TaskRef(task), title: task.title, boards: [task.boardId], arguments: ["restore", id], baseHash: task.hash, shown: { $0 }))
    }

    func setDuration(_ task: TaskItem, _ minutes: Int?) {
        guard task.durationMinutes != minutes else { return }
        update(task, ["edit", "<id>"] + (minutes.map { ["--duration", String($0)] } ?? ["--clear-duration"])) { var t = $0; t.durationMinutes = minutes; return t }
    }

    func setTitle(_ task: TaskItem, _ title: String, draft: DraftKey) {
        update(task, ["edit", "<id>", "--title=\(title)"], draft: draft) { var t = $0; t.title = title; return t }
    }

    func setDescription(_ task: TaskItem, _ text: String, draft: DraftKey) {
        let lines = text.isEmpty ? [] : text.components(separatedBy: "\n")
        update(task, ["edit", "<id>", "--description=\(text == "-" ? "-\n" : text)"], draft: draft) { var t = $0; t.description = lines; return t }
    }

    func setSubtasks(_ task: TaskItem, _ list: [Subtask], draft: DraftKey? = nil) {
        let json = list.map { ["text": $0.text, "done": $0.done] as [String: Any] }
        update(task, ["edit", "<id>", "--set-subtasks=\(AppModel.json(json))"], draft: draft) { var t = $0; t.subtasks = list; return t }
    }

    func setLinks(_ task: TaskItem, _ list: [String], draft: DraftKey? = nil) {
        update(task, ["edit", "<id>", "--set-links=\(AppModel.json(list))"], draft: draft) { var t = $0; t.links = list; return t }
    }

    func setNotes(_ task: TaskItem, _ list: [String], draft: DraftKey? = nil) {
        update(task, ["edit", "<id>", "--set-notes=\(AppModel.json(list))"], draft: draft) { var t = $0; t.notes = list; return t }
    }

    static func json(_ any: Any) -> String { JSONRead.data(any, pretty: false).map { String(decoding: $0, as: UTF8.self) } ?? "[]" }

    // MARK: the done view

    func loadDone() async {
        let shown = shownBoards, hours = settings.restoreWindowHours
        doneTasks = await readWorker.run { [cache] in cache.done(boards: shown, windowHours: hours) }
        scheduleDoneWindow()
    }

    /// The oldest task leaves the list at the exact end of its window (US-08 AC4).
    func scheduleDoneWindow() {
        let ends = doneTasks.compactMap { $0.completedAt?.date.addingTimeInterval(Double(settings.restoreWindowHours) * 3600 + 1) }.filter { $0 > now }
        guard pushed.last == .done, let next = ends.min() else { return pulse.cancel(.doneWindow) }
        pulse.set(.doneWindow, at: next) { [weak self] in
            self?.timePassed()
            Task { await self?.loadDone() }
        }
    }
}
