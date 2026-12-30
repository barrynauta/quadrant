import Foundation
import Testing
@testable import FocusCLIKit
@testable import QuadrantCore

let packageRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
let binDir = packageRoot.appendingPathComponent(".build/debug")

/// The example fixture (tools/fixture.sh) in a fresh folder, and `focus` run in-process on it.
final class CLIWorld {
    let root: URL
    var environment: [String: String]
    var stdin = ""
    var stdinIsTerminal = false

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("quadrant-cli-\(UUID().uuidString)")
        let p = Process()
        p.executableURL = packageRoot.appendingPathComponent("tools/fixture.sh")
        p.arguments = [root.path, binDir.path]
        try p.run()
        p.waitUntilExit()
        environment = ["QUADRANT_STATE_DIR": root.path + "/state", "QUADRANT_NOW": "2026-12-21T10:00:00+01:00", "QUADRANT_CLOCK": "fixed",
                       "TZ": "Europe/Brussels", "QUADRANT_STINT_STATUS": root.path + "/standin/status.json", "STANDIN_DIR": root.path + "/standin",
                       "QUADRANT_CALENDAR_FIXTURE": root.path + "/calendar.json", "HOME": root.path]
    }

    @discardableResult
    func run(_ args: String...) -> RunResult { run(args) }

    func run(_ args: [String]) -> RunResult {
        let input = stdin
        let env = RunEnvironment(environment: environment, stdoutIsTerminal: false, stdinIsTerminal: stdinIsTerminal,
                                 readStdin: { input }, currentDirectory: root.path)
        return FocusCLI.run(args, env)
    }

    func script(_ name: String, _ json: String) { try? Data(json.utf8).write(to: root.appendingPathComponent("standin/\(name)")) }
    func file(_ name: String) -> String { (try? String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)) ?? "" }
    func json(_ r: RunResult) -> [String: Any] { JSONRead.object(Data(r.stdout.utf8)) ?? [:] }
}

