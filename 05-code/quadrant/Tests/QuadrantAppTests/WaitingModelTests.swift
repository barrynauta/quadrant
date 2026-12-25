import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

@Suite("CR-18: the waiting-on-me card", .serialized) @MainActor struct WaitingModelTests {
    static let one = #"{"schema":1,"sources":[{"name":"GitHub","checkedAt":"2026-12-21T09:55:00+01:00"}],"items":[{"id":"1","title":"Merge or close: Bell","source":"GitHub","since":"2026-12-20T09:00:00+01:00","target":"https://github.com/a/b/pull/1"},{"id":"2","title":"Run failed","source":"SAIL","target":"/tmp/run"}]}"#
    static let none = #"{"schema":1,"sources":[],"items":[]}"#

    func world(_ text: String) async throws -> (AppWorld, URL) {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("waiting-\(UUID().uuidString).json")
        try Data(text.utf8).write(to: file)
        return (try await AppWorld.started(settings: ["waitingFile": file.path]), file)
    }

    @Test func withoutTheSettingThereIsNoCard() async throws {
        let m = try await AppWorld.started().model
        m.refreshWaiting()
        #expect(m.waiting == nil && !m.waitingUnreadable && !m.pulse.has(.waiting))
    }

    @Test func itemsComeAndGoWithTheFile() async throws {
        let (w, file) = try await world(Self.one)
        #expect(await w.until { w.model.waiting?.items.count == 2 })
        try Data(Self.none.utf8).write(to: file, options: .atomic)
        w.model.refreshWaiting()
        #expect(await w.until { w.model.waiting?.items.isEmpty == true })
        try FileManager.default.removeItem(at: file)
        w.model.refreshWaiting()
        #expect(await w.until { w.model.waitingUnreadable })
    }

    @Test func itIsReadAgainOnlyWhileASurfaceIsOpen() async throws {
        let (w, _) = try await world(Self.one)
        #expect(await w.until { w.model.waiting != nil })
        #expect(!w.model.pulse.has(.waiting))
        w.model.surfaceVisible = true
        w.model.refreshWaiting()
        #expect(await w.until { w.model.pulse.has(.waiting) })
    }

    @Test func aClickOpensTheSourceAndATaskStartsInTheCaptureBox() async throws {
        let (w, _) = try await world(Self.one)
        #expect(await w.until { w.model.waiting?.items.count == 2 })
        for item in w.model.waiting!.items { w.model.openWaiting(item) }
        let opened = w.text("standin/opened.jsonl")
        #expect(opened.contains("https://github.com/a/b/pull/1") && opened.contains("/tmp/run"))
        w.model.taskFromWaiting(w.model.waiting!.items[0])
        #expect(w.model.capture.title == "Merge or close: Bell")
        #expect(w.surfaces.calls.suffix(2) == ["closePopover", "capture"]) // the popover never stays over the box
        w.model.cancelCapture()
        #expect(!w.model.capture.isOpen && w.surfaces.calls.last == "closeCapture")
    }

    @Test func onlyAListCanBeChosen() async throws {
        let w = try await AppWorld.started()
        let bad = w.root.appendingPathComponent("bad.json"), good = w.root.appendingPathComponent("good.json")
        try Data("{}".utf8).write(to: bad)
        try Data(Self.one.utf8).write(to: good)
        w.surfaces.files = [bad, good]
        await w.model.chooseWaitingFile()
        #expect(w.model.settings.waitingFile == nil && w.model.settingRefusals["waitingFile"] != nil)
        await w.model.chooseWaitingFile()
        #expect(await w.until { w.model.waiting?.items.count == 2 })
        await w.model.clearWaitingFile()
        #expect(await w.until { w.model.waiting == nil })
        #expect(w.setting("waitingFile") == nil)
    }
}
