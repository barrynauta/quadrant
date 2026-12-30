import Foundation
import QuadrantCore
import QuadrantSystem

/// What the capture box holds (SF4).
struct CaptureState {
    var title = ""
    var board: String?
    var due: LocalDate?
    var duration: Int?
    var refusal: String?
    var failure: String?
    /// Quarantined: Try again is offered again only after the title changed (US-26 AC14).
    var retryBlocked = false
    var saving = false
    /// The id of this task, made once, so a second try of a stored task stores it once (US-26 AC9).
    var id = TaskID.makeBlockId() // operator patch CR-02 step 2: KB block id form
    var isOpen = false
    /// What the last try sent.
    var triedTitle: String?
    var triedDue: LocalDate?
    var triedDuration: Int?
}

extension AppModel {
    enum CaptureTarget: Equatable { case noStorage, noBoards, board(id: String, title: String, quadrant: String, key: String?, defaultGone: Bool) }

    var captureTarget: CaptureTarget {
        switch phase {
        case .ready: break
        case .noBoards: return .noStorage
        default: return .noStorage
        }
        let shown = shownBoards.filter { !isReadOnly(board: $0.id) }
        guard let target = settings.captureTarget(shown: shown, all: boards) else { return .noBoards }
        let board = capture.board.flatMap { id in shown.first { $0.id == id } } ?? target.board
        let gone = target.defaultGone && board.id == target.board.id
        let label = target.quadrant.flatMap { key in settings.quadrants.first { $0.key == key }?.label } ?? TX("matrix.unsorted")
        return .board(id: board.id, title: board.title, quadrant: label, key: target.quadrant, defaultGone: gone)
    }

    func openCapture() {
        let started = ContinuousClock.now
        if !capture.isOpen {
            if capture.failure == nil { capture = CaptureState() }
            capture.isOpen = true
        }
        surfaces?.showCapture()
        Timing.record("captureReady", since: started, seams)
    }

    func typeCapture(_ text: String) {
        guard text != capture.title else { return }
        capture.title = text
        capture.refusal = nil
        capture.retryBlocked = false
    }

    func cancelCapture() {
        guard !capture.saving else { return }
        capture = CaptureState()
        surfaces?.closeCapture()
    }

    func submitCapture() {
        guard !capture.saving, !capture.retryBlocked, case .board(let board, _, _, let key, _) = captureTarget else { return }
        let title = capture.title
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        if let refusal = FieldRefusal.title(title, fieldName: TX("item.title")) {
            let text = TX(refusal.key, refusal.values)
            capture.refusal = text
            return announce(text)
        }
        var arguments = ["add", "--id", capture.id, "--board", board]
        if let key { arguments += ["--quadrant", key] }
        if let due = capture.due { arguments += ["--due", due.description] }
        if let minutes = capture.duration { arguments += ["--duration", String(minutes)] }
        arguments += ["--", title]
        capture.saving = true
        capture.failure = nil
        let edit = editsOfStored(title: title, due: capture.due, duration: capture.duration)
        let runner = seams.runner(settings), started = ContinuousClock.now, call = arguments
        Task {
            let result: Result<FocusAnswer, StoreError> = await writeWorker.run {
                do throws(StoreError) {
                    var answer = try runner.run(call)
                    // an earlier try was stored although its answer was lost: what was typed since is set now
                    if let task = answer.task, let id = task.id, let more = edit(task) { answer = try runner.run(["edit", id] + more) }
                    return .success(answer)
                } catch { return .failure(error) }
            }
            capture.saving = false
            switch result {
            case .success(let answer): captured(answer)
            case .failure(let error): captureFailed(error)
            }
            Timing.record("captureSaved", since: started, seams)
        }
    }

    /// The options that make a stored task what the box says now; nil when nothing differs (US-26 AC9).
    /// Only after a failed try: the KB filter may shorten the text of a first try.
    private func editsOfStored(title: String, due: LocalDate?, duration: Int?) -> @Sendable (TaskItem) -> [String]? {
        let tried = capture.triedTitle
        capture.triedTitle = title
        let triedDue = capture.triedDue, triedDuration = capture.triedDuration
        (capture.triedDue, capture.triedDuration) = (due, duration)
        return { _ in
            guard let tried else { return nil }
            var more: [String] = []
            if title != tried { more.append("--title=\(title)") }
            if due != triedDue { more += due.map { ["--due", $0.description] } ?? ["--clear-due"] }
            if duration != triedDuration { more += duration.map { ["--duration", String($0)] } ?? ["--clear-duration"] }
            return more.isEmpty ? nil : more
        }
    }

    func captured(_ answer: FocusAnswer) {
        if answer.gate == .changed, let task = answer.task {
            raise(NoticeItem(key: "gate:\(capture.id)", kind: "gateChanged", text: TX("notice.gateChanged", ["text": task.title]), level: .info, life: .untilSeen))
        }
        capture = CaptureState()
        surfaces?.closeCapture()
        Task { await reload() }
    }

    func captureFailed(_ error: StoreError) {
        if case .quarantined = error { capture.retryBlocked = true }
        if case .commandMissing(let setting, let notTrusted) = error {
            noticeCommandMissing(setting: setting, path: setting == "focus" ? seams.focusCommand : settings.kbWriteCommand ?? "", notTrusted: notTrusted)
        }
        let text = TX("notice.failedWrite", ["title": capture.title, "reason": reasonText(error)])
        capture.failure = text
        announce(text)
    }
}
