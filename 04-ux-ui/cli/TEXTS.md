# Quadrant CLI: texts (step 4)

Every visible text of `focus`, by key, English only. The source is [texts.json](texts.json); this file lists the same keys and values for review. Placeholders are in braces and are filled by the program: ids, board titles, quadrant labels and keys, dates, times, counts, and Stint's own message, which is shown unchanged. A line break inside a value is shown as `\n`. An empty value prints nothing. Where each key is used: [COMMANDS.md](COMMANDS.md).


## Help texts (help.*): the abstract, discussion, argument and option help of every command

| Key | Text |
|---|---|
| `help.focus.abstract` | Read and change your Quadrant tasks, day plan and timer from the terminal. |
| `help.focus.discussion` | focus works on the same boards and day plan as the Quadrant app. Every command takes --json for scripts and agents, never asks a question, and exits 0 on success.\n\nExit codes: 0 success, 1 usage error, 2 not found, 3 conflict, 4 refused, 5 storage failure, 6 held back by the KB gate, 7 Stint failed, 8 no backend set.\n\nStart with: focus backend set kb <folder>  or  focus backend set folder <folder> |
| `help.option.json` | Print one JSON object on stdout (schema 1); errors become one JSON line on stderr. |
| `help.option.source` | Label the writer in the event log as cli:<name> (letters, digits and hyphen, 1 to 32). Default: FOCUS_SOURCE, else cli. |
| `help.option.noColor` | Print without colour (also when NO_COLOR is set or stdout is not a terminal). |
| `help.option.version` | Print the version of focus and exit. |
| `help.option.help` | Show help for this command. |
| `help.option.expect` | The hash of the task as you last read it. If the task changed since, nothing is written and focus exits 3. |
| `help.option.within` | Hide tasks due later than this: <n>d (1 to 3650), week, month, 3months or all. Overdue and undated tasks always show. |
| `help.option.board` | A board by its id or its title. |
| `help.option.quadrant` | A quadrant by its key, with or without #. |
| `help.option.date` | A date: YYYY-MM-DD, today or tomorrow. Default: today. |
| `help.arg.id` | A task id, or a unique start of it of at least 4 characters. |
| `help.boards.abstract` | List the boards of the backend. |
| `help.boards.discussion` | Boards you hid are listed with the mark hidden. Hide or show a board with focus boards hide <board> and focus boards show <board>. |
| `help.boards.show.abstract` | Show a hidden board again in the home list, the matrix default and the app. |
| `help.boards.hide.abstract` | Hide a board from the home list, the matrix default and the app. Its file stays untouched; its tasks leave the day plan. |
| `help.boards.add.abstract` | Add a board: a new, empty to-do file. |
| `help.boards.delete.abstract` | Delete a board that has no open tasks. Its files move to the folder _archive; nothing is erased. |
| `help.boards.arg.title` | The title of the new board, 1 to 40 characters. |
| `help.boards.arg.delete` | The board to delete, by id or title. |
| `help.boards.arg.board` | The board to show or hide, by id or title. |
| `help.matrix.abstract` | Show the quadrants of one board. |
| `help.matrix.discussion` | Without a board, the first shown board. Tasks are sorted by due date, undated last. Done tasks are not listed. |
| `help.matrix.arg.board` | The board, by id or title. Hidden boards can be named too. |
| `help.home.abstract` | Show the home list: the tasks of the home quadrants on every shown board. |
| `help.list.abstract` | List tasks, filtered. |
| `help.list.discussion` | Without --board, every board, hidden ones included. Without --limit, every task. |
| `help.list.option.board` | Only this board, by id or title. |
| `help.list.option.quadrant` | Only this quadrant key, with or without #. Use none for unsorted tasks. |
| `help.list.option.state` | Only this state: open, in-progress or done. |
| `help.list.option.dueBefore` | Only tasks due before this date (YYYY-MM-DD, today or tomorrow). |
| `help.list.option.limit` | List at most N tasks; the rest is counted. |
| `help.show.abstract` | Show one task with every field. |
| `help.add.abstract` | Add a task. |
| `help.add.discussion` | Default board: the first shown board. Default quadrant: none (unsorted). Put -- before a title that starts with a hyphen.\n\nExample: focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45 |
| `help.add.arg.title` | The title: one line, at most 200 characters. |
| `help.add.option.id` | The id to give the task (10 characters). Adding again with the same id changes nothing, so a retry is safe. |
| `help.add.option.board` | The board to add to, by id or title. |
| `help.add.option.quadrant` | The quadrant key, with or without #. |
| `help.add.option.due` | The due date: YYYY-MM-DD, today or tomorrow. |
| `help.add.option.duration` | The duration: minutes, or 25m, 1h, 1h30m. |
| `help.add.option.description` | Give - to read the description from stdin. stdin must be a pipe or a file. |
| `help.add.option.note` | Add a note (at most 1,000 characters). Repeat for more, up to 50. |
| `help.add.option.link` | Add a link (http or https). Repeat for more, up to 20. |
| `help.add.option.subtask` | Add an open subtask (at most 200 characters). Repeat for more, up to 50. |
| `help.edit.abstract` | Change the fields of a task. |
| `help.edit.discussion` | Give at least one change. Subtasks are numbered from 1, as focus show lists them. |
| `help.edit.option.title` | The new title. |
| `help.edit.option.description` | Give - to read the new description from stdin. |
| `help.edit.option.due` | The new due date. |
| `help.edit.option.clearDue` | Remove the due date. |
| `help.edit.option.duration` | The new duration. |
| `help.edit.option.clearDuration` | Remove the duration. |
| `help.edit.option.addNote` | Add a note at the end. |
| `help.edit.option.clearNotes` | Remove every note. |
| `help.edit.option.addLink` | Add a link at the end. |
| `help.edit.option.clearLinks` | Remove every link. |
| `help.edit.option.addSubtask` | Add an open subtask at the end. |
| `help.edit.option.tickSubtask` | Tick subtask N. |
| `help.edit.option.untickSubtask` | Untick subtask N. |
| `help.edit.option.clearSubtasks` | Remove every subtask. |
| `help.move.abstract` | Move a task to another quadrant or board. |
| `help.move.option.quadrant` | The quadrant key, or none for unsorted. |
| `help.move.option.board` | The board to move to. The task keeps its id. |
| `help.state.abstract` | Set the state of a task: open, in-progress or done. |
| `help.state.arg.state` | open, in-progress (or in_progress) or done. done completes the task. |
| `help.done.abstract` | Complete a task. Running it again changes nothing. |
| `help.done.discussion` | The task moves to the done file of its board. A timer Quadrant started for it is stopped and its slot is disarmed. |
| `help.restore.abstract` | Bring a completed task back to its board, within the restore window. |
| `help.due.abstract` | Set or remove the due date of a task. |
| `help.due.arg.date` | The new due date: YYYY-MM-DD, today or tomorrow. |
| `help.due.option.clearDue` | Remove the due date instead. |
| `help.completed.abstract` | List the tasks completed within the restore window. |
| `help.day.abstract` | Show a day: calendar events, planned tasks and quick items, in time order. |
| `help.day.discussion` | Calendar events show only when macOS already allows focus to read the calendar. focus never asks for that. |
| `help.plan.abstract` | Put a task on a day, or move it there. |
| `help.plan.discussion` | Without --at, the next free quarter hour from now. Without --length, the task duration, else the default block. |
| `help.plan.option.at` | The start time, HH:MM. |
| `help.plan.option.length` | The length: minutes, or 25m, 1h, 1h30m. |
| `help.unplan.abstract` | Take a task off a day. Its timer ends; the task stays on its board. |
| `help.start.abstract` | Start focus on a planned task now, or arm it for its slot later today. |
| `help.start.discussion` | Stint runs the timer. When another timer runs, Stint refuses, the task waits and starts when that timer ends, if its slot still runs; focus exits 7 and shows the refusal. |
| `help.stop.abstract` | Ask Stint to stop the timer that runs, whoever started it. |
| `help.disarm.abstract` | Disarm a task, so no timer starts at its slot. |
| `help.status.abstract` | Show the timer, the backend, recent events and versions. |
| `help.backend.abstract` | Show the storage backend. |
| `help.backend.set.abstract` | Set the storage backend: kb or folder, and its folder. |
| `help.backend.set.discussion` | kb needs a folder with boards.json. Switching takes the tasks of the old backend off the day plan and stops their timer. The files of both backends stay untouched. --write-command sets the KB write command (kb only); it must be a regular file that you own and others cannot change. |
| `help.backend.set.arg.kind` | kb or folder. |
| `help.backend.set.arg.path` | The folder, as an absolute or relative path. |
| `help.backend.set.option.writeCommand` | The KB write command, as an absolute path. kb only. |
| `help.log.abstract` | Show the event log, newest first. It holds ids and error classes, never task text. |
| `help.log.option.limit` | Show at most N events. Default: 20. |

