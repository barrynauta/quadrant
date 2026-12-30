import QuadrantCore
import QuadrantSystem

/// CR-N1: a board is added and deleted in the settings. `focus` does it, as with every task write (AD-07).
extension AppModel {
    static let newBoardRow = "boards.new"

    func boardRow(_ id: String) -> String { "board:\(id)" }

    /// Why a board cannot be deleted now; nil when it can. Finished to-dos never count.
    func deleteBlocked(_ board: Board) -> String? {
        if boardChange != nil { return TX("common.saving") }
        guard let content = contents[board.id], !isReadOnly(board: board.id) else {
            return readOnlyReason(board.id) ?? TX("board.unreadable", ["board": board.title])
        }
        let open = max(BoardAdmin.openCount(content), tasks(of: board.id).count) // a change on its way counts too
        if open > 0 { return TX(open == 1 ? "settings.boards.open.one" : "settings.boards.open.other", ["count": String(open)]) }
        return boards.count == 1 ? TX("settings.boards.last") : nil
    }

    /// True when the board is there; false leaves the typed title in its field, with the reason under it.
    func addBoard(_ typed: String) async -> Bool {
        let title = BoardAdmin.clean(typed)
        guard !title.isEmpty, boardChange == nil else { return false }
        return await changeBoards(Self.newBoardRow, ["boards", "add", "--", title])
    }

    func deleteBoard(_ board: Board) async {
        guard deleteBlocked(board) == nil, await surfaces?.askDeleteBoard(title: board.title) == true else { return }
        // asked again after the question: a to-do may have come in meanwhile
        if let reason = deleteBlocked(board) { return refuseSetting(boardRow(board.id), reason) }
        guard await changeBoards(boardRow(board.id), ["boards", "delete", "--", board.id]) else { return }
        if boardId == board.id { boardId = nil }
        passing("boardDeleted", TX("notice.boardDeleted", ["board": board.title]))
    }

    private func changeBoards(_ row: String, _ arguments: [String]) async -> Bool {
        settingRefusals[row] = nil
        boardChange = row
        defer { boardChange = nil }
        let runner = seams.runner(settings)
        let result: Result<FocusAnswer, StoreError> = await writeWorker.run {
            do throws(StoreError) { return .success(try runner.run(arguments)) } catch { return .failure(error) }
        }
        await reload(force: true)
        await refreshDay()
        switch result {
        case .success: return true
        case .failure(.invalid(_, let message)): refuseSetting(row, message)
        case .failure(let error): refuseSetting(row, TX("settings.boards.failed", ["reason": reasonText(error)]))
        }
        return false
    }
}
