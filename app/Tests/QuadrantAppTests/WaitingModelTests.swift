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

    @Test func doneHidesTheItemAndUndoBringsItBack() async throws {
        let (w, _) = try await world(Self.one)
        let m = w.model
        #expect(await w.until { m.waitingItems.count == 2 })
        let (first, second) = (m.waitingItems[0], m.waitingItems[1])
        m.markWaitingDone(first)
        #expect(m.waitingItems == [second] && m.waitingUndo == first)
        m.undoWaitingDone()
        #expect(m.waitingItems.count == 2 && m.waitingUndo == nil)
        m.markWaitingDone(first)
        m.markWaitingDone(second)
        #expect(await w.until { w.text("state/waiting-done.json").contains("\"2\"") && w.text("state/waiting-done.json").contains("\"1\"") })
        m.refreshWaiting() // read again from the files, as after a restart
        #expect(await w.until { m.waitingItems.isEmpty })
        try w.setNow("2026-12-22T10:01:00+01:00")
        #expect(await w.until { m.waitingItems.count == 2 }) // still listed a day later
    }

    @Test func aDoneThatIsNotSavedShowsTheItemAgain() async throws {
        let (w, _) = try await world(Self.one)
        #expect(await w.until { w.model.waitingItems.count == 2 })
        let state = w.root.appendingPathComponent("state").path
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: state)
        w.model.markWaitingDone(w.model.waitingItems[0])
        #expect(await w.until { w.model.waitingItems.count == 2 && w.model.waitingUndo == nil })
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: state)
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