## Labels and markers (label.*)

| Key | Text |
|---|---|
| `label.state.open` | [ ] |
| `label.state.inProgress` | [~] |
| `label.state.done` | [x] |
| `label.unsorted` | Unsorted |
| `label.noTasks` | (no tasks) |
| `label.none` | none |
| `label.hidden` | hidden |
| `label.due` | due {date} |
| `label.overdue` | overdue {days}d |
| `label.duration` | {minutes}m |
| `label.overlaps` | overlaps |
| `label.kind.event` | event |
| `label.kind.task` | task |
| `label.kind.quick` | quick |
| `label.health.ok` |  |
| `label.health.warningUnreadableLines` | has unreadable lines |
| `label.health.unreadable` | unreadable |
| `label.health.downloading` | downloading |
| `label.health.notAvailableOffline` | not available offline |
| `label.health.overCapacity` | over capacity |
| `label.arm.unarmed` |  |
| `label.arm.armed` | armed |
| `label.arm.requested` | starting |
| `label.arm.running` | running |
| `label.arm.waiting` | waiting |
| `label.arm.missed` | missed |
| `label.arm.ended` | ended |

## Field names of focus show (show.field.*)

| Key | Text |
|---|---|
| `show.field.id` | id |
| `show.field.board` | board |
| `show.field.quadrant` | quadrant |
| `show.field.state` | state |
| `show.field.due` | due |
| `show.field.duration` | duration |
| `show.field.added` | added |
| `show.field.completed` | completed |
| `show.field.hash` | hash |
| `show.field.description` | description |
| `show.field.subtasks` | subtasks |
| `show.field.links` | links |
| `show.field.notes` | notes |