@Suite("focus command line", .serialized) struct CLITests {
    @Test("E9: the day names the calendar of an event, chosen by its id") func calendarOfIds() throws {
        let w = try CLIWorld()
        try Data(#"{"calendars": [{"id": "h", "name": "Home"}, {"id": "s", "name": "Sport"}], "events": [{"calendar": "h", "title": "Dentist", "start": "2026-12-21T09:00:00+01:00", "end": "2026-12-21T09:30:00+01:00"}, {"calendar": "s", "title": "Run", "start": "2026-12-21T18:00:00+01:00", "end": "2026-12-21T19:00:00+01:00"}]}"#.utf8)
            .write(to: w.root.appendingPathComponent("calendar.json"))
        #expect(w.run("day").stdout.contains("Run"))
        let settings = w.root.appendingPathComponent("state/settings.json")
        var raw = JSONRead.object(try Data(contentsOf: settings))!
        raw["calendars"] = ["h"]
        try JSONRead.data(raw)!.write(to: settings)
        let day = w.run("day").stdout
        #expect(day.contains("Dentist") && !day.contains("Run"))
    }

    @Test func helpAndVersionNeedNoBackend() throws {
        let w = try CLIWorld()
        w.environment["QUADRANT_STATE_DIR"] = w.root.path + "/empty"
        #expect(w.run("--version").stdout == "focus 1.0.0\n")
        let help = w.run("done", "--help")
        #expect(help.exitCode == 0)
        #expect(help.stdout.contains("USAGE: focus done <id> [--expect <hash>] [--json] [--source <name>] [--no-color]"))
        #expect(help.stdout.contains("-h, --help              Show help for this command."))
        #expect(w.run().stdout.hasPrefix("OVERVIEW: Read and change your Quadrant tasks"))
        #expect(w.run("boards", "hide", "-h").exitCode == 0)
        let r = w.run("boards")
        #expect(r.exitCode == 8)
        #expect(r.stdout.isEmpty)
        #expect(w.run("status").exitCode == 0)
        #expect(w.run("log").stdout == "The event log is empty.\n")
        #expect(w.run("backend").stdout == "No backend is set. Set one with: focus backend set kb <folder>\n")
    }

    @Test func usageErrorsComeFirstAndAreOneLine() throws {
        let w = try CLIWorld()
        w.environment["QUADRANT_STATE_DIR"] = w.root.path + "/empty"
        // a usage error wins over the missing backend
        let r = w.run("list", "--bogus")
        #expect(r.exitCode == 1)
        #expect(r.stderr == "focus: There is no option --bogus. See focus list --help.\n")
        #expect(w.run("state", "a1b2c3d4e5", "later").stderr == "focus: state cannot be later: use open, in-progress or done. See focus state --help.\n")
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "25:00").stderr.contains("--at cannot be 25:00"))
        #expect(w.run("add", "x", "--id", "ABC").exitCode == 1)
        #expect(w.run("edit", "7f3k9x2m4q").stderr.contains("Give at least one change."))
        #expect(w.run("edit", "7f3k9x2m4q", "--due", "today", "--clear-due").exitCode == 1)
        #expect(w.run("completed", "--within", "week").stderr.contains("--within does not apply to focus completed"))
        #expect(w.run("nosuch").stderr == "focus: There is no command nosuch. See focus --help.\n")
        let j = w.run("list", "--bogus", "--json")
        #expect(j.stderr == #"{"schema":1,"error":{"class":"usage","message":"There is no option --bogus. See focus list --help.","taskId":null}}"# + "\n")
        w.stdinIsTerminal = true
        #expect(w.run("add", "x", "--description", "-").stderr.contains("stdin is a terminal"))
    }

    @Test func readsMatchTheExamples() throws {
        let w = try CLIWorld()
        #expect(w.run("boards").stdout == "Errands\nGarden\nBooks  hidden\n")
        let m = w.run("matrix", "--within", "month")
        #expect(m.stdout.hasPrefix("Errands\n\nUrgent\n  m4n5p6q7r8  [ ]  Pay the invoice  due 2026-12-18  overdue 3d\n"))
        #expect(m.stdout.hasSuffix("\n\n1 later task hidden\n"))
        let mj = w.json(w.run("matrix", "Errands", "--json"))
        #expect((mj["quadrants"] as? [[String: Any]])?.count == 4)
        #expect(w.run("home").stdout.contains("  r5s6t7v8w9  [ ]  Prune the roses  Garden  due 2026-12-23\n"))
        let list = w.run("list", "--board", "Errands", "--state", "open", "--limit", "3", "--json")
        #expect(w.json(list)["total"] as? Int == 4)
        #expect(w.run("list", "--quadrant", "none").stdout == "c2d3e4f5g6  [ ]  Call the plumber  Errands  Unsorted\n")
        #expect(w.run("list", "--due-before", "2026-12-20").stdout.contains("m4n5p6q7r8"))
        #expect(w.run("show", "7f3k").stdout.contains("quadrant     Important (#important)\n"))
        #expect(w.run("show", "zzzz9999zz").exitCode == 2)
        #expect(w.run("completed").stdout == "q9w8e7r6t5  [x]  Renew the library card  Errands  Low  done 2026-12-21 09:12\n")
        let day = w.run("day")
        #expect(day.stdout == "Monday 2026-12-21\n09:00-09:30  event  Dentist\n10:30-11:00  task   m4n5p6q7r8  [ ]  Pay the invoice  Errands  armed\n12:00-12:30  quick  Lunch\n")
        #expect(w.run("day", "--date", "2026-12-24").stdout == "Thursday 2026-12-24\nNothing planned.\n")
        w.environment["QUADRANT_CALENDAR_FIXTURE"] = "refused"
        let refused = w.run("day", "--json")
        #expect(w.json(refused)["calendar"] as? String == "notAllowed")
        #expect(refused.stderr.contains("calendarNotAllowed"))
    }

    @Test func theMainFlowWritesThroughTheKBCommand() throws {
        let w = try CLIWorld()
        let add = w.run("add", "Book the train", "--board", "Errands", "--quadrant", "important", "--due", "tomorrow", "--duration", "45", "--id", "h2j3k4m5n6", "--json")
        #expect(add.exitCode == 0)
        #expect((w.json(add)["task"] as? [String: Any])?["hash"] as? String == "da811a66a2f7360d2e9a9f7a57ca911881b70e309226e567a048f5d3151249c3")
        #expect(w.run("add", "Book the train", "--id", "h2j3k4m5n6").stdout == "h2j3k4m5n6 already exists on Errands; nothing was added.\n")
        #expect(w.run("move", "c2d3e4f5g6", "--quadrant", "important").stdout == "Moved c2d3e4f5g6 to Important.\n")
        #expect(w.run("move", "c2d3e4f5g6", "--quadrant", "none").stdout == "Moved c2d3e4f5g6 to unsorted.\n")
        #expect(w.run("plan", "7f3k9x2m4q", "--at", "12:15").stdout == "Planned 7f3k9x2m4q on 2026-12-21 from 12:15 to 13:00.\n")
        let done = w.run("done", "m4n5p6q7r8")
        #expect(done.stdout == "Done: m4n5p6q7r8 Pay the invoice\nDisarmed the slot of m4n5p6q7r8 on 2026-12-21.\n")
        #expect(w.run("done", "m4n5p6q7r8").stdout == "m4n5p6q7r8 was already done at 2026-12-21 10:00; nothing changed.\n")
        #expect(w.run("restore", "q9w8e7r6t5").stdout == "Restored q9w8e7r6t5 to Errands: Renew the library card\n")
        #expect(w.run("restore", "q9w8e7r6t5").stdout.contains("is already open on Errands"))
        #expect(w.run("state", "a1b2c3d4e5", "open").stdout == "a1b2c3d4e5 is now open.\n")
        #expect(w.run("due", "7f3k9x2m4q", "2027-01-10").stdout == "7f3k9x2m4q is now due 2027-01-10.\n")
        #expect(w.run("due", "7f3k9x2m4q", "--clear-due").stdout == "7f3k9x2m4q has no due date now.\n")
        w.stdin = "Leave before nine\n"
        #expect(w.run("edit", "7f3k9x2m4q", "--description", "-", "--add-link", "https://example.org/b", "--tick-subtask", "2").exitCode == 0)
        #expect(w.run("show", "7f3k9x2m4q").stdout.contains("  Leave before nine\n"))
        #expect(w.run("edit", "7f3k9x2m4q", "--tick-subtask", "5").stderr == "focus: 7f3k9x2m4q has no subtask 5; it has 2.\n")
        #expect(w.run("state", "m4n5p6q7r8", "in-progress").stdout == "Restored m4n5p6q7r8 to Errands: Pay the invoice\n")
        let log = w.run("log", "--limit", "3")
        #expect(log.stdout.contains("write  cli:cli"))
        #expect(w.file("kb/Errands-done.md").contains("q9w8e7r6t5") == false)
        // the KB stand-in saw ids and classes only
        #expect(!w.file("standin/kb-requests.jsonl").contains("Book the train"))
    }

    @Test func refusalsAndFailuresGiveTheirExitCodes() throws {
        let w = try CLIWorld()
        #expect(w.run("add", "Learn the flute", "--quadrant", "someday").exitCode == 4)
        #expect(w.run("add", String(repeating: "a", count: 201)).exitCode == 4)
        w.script("kb-script.json", #"{"quarantineWords": ["abc"]}"#)
        #expect(w.run("add", "Store the key abc").exitCode == 6)
        w.script("kb-script.json", #"{"fail": "busy"}"#)
        #expect(w.run("edit", "7f3k9x2m4q", "--title", "New").stderr == "focus: Errands is busy, try again.\n")
        w.script("kb-script.json", #"{}"#)
        let old = "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c"
        #expect(w.run("edit", "7f3k9x2m4q", "--add-note", "One.", "--source", "nightly").exitCode == 0)
        let conflict = w.run("edit", "7f3k9x2m4q", "--title", "My title", "--expect", old, "--json")
        #expect(conflict.exitCode == 3)
        #expect(conflict.stderr.contains(#""writer":"cli:nightly""#))
        #expect(w.run("start", "c2d3e4f5g6").exitCode == 4)
        #expect(w.run("restore", "a1b2c3d4e5").stdout.contains("already open"))
        // every board hidden
        #expect(w.run("boards", "hide", "Errands").exitCode == 0)
        #expect(w.run("boards", "hide", "Errands").stdout == "Errands is already hidden; nothing changed.\n")
        #expect(w.run("boards", "hide", "Garden").exitCode == 0)
        #expect(w.run("add", "Buy milk").exitCode == 4)
        #expect(w.run("boards", "show", "Garden").stdout == "Garden is shown.\n")
        // an untrusted KB write command
        let cmd = w.root.appendingPathComponent("kb-write")
        try Data("#!/bin/sh\n".utf8).write(to: cmd)
        chmod(cmd.path, 0o777)
        let bad = w.run("backend", "set", "kb", w.root.path + "/kb", "--write-command", cmd.path, "--json")
        #expect(bad.exitCode == 5)
        #expect(bad.stderr.contains(#""setting":"kbWriteCommand""#))
        #expect(w.run("backend", "set", "kb", w.root.path + "/standin").exitCode == 4)
        #expect(w.run("backend", "set", "kb", w.root.path + "/nosuch").exitCode == 2)
        #expect(w.run("backend", "set", "folder", w.root.path + "/kb", "--write-command", cmd.path).exitCode == 1)
    }

    @Test func theTimerFlowWithTheStintStandIn() throws {
        let w = try CLIWorld()
        #expect(w.run("start", "m4n5p6q7r8").stdout == "Armed m4n5p6q7r8 for 10:30 to 11:00. Quadrant asks Stint at 10:30 while the app runs.\n")
        #expect(w.run("plan", "7f3k9x2m4q", "--at", "10:00", "--length", "60").exitCode == 0)
        #expect(w.run("start", "7f3k9x2m4q").stdout == "Started focus on 7f3k9x2m4q until 10:55, break until 11:00.\n")
        let status = w.run("status")
        #expect(status.stdout.hasPrefix("Timer: focus, 55m left, ends 10:55 (Draft the trip budget, 7f3k9x2m4q)\n"))
        #expect(w.json(w.run("status", "--json"))["watching"] as? String == "appNotRunning")
        #expect(w.run("day").stdout.contains("Draft the trip budget  Errands  running"))
        #expect(w.run("start", "7f3k9x2m4q").stdout.contains("already runs"))
        // another task cannot start while the timer runs: it waits, exit 7
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "10:00").exitCode == 0)
        let wait = w.run("start", "c2d3e4f5g6")
        #expect(wait.exitCode == 7)
        #expect(wait.stdout.contains("waits"))
        #expect(wait.stderr == "focus: Stint refused: a timer is already running\n")
        #expect(w.run("disarm", "c2d3e4f5g6").stdout == "Disarmed c2d3e4f5g6.\n")
        #expect(w.run("disarm", "c2d3e4f5g6").stderr.contains("is not armed"))
        let unplan = w.run("unplan", "7f3k9x2m4q")
        #expect(unplan.stdout == "Took 7f3k9x2m4q off 2026-12-21.\nStopped the timer of 7f3k9x2m4q.\n")
        #expect(w.run("unplan", "7f3k9x2m4q").stderr.contains("is not on the day plan"))
        #expect(w.run("stop").stderr == "focus: No timer is running; nothing changed.\n")
        #expect(w.run("plan", "7f3k9x2m4q", "--at", "10:00", "--length", "15").exitCode == 0)
        #expect(w.run("start", "7f3k9x2m4q").stdout == "Started focus on 7f3k9x2m4q until 10:15.\n")
        #expect(w.run("stop").stdout == "Asked Stint to stop the timer.\nDisarmed the slot of 7f3k9x2m4q on 2026-12-21.\n")
        // a failing stop
        _ = w.run("start", "7f3k9x2m4q")
        w.script("stint-script.json", #"{"contract": 2, "stop": {"answer": "fail", "exit": 1, "message": "status file locked"}}"#)
        let failed = w.run("stop", "--json")
        #expect(failed.exitCode == 7)
        #expect(failed.stderr.contains(#""errorClass":"exit1""#))
        let done = w.run("done", "7f3k9x2m4q")
        #expect(done.exitCode == 0)
        #expect(done.stderr.contains("is done, but Stint did not stop its timer"))
        // Stint missing
        w.script("stint-script.json", #"{"contract": 2}"#)
        _ = try? FileManager.default.removeItem(atPath: w.root.path + "/standin/status.json")
        try Data(#"{"schema":1,"backend":"kb","folder":"\#(w.root.path)/kb","kbWriteCommand":"\#(binDir.path)/kb-write-standin","stintCommand":"/nonexistent/stint"}"#.utf8)
            .write(to: w.root.appendingPathComponent("state/settings.json"))
        #expect(w.run("status").stdout.hasPrefix("Timer: Stint is not installed"))
        #expect(w.run("plan", "c2d3e4f5g6", "--at", "10:00").exitCode == 0)
        let missing = w.run("start", "c2d3e4f5g6", "--json")
        #expect(missing.exitCode == 7)
        #expect(missing.stderr.contains(#""setting":"stintCommand""#))
    }

    @Test func hidingABoardAndSwitchingTheBackendTakeEntriesOff() throws {
        let w = try CLIWorld()
        #expect(w.run("plan", "r5s6t7v8w9", "--at", "11:00").exitCode == 0)
        #expect(w.run("start", "r5s6t7v8w9").exitCode == 0)
        let hide = w.run("boards", "hide", "Garden")
        #expect(hide.stdout == "Garden is hidden. Its file is untouched.\nDisarmed the slot of r5s6t7v8w9 on 2026-12-21.\nTook r5s6t7v8w9 off 2026-12-21.\n")
        #expect(hide.stderr == "focus: 1 entry left the day plan: their board is hidden.\n")
        let tasks = w.root.appendingPathComponent("Tasks")
        try FileManager.default.createDirectory(at: tasks, withIntermediateDirectories: true)
        try Data("- [ ] Folder task\n".utf8).write(to: tasks.appendingPathComponent("Home.md"))
        let set = w.run("backend", "set", "folder", "Tasks")
        #expect(set.stdout.hasPrefix("The backend is now folder \(tasks.path).\nDisarmed the slot of m4n5p6q7r8 on 2026-12-21.\n"))
        #expect(w.run("boards").stdout == "Home\n")
        #expect(w.run("add", "Second", "--json").exitCode == 0)
        #expect(w.run("day").stdout == "Monday 2026-12-21\n09:00-09:30  event  Dentist\n12:00-12:30  quick  Lunch\n")
        #expect(w.run("move", w.json(w.run("list", "--json")).description.isEmpty ? "x" : "zzzzzzzzzz", "--board", "Home").exitCode == 2)
        #expect(w.run("backend").stdout == "folder \(tasks.path)\n")
    }

    @Test func movingToAHiddenBoardTakesTheEntryOff() throws {
        let w = try CLIWorld()
        _ = w.run("plan", "m4n5p6q7r8", "--at", "10:00")
        _ = w.run("start", "m4n5p6q7r8")
        let r = w.run("move", "m4n5p6q7r8", "--board", "Books")
        #expect(r.stdout == "Moved m4n5p6q7r8 to Books.\nStopped the timer of m4n5p6q7r8.\nTook m4n5p6q7r8 off 2026-12-21.\n")
        #expect(w.file("kb/Books.md").contains("m4n5p6q7r8"))
    }

    @Test func colourOnlyOnATerminal() throws {
        let w = try CLIWorld()
        let env = RunEnvironment(environment: w.environment, stdoutIsTerminal: true, currentDirectory: w.root.path)
        #expect(FocusCLI.run(["matrix"], env).stdout.contains("\u{1B}[31moverdue 3d"))
        #expect(!FocusCLI.run(["matrix", "--no-color"], env).stdout.contains("\u{1B}["))
        var noColor = env
        noColor.environment["NO_COLOR"] = "1"
        #expect(!FocusCLI.run(["matrix"], noColor).stdout.contains("\u{1B}["))
    }
}
