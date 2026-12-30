import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import UserNotifications
@testable import QuadrantAppKit
@testable import QuadrantCore

/// The three known issues of the acceptance run of 22 Dec 2026, looked at before 1.0.0.
@Suite("Known issues before 1.0.0") @MainActor struct KnownIssueTests {
    final class Flag: @unchecked Sendable { var isSet = false }

    static let weather = """
    {"current":{"temperature_2m":7.4,"weather_code":3},"daily":{"temperature_2m_max":[9.1],"temperature_2m_min":[2.2]}}
    """

    // MARK: US-02 AC15

    /// The As-of line must be drawn when the answer is refused, not only when the clock moves on.
    @Test func aRefusedWeatherAnswerRedrawsTheTile() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-weather-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: file) }
        try Data(Self.weather.utf8).write(to: file)
        let w = try await AppWorld.started(["QUADRANT_WEATHER_FIXTURE": file.path])
        let m = w.model
        #expect(await w.until { m.weather != nil })
        try w.setNow("2026-12-21T10:30:30+01:00")
        m.timePassed()
        #expect(await w.until { m.formats.time(m.now) == "10:30" })
        #expect(!m.weatherIsOld)
        try Data(repeating: 0x20, count: 300_000).write(to: file)
        let drawnAgain = Flag()
        withObservationTracking { _ = m.weatherIsOld } onChange: { drawnAgain.isSet = true }
        m.refreshWeather()
        #expect(await w.until { m.weatherIsOld })
        #expect(drawnAgain.isSet)
        #expect(m.weather.map { m.formats.time($0.fetchedAt) } == "10:00")
    }

    // MARK: US-10 AC3

    /// What VoiceOver finds: role, name and whether it can be pressed.
    private func elements(_ root: Any, _ depth: Int = 0) -> [(role: String, label: String, enabled: Bool)] {
        guard depth < 40, let e = root as? NSObject else { return [] }
        // by name: the nodes SwiftUI makes answer these messages but do not all declare the protocol
        func value(_ name: String) -> Any? {
            let get = Selector((name))
            return e.responds(to: get) ? e.perform(get)?.takeUnretainedValue() : nil
        }
        let label = value("accessibilityLabel") as? String ?? value("accessibilityTitle") as? String ?? ""
        let enabled = e.responds(to: Selector(("isAccessibilityEnabled"))) ? e.value(forKey: "accessibilityEnabled") as? Bool ?? true : true
        let me = (value("accessibilityRole") as? String ?? "", label, enabled)
        return [me] + (value("accessibilityChildren") as? [Any] ?? []).flatMap { elements($0, depth + 1) }
    }

    @Test(arguments: [false, true]) func theClaudeButtonIsAButton(_ busy: Bool) async throws {
        let w = try await AppWorld.started()
        w.model.handoffBusy = busy
        let view = NSHostingView(rootView: SendToClaudeButton(model: w.model, task: w.task(plumber), reason: nil))
        let window = NSWindow(contentRect: NSRect(x: -4000, y: -4000, width: 500, height: 200), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        // SwiftUI makes its accessibility tree only when something like VoiceOver asks for it
        let enhanced = Selector(("accessibilitySetValue:forAttribute:"))
        (NSApp as NSObject).perform(enhanced, with: true as NSNumber, with: "AXEnhancedUserInterface")
        defer { (NSApp as NSObject).perform(enhanced, with: false as NSNumber, with: "AXEnhancedUserInterface") }
        view.layoutSubtreeIfNeeded()
        defer { window.close() }
        let name = TX(busy ? "item.sendToClaude.busy" : "item.sendToClaude")
        var found: [(role: String, label: String, enabled: Bool)] = []
        _ = await w.until { found = elements(view); return found.contains { $0.label == name } }
        let button = found.first { $0.role == "AXButton" && $0.label == name }
        #expect(button != nil, "\(found)")
        #expect(button?.enabled == !busy, "\(found)")
    }

    // MARK: US-11 AC5 and AC6

    /// Another program that writes no log line: the change is there, the log says nothing about it.
    private func unlogged(_ w: AppWorld, _ change: () throws -> Void) throws {
        let log = w.root.appendingPathComponent("state/log/events.jsonl")
        let before = try? Data(contentsOf: log)
        try change()
        if let before { try before.write(to: log) } else { try? FileManager.default.removeItem(at: log) }
    }

    private func stale(_ task: TaskItem, _ arguments: [String]) -> PendingChange {
        PendingChange(ref: TaskRef(task), title: task.title, boards: ["Errands"], arguments: arguments, baseHash: task.hash, shown: { $0 })
    }

    @Test func anUnloggedChangeThatWinsNamesAnotherProgram() async throws {
        let w = try await AppWorld.started()
        let old = w.task(plumber)
        try unlogged(w) { try w.cli("edit", plumber, "--title", "Call the baker") }
        await w.model.perform(stale(old, ["edit", plumber, "--title", "Call the painter"]))
        #expect(await w.until { w.model.notices.contains { $0.kind == "outsideChangeWon" && $0.text.contains(TX("notice.writer.unknown")) } },
                "\(w.model.notices.map(\.text))")
    }

    @Test func anUnloggedChangeEqualToMineNamesAnotherProgram() async throws {
        let w = try await AppWorld.started()
        let old = w.task(plumber)
        try unlogged(w) { try w.cli("due", plumber, "2026-12-24") }
        await w.model.perform(stale(old, ["due", plumber, "2026-12-24"]))
        #expect(await w.until { w.model.notices.contains { $0.kind == "outsideChangeWon" && $0.text.contains(TX("notice.writer.unknown")) } },
                "\(w.model.notices.map(\.text))")
        #expect(w.model.failures.isEmpty)
    }

    /// The same change twice, and a change tried again, are mine: no notice.
    @Test func myOwnChangesRaiseNoNotice() async throws {
        let w = try await AppWorld.started()
        let old = w.task(plumber)
        await w.model.perform(stale(old, ["due", plumber, "2026-12-24"]))
        await w.model.perform(stale(old, ["due", plumber, "2026-12-24"]))
        await w.model.perform(stale(w.task(plumber), ["due", plumber, "2026-12-24"]))
        try? await Task.sleep(for: .seconds(1))
        #expect(w.model.notices.isEmpty, "\(w.model.notices.map(\.text))")
    }

    // MARK: CR-13, found by the clean-account check of 1.0.0 (30 Dec 2026)

    /// What macOS does: `denied` while its question is open, then the answer.
    actor Mac {
        var status = UNAuthorizationStatus.notDetermined
        var asked = 0
        let answer: Bool
        init(answer: Bool) { self.answer = answer }
        func request() async -> Bool {
            asked += 1
            status = .denied
            try? await Task.sleep(for: .milliseconds(150))
            status = answer ? .authorized : .denied
            return answer
        }
    }

    /// The first bell checks twice, the second time while the question is open. That is no refusal.
    @Test(arguments: [true, false]) func everyoneWaitsForTheOpenPermissionQuestion(_ allows: Bool) async throws {
        let mac = Mac(answer: allows), question = PermissionQuestion()
        func ask() -> Task<Bool, Never> { Task { await question.answer(status: { await mac.status }, request: { await mac.request() }) } }
        let first = ask()
        try await Task.sleep(for: .milliseconds(50))
        let second = ask()
        #expect(await first.value == allows)
        #expect(await second.value == allows)
        #expect(await mac.asked == 1)
        #expect(await ask().value == allows) // asked again later: the stored answer, no new question
        #expect(await mac.asked == 1)
    }
}