## List lines

| Key | Text |
|---|---|
| `list.hiddenLine.one` | 1 later task hidden |
| `list.hiddenLine.other` | {count} later tasks hidden |
| `list.moreLine` | {count} more not shown |
| `completed.empty` | No task was completed in the last {hours} hours. |

## Day view

| Key | Text |
|---|---|
| `day.title` | {weekday} {date} |

## Weekdays (weekday.*)

| Key | Text |
|---|---|
| `weekday.monday` | Monday |
| `weekday.tuesday` | Tuesday |
| `weekday.wednesday` | Wednesday |
| `weekday.thursday` | Thursday |
| `weekday.friday` | Friday |
| `weekday.saturday` | Saturday |
| `weekday.sunday` | Sunday |

## Day view

| Key | Text |
|---|---|
| `day.empty` | Nothing planned. |
| `day.calendar.notAllowed` | Calendar events are not shown: calendar access is not granted to focus |

## Backend

| Key | Text |
|---|---|
| `backend.none` | No backend is set. Set one with: focus backend set kb <folder> |
| `backend.line` | {backend} {folder} |

## Status

| Key | Text |
|---|---|
| `status.timer.idle` | Timer: none running |
| `status.timer.focus` | Timer: focus, {minutes}m left, ends {ends}{task} |
| `status.timer.break` | Timer: break, {minutes}m left, ends {ends}{task} |
| `status.timer.paused` | Timer: paused by {from}, {minutes}m left |
| `status.timer.task` |  ({title}, {id}) |
| `status.timer.notInstalled` | Timer: Stint is not installed at the path of Stint command (stintCommand) in Quadrant Settings |
| `status.timer.unreadable` | Timer: the Stint status cannot be read |
| `status.backend` | Backend: {backend} {folder} |
| `status.backend.none` | Backend: none set |
| `status.watching.watching` | App: running, watching for changes |
| `status.watching.polling` | App: running, polling every {seconds} s |
| `status.watching.appNotRunning` | App: not running |
| `status.events` | Last events: |
| `status.failedLogAppends` | Failed event log appends: {count} |
| `status.versions` | Versions: app {app}, focus {cli} |
| `status.version.unknown` | unknown |
| `version.line` | focus {version} |

