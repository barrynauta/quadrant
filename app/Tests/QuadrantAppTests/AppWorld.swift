import AppKit
import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore
@testable import QuadrantSystem

/// The window side as a double: it answers the panels and counts what was asked.
@MainActor final class FakeSurfaces: Surfaces {
    var folders: [URL?] = []
    var files: [URL?] = []
    var isCopy = false
    var hotkeyFree = true
    var calls: [String] = []
    func openSettings(_ tab: SettingsTab) { calls.append("settings:\(tab.rawValue)") }
    func openWindow() { calls.append("window") }
    func closePopover() { calls.append("closePopover") }
    func firstRunEnded() { calls.append("firstRunEnded") }
    func quit() { calls.append("quit") }
    func pickFolder(startingAt: URL?) async -> URL? { folders.isEmpty ? nil : folders.removeFirst() }
    func pickFile() async -> URL? { files.isEmpty ? nil : files.removeFirst() }
    func askCopyQuestion(board: String, file: String) async -> Bool { calls.append("copy:\(file)"); return isCopy }
    var deletes = true
    func askDeleteBoard(title: String) async -> Bool { calls.append("delete:\(title)"); return deletes }
    func hotkeyRegister(_ hotkey: Hotkey) -> Bool { calls.append("hotkey:\(hotkey.key)"); return hotkeyFree }
    func showCapture() { calls.append("capture") }
    func closeCapture() { calls.append("closeCapture") }
    func applyTheme(_ theme: ThemeChoice) { calls.append("theme:\(theme.rawValue)") }
}

/// The app's model on the fixture of the CLI examples, with the real `focus` and the stand-ins.
@MainActor final class AppWorld {
    static let package = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let root: URL
    let model: AppModel
    let surfaces = FakeSurfaces()
    let now: URL

    init(_ extra: [String: String] = [:], settings: [String: Any] = [:], boards: [String: String] = [:], configured: Bool = true) throws {
        _ = NSApplication.shared
        root = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-app-\(UUID().uuidString)")
        let bin = Self.package.appendingPathComponent(".build/debug").path
        let r = try ProcessRunner.run("/bin/sh", arguments: [Self.package.appendingPathComponent("tools/fixture.sh").path, root.path, bin], timeout: 20, environment: ["PATH": "/usr/bin:/bin"])
        #expect(r.exitCode == 0)
        now = root.appendingPathComponent("now")
        try Data("2026-12-21T10:00:00+01:00".utf8).write(to: now)
        for (name, text) in boards { try Data(text.utf8).write(to: root.appendingPathComponent("kb/\(name)")) }
        let file = root.appendingPathComponent("state/settings.json")
        if configured {
            var raw = JSONRead.object(try Data(contentsOf: file))!
            for (k, v) in settings { raw[k] = v }
            try JSONRead.data(raw, pretty: true)!.write(to: file)
        } else {
            try FileManager.default.removeItem(at: file)
        }
        var e = ["PATH": "/usr/bin:/bin", "HOME": root.path, "TZ": "Europe/Brussels", "QUADRANT_STATE_DIR": root.appendingPathComponent("state").path, "QUADRANT_NOW_FILE": now.path,
                 "QUADRANT_STINT_STATUS": root.appendingPathComponent("standin/status.json").path, "STANDIN_DIR": root.appendingPathComponent("standin").path,
                 "QUADRANT_CALENDAR_FIXTURE": root.appendingPathComponent("calendar.json").path, "QUADRANT_FOCUS_COMMAND": bin + "/focus",
                 "QUADRANT_ICLOUD_DIR": root.appendingPathComponent("icloud").path, "QUADRANT_PASTEBOARD": "quadrant.tests.\(root.lastPathComponent)"]
        e.merge(extra) { _, b in b }
        model = AppModel(seams: Seams(environment: e))
        model.surfaces = surfaces
    }

    static func started(_ extra: [String: String] = [:], settings: [String: Any] = [:], boards: [String: String] = [:]) async throws -> AppWorld {
        let w = try AppWorld(extra, settings: settings, boards: boards)
        await w.model.start()
        #expect(await w.until { w.model.phase == .ready })
        return w
    }

    /// Waits for a state of the model, at most 8 s.
    func until(_ done: () -> Bool) async -> Bool {
        let end = ContinuousClock.now + .seconds(8)
        while ContinuousClock.now < end {
            if done() { return true }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return done()
    }

    func idle() async -> Bool { await until { model.pending.isEmpty && model.savingEntries.isEmpty } }
    func text(_ name: String) -> String { (try? String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)) ?? "" }
    func task(_ id: String) -> TaskItem { model.task(TaskRef(id: id))! }
    func entry(_ id: String) -> DayEntry? { model.plan.entries.first { $0.entryId == id } }
    func kbScript(_ json: String) throws { try Data(json.utf8).write(to: root.appendingPathComponent("standin/kb-script.json")) }
    func setNow(_ text: String) throws { try Data(text.utf8).write(to: now) }
    func setting(_ key: String) -> Any? { (try? Data(contentsOf: root.appendingPathComponent("state/settings.json"))).flatMap { JSONRead.object($0) }?[key] }

    /// Another program: `focus` run from a terminal.
    @discardableResult func cli(_ arguments: String...) throws -> Int32 {
        var e = model.seams.environment
        e["FOCUS_SOURCE"] = "other"
        return try ProcessRunner.run(e["QUADRANT_FOCUS_COMMAND"]!, arguments: arguments, timeout: 20, environment: e).exitCode
    }
}

let pay = "m4n5p6q7r8", plumber = "c2d3e4f5g6", budget = "7f3k9x2m4q", card = "q9w8e7r6t5"
