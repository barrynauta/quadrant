import ArgumentParser
import QuadrantCore

// The command tree of COMMANDS.md 1, declared with swift-argument-parser. Values are taken as
// strings and checked by focus itself, so a bad value gets the wording of texts.json and exit 1.

struct GlobalOptions: ParsableArguments {
    @Flag(name: .customLong("json"), help: ArgumentHelp(T("help.option.json")))
    var json = false
    @Option(name: .customLong("source"), help: ArgumentHelp(T("help.option.source"), valueName: "name"))
    var source: String?
    @Flag(name: .customLong("no-color"), help: ArgumentHelp(T("help.option.noColor")))
    var noColor = false
}

protocol FocusCommand: ParsableCommand {
    var global: GlobalOptions { get }
    /// The words after `focus`, as in `See focus boards hide --help.`
    static var path: String { get }
}

private func idArg() -> ArgumentHelp { ArgumentHelp(T("help.arg.id"), valueName: "id") }
private func withinHelp() -> ArgumentHelp { ArgumentHelp(T("help.option.within"), valueName: "W") }

struct Focus: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "focus",
        abstract: T("help.focus.abstract"),
        discussion: T("help.focus.discussion"),
        subcommands: [Boards.self, Matrix.self, Home.self, ListCmd.self, Show.self, Add.self, Edit.self, Move.self,
                      StateCmd.self, DoneCmd.self, Restore.self, Due.self, Completed.self, Day.self, Plan.self,
                      Unplan.self, Start.self, Stop.self, Disarm.self, Status.self, Backend.self, Log.self])
    @Flag(name: .customLong("version"), help: ArgumentHelp(T("help.option.version")))
    var version = false
}

struct Boards: FocusCommand {
    static let path = "boards"
    static let configuration = CommandConfiguration(commandName: "boards", abstract: T("help.boards.abstract"),
                                                    discussion: T("help.boards.discussion"),
                                                    subcommands: [BoardsShow.self, BoardsHide.self, BoardsAdd.self, BoardsDelete.self])
    @OptionGroup var global: GlobalOptions
}

struct BoardsShow: FocusCommand {
    static let path = "boards show"
    static let configuration = CommandConfiguration(commandName: "show", abstract: T("help.boards.show.abstract"))
    @Argument(help: ArgumentHelp(T("help.boards.arg.board"), valueName: "board")) var board: String
    @OptionGroup var global: GlobalOptions
}

struct BoardsHide: FocusCommand {
    static let path = "boards hide"
    static let configuration = CommandConfiguration(commandName: "hide", abstract: T("help.boards.hide.abstract"))
    @Argument(help: ArgumentHelp(T("help.boards.arg.board"), valueName: "board")) var board: String
    @OptionGroup var global: GlobalOptions
}

struct BoardsAdd: FocusCommand {
    static let path = "boards add"
    static let configuration = CommandConfiguration(commandName: "add", abstract: T("help.boards.add.abstract"))
    @Argument(help: ArgumentHelp(T("help.boards.arg.title"), valueName: "title")) var title: String
    @OptionGroup var global: GlobalOptions
}

struct BoardsDelete: FocusCommand {
    static let path = "boards delete"
    static let configuration = CommandConfiguration(commandName: "delete", abstract: T("help.boards.delete.abstract"))
    @Argument(help: ArgumentHelp(T("help.boards.arg.delete"), valueName: "board")) var board: String
    @OptionGroup var global: GlobalOptions
}

struct Matrix: FocusCommand {
    static let path = "matrix"
    static let configuration = CommandConfiguration(commandName: "matrix", abstract: T("help.matrix.abstract"), discussion: T("help.matrix.discussion"))
    @Argument(help: ArgumentHelp(T("help.matrix.arg.board"), valueName: "board")) var board: String?
    @Option(name: .customLong("within"), help: withinHelp()) var within: String?
    @OptionGroup var global: GlobalOptions
}

struct Home: FocusCommand {
    static let path = "home"
    static let configuration = CommandConfiguration(commandName: "home", abstract: T("help.home.abstract"))
    @Option(name: .customLong("within"), help: withinHelp()) var within: String?
    @OptionGroup var global: GlobalOptions
}

struct ListCmd: FocusCommand {
    static let path = "list"
    static let configuration = CommandConfiguration(commandName: "list", abstract: T("help.list.abstract"), discussion: T("help.list.discussion"))
    @Option(name: .customLong("board"), help: ArgumentHelp(T("help.list.option.board"), valueName: "board")) var board: String?
    @Option(name: .customLong("quadrant"), help: ArgumentHelp(T("help.list.option.quadrant"), valueName: "key")) var quadrant: String?
    @Option(name: .customLong("state"), help: ArgumentHelp(T("help.list.option.state"), valueName: "state")) var state: String?
    @Option(name: .customLong("due-before"), help: ArgumentHelp(T("help.list.option.dueBefore"), valueName: "date")) var dueBefore: String?
    @Option(name: .customLong("within"), help: withinHelp()) var within: String?
    @Option(name: .customLong("limit"), help: ArgumentHelp(T("help.list.option.limit"), valueName: "n")) var limit: String?
    @OptionGroup var global: GlobalOptions
}