## Log

| Key | Text |
|---|---|
| `log.line` | {time}  {event}  {source}{details} |
| `log.empty` | The event log is empty. |

## Main lines of successful commands (done.*)

| Key | Text |
|---|---|
| `done.added` | Added {id} to {board}: {title} |
| `done.addedExisting` | {id} already exists on {board}; nothing was added. |
| `done.edited` | Changed {id}: {title} |
| `done.unchanged` | {id} already holds this change; nothing was written. |
| `done.movedQuadrant` | Moved {id} to {quadrant}. |
| `done.movedUnsorted` | Moved {id} to unsorted. |
| `done.movedBoard` | Moved {id} to {board}. |
| `done.state` | {id} is now {state}. |
| `done.completed` | Done: {id} {title} |
| `done.alreadyCompleted` | {id} was already done at {time}; nothing changed. |
| `done.restored` | Restored {id} to {board}: {title} |
| `done.alreadyRestored` | {id} is already open on {board}; nothing changed. |
| `done.due` | {id} is now due {date}. |
| `done.dueCleared` | {id} has no due date now. |
| `done.planned` | Planned {id} on {date} from {start} to {end}. |
| `done.unplanned` | Took {id} off {date}. |
| `done.armed` | Armed {id} for {start} to {end}. Quadrant asks Stint at {start} while the app runs. |
| `done.started` | Started focus on {id} until {focusEnd}, break until {end}. |
| `done.startedNoBreak` | Started focus on {id} until {end}. |
| `done.startedBreakOnly` | Started the break of {id} until {end}; its focus time is over. |
| `done.alreadyRunning` | The timer of {id} already runs; nothing changed. |
| `done.waiting` | Another timer runs, so {id} waits. It starts when that timer ends, if its slot still runs. |
| `done.stopped` | Asked Stint to stop the timer. |
| `done.disarmed` | Disarmed {id}. |
| `done.boardShown` | {board} is shown. |
| `done.boardHidden` | {board} is hidden. Its file is untouched. |
| `done.boardAdded` | {board} is added. |
| `done.boardDeleted` | {board} is deleted. Its files are in the folder _archive. |
| `done.boardAlready` | {board} is already {state}; nothing changed. |
| `done.backendSet` | The backend is now {backend} {folder}. |

## Effect lines (effect.*)

| Key | Text |
|---|---|
| `effect.entryDisarmed` | Disarmed the slot of {id} on {date}. |
| `effect.entryRemoved` | Took {id} off {date}. |
| `effect.timerStopped` | Stopped the timer of {id}. |
| `effect.timerStoppedOther` | Stopped the timer another app started. |

## Notices and warnings on stderr (notice.*)

