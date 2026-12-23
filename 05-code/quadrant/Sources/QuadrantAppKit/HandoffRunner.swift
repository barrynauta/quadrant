import AppKit
import ApplicationServices
import QuadrantCore

/// The outside world of a handoff (I7): Warp, the marker file, and the paste.
@MainActor protocol HandoffWorld {
    /// Opens the launch configuration; false when Warp cannot be opened.
    func launch(name: String, file: URL, marker: URL) async -> Bool
    /// Nil when the paste was sent, else the key of the error text.
    func paste(_ text: String, change: Int) -> String?
    /// Whether the marker file is there: the terminal is ready.
    func isReady(_ marker: URL) -> Bool
}

extension HandoffWorld {
    func isReady(_ marker: URL) -> Bool { FileManager.default.fileExists(atPath: marker.path) }
}

@MainActor final class HandoffRunner {
    enum Outcome: Equatable { case pasted, error(String, [String: String]) }

    private unowned let model: AppModel
    private let seams: Seams
    private var clipboard: (change: Int, text: String)?
    static let fileName = "quadrant-handoff"

    init(model: AppModel) {
        self.model = model
        seams = model.seams
        removeStale()
    }

    private var folder: URL { seams.stateRoot.appendingPathComponent("handoff", isDirectory: true) }

