import AppKit
import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

@Suite("Settings, capture and first run in the app model") @MainActor struct SettingsModelTests {
    @Test func numbersAreStoredOrRefusedInWords() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.setNumber(.defaultBlock, 481, label: "Default length")
        #expect(m.settingRefusals.values.first?.contains("5") == true)
        #expect(w.setting("defaultBlockMinutes") == nil)
        m.setNumber(.defaultBlock, 45, label: "Default length")
        #expect(await w.until { w.setting("defaultBlockMinutes") as? Int == 45 && m.settings.defaultBlockMinutes == 45 })
        #expect(m.settingRefusals.isEmpty)
        m.setNumber(.defaultBlock, nil, label: "Default length")
        #expect(!m.settingRefusals.isEmpty)
    }

    @Test func theThemeAppliesAtOnce() async throws {
        let w = try await AppWorld.started()
        w.model.set("theme", "dark", label: "Appearance")
        #expect(await w.until { w.surfaces.calls.contains("theme:dark") })
    }

    @Test func quadrantsAreRenamedAddedAndRemoved() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.renameQuadrant("#low", "Some day")
        #expect(await w.until { m.settings.quadrants.contains { $0.label == "Some day" } })
        m.addQuadrant("Waiting")
        #expect(await w.until { m.settings.quadrants.contains { $0.label == "Waiting" } })
        m.setOnHome("#low", true)
        #expect(await w.until { m.settings.quadrants.contains { $0.key == "#low" && $0.onHome } })
        let key = m.settings.quadrants.first { $0.label == "Waiting" }!.key
        m.removeQuadrant(key)
        #expect(await w.until { !m.settings.quadrants.contains { $0.key == key } })
        m.addQuadrant(String(repeating: "a", count: 31))
        #expect(await w.until { !m.settingRefusals.isEmpty })
    }

    @Test func aHiddenBoardTakesItsTasksOffTheDay() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        m.setShown(m.boards.first { $0.id == "Errands" }!, false)
        #expect(await w.until { m.shownBoards.map(\.id) == ["Garden"] && w.entry("e1") == nil })
        #expect(!m.notices.isEmpty)
        m.setShown(m.boards.first { $0.id == "Books" }!, true)
        #expect(await w.until { m.shownBoards.map(\.id) == ["Garden", "Books"] })
    }

    @Test func aTakenHotkeyKeepsTheOldOne() async throws {
        let w = try await AppWorld.started()
        w.surfaces.hotkeyFree = false
        await w.model.setHotkey(Hotkey(keyCode: 40, modifiers: ["command", "control"], key: "K"))
        #expect(w.setting("captureHotkey") == nil)
        #expect(!w.model.settingRefusals.isEmpty)
        w.surfaces.hotkeyFree = true
        await w.model.setHotkey(Hotkey(keyCode: 40, modifiers: ["command", "control"], key: "K"))
        #expect(await w.until { w.model.settings.hotkey.key == "K" })
    }

    @Test func aCommandThatOthersMayChangeIsNotTrusted() async throws {
        let w = try await AppWorld.started()
        let file = w.root.appendingPathComponent("loose")
        try Data("#!/bin/sh\n".utf8).write(to: file)
        try FileManager.default.setAttributes([.posixPermissions: 0o777], ofItemAtPath: file.path)
        await w.model.setCommand("stintCommand", file.path)
        #expect(w.setting("stintCommand") as? String != file.path)
        #expect(!w.model.settingRefusals.isEmpty)
    }

    @Test func theLoginItemIsRecorded() async throws {
        let w = try await AppWorld.started()
        w.model.setLoginItem(true)
        #expect(w.model.loginItem)
        #expect(!w.text("standin/login-item.jsonl").isEmpty)
        w.model.setLoginItem(false)
        #expect(!w.model.loginItem)
    }

    @Test func aBackendSwitchReadsTheNewFolder() async throws {
        let w = try await AppWorld.started()
        let folder = w.root.appendingPathComponent("icloud")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("- [ ] From the folder #urgent\n".utf8).write(to: folder.appendingPathComponent("Home.md"))
        await w.model.switchBackend(.folder, folder: folder.path)
        #expect(await w.until { w.model.boards.map(\.id) == ["Home"] && w.model.tasks(of: "Home").first?.id != nil })
        #expect(await w.until { w.model.plan.entries.allSatisfy { $0.kind == .quick } })
    }

    // capture (US-26)

    @Test func aCaptureIsStoredOnceAlsoAfterAFailure() async throws {
        let w = try await AppWorld.started(settings: ["captureQuadrant": "#low"])
        let m = w.model
        m.openCapture()
        m.submitCapture()
        #expect(!m.capture.saving)
        m.typeCapture("Buy stamps")
        m.capture.due = LocalDate("2026-12-24")!
        m.capture.duration = 15
        try w.kbScript(#"{"fail": "locked"}"#)
        m.submitCapture()
        #expect(await w.until { m.capture.failure != nil })
        #expect(m.capture.title == "Buy stamps")
        try w.kbScript("{}")
        let id = m.capture.id
        m.submitCapture()
        #expect(await w.until { !m.capture.isOpen })
        #expect(w.text("kb/Errands.md").contains("Buy stamps #low (due 2026-12-24) (dur 15m) (added 2026-12-21) \(id)"))  // operator patch CR-02 step 2: block id form
        #expect(w.surfaces.calls.contains("closeCapture"))
    }

    @Test func aQuarantinedCaptureNeedsAnotherTitle() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        try w.kbScript(#"{"quarantineWords": ["secret"]}"#)
        m.openCapture()
        m.typeCapture("A secret")
        m.submitCapture()
        #expect(await w.until { m.capture.retryBlocked })
        m.submitCapture()
        #expect(!m.capture.saving)
        m.typeCapture("A plan")
        #expect(!m.capture.retryBlocked)
        m.typeCapture("Bad\u{7}")
        m.submitCapture()
        #expect(m.capture.refusal != nil)
        m.cancelCapture()
        #expect(m.capture.title.isEmpty)
    }

    // first run (US-37)

    @Test("CR-01: the first start asks nothing and has the boards Work and Personal") func theFirstStartIsReady() async throws {
        let w = try AppWorld(configured: false)
        let m = w.model
        await m.start()
        #expect(await w.until { m.phase == .ready })
        #expect(!w.surfaces.calls.contains("window"))
        #expect(w.setting("backend") as? String == "folder")
        #expect(w.setting("firstRunOpen") == nil)
        #expect(Set(m.boards.map(\.title)) == ["Work", "Personal"])
        for name in ["Work", "Personal"] {
            #expect(FileManager.default.fileExists(atPath: w.root.appendingPathComponent("state/Boards/\(name).md").path))
        }
    }

    /// The questions of before CR-01 stay only for a first run that was left half way.
    @Test func aFirstRunLeftHalfWayStoresTheKnowledgeBase() async throws {
        let w = try AppWorld(configured: false)
        try Data(#"{"schema": 1, "firstRunOpen": true}"#.utf8).write(to: w.root.appendingPathComponent("state/settings.json"))
        let m = w.model
        await m.start()
        #expect(m.phase == .firstRun)
        #expect(w.surfaces.calls.contains("window"))
        w.surfaces.folders = [nil, w.root.appendingPathComponent("state"), w.root.appendingPathComponent("kb")]
        await m.firstChooseFolder() // cancelled
        #expect(m.firstRun.step == .welcome)
        await m.firstChooseFolder()
        #expect(m.firstRun.step == .notKB(folder: w.root.appendingPathComponent("state").path))
        m.firstBack()
        await m.firstChooseFolder()
        let kb = w.root.appendingPathComponent("kb").path
        #expect(m.firstRun.step == .kbFound(folder: kb, count: 3))
        await m.firstConfirmKB(folder: kb)
        #expect(m.firstRun.step == .kbCommand(folder: kb))
        #expect(w.setting("backend") as? String == "kb") // stored at the confirmation
        #expect(w.setting("folder") as? String == kb)
        var left = FirstRunState()
        left.resume(m.settings)
        #expect(left.step == .kbCommand(folder: kb))
        w.surfaces.files = [URL(fileURLWithPath: "/nowhere/kb-write"), AppWorld.package.appendingPathComponent(".build/debug/kb-write-standin")]
        await m.firstChooseCommand(folder: kb)
        #expect(m.firstRun.untrusted != nil)
        await m.firstChooseCommand(folder: kb)
        #expect(m.firstRun.step == .calendar)
        #expect(w.setting("backend") as? String == "kb")
        // left here and started again: it goes on at the calendar step
        let again = AppModel(seams: m.seams)
        again.surfaces = w.surfaces
        await again.start()
        #expect(again.phase == .firstRun)
        #expect(again.firstRun.step == .calendar)
        again.firstStep(.start)
        await again.finishFirstRun()
        #expect(await w.until { again.phase == .ready })
        #expect(w.setting("firstRunOpen") == nil)
        #expect(w.surfaces.calls.contains("firstRunEnded"))
    }

    @Test func theFirstRunCanUseTheCloudFolderAndPickCalendars() async throws {
        let w = try AppWorld(["QUADRANT_PHOTO_FIXTURE": "refused"], configured: false)
        try Data(#"{"calendars": ["Work", "Home"], "default": "Home", "events": []}"#.utf8).write(to: w.root.appendingPathComponent("calendar.json"))
        let m = w.model
        await m.start()
        await m.firstUseICloud()
        #expect(w.setting("backend") as? String == "folder")
        await m.firstCalendars()
        #expect(m.firstRun.step == .calendars)
        #expect(m.firstRun.picked == ["Home"])
        await m.firstCalendarsChosen()
        #expect(w.setting("calendars") as? [String] == ["Home"])
        await m.firstPhotos()
        #expect(m.firstRun.step == .start)
        await m.finishFirstRun()
        #expect(await w.until { if case .noBoards = m.phase { return true }; return false })
    }

    // storage states (V7)

    @Test func aFolderThatIsGoneIsNamedAndComesBack() async throws {
        let w = try AppWorld(settings: ["folderWaitSeconds": 1])
        let kb = w.root.appendingPathComponent("kb"), away = w.root.appendingPathComponent("away")
        try FileManager.default.moveItem(at: kb, to: away)
        await w.model.start()
        #expect(w.model.phase == .loading)
        #expect(await w.until { w.model.phase == .folderGone(folder: kb.path) })
        try FileManager.default.moveItem(at: away, to: kb)
        #expect(await w.until { w.model.phase == .ready })
    }

    @Test func aBrokenBoardListKeepsTheLastBoards() async throws {
        let w = try await AppWorld.started()
        try Data("{".utf8).write(to: w.root.appendingPathComponent("kb/boards.json"))
        #expect(await w.until { w.model.notices.contains { $0.kind == "boardsListUnreadable" } })
        #expect(w.model.boards.count == 3)
    }

    @Test func aCopyInTheFolderIsAskedAboutOnce() async throws {
        let w = try AppWorld(settings: ["backend": "folder"])
        let kb = w.root.appendingPathComponent("kb")
        try FileManager.default.copyItem(at: kb.appendingPathComponent("Garden.md"), to: kb.appendingPathComponent("Garden 2.md"))
        w.surfaces.isCopy = true
        w.model.surfaceVisible = true
        await w.model.start()
        #expect(await w.until { w.surfaces.calls.contains("copy:Garden 2.md") })
        #expect(await w.until { w.text("state/settings.json").contains("Garden 2.md") })
        #expect(await w.until { !w.model.boards.contains { $0.id == "Garden 2" } })
        #expect(await w.until { w.model.notices.contains { $0.kind == "conflictCopy" } })
        #expect(w.surfaces.calls.filter { $0.hasPrefix("copy:") }.count == 1)
    }

    // handoff (US-34, US-35)

    @Test func theHandoffPastesTheTaskAsData() async throws {
        let w = try await AppWorld.started(["QUADRANT_HANDOFF_FIXTURE": "ok:0.1"], settings: ["handoffSettleSeconds": 0])
        w.model.handoff.send(w.task(budget))
        #expect(w.model.handoffBusy)
        #expect(await w.until { !w.model.handoffBusy })
        let log = w.text("standin/handoff.jsonl")
        #expect(log.contains("Draft the trip budget"))
        #expect(!log.components(separatedBy: "\n")[0].contains("trip budget")) // the launch configuration holds no task text
        #expect(w.model.handoffError.isEmpty)
    }

    @Test(arguments: [("warpMissing", "handoff.error.warp"), ("refused", "handoff.error.permission"), ("notFront", "handoff.error.notFront")])
    func aFailedHandoffLeavesTheTextOnTheClipboard(_ plan: String, _ key: String) async throws {
        let w = try await AppWorld.started(["QUADRANT_HANDOFF_FIXTURE": plan], settings: ["handoffSettleSeconds": 0])
        w.model.handoff.send(w.task(budget))
        #expect(await w.until { !w.model.handoffBusy })
        #expect(w.model.handoffError[TaskRef(id: budget)]?.hasPrefix(TX(key)) == true)
        #expect(w.model.handoff.pasteboard.string(forType: .string)?.contains("Draft the trip budget") == true)
        w.model.handoff.pasteboard.releaseGlobally()
    }

    // home extras (US-01, US-02, US-04)

    @Test func theWeatherShowsAndTheLastOneStaysWhenTheNetIsGone() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-weather-\(UUID().uuidString).json")
        try Data(#"{"current":{"temperature_2m":6.2,"weather_code":2},"daily":{"weather_code":[3],"temperature_2m_max":[8.1],"temperature_2m_min":[1.9]}}"#.utf8).write(to: file)
        let w = try await AppWorld.started(["QUADRANT_WEATHER_FIXTURE": file.path])
        #expect(await w.until { w.model.weather?.temperature == 6.2 })
        try FileManager.default.removeItem(at: file)
        #expect(!w.model.weatherIsOld)
        try w.setNow("2026-12-21T10:31:00+01:00")
        #expect(await w.until { w.model.weatherFailed })
        #expect(w.model.weather?.temperature == 6.2)
        #expect(w.model.weatherIsOld)
        #expect(!w.text("standin/network-requests.jsonl").contains("nauta"))
    }
}