| Key | Text |
|---|---|
| `notice.prefix` | focus:  |
| `notice.idAssignFailed` | Could not give ids to the tasks without one on {board} ({errorClass}); they are listed without an id. |
| `notice.conflictCopy` | {board} has a conflict copy from iCloud Drive ({file}). It is not listed; resolve it in Finder. |
| `notice.maybeCopy` | {board} may be a copy of {original}. Confirm in the Quadrant app whether it is a board or a copy. |
| `notice.duplicateId` | The id {id} was on {board} and on {otherBoard}. The task on {otherBoard} now has the id {newId}. |
| `notice.unreadableLine` | {board}, line {line}: this line cannot be read. It is kept as it is. |
| `notice.overCapacityBoard` | {board} holds {count} tasks, more than 500. It works, but may be slow. |
| `notice.overCapacityBoards` | The backend holds {count} boards, more than 10. They work, but may be slow. |
| `notice.overCapacityDone` | The done file of {board} holds {count} tasks, more than 20,000. It works, but may be slow. |
| `notice.boardNewerFormat` | {board} uses a newer board format. It is read only here; update focus to change it. |
| `notice.settingsNewer` | settings.json is from a newer version of Quadrant. It is read only here. |
| `notice.stateReset.day` | The day plan could not be read and was reset to empty. The old file is kept as {badFile}. |
| `notice.stateReset.settings` | The settings could not be read and were reset to the defaults. The old file is kept as {badFile}. |
| `notice.gateChanged` | The KB gate changed the text of {id} before it was saved. See focus show {id}. |
| `notice.stintRequestFailed` | {id} is done, but Stint did not stop its timer: {stintMessage} |
| `notice.stintStatusStale` | Stint's status is stale (older than 10 minutes, and Stint is not running), so no timer is counted. |
| `notice.notOnDay` | {id} is not on the day plan of {date}; nothing changed. |
| `notice.noTimer` | No timer is running; nothing changed. |
| `notice.notArmed` | {id} is not armed; nothing changed. |
| `notice.entriesLeftDay.one` | 1 entry left the day plan: {reason}. |
| `notice.entriesLeftDay.other` | {count} entries left the day plan: {reason}. |
| `notice.reason.backendSwitch` | their backend is no longer active |
| `notice.reason.boardHidden` | their board is hidden |

## Errors on stderr (error.*)