    private var configurationFile: URL {
        let base: URL
        if let path = seams.value("QUADRANT_WARP_CONFIG_DIR") {
            base = URL(fileURLWithPath: path, isDirectory: true)
        } else if seams.isTest {
            base = seams.stateRoot.appendingPathComponent("warp", isDirectory: true)
        } else {
            base = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".warp/launch_configurations", isDirectory: true)
        }
        return base.appendingPathComponent(HandoffRunner.fileName + ".yaml")
    }

    var pasteboard: NSPasteboard { seams.value("QUADRANT_PASTEBOARD").map { NSPasteboard(name: .init($0)) } ?? .general }

    /// Markers and the launch configuration of a handoff that a quit interrupted.
    private func removeStale() {
        guard !isRecorded else { return }
        try? FileManager.default.removeItem(at: folder)
        try? FileManager.default.removeItem(at: configurationFile)
    }

    /// With `QUADRANT_HANDOFF_RECORD` every step is written down and none is taken (E8).
    private var isRecorded: Bool { seams.value("QUADRANT_HANDOFF_RECORD") != nil }
    private func step(_ name: String, _ content: [String: Any]) {
        seams.record(in: "QUADRANT_HANDOFF_RECORD", content.merging(["step": name]) { a, _ in a })
    }

    private var world: any HandoffWorld {
        if isRecorded { return RecordedHandoffWorld(marker: seams.value("QUADRANT_HANDOFF_MARKER") ?? "ready", runner: self) }
        return seams.isTest ? FakeHandoffWorld(plan: seams.value("QUADRANT_HANDOFF_FIXTURE") ?? "ok", seams: seams) : WarpWorld()
    }

    func send(_ task: TaskItem) {
        guard let id = task.id, !model.handoffBusy else { return }
        let ref = TaskRef(task), settings = model.settings
        let label = task.quadrantKey.flatMap { key in settings.quadrants.first { $0.key == key }?.label } ?? TX("matrix.unsorted")
        let token = Handoff.token()
        let text = Handoff.text(for: task, id: id, context: .init(boardTitle: model.title(ofBoard: task.boardId), quadrantLabel: label), token: token)
        model.handoffError[ref] = nil
        model.handoffBusy = true
        Task {
            let outcome = await run(text, token: token, settings: settings)
            if case .error(let key, let values) = outcome {
                let line = TX(key, values) + " " + TX("handoff.clipboard")
                model.handoffError[ref] = line
                // sent from a row: the item opens, so the reason and the next step are seen (US-10)
                if model.pushed.last != .item(ref) { model.open(ref); model.handoffError[ref] = line }
                model.announce(line)
            }
            model.handoffBusy = false
        }
    }

    private func run(_ text: String, token: String, settings: Settings) async -> Outcome {
        guard text.count <= settings.handoffTextLimit else {
            put(text)
            return .error("handoff.error.length", ["max": settings.handoffTextLimit.formatted(.number)])
        }
        let marker = folder.appendingPathComponent(token + ".ready"), world = world
        defer {
            if !isRecorded { removeFiles(marker) }
        }
        // operator patch (23 Dec 2026): Claude Code starts in the handoff folder, which must exist
        let start = settings.handoffStart
        var isFolder: ObjCBool = false
        guard FileManager.default.fileExists(atPath: start, isDirectory: &isFolder), isFolder.boolValue else {
            put(text)
            return .error("handoff.error.folder", ["folder": start])
        }
        let trusted = isRecorded || seams.isTest || HandoffRunner.claudeTrusts(start)
        guard write(token: token, marker: marker, cwd: start), await world.launch(name: HandoffRunner.fileName, file: configurationFile, marker: marker) else {
            put(text)
            return .error("handoff.error.warp", [:])
        }
        guard await wait(settings.handoffTimeLimitSeconds, until: { world.isReady(marker) }) else {
            put(text)
            return .error("handoff.error.noStart", ["seconds": String(Int(settings.handoffTimeLimitSeconds))])
        }
        if isRecorded { step("marker", ["path": marker.path]) }
        _ = await wait(settings.handoffSettleSeconds) { false }
        // Claude Code first asks whether to trust a new folder; a paste would land in that question
        guard trusted else {
            put(text)
            return .error("handoff.error.trust", ["folder": start])
        }
        let change = put(text)
        return world.paste(text, change: change).map { .error($0, [:]) } ?? .pasted
    }

    private func removeFiles(_ marker: URL) {
        try? FileManager.default.removeItem(at: marker)
        try? FileManager.default.removeItem(at: configurationFile)
    }

    /// True when Claude Code has accepted the trust question for this folder (its `~/.claude.json`).
    static func claudeTrusts(_ folder: String) -> Bool {
        let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".claude.json")
        guard let data = try? Data(contentsOf: url), data.count < 64 << 20,
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let projects = root["projects"] as? [String: Any] else { return false }
        let path = URL(fileURLWithPath: folder).standardizedFileURL.path
        return ((projects[path] ?? projects[folder]) as? [String: Any])?["hasTrustDialogAccepted"] as? Bool == true
    }

    private func write(token: String, marker: URL, cwd: String) -> Bool {
        let text = Handoff.launchConfiguration(name: HandoffRunner.fileName, token: token, home: cwd, markerPath: marker.path)
        guard !isRecorded else {
            step("launchConfig", ["path": configurationFile.path, "text": text])
            return true
        }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            try FileManager.default.createDirectory(at: configurationFile.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: configurationFile, options: .atomic)
            return true
        } catch { return false }
    }

    /// True as soon as `done` is; false when the time passed, by real time or by the injected clock.
    private func wait(_ seconds: Double, until done: () -> Bool) async -> Bool {
        let end = ContinuousClock.now + .seconds(seconds), clockEnd = seams.clock.now.addingTimeInterval(seconds)
        while true {
            if done() { return true }
            let left = min(end - .now, .seconds(clockEnd.timeIntervalSince(seams.clock.now)))
            guard left > .zero else { return false }
            try? await Task.sleep(for: min(left, .milliseconds(100)))
        }
    }

    var time: Date { seams.clock.now }

    /// The recorded steps of the outside world.
    func recordOpen(_ name: String) { step("open", ["url": WarpWorld.link(name)]) }
    func recordPaste(_ text: String) { step("paste", ["text": text]) }

    // MARK: the pasteboard: this Mac only, cleared after 2 minutes when it still holds the text (US-10 AC8, AC10)

    @discardableResult
    private func put(_ text: String) -> Int {
        let board = pasteboard
        guard !isRecorded else {
            step("pasteboard", ["text": text, "currentHostOnly": true])
            clearLater(board.changeCount, text)
            return board.changeCount
        }
        board.prepareForNewContents(with: .currentHostOnly)
        board.setString(text, forType: .string)
        seams.record("handoff.jsonl", ["kind": "pasteboard", "currentHostOnly": true, "text": text])
        clearLater(board.changeCount, text)
        return board.changeCount
    }

    private func clearLater(_ change: Int, _ text: String) {
        clipboard = (change, text)
        model.pulse.set(.clipboard, at: seams.clock.now.addingTimeInterval(120)) { [weak self] in self?.clearPasteboard() }
    }

    func clearPasteboard() {
        guard let mine = clipboard else { return }
        clipboard = nil
        guard pasteboard.changeCount == mine.change else { return }
        if isRecorded { step("pasteboard", ["text": "", "cleared": true]) } else { pasteboard.clearContents() }
    }
}

