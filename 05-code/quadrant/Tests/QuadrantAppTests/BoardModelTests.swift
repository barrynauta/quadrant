import Foundation
import Testing
@testable import QuadrantAppKit
@testable import QuadrantCore

@Suite("Boards are added and deleted in the settings") @MainActor struct BoardModelTests {
    @Test func aNewBoardShowsAtOnceAndGoesAgain() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        #expect(await m.addBoard(" Music "))
        #expect(m.boards.map(\.title) == ["Errands", "Garden", "Books", "Music"])
        let music = m.boards.last!
        #expect(m.deleteBlocked(music) == nil)
        m.boardId = music.id
        w.surfaces.deletes = false
        await m.deleteBoard(music) // cancelled
        #expect(m.boards.count == 4)
        w.surfaces.deletes = true
        await m.deleteBoard(music)
        #expect(m.boards.map(\.title) == ["Errands", "Garden", "Books"])
        #expect(m.boardId == nil && m.boardChange == nil)
        #expect(m.notices.contains { $0.text.contains("Music is deleted") })
    }

    @Test func openTasksBlockADelete() async throws {
        let w = try await AppWorld.started()
        let m = w.model
        #expect(m.deleteBlocked(m.boards[0]) == "5 open to-dos left")
        #expect(m.deleteBlocked(m.boards[1]) == "1 open to-do left")
        await m.deleteBoard(m.boards[1])
        #expect(!w.surfaces.calls.contains("delete:Garden"))
        #expect(m.boards.count == 3)
    }

    @Test func aTakenTitleIsRefusedUnderItsField() async throws {
        let w = try await AppWorld.started()
        #expect(await !w.model.addBoard("garden"))
        #expect(w.model.settingRefusals[AppModel.newBoardRow]?.contains("already") == true)
        #expect(await w.model.addBoard("Music"))
        #expect(w.model.settingRefusals[AppModel.newBoardRow] == nil)
    }

    @Test func aFailedWriteSaysSo() async throws {
        let w = try await AppWorld.started()
        try w.kbScript(#"{"fail": "locked"}"#)
        #expect(await !w.model.addBoard("Music"))
        #expect(w.model.settingRefusals[AppModel.newBoardRow]?.contains("Nothing was changed") == true)
        #expect(w.model.boards.count == 3)
    }
}