| Key | Text |
|---|---|
| `error.prefix` | focus:  |
| `error.usage` | {detail} See focus {command} --help. |
| `error.usage.unknownCommand` | There is no command {command}. |
| `error.usage.unknownOption` | There is no option {option}. |
| `error.usage.badValue` | {option} cannot be {value}: {expected}. |
| `error.usage.missingArgument` | {argument} is missing. |
| `error.usage.noChange` | Give at least one change. |
| `error.usage.stdinTerminal` | --description - reads from stdin, but stdin is a terminal. Pipe the text in. |
| `error.usage.withinNotHere` | --within does not apply to focus {command}; this view is never filtered. |
| `error.expected.within` | use <n>d with n from 1 to 3650, week, month, 3months or all |
| `error.expected.date` | use YYYY-MM-DD, today or tomorrow |
| `error.expected.time` | use HH:MM from 00:00 to 23:59 |
| `error.expected.duration` | use minutes, or 25m, 1h, 1h30m |
| `error.expected.id` | use 10 characters from 0 to 9 and a to z without i, l, o and u, or a start of at least 4 |
| `error.expected.state` | use open, in-progress or done |
| `error.expected.kind` | use kb or folder |
| `error.notConfigured` | No backend is set. Set one with: focus backend set kb <folder>  or  focus backend set folder <folder> |
| `error.notFound` | No task has the id {id}. |
| `error.ambiguousId` | The id {prefix} matches {matches}. Give more characters. |
| `error.ambiguousBoard` | The board name {board} matches {matches}. Use a board id. |
| `error.invalid.boardTitle` | {title} cannot be the title of a board. Use 1 to {max} characters with at least one letter or digit, and no slash or colon. |
| `error.invalid.boardTaken` | There is already a board or a file for {title}. Use another title. |
| `error.invalid.boardOpen.one` | {board} has 1 open to-do left, so it was not deleted. |
| `error.invalid.boardOpen.other` | {board} has {count} open to-dos left, so it was not deleted. |
| `error.invalid.boardLast` | {board} is the only board, so it was not deleted. |
| `error.invalid.boardKeeps` | The knowledge base needs {board}, so it was not deleted. |
| `error.invalid.boardOp` | The KB write command cannot add or delete boards yet. Update it first. |
| `error.boardNotFound` | There is no board {board}. See focus boards. |
| `error.conflict` | {id} was changed by {writer} since you read it; nothing was written. Its hash is now {hash}. |
| `error.writer.unknown` | another program |
| `error.invalid.title.empty` | The title is empty. |
| `error.invalid.title.tooLong` | The title is too long: at most 200 characters. |
| `error.invalid.title.lineBreak` | The title holds a line break; a title is one line. |
| `error.invalid.title.control` | The title holds a control character. |
| `error.invalid.duration` | The duration must be from 1 to 1,440 minutes. |
| `error.invalid.links` | The link {value} is not an http or https address of at most 2,048 characters. |
| `error.invalid.links.tooMany` | Too many links: at most 20. |
| `error.invalid.notes.tooMany` | Too many notes: at most 50. |
| `error.invalid.subtasks.tooMany` | Too many subtasks: at most 50. |
| `error.invalid.text.tooLong` | The {field} is too long: at most {max} characters. |
| `error.invalid.quadrant` | The quadrant {key} is not configured. Configured: {keys}. |
| `error.invalid.subtasks` | {id} has no subtask {number}; it has {count}. |
| `error.invalid.length` | The length must be from {min} to 1,440 minutes. |
| `error.noShownBoard` | No board is shown, so there is no default board. Name one with --board. |
| `error.restoreWindowPassed` | {id} was completed more than {hours} hours ago, so it can no longer be restored. |
| `error.boardGone` | {id} cannot be restored: its board {board} no longer exists. |
| `error.notPlanned` | {id} is not on today's day plan. Plan it first: focus plan {id} |
| `error.notKb` | The folder {folder} holds no boards.json, so it is not a KB. Nothing was changed. |
| `error.folderGone` | The backend folder {folder} is gone. Set it again with focus backend set. |
| `error.folderNotFound` | There is no folder {folder}. Nothing was changed. |
| `error.unreadable` | {board} cannot be read (not plain UTF-8 text, or too large); nothing was written. |
| `error.notDownloaded` | {board} is not downloaded from iCloud Drive yet; nothing was read or written. Try again in a moment. |
| `error.writeFailed` | The change could not be saved ({errorClass}); nothing was written. |
| `error.busy` | {board} is busy, try again. |
| `error.busyState` | The day plan and settings are busy, try again. |
| `error.timedOut` | The write took longer than {seconds} s and was stopped; nothing was written. Try again. |
| `error.commandMissing.kb` | The KB write command is not set. Set KB write command (kbWriteCommand) in Quadrant Settings. |
| `error.commandMissing.kbNotTrusted` | The KB write command was not run: it is not a regular file owned by you, or others may change it. Fix KB write command (kbWriteCommand) in Quadrant Settings. |
| `error.boardsListUnreadable` | The list of boards (boards.json) in the KB cannot be read, so nothing was written. Fix boards.json and try again. |
| `error.commandMissing.stint` | Stint is not installed at the path of Stint command (stintCommand) in Quadrant Settings. Install Stint or fix the path there. |
| `error.commandMissing.stintNotTrusted` | Stint was not run: it is not a regular file owned by you, or others may change it. Fix Stint command (stintCommand) in Quadrant Settings. |
| `error.newerVersion` | {file} was written by a newer version of Quadrant. It is read only here; update focus. |
| `error.quarantined` | The KB gate held this text back; nothing was written. |
| `error.stintRefused` | Stint refused: {stintMessage} |
| `error.stintFailed` | Stint failed ({errorClass}) for {id}; the slot is marked missed. |
| `error.stintFailed.stop` | Stint failed ({errorClass}) to stop the timer. |
| `error.stintFailed.disarm` | Stint failed ({errorClass}) to stop the timer of {id}; {id} is disarmed. |
| `error.stintNoAnswer` | Stint did not answer within 3 s for {id}; the slot is marked missed. |

Total: 294 keys.