/// The real world: Warp, opened by its launch configuration link, and Cmd-V sent to Warp's process only.
@MainActor struct WarpWorld: HandoffWorld {
    static let bundle = "dev.warp.Warp-Stable"
    static func link(_ name: String) -> String { "warp://launch/\(name)" }

    func launch(name: String, file: URL, marker: URL) async -> Bool {
        guard NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundle) != nil,
              let url = URL(string: Self.link(name)) else { return false }
        return (try? await NSWorkspace.shared.open(url, configuration: NSWorkspace.OpenConfiguration())) != nil
    }

    func paste(_ text: String, change: Int) -> String? {
        guard let front = NSWorkspace.shared.frontmostApplication, front.bundleIdentifier == Self.bundle else { return "handoff.error.notFront" }
        let ask = ["AXTrustedCheckOptionPrompt" as CFString: true] as CFDictionary
        guard AXIsProcessTrustedWithOptions(ask) else { return "handoff.error.permission" }
        let source = CGEventSource(stateID: .privateState)
        let v: CGKeyCode = 9
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: v, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: v, keyDown: false) else { return "handoff.error.permission" }
        for event in [down, up] {
            event.flags = .maskCommand
            event.postToPid(front.processIdentifier)
        }
        return nil
    }
}

/// The world of `QUADRANT_HANDOFF_RECORD` (E8): nothing is opened or pasted, each step is a line. The marker is
/// `ready` at once, `never` there, or there after a number of seconds.
@MainActor final class RecordedHandoffWorld: HandoffWorld {
    private let delay: Double?
    private let runner: HandoffRunner
    private var started: (real: ContinuousClock.Instant, clock: Date)?

    init(marker: String, runner: HandoffRunner) {
        delay = marker == "never" ? nil : Double(marker) ?? 0
        self.runner = runner
    }

    func launch(name: String, file: URL, marker: URL) async -> Bool {
        runner.recordOpen(name)
        started = (.now, runner.time)
        return true
    }

    func isReady(_ marker: URL) -> Bool {
        guard let delay, let started else { return false }
        return ContinuousClock.now - started.real >= .seconds(delay) || runner.time.timeIntervalSince(started.clock) >= delay
    }

    func paste(_ text: String, change: Int) -> String? {
        runner.recordPaste(text)
        return nil
    }
}

/// The test double: `ok`, `ok:<seconds>`, `noStart`, `refused`, `notFront` or `warpMissing`.
@MainActor struct FakeHandoffWorld: HandoffWorld {
    let plan: String
    let seams: Seams

    func launch(name: String, file: URL, marker: URL) async -> Bool {
        guard plan != "warpMissing" else { return false }
        seams.record("handoff.jsonl", ["kind": "launch", "file": file.path, "configuration": (try? String(contentsOf: file, encoding: .utf8)) ?? "", "marker": marker.path])
        guard plan != "noStart" else { return true }
        let delay = plan.split(separator: ":").dropFirst().first.flatMap { Double($0) } ?? 0.2
        Task {
            try? await Task.sleep(for: .seconds(delay))
            FileManager.default.createFile(atPath: marker.path, contents: Data())
        }
        return true
    }

    func paste(_ text: String, change: Int) -> String? {
        if plan == "refused" { return "handoff.error.permission" }
        if plan == "notFront" { return "handoff.error.notFront" }
        seams.record("handoff.jsonl", ["kind": "paste", "text": text, "keys": ["Command-V"], "returnSent": false])
        return nil
    }
}
