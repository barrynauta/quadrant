import Foundation

/// Adding and deleting a board (CR-N1). The rules both backends share are here; the folder backend also does
/// its files here. A knowledge base does its own files, in its write command.
public struct BoardAdmin: Sendable {
    public static let titleLimit = 40
    /// Deleted boards of a folder move to this folder inside it. Nothing is erased.
    public static let archiveFolder = "_archive"

    public enum TitleProblem: Equatable, Sendable { case notValid, taken }

    /// The title as it is stored: spaces at the ends and doubled spaces are taken out.
    public static func clean(_ title: String) -> String {
        title.split(whereSeparator: { $0 == " " || $0 == "\t" }).joined(separator: " ")
    }

    /// What is wrong with a (clean) title for a new board; nil when it can be used.
    public static func problem(_ title: String, boards: [Board], kind: BackendKind) -> TitleProblem? {
        guard (1...titleLimit).contains(title.count), title.contains(where: { $0.isLetter || $0.isNumber }),
              !title.unicodeScalars.contains(where: { CharacterSet.controlCharacters.union(.newlines).contains($0) }) else { return .notValid }
        let name = title.lowercased()
        if boards.contains(where: { $0.title.lowercased() == name || $0.id.lowercased() == name }) { return .taken }
        guard kind == .folder else { return nil }
        // the title is the file name, and some names mean something else to the folder backend
        if title.hasPrefix(".") || name.hasSuffix("-done") || title.contains("/") || title.contains(":") { return .notValid }
        if let original = BoardCatalog.copyOriginal(name), boards.contains(where: { $0.id.lowercased() == original }) { return .notValid }
        return nil
    }

    /// The board a folder would get for a title: its file does not exist yet.
    public static func planned(_ title: String, in folder: URL) -> Board {
        let file = folder.appendingPathComponent(title + ".md")
        return Board(id: title, title: title, file: file, doneFile: BoardCatalog.doneURL(file), order: -1)
    }

    public static func openCount(_ content: BoardContent) -> Int { content.tasks.filter { $0.state != .done }.count }

    // MARK: the folder backend

    /// An empty file. A file that is there already is never replaced.
    static func addFile(_ board: Board) throws(StoreError) {
        let fd = open(board.file.path, O_WRONLY | O_CREAT | O_EXCL, 0o644)
        guard fd >= 0 else {
            if errno == EEXIST { throw .invalid(field: "title", message: "taken") }
            throw .writeFailed(errorClass: "writeFailed")
        }
        close(fd)
    }

    /// The board file and its done file move to `_archive/<title>-<date>`; refused while a task is open.
    @discardableResult
    static func archiveFiles(_ board: Board, reader: BoardReader, day: LocalDate) throws(StoreError) -> URL {
        let content = reader.read(board, checkDownload: true)
        guard content.parsed != nil else { throw content.health == .downloading ? .notDownloaded(board: board.title) : .unreadable(board: board.title) }
        guard !content.readOnly else { throw .newerVersion(file: board.file.lastPathComponent) }
        let open = openCount(content)
        guard open == 0 else { throw .invalid(field: "openTasks", message: String(open)) }
        let fm = FileManager.default
        let base = board.file.deletingLastPathComponent().appendingPathComponent(archiveFolder, isDirectory: true)
        let name = "\(board.id)-\(day.description)"
        var target = base.appendingPathComponent(name, isDirectory: true), n = 2
        while fm.fileExists(atPath: target.path) { target = base.appendingPathComponent("\(name)-\(n)", isDirectory: true); n += 1 }
        var moved: [(from: URL, to: URL)] = []
        do {
            try fm.createDirectory(at: target, withIntermediateDirectories: true)
            // the done file first: until the board file goes, the board is still there
            for file in [board.doneFile, board.file] where fm.fileExists(atPath: file.path) {
                let to = target.appendingPathComponent(file.lastPathComponent)
                try fm.moveItem(at: file, to: to)
                moved.append((file, to))
            }
        } catch {
            for m in moved { try? fm.moveItem(at: m.to, to: m.from) }
            throw .writeFailed(errorClass: "renameFailed")
        }
        return target
    }
}