struct Show: FocusCommand {
    static let path = "show"
    static let configuration = CommandConfiguration(commandName: "show", abstract: T("help.show.abstract"))
    @Argument(help: idArg()) var id: String
    @OptionGroup var global: GlobalOptions
}

struct Add: FocusCommand {
    static let path = "add"
    static let configuration = CommandConfiguration(commandName: "add", abstract: T("help.add.abstract"), discussion: T("help.add.discussion"))
    @Argument(help: ArgumentHelp(T("help.add.arg.title"), valueName: "title")) var title: String
    @Option(name: .customLong("id"), help: ArgumentHelp(T("help.add.option.id"), valueName: "id")) var id: String?
    @Option(name: .customLong("board"), help: ArgumentHelp(T("help.add.option.board"), valueName: "board")) var board: String?
    @Option(name: .customLong("quadrant"), help: ArgumentHelp(T("help.add.option.quadrant"), valueName: "key")) var quadrant: String?
    @Option(name: .customLong("due"), help: ArgumentHelp(T("help.add.option.due"), valueName: "date")) var due: String?
    @Option(name: .customLong("duration"), help: ArgumentHelp(T("help.add.option.duration"), valueName: "duration")) var duration: String?
    @Option(name: .customLong("description"), help: ArgumentHelp(T("help.add.option.description"), valueName: "-")) var description: String?
    @Option(name: .customLong("note"), help: ArgumentHelp(T("help.add.option.note"), valueName: "text")) var note: [String] = []
    @Option(name: .customLong("link"), help: ArgumentHelp(T("help.add.option.link"), valueName: "url")) var link: [String] = []
    @Option(name: .customLong("subtask"), help: ArgumentHelp(T("help.add.option.subtask"), valueName: "text")) var subtask: [String] = []
    @OptionGroup var global: GlobalOptions
}

