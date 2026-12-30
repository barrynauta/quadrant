import Foundation
import Testing
@testable import FocusCLIKit
@testable import QuadrantCore

/// CR-N1: `focus boards add` and `focus boards delete`, on both backends.
@Suite("boards are added and deleted", .serialized) struct BoardAdminTests {
    private func folderWorld() throws -> (CLIWorld, URL) {
        let w = try CLIWorld()
        let folder = w.root.appendingPathComponent("boards")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("- [ ] Buy bread\n".utf8).write(to: folder.appendingPathComponent("Home.md"))
        try Data("- [x] Dig (done 2026-12-01T10:00+01:00) <!-- id:r5s6t7v8w9 -->\n".utf8).write(to: folder.appendingPathComponent("Garden.md"))
        try Data("- [x] Sow (done 2026-11-01T10:00+01:00) <!-- id:s5s6t7v8w9 -->\n".utf8).write(to: folder.appendingPathComponent("Garden-done.md"))
        #expect(w.run("backend", "set", "folder", folder.path).exitCode == 0)
        return (w, folder)
    }

    private func titles(_ w: CLIWorld) -> [String] { (w.json(w.run("boards", "--json"))["boards"] as? [[String: Any]] ?? []).compactMap { $0["title"] as? String } }

    @Test func aFolderGetsAFileAndTasksGoIntoIt() throws {
        let (w, folder) = try folderWorld()
        #expect(w.run("boards", "add", "  Music   lessons ").stdout == "Music lessons is added.\n")
        #expect(titles(w) == ["Garden", "Home", "Music lessons"])
        #expect(w.run("add", "Tune the piano", "--board", "Music lessons").exitCode == 0)
        #expect(try String(contentsOf: folder.appendingPathComponent("Music lessons.md"), encoding: .utf8).contains("Tune the piano"))
    }

    @Test(arguments: ["", "  ", "a/b", "a:b", ".hidden", "Home-done", "Home 2", "???", "two\nlines", String(repeating: "x", count: 41), "home", "GARDEN"])
    func aTitleThatCannotBeUsedChangesNothing(_ title: String) throws {
        let (w, folder) = try folderWorld()
        let before = try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
        let r = w.run("boards", "add", "--json", "--", title)
        #expect(r.exitCode == 4)
        #expect(r.stderr.contains("\"title\""))
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted() == before)
    }

    @Test func aBoardWithOpenTasksStays() throws {
        let (w, folder) = try folderWorld()
        let r = w.run("boards", "delete", "Home")
        #expect(r.exitCode == 4)
        #expect(r.stderr.contains("Home has 1 open to-do left"))
        #expect(FileManager.default.fileExists(atPath: folder.appendingPathComponent("Home.md").path))
    }

    @Test func aFinishedBoardMovesToTheArchiveWithItsDoneFile() throws {
        let (w, folder) = try folderWorld()
        let file = w.root.appendingPathComponent("state/settings.json")
        var raw = JSONRead.object(try Data(contentsOf: file))!
        raw["captureBoard"] = "Garden"
        try JSONRead.data(raw)!.write(to: file)
        w.run("boards", "hide", "Garden")
        #expect(w.run("boards", "delete", "garden").exitCode == 0)
        #expect(titles(w) == ["Home"])
        let archive = folder.appendingPathComponent("_archive/Garden-2026-12-21")
        #expect(try FileManager.default.contentsOfDirectory(atPath: archive.path).sorted() == ["Garden-done.md", "Garden.md"])
        #expect(!w.file("state/settings.json").contains("Garden"))
        // the same title again is a fresh, shown board, and a second archive of the day gets its own folder
        #expect(w.run("boards", "add", "Garden").exitCode == 0)
        #expect(!w.run("boards").stdout.contains("hidden"))
        #expect(w.run("boards", "delete", "Garden").exitCode == 0)
        #expect(FileManager.default.fileExists(atPath: folder.appendingPathComponent("_archive/Garden-2026-12-21-2/Garden.md").path))
    }

    @Test func theLastBoardStays() throws {
        let (w, _) = try folderWorld()
        let id = (w.json(w.run("list", "--board", "Home", "--json"))["tasks"] as? [[String: Any]])?.first?["id"] as? String
        #expect(w.run("done", id ?? "").exitCode == 0)
        #expect(w.run("boards", "delete", "Garden").exitCode == 0)
        let r = w.run("boards", "delete", "Home")
        #expect(r.exitCode == 4 && r.stderr.contains("only board"))
    }

    @Test func aKnowledgeBaseDoesItThroughItsCommand() throws {
        let w = try CLIWorld()
        #expect(w.run("boards", "add", "Music").exitCode == 0)
        #expect(titles(w) == ["Errands", "Garden", "Books", "Music"])
        #expect(w.run("boards", "delete", "Garden").exitCode == 4)
        #expect(w.run("boards", "delete", "Music").exitCode == 0)
        #expect(titles(w) == ["Errands", "Garden", "Books"])
        let log = w.file("standin/kb-requests.jsonl")
        #expect(log.contains("addBoard") && log.contains("deleteBoard"))
    }

    @Test func anOldWriteCommandIsNamed() throws {
        let w = try CLIWorld()
        let old = w.root.appendingPathComponent("old-command")
        try Data("#!/bin/sh\ncat >/dev/null\necho '{\"field\": \"op\"}'\nexit 4\n".utf8).write(to: old)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: old.path)
        let file = w.root.appendingPathComponent("state/settings.json")
        var raw = JSONRead.object(try Data(contentsOf: file))!
        raw["kbWriteCommand"] = old.path
        try JSONRead.data(raw)!.write(to: file)
        #expect(w.run("boards", "add", "Music").stderr.contains("Update it first"))
    }
}