struct Edit: FocusCommand {
    static let path = "edit"
    static let configuration = CommandConfiguration(commandName: "edit", abstract: T("help.edit.abstract"), discussion: T("help.edit.discussion"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("title"), help: ArgumentHelp(T("help.edit.option.title"), valueName: "title")) var title: String?
    @Option(name: .customLong("description"), help: ArgumentHelp(T("help.edit.option.description"), valueName: "-")) var description: String?
    @Option(name: .customLong("due"), help: ArgumentHelp(T("help.edit.option.due"), valueName: "date")) var due: String?
    @Flag(name: .customLong("clear-due"), help: ArgumentHelp(T("help.edit.option.clearDue"))) var clearDue = false
    @Option(name: .customLong("duration"), help: ArgumentHelp(T("help.edit.option.duration"), valueName: "duration")) var duration: String?
    @Flag(name: .customLong("clear-duration"), help: ArgumentHelp(T("help.edit.option.clearDuration"))) var clearDuration = false
    @Option(name: .customLong("add-note"), help: ArgumentHelp(T("help.edit.option.addNote"), valueName: "text")) var addNote: [String] = []
    @Flag(name: .customLong("clear-notes"), help: ArgumentHelp(T("help.edit.option.clearNotes"))) var clearNotes = false
    @Option(name: .customLong("add-link"), help: ArgumentHelp(T("help.edit.option.addLink"), valueName: "url")) var addLink: [String] = []
    @Flag(name: .customLong("clear-links"), help: ArgumentHelp(T("help.edit.option.clearLinks"))) var clearLinks = false
    @Option(name: .customLong("add-subtask"), help: ArgumentHelp(T("help.edit.option.addSubtask"), valueName: "text")) var addSubtask: [String] = []
    @Option(name: .customLong("tick-subtask"), help: ArgumentHelp(T("help.edit.option.tickSubtask"), valueName: "n")) var tickSubtask: [String] = []
    @Option(name: .customLong("untick-subtask"), help: ArgumentHelp(T("help.edit.option.untickSubtask"), valueName: "n")) var untickSubtask: [String] = []
    @Flag(name: .customLong("clear-subtasks"), help: ArgumentHelp(T("help.edit.option.clearSubtasks"))) var clearSubtasks = false
    /// The app's whole-list edits (EXTEND-NOTES.md); hidden from the help.
    @Option(name: .customLong("set-notes"), help: .hidden) var setNotes: String?
    @Option(name: .customLong("set-links"), help: .hidden) var setLinks: String?
    @Option(name: .customLong("set-subtasks"), help: .hidden) var setSubtasks: String?
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct Move: FocusCommand {
    static let path = "move"
    static let configuration = CommandConfiguration(commandName: "move", abstract: T("help.move.abstract"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("quadrant"), help: ArgumentHelp(T("help.move.option.quadrant"), valueName: "key")) var quadrant: String?
    @Option(name: .customLong("board"), help: ArgumentHelp(T("help.move.option.board"), valueName: "board")) var board: String?
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct StateCmd: FocusCommand {
    static let path = "state"
    static let configuration = CommandConfiguration(commandName: "state", abstract: T("help.state.abstract"))
    @Argument(help: idArg()) var id: String
    @Argument(help: ArgumentHelp(T("help.state.arg.state"), valueName: "state")) var state: String
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct DoneCmd: FocusCommand {
    static let path = "done"
    static let configuration = CommandConfiguration(commandName: "done", abstract: T("help.done.abstract"), discussion: T("help.done.discussion"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct Restore: FocusCommand {
    static let path = "restore"
    static let configuration = CommandConfiguration(commandName: "restore", abstract: T("help.restore.abstract"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct Due: FocusCommand {
    static let path = "due"
    static let configuration = CommandConfiguration(commandName: "due", abstract: T("help.due.abstract"))
    @Argument(help: idArg()) var id: String
    @Argument(help: ArgumentHelp(T("help.due.arg.date"), valueName: "date")) var date: String?
    @Flag(name: .customLong("clear-due"), help: ArgumentHelp(T("help.due.option.clearDue"))) var clearDue = false
    @Option(name: .customLong("expect"), help: ArgumentHelp(T("help.option.expect"), valueName: "hash")) var expect: String?
    @OptionGroup var global: GlobalOptions
}

struct Completed: FocusCommand {
    static let path = "completed"
    static let configuration = CommandConfiguration(commandName: "completed", abstract: T("help.completed.abstract"))
    /// Accepted only to answer with `error.usage.withinNotHere`.
    @Option(name: .customLong("within"), help: .hidden) var within: String?
    @OptionGroup var global: GlobalOptions
}

struct Day: FocusCommand {
    static let path = "day"
    static let configuration = CommandConfiguration(commandName: "day", abstract: T("help.day.abstract"), discussion: T("help.day.discussion"))
    @Option(name: .customLong("date"), help: ArgumentHelp(T("help.option.date"), valueName: "date")) var date: String?
    @Option(name: .customLong("within"), help: .hidden) var within: String?
    @OptionGroup var global: GlobalOptions
}

struct Plan: FocusCommand {
    static let path = "plan"
    static let configuration = CommandConfiguration(commandName: "plan", abstract: T("help.plan.abstract"), discussion: T("help.plan.discussion"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("at"), help: ArgumentHelp(T("help.plan.option.at"), valueName: "HH:MM")) var at: String?
    @Option(name: .customLong("date"), help: ArgumentHelp(T("help.option.date"), valueName: "date")) var date: String?
    @Option(name: .customLong("length"), help: ArgumentHelp(T("help.plan.option.length"), valueName: "length")) var length: String?
    @OptionGroup var global: GlobalOptions
}

struct Unplan: FocusCommand {
    static let path = "unplan"
    static let configuration = CommandConfiguration(commandName: "unplan", abstract: T("help.unplan.abstract"))
    @Argument(help: idArg()) var id: String
    @Option(name: .customLong("date"), help: ArgumentHelp(T("help.option.date"), valueName: "date")) var date: String?
    @OptionGroup var global: GlobalOptions
}

struct Start: FocusCommand {
    static let path = "start"
    static let configuration = CommandConfiguration(commandName: "start", abstract: T("help.start.abstract"), discussion: T("help.start.discussion"))
    @Argument(help: idArg()) var id: String
    @OptionGroup var global: GlobalOptions
}

struct Stop: FocusCommand {
    static let path = "stop"
    static let configuration = CommandConfiguration(commandName: "stop", abstract: T("help.stop.abstract"))
    @OptionGroup var global: GlobalOptions
}

struct Disarm: FocusCommand {
    static let path = "disarm"
    static let configuration = CommandConfiguration(commandName: "disarm", abstract: T("help.disarm.abstract"))
    @Argument(help: idArg()) var id: String
    @OptionGroup var global: GlobalOptions
}

struct Status: FocusCommand {
    static let path = "status"
    static let configuration = CommandConfiguration(commandName: "status", abstract: T("help.status.abstract"))
    @OptionGroup var global: GlobalOptions
}

struct Backend: FocusCommand {
    static let path = "backend"
    static let configuration = CommandConfiguration(commandName: "backend", abstract: T("help.backend.abstract"), subcommands: [BackendSet.self])
    @OptionGroup var global: GlobalOptions
}

struct BackendSet: FocusCommand {
    static let path = "backend set"
    static let configuration = CommandConfiguration(commandName: "set", abstract: T("help.backend.set.abstract"), discussion: T("help.backend.set.discussion"))
    @Argument(help: ArgumentHelp(T("help.backend.set.arg.kind"), valueName: "kind")) var kind: String
    @Argument(help: ArgumentHelp(T("help.backend.set.arg.path"), valueName: "path")) var path: String
    @Option(name: .customLong("write-command"), help: ArgumentHelp(T("help.backend.set.option.writeCommand"), valueName: "path")) var writeCommand: String?
    @OptionGroup var global: GlobalOptions
}

struct Log: FocusCommand {
    static let path = "log"
    static let configuration = CommandConfiguration(commandName: "log", abstract: T("help.log.abstract"))
    @Option(name: .customLong("limit"), help: ArgumentHelp(T("help.log.option.limit"), valueName: "n")) var limit: String?
    @OptionGroup var global: GlobalOptions
}
