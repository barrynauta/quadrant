# Quadrant: command line (step 4)

Status: approved by Barry on 21 Dec 2026 (validation/approvals.json); changed after approval by the validation round full-r1 and, on 30 Dec 2026, D52 and D60 (see JOURNAL.md); health.py shows the change since approval. Approver: designer (Barry). Follows the Command Line Interface Guidelines (NAT-15).

Inputs: the CLI contract I2 ([ARCHITECTURE.md](../../02-architecture/ARCHITECTURE.md) section 5.2) and the shapes of 3.2, 5.3 and 5.10; the [Core] and [CLI] stories of [03-stories](../../03-stories/README.md), whose criteria run through this CLI; [STANDARDS.md](../../STANDARDS.md) (STD-03, STD-07, STD-08, STD-09, STD-11) and [ADR-001](../../adr/ADR-001-run-the-app-outside-the-sandbox.md); [DECISIONS.md](../../DECISIONS.md) (D22, D28, D37, D39, D42 above all); the rules NAT-15, NAT-16 and NAT-18 of RULES.md. Every visible text is in [texts.json](texts.json) and [TEXTS.md](TEXTS.md); each command has a transcript in [examples/](examples/README.md). The questions of [QUESTIONS.md](QUESTIONS.md) (U50 to U63) were answered on 21 Dec 2026, all as proposed; this design follows them.

Standards applied: STD-03 (labels, board names, limits and windows come from settings, never from code), STD-07 (every time in the output comes from the injected clock), STD-08 (no meaning in colour alone: every marker is a word or a symbol), STD-09 (no task text in the event log; errors from the KB write command show only an error class), STD-11 (swift-argument-parser). The CLI is the first front end built (D22) and the test seam of the [Core] stories, so its output is exact: a build must not invent a text, a field or an exit code.

## 0. Rules for every command

| Topic | Rule |
|---|---|
| Program | `focus`. Subcommands as in section 1; `focus` alone prints the top help (`help.focus.*`) and exits 0. |
| Global options | `--json`, `--source <name>` (or `FOCUS_SOURCE`), `--no-color`, `-h` and `--help` on every command, `--version` on `focus` only. Options can come before or after the arguments. |
| Help | On stdout, exit 0, in the layout of swift-argument-parser (OVERVIEW, USAGE, ARGUMENTS, OPTIONS), texts `help.*`. No option sets `stintCommand`; the only CLI way to set `kbWriteCommand` is `focus backend set kb <path> --write-command <path>` (W2, 2-V7, US-35 AC10). |
| Plain output | stdout, UTF-8, LF. One record per line; fields separated by two spaces; ids first so they line up. Dates `YYYY-MM-DD`, times `HH:MM` local wall clock, durations `45m`. Lines are never cut or wrapped to the terminal width. Markers are words or symbols: `[ ]`, `[~]`, `[x]`, `overdue 3d`, `hidden`, `overlaps`, the arm words of section 2.17. |
| Colour | Only when stdout is a terminal, `NO_COLOR` is not set and `--no-color` is not given. Then: quadrant labels bold, `overdue Nd` red, `[~]` yellow, health words other than ok red. Without colour the output is the same text, byte for byte, without escape sequences (US-05 AC8, US-52 AC6 to AC8). |
| JSON output | With `--json`: one JSON object on stdout, `"schema": 1` first, field names of I2 and 3.2, printed with 2-space indent and a final LF; nothing else on stdout. Date-times are ISO 8601 always with seconds and the offset (`2026-12-21T10:00:00+01:00`). Absent values are `null`, empty lists `[]`; every documented field is always present, so scripts never test for a missing key (U57). |
| Errors | stderr, one line, exit code of section 0.1, stdout empty (the one exception: `focus start` when Stint refuses a start for a task, section 2.13: stdout also carries `done.waiting`, or with `--json` the entry). Plain: `focus: <message>`. With `--json`: one compact JSON line `{"schema":1,"error":{"class":..,"message":..,"taskId":..}}` plus the extra fields of the class (section 0.2, U61) and no plain line. |
| Notices and warnings | stderr, one line each, never on stdout, never a change of the exit code. Plain: `focus: <message>`. With `--json`: one compact JSON line each, `{"schema":1,"notice":{"kind":..,"taskId":..,"message":..}}`; a writing command also lists them in `notices` on stdout (U54). |
| Effects | What a command also did (an entry disarmed, a timer stopped, an entry removed from the day). Plain: one line each on stdout after the main line, texts `effect.*`. JSON: `effects`, a list of `{"kind","taskId","date"}` with `kind` one of `entryDisarmed`, `entryRemoved`, `timerStopped`, in the order they happened; `taskId` null for a timer another app started (U59). |
| No questions | No command ever prompts or waits for input, with or without a terminal (NAT-15). Only `--description -` reads stdin, and only from a pipe or a file: when stdin is a terminal it is a usage error, exit 1, `error.usage.stdinTerminal` (U53). |
| Usage errors | A bad option, value, argument or an unknown command: exit 1 and one line, `error.usage` with the detail key. This replaces the default of swift-argument-parser (exit 64 and a usage block of several lines); the build overrides it in one place. |
| Without a backend | `focus backend`, `focus backend set`, `focus status`, `focus log`, `--help` and `--version` work and exit 0. Every other command exits 8 with `error.notConfigured` (US-25 AC1, U56). |
| Ids | A full id or a unique start of at least 4 characters. Ambiguous: exit 2, `error.ambiguousId` with every match on the same line. A value that is not in the id grammar (`--id ABC`): exit 1. |
| Boards | `<board>` and `--board` match a board id exactly, else a board title without regard to case; two titles matching is an ambiguity: exit 2, class `ambiguousBoard`, `error.ambiguousBoard`, with the matching board ids in `matches` (U50). Hidden boards can always be named. |
| Writes | Every write logs an event with its source (`cli:<name>`, default `cli:cli`), the task id and the hash, never the title (I13). `--source` that breaks the grammar is replaced by `cli` without a message. |
| Stint messages | Stint's own message is shown after `Stint refused: `, cleaned as ARCHITECTURE 5.6 says (one line, control and format characters removed, at most 200 characters), otherwise as Stint worded it (US-30 AC7, US-51 AC3). Output of the KB write command is never shown; only its error class (US-44 AC10). |
| Timing | Each command answers within 500 ms on the full fixture, on the success path (the Stint no-answer path waits up to 3 s by design, AD-24) (FOC-R73, D28). |
| Interactive view | None in v2. |

### 0.1 Exit codes and error classes

| Code | Classes | Text keys |
|---|---|---|
| 0 | success, also a repeat that changes nothing | `done.*`, `effect.*` |
| 1 | `usage` | `error.usage`, `error.usage.*`, `error.expected.*` |
| 2 | `notFound`, `ambiguousId`, `boardNotFound`, `ambiguousBoard` | `error.notFound`, `error.ambiguousId`, `error.boardNotFound`, `error.ambiguousBoard`, `error.folderNotFound` |
| 3 | `conflict` | `error.conflict`, `error.writer.unknown` |
| 4 | `invalid` (with `field`), `noShownBoard`, `restoreWindowPassed`, `boardGone`, `notPlanned` | `error.invalid.*`, `error.noShownBoard`, `error.restoreWindowPassed`, `error.boardGone`, `error.notPlanned`, `error.notKb` |
| 5 | `folderGone`, `unreadable`, `notDownloaded`, `writeFailed`, `busy`, `timedOut`, `commandMissing` (KB write command), `boardsListUnreadable`, `newerVersion` | `error.folderGone`, `error.unreadable`, `error.notDownloaded`, `error.writeFailed`, `error.busy`, `error.busyState`, `error.timedOut`, `error.commandMissing.kb`, `error.commandMissing.kbNotTrusted`, `error.boardsListUnreadable`, `error.newerVersion` |
| 6 | `quarantined` | `error.quarantined` |
| 7 | `stintRefused`, `stintFailed`, `stintNoAnswer` (no answer from Stint within 3 s), `commandMissing` (Stint) | `error.stintRefused`, `error.stintFailed`, `error.stintNoAnswer`, `error.commandMissing.stint`, `error.commandMissing.stintNotTrusted` |
| 8 | `notConfigured` | `error.notConfigured` |

### 0.2 Extra fields of the JSON error line (U61)

| Class | Extra fields |
|---|---|
| `conflict` | `hash` (current hash of the task), `writer` (`app`, `cli:<name>` or null for another program) |
| `ambiguousId`, `ambiguousBoard` | `matches` (list of task ids or board ids) |
| `invalid` | `field` (`title`, `description`, `due`, `duration`, `quadrant`, `notes`, `links`, `subtasks`, `length`, `boards.json`; for `focus boards add` and `delete` also `openTasks`, `board`, `op`) |
| `boardNotFound`, `boardGone`, `unreadable`, `notDownloaded` | `board` |
| `commandMissing` | `setting` (`kbWriteCommand` or `stintCommand`, U62) |
| `writeFailed`, `stintFailed` | `errorClass` |

### 0.3 Notices on stderr (U54)

| Kind | When | Text key |
|---|---|---|
| `idAssignFailed` | a read could not give ids (busy, timedOut, quarantined, another failure); the command still exits 0 | `notice.idAssignFailed` |
| `conflictCopy` | the folder backend holds an unresolved iCloud conflict version of a board | `notice.conflictCopy` |
| `maybeCopy` | a file named like a copy (`<stem> <n>.md`) with no saved answer; it is listed as a board | `notice.maybeCopy` |
| `duplicateId` | two different open tasks had one id; the later one got a new id | `notice.duplicateId` |
| `unreadableLine` | a task line the reader cannot read, kept as it is | `notice.unreadableLine` |
| `capacity` | over 500 tasks on a board, over 10 boards, over 20,000 tasks in a done file | `notice.overCapacityBoard`, `notice.overCapacityBoards`, `notice.overCapacityDone` |
| `newerVersion` | a board or `settings.json` of a newer version, read only | `notice.boardNewerFormat`, `notice.settingsNewer` |
| `stateReset` | `day.json` or `settings.json` did not parse and was reset | `notice.stateReset.day`, `notice.stateReset.settings` |
| `gateChanged` | the KB gate changed the text of a write | `notice.gateChanged` |
| `stintRequestFailed` | a stop for a completed or removed task failed; the write still succeeded | `notice.stintRequestFailed` |
| `entriesLeftDay` | hiding a board or switching the backend took entries off the day | `notice.entriesLeftDay.one`, `notice.entriesLeftDay.other`, `notice.reason.*` |
| `stintStatusStale` | Stint's status says `paused` or `waiting`, is older than 10 minutes and no Stint process runs: it counts as no timer (2-V15) | `notice.stintStatusStale` |
| `notOnDay`, `noTimer`, `notArmed` | `unplan`, `stop`, `disarm` with nothing to do (exit 0) | `notice.notOnDay`, `notice.noTimer`, `notice.notArmed` |
| `calendarNotAllowed` | `focus day` and macOS has not granted the CLI calendar access | `day.calendar.notAllowed` |

## 1. Commands

| Command | What it does | Stories |
|---|---|---|
| `focus boards` | lists the boards of the backend, hidden ones marked | US-27, US-34, US-35, US-36, US-41, US-45 |
| `focus boards show <board>`, `focus boards hide <board>` | shows or hides a board, with the day plan effects | US-32, US-34, US-46 |
| `focus boards add <title>`, `focus boards delete <board>` | adds or deletes a board; the files of a deleted board are kept | US-59 |
| `focus matrix [<board>] [--within W]` | the quadrants of one board | US-05, US-27, US-28, US-40, US-41, US-45, US-52 |
| `focus home [--within W]` | the home quadrants of every shown board | US-05, US-27, US-34, US-53 |
| `focus list [--board B] [--quadrant K] [--state S] [--due-before D] [--within W] [--limit N]` | a filtered list over every board | US-27, US-35, US-38, US-44, US-52, US-53 |
| `focus show <id>` | one task, every field | US-27, US-38, US-42, US-52 |
| `focus add <title> [options]` | adds a task | US-16, US-34, US-35, US-38, US-39, US-44, US-47, US-52 |
| `focus edit <id> [options]` | changes fields | US-16, US-40, US-41, US-43, US-45 |
| `focus move <id> (--quadrant K or --board B)` | moves to a quadrant or a board | US-32, US-36, US-40, US-41 |
| `focus state <id> (open or in-progress or done)` | sets the state | US-40, US-42 |
| `focus done <id>` | completes | US-32, US-36, US-42, US-47, US-52 |
| `focus restore <id>` | restores within the window | US-42 |
| `focus due <id> (<date> or --clear-due)` | sets or clears the due date | US-40, US-41, US-45 |
| `focus completed` | the Done list | US-28, US-35, US-42, US-45, US-53 |
| `focus day [--date D]` | the day: events, planned tasks, quick items | US-28, US-46, US-50, US-54 |
| `focus plan <id> [--at HH:MM] [--date D] [--length M]` | puts a task on a day or moves it there | US-16, US-46, US-50 |
| `focus unplan <id> [--date D]` | takes a task off a day | US-32, US-50 |
| `focus start <id>` | starts focus now or arms for later | US-29, US-30, US-31, US-51, US-54 |
| `focus stop` | asks Stint to stop the timer | US-54 |
| `focus disarm <id>` | disarms | US-54 |
| `focus status` | timer, backend, app mode, events, versions | US-47, US-51, US-54 |
| `focus backend`, `focus backend set (kb or folder) <path>` | shows or sets the backend | US-25, US-34, US-46 |
| `focus log [--limit N]` | the event log, newest first | US-47, US-52 |
| `focus --version`, `--help` | version and help | US-35, US-52 |

## 2. Per command

Each section gives the syntax, the plain output, the JSON, the exit codes and the texts. The JSON task object is always the 14 fields of I2: `id`, `title`, `description` (list of lines), `due`, `durationMinutes`, `quadrant` (the key with `#`, or null), `state` (`open`, `in_progress`, `done`), `added`, `completedAt` (ISO 8601 with offset), `board` (the board id), `notes`, `links`, `subtasks` (list of `{"text","done"}`), `hash`. A board is `{"id","title","hidden","health"}`. Help texts are `help.<command>.*` plus the shared `help.option.*`.

### 2.1 Task lines (shared by matrix, home, list and completed)

`<id>  <state>  <title>[  <board>][  <quadrant label>][  due <date>[  overdue <n>d]][  <n>m][  done <date> <time>]`

- `<state>` is `[ ]`, `[~]` or `[x]` (`label.state.*`); in progress counts as open for sorting and the horizon (D37).
- `overdue <n>d` when the due date is before today on the injected clock, n in calendar days of the current time zone (US-05 AC4 to AC7). Never on a done task.
- A task without an id (best effort failed, or a read-only board) prints 10 spaces in the id column.
- `<board>` on home, list and completed, printed as the board title; JSON keeps the board id. `<quadrant label>` on list and completed (`label.unsorted` for none).
- A horizon that hid tasks adds the last line `list.hiddenLine.one` (`1 later task hidden`) or `list.hiddenLine.other` (`N later tasks hidden`); nothing hidden, no line (US-53 AC3, US-53 AC11). A `--limit` that cut the list adds `list.moreLine` (`N more not shown`).

### 2.2 `focus boards`

Lists every board of the active backend in backend order: one line, the title, then `hidden` and the health word when not ok (`label.health.*`). Never lists a done file, a conflict copy, a temporary file or a file answered as a copy; reading boards removes a temporary file older than 1 minute (US-36 AC9).

JSON: `{"schema":1,"backend":"kb","boards":[board...]}`. Notices: `conflictCopy`, `maybeCopy`, `unreadableLine`, `capacity`, `newerVersion`, `idAssignFailed`. Exit: 0, 5 (`folderGone`), 8. Example: [boards.md](examples/boards.md).

### 2.3 `focus boards show <board>`, `focus boards hide <board>`

Changes the hidden set of the active backend in `settings.json` at once, under `state.lock`; never touches a board file. Hide takes the board's entries off the day with the disarm rules of FOC-R85 and lists them as effects; show puts nothing back (US-34 AC8). Already in that state: `done.boardAlready`, exit 0.

Plain: `done.boardHidden` or `done.boardShown`, then the effect lines; notice `entriesLeftDay` when entries left. JSON: `{"schema":1,"board":board,"effects":[..],"notices":[..]}`. Exit: 0, 2 (`boardNotFound`), 5 (`busy`, `newerVersion`), 7 never (a failed stop is a notice), 8. Example: [boards-hide-show.md](examples/boards-hide-show.md).

### 2.3a `focus boards add <title>`, `focus boards delete <board>`

Adds or deletes a board of the active backend, with the rules of AD-49 (D60). Neither asks anything. The title is trimmed and its spaces are collapsed. Folder backend: `add` makes an empty `<title>.md`, `delete` moves the board file and its done file to `_archive/<board>-<date>/`. KB backend: the KB write command does both. A board with open tasks (in progress counts) is not deleted, nor is the only board.

Plain: `done.boardAdded` or `done.boardDeleted`. JSON: `add` gives `{"schema":1,"board":board,"effects":[],"notices":[..]}`; `delete` gives the same with `board` as `{"id","title"}`. Refusals are exit 4, class `invalid`, nothing changed: field `title` (`error.invalid.boardTitle`, `error.invalid.boardTaken`), `openTasks` (`error.invalid.boardOpen.*`), `board` (`error.invalid.boardLast`, `error.invalid.boardKeeps`), `op` when the KB write command does not know the request (`error.invalid.boardOp`). Exit: 0, 2 (`boardNotFound`), 4, 5, 6, 8. Example: [boards-add-delete.md](examples/boards-add-delete.md).

### 2.4 `focus matrix [<board>] [--within W]`

Without a board: the first shown board; with every board hidden: exit 4, `error.noShownBoard`. Plain: the board title, a blank line, then per configured quadrant in its order the label and its task lines (2.1, indented 2 spaces), `label.noTasks` for an empty quadrant, a blank line between quadrants, and last the part `label.unsorted` for tasks whose key is missing or not configured. Order in a quadrant: due date ascending, undated last, then file order (US-05). Done tasks are not listed.

JSON: `{"schema":1,"board":board,"quadrants":[{"key","label","tasks":[task...]}],"unsorted":[task...],"hiddenCount":n}`. Exit: 0, 1, 2, 4, 5 (`unreadable`, `notDownloaded`, `folderGone`), 8. Example: [matrix.md](examples/matrix.md).

### 2.5 `focus home [--within W]`

The home quadrants (those with `onHome`) of every shown board. Plain: per home quadrant its label, then its task lines with the board; order in a quadrant: due date, undated last, then board order, then file order (US-05 AC3). JSON: `{"schema":1,"quadrants":[{"key","label","tasks":[..]}],"hiddenCount":n}`. Exit: 0, 1, 5, 8. Example: [home.md](examples/home.md).

### 2.6 `focus list [filters]`

Filters combine with AND. `--quadrant none` keeps unsorted tasks; `--state` takes `open`, `in-progress` (or `in_progress`) and `done` (done tasks of the board, not of the done file; the Done list is `focus completed`). Order: boards in backend order, tasks in file order (U63). Without `--board`, every board, hidden ones included. Plain: task lines with board and quadrant label. JSON: `{"schema":1,"tasks":[..],"hiddenCount":n,"truncated":bool,"total":n}`; `total` counts the tasks after the filters and the horizon, before `--limit` (U57). Exit: 0, 1, 2, 5, 8. Example: [list.md](examples/list.md).

### 2.7 `focus show <id>`

Plain: the title on the first line, then one `field  value` line per field (`show.field.*`, the name padded to the longest `show.field.*` name plus 2 spaces; values `label.none` when empty), then the blocks description, subtasks (numbered from 1, the numbers of `--tick-subtask`), links and notes; an empty block is left out. The quadrant shows as `Label (#key)`. JSON: `{"schema":1,"task":task}`. Exit: 0, 1, 2, 5, 8. Example: [show.md](examples/show.md).

### 2.8 Writing a task: `add`, `edit`, `move`, `state`, `done`, `restore`, `due`

JSON of every task write: `{"schema":1,"task":task,"gate":"unchanged"|"changed","notices":[..],"effects":[..]}`; `task` is the stored task (after the KB gate). Plain: one main line (`done.*`), then the effect lines. A retry that changes nothing prints its own main line (`done.addedExisting`, `done.unchanged`, `done.alreadyCompleted`, `done.alreadyRestored`) and exits 0. `--expect <hash>` on `edit`, `move`, `state`, `done`, `restore`, `due`; a mismatch where the change would alter the stored task: exit 3, `error.conflict`, which names the writer from the event log (`app`, `cli:<name>`) or `error.writer.unknown`, and carries the current hash.

| Command | Options and rules | Main line | Refusals |
|---|---|---|---|
| `add <title>` | `--id`, `--board`, `--quadrant`, `--due`, `--duration`, `--description -`, `--note`..., `--link`..., `--subtask`...; defaults: first shown board, unsorted, `added` today; title tokens that look like fields are stored escaped and read back as typed (US-39 AC7, AC8) | `done.added` | 1 bad value or id; 2 board; 4 title, quadrant, notes, links, subtasks, duration, `noShownBoard`; 5; 6 |
| `edit <id>` | the options of I2 5.2; at least one change, else exit 1 `error.usage.noChange`; `--due` with `--clear-due` (and the other pairs) is exit 1 | `done.edited` | 1; 2; 3; 4 a field or `subtasks`; 5; 6 |
| `move <id>` | exactly one of `--quadrant K`, `--quadrant none`, `--board B`; the id stays | `done.movedQuadrant`, `done.movedUnsorted`, `done.movedBoard` | 1; 2; 3; 4 `quadrant`; 5 |
| `state <id> <state>` | `done` is `focus done`; `open` or `in-progress` on a done task is a restore with the checks of `focus restore` (2-V12) | `done.state` (state printed as stored: `open`, `in_progress`, `done`); on a done task `done.restored` | 1; 2; 3; 4 `restoreWindowPassed`, `boardGone` (on a done task); 5 |
| `done <id>` | stops the task's timer and disarms its slot (effects); a failed stop is the notice `stintRequestFailed`, still exit 0 (C5) | `done.completed`; repeat `done.alreadyCompleted` | 2; 3; 5 |
| `restore <id>` | back to its board within the restore window | `done.restored`; repeat `done.alreadyRestored` | 2; 3; 4 `restoreWindowPassed`, `boardGone`; 5 |
| `due <id> <date>`, `due <id> --clear-due` | same date grammar as `add` | `done.due`, `done.dueCleared` | 1; 2; 3; 5 |

Examples: [add.md](examples/add.md), [edit.md](examples/edit.md), [move.md](examples/move.md), [state.md](examples/state.md), [done.md](examples/done.md), [restore.md](examples/restore.md), [due.md](examples/due.md).

### 2.9 `focus completed`

The tasks completed within the restore window, from the boards and the done files, each listed once, newest completion first; plain task lines with board, quadrant label and `done <date> <time>`. Empty: `completed.empty`. `--within` is exit 1 (`error.usage.withinNotHere`). JSON: `{"schema":1,"tasks":[..],"hiddenCount":0}`. Exit: 0, 1 (`usage`), 5 (`folderGone`, `unreadable`, `notDownloaded`), 8. Example: [completed.md](examples/completed.md).

### 2.10 `focus day [--date D]`

Plain: the title line `day.title` (weekday and date), then one line per item in time order, events first at equal start: `<start>-<end>  <kind>  ...` with kind `event`, `task` or `quick` (`label.kind.*`, padded to 5). An event: its title. A task: id, state symbol, title (the title at completion when done), board title, the arm word, `overlaps`. A quick item: its title and `overlaps`. An all-day event (U5) prints first, as `all day  event  <title>`; it never gets or gives `overlaps` (`overlaps` false in the JSON). Nothing: `day.empty`. An entry cut at midnight ends at `24:00`. `--within` is exit 1. Calendar: shown only when calendar inclusion is on and macOS has granted the CLI access (it reads the status, never requests it); not granted or not determined: the notice `calendarNotAllowed` (`day.calendar.notAllowed`, "calendar access is not granted to focus" until the phase 0 spike shows how macOS attributes the CLI's access, K21) and one `permissionRefused` event per run; inclusion off: nothing on stderr, `calendar` `off` in the JSON says it. A damaged `day.json`: the notice `stateReset`, an empty plan, exit 0.

JSON (U51): `{"schema":1,"date","calendar":"shown"|"off"|"notAllowed","events":[{"title","start","end","allDay","overlaps"}],"entries":[{"entryId","kind","taskId","board","title","date","start","end","arm","state","overlaps"}]}`; `state` is the task state, null for a quick item; for an all-day event `start` and `end` are null. Exit: 0, 1 (`usage`), 5 (`folderGone`, `unreadable`, `notDownloaded`), 8. Example: [day.md](examples/day.md).

### 2.11 `focus plan <id> [--at HH:MM] [--date D] [--length M]`

Places or moves the task's entry (one per task per date); the arming follows 3.4 (S7). Without `--at`: the next free quarter hour from now, or 23:45 (C53); all-day events do not count as taken (3.5, U5). A time that does not exist on that date (spring forward) moves to the first valid minute (US-50 AC9). `--length` from the minimum day item length (setting) to 1440, else exit 4 `length`. Overlap is allowed (D6). Plain: `done.planned`, then effects. JSON: `{"schema":1,"entry":entry,"notices":[..],"effects":[..]}` (U60). Exit: 0, 1, 2, 4, 5 (`busy`, `newerVersion`, `writeFailed`), 8. Example: [plan.md](examples/plan.md).

### 2.12 `focus unplan <id> [--date D]`

Removes the entry and ends its timer as FOC-R85; never touches the board file. Not on that day: notice `notOnDay`, exit 0, `entry` null. Plain: `done.unplanned`, then effects. JSON as plan. Exit: 0, 1, 2 (`notFound`), 5 (`busy`, `newerVersion`, `writeFailed`), 8. Example: [unplan.md](examples/unplan.md).

### 2.13 `focus start <id>`

| Situation | Outcome | Exit | Text |
|---|---|---|---|
| slot runs, Stint idle | start request (focus and break split of 3.4 and US-29); entry `running` | 0 | `done.started`, `done.startedNoBreak`, `done.startedBreakOnly` |
| slot later today | entry `armed`, no request | 0 | `done.armed` |
| Stint's status shows a timer (an explicit start always sends the request, 2-V6) | the request is sent and Stint refuses; entry `waiting` | 7 `stintRefused` | stdout `done.waiting`, stderr `error.stintRefused` |
| already running for this task | nothing | 0 | `done.alreadyRunning` |
| not on today's plan | nothing | 4 `notPlanned` | `error.notPlanned` |
| Stint refuses with exit 2 (a timer is active that the status did not show yet, AD-27) | entry `waiting` | 7 `stintRefused` | stdout `done.waiting`, stderr `error.stintRefused` |
| Stint refuses in any other way | entry `missed` | 7 `stintRefused` | `error.stintRefused` |
| no answer in 3 s | entry `missed` | 7 `stintNoAnswer` | `error.stintNoAnswer` |
| unreadable status, failure | entry `missed` | 7 `stintFailed` | `error.stintFailed` |
| Stint missing or not trusted | entry `missed` | 7 `commandMissing` | `error.commandMissing.stint*` |
| answer lost but status shows our timer | entry `running` | 0 | `done.started` |

A refusal that leaves the entry `waiting` still prints the main line on stdout, and with `--json` the entry object, besides the error line on stderr (2-V6). JSON: `{"schema":1,"entry":entry,"notices":[..],"effects":[..]}`. Exit: 0, 1, 2 (`notFound`), 4 (`notPlanned`), 5 (`busy`, `newerVersion`, `writeFailed`), 7 (`stintRefused`, `stintNoAnswer`, `stintFailed`, `commandMissing`), 8. Never sends pause or resume. Example: [start.md](examples/start.md).

### 2.14 `focus stop`

Asks Stint to stop whatever runs, whoever started it; a Quadrant entry that ran becomes `unarmed`. Nothing runs: notice `noTimer`, exit 0, no request. Plain: `done.stopped`, which stands for the `timerStopped` effect, then the other effects. JSON: `{"schema":1,"notices":[..],"effects":[..]}`. Exit: 0, 7. A failed stop: exit 7, `error.stintFailed.stop`. Other commands print `effect.timerStopped` for a timer of a task and `effect.timerStoppedOther` for a timer another app started (`taskId` null). Example: [stop.md](examples/stop.md).

### 2.15 `focus disarm <id>`

Armed, waiting or running: `unarmed` (a running timer is stopped first, effect `timerStopped`). Not armed: notice `notArmed`, exit 0. A failed stop of the running timer: exit 7, `error.stintFailed.disarm`, and the entry is `unarmed`. Plain: `done.disarmed`. JSON as plan. Exit: 0, 1, 2 (`notFound`), 5 (`busy`, `newerVersion`, `writeFailed`), 7 (the stop of a running timer failed: `stintFailed`, `stintNoAnswer`, `commandMissing`), 8. Example: [disarm.md](examples/disarm.md).

### 2.16 `focus status`

Plain, one line each: the timer (`status.timer.*`), the backend (`status.backend`), the app mode (`status.watching.*`), `status.events` and the last 5 events, one line each indented 2 spaces: `<HH:MM>  <event>  <source>  <part>`, where `<part>` is the task id, else the board id, else the version of a `started` event; then `status.failedLogAppends`, `status.versions`. Minutes left are written as a duration (`25m`). Stint missing is a timer state, not an error: exit 0 (US-51 AC8).

JSON (U52): `{"schema":1,"timer":{"state","phase","ends","remaining","ref","from","taskId","title","lastError"},"backend","folder","watching","events":[event x5],"failedLogAppends":n,"versions":{"app","cli"}}`. `timer.state`: `idle`, `running`, `paused`, `notInstalled`, `unreadable`; `remaining` in seconds; `taskId` and `title` when the timer is Quadrant's. `watching`: `watching`, `polling` or `appNotRunning`, from the newest `started`, `quit` and `watcherFellBackToPolling` events; `versions.app` from the newest `started` event, null when none. Events as I13; `version` is the one event field that only a `started` event carries. Exit: 0, also without a backend (U56). Example: [status.md](examples/status.md).

### 2.17 Arm words (DDD-05)

`unarmed` prints nothing; `armed` "armed"; `requested` "starting"; `running` "running"; `waiting` "waiting"; `missed` "missed"; `ended` "ended" (`label.arm.*`, U58). JSON always uses the stored names of 3.4.

### 2.18 `focus backend`, `focus backend set (kb or folder) <path> [--write-command <path>]`

`focus backend`: `backend.line`, or `backend.none` when none is set (exit 0). `set`: the path is made absolute; kb needs `boards.json` (else exit 4, `error.notKb`, field `boards.json`, settings unchanged); a folder that does not exist: exit 2 `notFound`, `error.folderNotFound`. `--write-command <path>` (kb only; with `folder` it is exit 1) also sets `kbWriteCommand`, with the trust checks of ARCHITECTURE 6.5 run first: a path that fails them is exit 5, class `commandMissing` with `setting` `kbWriteCommand`, `error.commandMissing.kbNotTrusted`, and the settings stay unchanged (2-V7); the log gets a `backendSwitched` and a `commandPathSet` event, without the path (2-V14). Switching takes the old backend's task entries off the day, stops their timer (effects, notice `entriesLeftDay`), keeps quick items and the hidden sets of both backends, and touches no board file of either backend. Creates the state folder and `settings.json` when missing. JSON: `{"schema":1,"backend","folder"}`, and for `set` also `effects` and `notices`. Exit: 0, 1 (`usage`), 2 (`notFound`), 4 (`invalid`, field `boards.json`), 5 (`busy`, `newerVersion`, `writeFailed`, `commandMissing`); both work without a backend (U56). Example: [backend.md](examples/backend.md).

### 2.19 `focus log [--limit N]`

Newest first, default 20. Plain: `log.line`: `<YYYY-MM-DD HH:MM:SS>  <event>  <source>  <taskId or boardId>  <boardId>  <error>` (empty parts left out). Empty: `log.empty`. JSON: `{"schema":1,"events":[event...]}`, each event as I13. Exit: 0, also without a backend (U56); 1 (`usage`). Example: [log.md](examples/log.md).

### 2.20 `--version` and `--help`

`focus --version` prints `version.line`, exit 0. Every command and subcommand has `-h` and `--help`: usage on stdout, exit 0 (US-52 AC3). Example: [help.md](examples/help.md), [version.md](examples/version.md).

## 3. Interactive view

None. Every command is one-shot and non-interactive (NAT-15); the Mac app is the interactive front end.

## 4. Texts

Every help text, message, label and error is in [texts.json](texts.json), listed by key in [TEXTS.md](TEXTS.md). Placeholders are in braces. English only. Values that come from settings (quadrant labels, board titles) or from other programs (Stint's message) are never in texts.json.

## 5. UI criteria mapping

Every criterion of the [Core] and [CLI] stories (310), with the command it runs and the output of this design that satisfies it. Section numbers point to section 2 above; keys are texts.json keys. A criterion whose When is not a `focus` command is marked "Not CLI output" or "Core ..." (31): it is proven by the core, a seam or a suite, and where it is observed through the CLI the row says how. "plain lines as in" and "JSON as in" mean the output of that section shows the fields the criterion checks.

| Criterion | Command | Output that satisfies it |
|---|---|---|
| US-05 AC1 (main) | `focus matrix Errands` | exit 0; quadrant Important lists C, A, B: due date ascending, undated last (2.4) |
| US-05 AC2 (main) | `focus matrix Errands --json` | `quadrants[].tasks` in the order E, D, G, F: same due date and undated keep file order (2.4) |
| US-05 AC3 (main) | `focus home` | home order: due date, then board order (2.5) |
| US-05 AC4 (main) | `focus matrix Errands` | line marker `overdue 3d` (`label.overdue`, 2.1) |
| US-05 AC5 (corner) | `focus matrix Errands` | no `overdue` marker on the same calendar day (2.1) |
| US-05 AC6 (corner) | `focus matrix Errands` | line marker `overdue 1d` (`label.overdue`, 2.1) |
| US-05 AC7 (corner) | `focus matrix Errands` | overdue days in the current time zone of the injected clock (2.1) |
| US-05 AC8 (corner) | `focus matrix Errands` | no escape sequence without a terminal; the word marker stays (section 0, Colour) |
| US-05 AC9 (corner) | `focus matrix Errands` | `[~]` (`label.state.inProgress`); in progress sorts as open (2.1, 2.4) |
| US-16 AC1 (main) | `focus add "Paint the fence" --duration 1h30m --json` | exit 0, JSON `durationMinutes` (2.8) |
| US-16 AC2 (main) | `focus edit <id> --duration 45` | exit 0 (2.8) |
| US-16 AC3 (main) | `focus edit <id> --clear-duration --json` | exit 0, JSON `durationMinutes` (2.8) |
| US-16 AC4 (main) | `focus plan <id> --at 10:00` | then `focus day` lists the entry from 10:00 to 11:30 (2.10, 2.11) |
| US-16 AC5 (main) | `focus plan <id> --at 10:00` | then `focus day` lists the entry from 10:00 to 10:30 (2.10, 2.11) |
| US-16 AC6 (corner) | `focus plan <id> --at 10:00 --length 20` | then `focus day` lists the entry from 10:00 to 10:20 (2.10); the task line keeps `(dur 90m)` (checked in the file) |
| US-16 AC7 (corner) | `focus add "Call the bank" --duration 1h` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-16 AC8 (corner) | `focus edit <id> --duration 90x` | exit 1, one stderr line (2.8) |
| US-16 AC9 (corner) | `focus edit <id> --duration 0` | exit 4 (2.8) |
| US-25 AC1 (main) | `focus boards` | exit 8, stdout empty, one stderr line `error.notConfigured` naming `focus backend set` |
| US-25 AC2 (main) | `focus backend set kb <test KB folder>` | exit 0 (2.18) |
| US-25 AC3 (main) | `focus backend set kb <test folder>` | exit 4, `error.notKb` names `boards.json`; settings unchanged (2.18) |
| US-25 AC4 (main) | `focus backend set folder <test folder>` | exit 0 (2.18) |
| US-25 AC5 (main) | `focus backend set folder <test folder> --json` | `effects` `entryDisarmed` and `entryRemoved` for X; `focus day` keeps the quick item (2.18, U59) |
| US-25 AC6 (main) | `focus backend set folder <test folder>` | one effect line `effect.timerStopped` (2.18) |
| US-25 AC7 (corner) | `focus backend set folder <test folder>` | no board file written by `backend set` (2.18) |
| US-25 AC8 (main) |  | Not CLI output: shared contract suite (ARCHITECTURE 5.1) |
| US-25 AC9 (corner) | `focus add "Buy milk" --json` | exit 8, one JSON error line class `notConfigured`, stdout empty (section 0) |
| US-25 AC10 (corner) | `focus boards` | exit 5 class `folderGone` (`error.folderGone`); settings unchanged |
| US-25 AC11 (main) | `focus backend set kb <test KB folder> --write-command <path>` | exit 0, `done.backendSet`; `settings.json` holds `kbWriteCommand`; then `focus add` runs the stand-in (2.18, 2-V7) |
| US-25 AC12 (corner) | `focus backend set kb <test KB folder> --write-command <path>` | exit 5 class `commandMissing`, `setting` `kbWriteCommand` (`error.commandMissing.kbNotTrusted`); settings unchanged (2.18, 2-V7) |
| US-27 AC1 (main) | `focus boards --json` | exit 0 (2.2) |
| US-27 AC2 (main) | `focus matrix Errands` | quadrant labels as headings, `Unsorted` part (`label.unsorted`), id first on every task line (2.4, 2.1) |
| US-27 AC3 (main) | `focus matrix` | the plain lines of 2.4 |
| US-27 AC4 (main) | `focus home --json` | exit 0; `quadrants[].tasks` holds the two urgent tasks of Errands and Garden only (2.5) |
| US-27 AC5 (main) | `focus show 7f3k9x2m4q --json` | JSON `id`, `title`, `description`, `due`, `durationMinutes`, `quadrant`, `state`, `added`, `completedAt`, `board`, `notes`, `links`, `subtasks`, `hash` (2.7) |
| US-27 AC6 (main) | `focus list --board Errands --quadrant important --state open --due-before 2026-12-31 --json` | exit 0; `tasks` holds exactly the matching tasks, by `quadrant`, `state` and `due` (2.6) |
| US-27 AC7 (main) | `focus list --board Errands --limit 2` | 2 task lines and the last line `3 more not shown` (`list.moreLine`) |
| US-27 AC8 (corner) | `focus list --board Errands --limit 2 --json` | JSON `truncated` true, `total` 5 (2.6, U57) |
| US-27 AC9 (main) | `focus show <id of X>` | exit 0; the title line shows "New title" (2.7) |
| US-27 AC10 (corner) | `focus boards` | timing NFR FOC-R73 (section 0, Timing); output as 2.2 to 2.9 |
| US-27 AC11 (corner) | `focus matrix Nosuch` | exit 2, one line `error.boardNotFound`, stdout empty |
| US-28 AC1 (main) | `focus matrix Errands --within month` | last line `1 later task hidden` (`list.hiddenLine.one`) |
| US-28 AC2 (main) | `focus matrix Errands --within week` | the plain lines of 2.4 |
| US-28 AC3 (main) | `focus matrix Errands --within 3months` | the plain lines of 2.4 |
| US-28 AC4 (main) | `focus matrix Errands --within week --json` | JSON `hiddenCount` (2.4) |
| US-28 AC5 (main) | `focus matrix Errands --within month` | the plain lines of 2.4 |
| US-28 AC6 (corner) | `focus matrix Errands --within month` | the plain lines of 2.4 |
| US-28 AC7 (main) | `focus day` | `focus day` is never filtered by the horizon (2.10) |
| US-28 AC8 (main) | `focus completed` | `focus completed` is never filtered (2.9) |
| US-28 AC9 (corner) | `focus matrix Errands --within month --json` | JSON `hiddenCount` (2.4) |
| US-28 AC10 (corner) | `focus matrix Errands --within all --json` | JSON `hiddenCount` (2.4) |
| US-29 AC1 (main) | `focus start <id of X>` | exit 0 (2.13) |
| US-29 AC2 (main) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC3 (main) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC4 (main) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC5 (corner) | `focus start <id of X>` | `done.startedBreakOnly`; Stint request break only (2.13) |
| US-29 AC6 (corner) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC7 (corner) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC8 (corner) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-29 AC9 (corner) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-30 AC1 (main) |  | Core scheduler with the fake clock (app or test host); observed as `arm` `waiting` in `focus day --json` (2.10) |
| US-30 AC2 (main) |  | Core scheduler; observed as `arm` `running` in `focus day --json` (2.10) |
| US-30 AC3 (main) |  | Core scheduler; observed as `arm` `missed` in `focus day --json` (2.10) |
| US-30 AC4 (main) |  | Core scheduler; observed as `arm` `waiting` in `focus day --json` (2.10) |
| US-30 AC5 (main) |  | Core scheduler; observed as `arm` `waiting` in `focus day --json` (2.10) |
| US-30 AC6 (corner) |  | Core scheduler; observed as `arm` `waiting` in `focus day --json` (2.10) |
| US-30 AC7 (corner) | `focus start <id of B>` | exit 7 class `stintRefused`, stderr `Stint refused: a timer is already running` (Stint's message after the cleaning of 5.6, which changes nothing in this text); `arm` `waiting` (2.13) |
| US-30 AC8 (corner) |  | Core scheduler; Stint stand-in request (no CLI output) |
| US-30 AC9 (corner) | `focus start <id of B>` | exit 7 class `stintRefused`, stderr `Stint refused: a timer is already running`; stdout `done.waiting`; `arm` `waiting` (2.13, 2-V6) |
| US-30 AC10 (corner) |  | Core scheduler with the fake clock; observed as `arm` `running` in `focus day --json` and the notice `notice.stintStatusStale` (0.3, 2.10) |
| US-31 AC1 (main) |  | Not CLI output: the entry of X is moved to 11:00 to 11:30 through the core day plan; JSON `arm` |
| US-31 AC2 (main) |  | Not CLI output: the entry of X is moved to 10:00 to 10:30 through the core day plan; the Stint stand-in receives one start request as in 3.4 (no CLI output) |
| US-31 AC3 (main) |  | Not CLI output: the entry of X is resized to 10:00 to 11:30 through the core day plan; the Stint stand-in receives one `retime` request as in 3.4 (no CLI output) |
| US-31 AC4 (main) |  | Not CLI output: the entry of X is resized to 10:00 to 10:15 through the core day plan; the Stint stand-in receives one `retime` request as in 3.4 (no CLI output) |
| US-31 AC5 (main) |  | Core day plan; notice kind `stintRequestFailed` in the core notice list (no CLI output) |
| US-31 AC6 (corner) |  | Not CLI output: the entry of X is moved to 10:40 to 11:40 through the core day plan; JSON `arm` |
| US-31 AC7 (corner) |  | Not CLI output: the entry of X is resized to 10:00 to 10:20 through the core day plan; JSON `arm` |
| US-31 AC8 (corner) |  | Not CLI output: the entry of X is resized to 10:00 to 10:54 through the core day plan; the Stint stand-in receives one `retime` request as in 3.4 (no CLI output) |
| US-31 AC9 (corner) |  | Not CLI output: the entry of X is moved to 2026-12-22 from 10:00 to 11:00 through the core day plan; JSON `arm` |
| US-31 AC10 (corner) |  | Core day plan; observed as `arm` `missed` in `focus day --json`; notice in the core list |
| US-31 AC11 (corner) |  | Not CLI output: the entry of X is moved to 11:00 to 11:30 through the core day plan; JSON `arm` |
| US-31 AC12 (corner) | `focus day --json`, then `focus start <id of X>` | `arm` `ended` in `focus day --json` (2.10); then `focus start` gives `done.started` and the entry goes on to `arm` `running`, with one start request (2.13, ARCHITECTURE 3.4) |
| US-31 AC13 (corner) |  | Core arm state machine under `state.lock`; observed as `arm` `unarmed` in `focus day --json` (2.10, 2-V9) |
| US-32 AC1 (main) | `focus done <id of A> --json` | exit 0; `effects` holds `timerStopped` (2.8, U59) |
| US-32 AC2 (main) | `focus done <id of A> --json` | `effects` holds `entryDisarmed` (2.8, U59) |
| US-32 AC3 (main) | `focus done <id of A>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.8 |
| US-32 AC4 (main) | `focus unplan <id of A>` | two lines `effect.timerStopped` and `done.unplanned` (2.12) |
| US-32 AC5 (main) | `focus boards hide Garden --json` | `effects` `entryDisarmed` and `entryRemoved` (2.3, U59) |
| US-32 AC6 (main) | `focus move <id of A> --board Books` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.8 |
| US-32 AC7 (corner) | `focus done <id of A>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.8 |
| US-32 AC8 (corner) | `focus done <id of A>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.8 |
| US-32 AC9 (corner) | `focus done <id of A> --json` | exit 0; `notices` holds `stintRequestFailed` (`notice.stintRequestFailed`); `focus day --json` shows the entry marked done with no `arm`, and `focus status --json` shows the timer with `taskId` null (2.10, 2.16) |
| US-32 AC10 (corner) |  | Core scheduler and Stint stand-in; the second stop request follows the next status read (no CLI output, 2-V9) |
| US-32 AC11 (corner) | `focus disarm <id of A>` | exit 0, `done.disarmed`; `arm` `unarmed` in `focus day --json`; the stop request follows Stint's answer (2.15, 2-V9) |
| US-32 AC12 (corner) | `focus done <id of A>` | exit 0, `done.completed`; the entry is marked done with no `arm`; the stop request follows Stint's answer (2.8, 2-V9) |
| US-32 AC13 (corner) |  | Core reload after an outside change; Stint stand-in receives one stop request (no CLI output, 2-V9) |
| US-34 AC1 (main) | `focus boards` | no `hidden` mark (`label.hidden`, 2.2) |
| US-34 AC2 (main) | `focus boards hide Garden` | exit 0; `hidden` mark in `focus boards`; board file untouched (2.3) |
| US-34 AC3 (main) | `focus boards show Garden` | exit 0 (2.3) |
| US-34 AC4 (main) | `focus home --json` | exit 0; `quadrants[].tasks` holds no task of Garden (2.5) |
| US-34 AC5 (main) | `focus add "Prune the roses" --board Garden` | exit 0 (2.8) |
| US-34 AC6 (corner) | `focus boards` | the plain lines of 2.2 |
| US-34 AC7 (corner) | `focus backend set kb <test KB folder>` | the plain lines of 2.18 |
| US-34 AC8 (corner) | `focus boards show Garden` | the plain lines of 2.3 |
| US-34 AC9 (corner) | `focus boards hide Nosuch` | exit 2 (2.3) |
| US-34 AC10 (corner) | `focus add "Buy milk"` | exit 4, `error.noShownBoard` |
| US-35 AC1 (main) | `focus add "Test task" --id 7f3k9x2m4q --board Errands` | exit 0; request to the KB write command as I5 (no extra CLI output) |
| US-35 AC2 (main) | `focus boards` | the plain lines of 2.2 |
| US-35 AC3 (main) | `focus list --board Errands --json` | JSON `quadrant`, `due`, `added` (2.6) |
| US-35 AC4 (main) | `focus completed --json` | JSON `completedAt` (2.9) |
| US-35 AC5 (main) | `focus add "Store the key abc" --json` | exit 0; JSON `gate` changed, stored title; `notices` `gateChanged` (`notice.gateChanged`) |
| US-35 AC6 (main) | `focus add "Store the key abc"` | exit 6 class `quarantined` (`error.quarantined`) |
| US-35 AC7 (corner) | `focus edit <id of X> --title "New title"` | exit 2, one line `error.notFound` |
| US-35 AC8 (corner) |  | Not CLI specific: KB git restore; then `focus list` lines (2.6) |
| US-35 AC9 (corner) | `focus add "Buy milk"` | exit 5 class `commandMissing`, `setting` `kbWriteCommand` (`error.commandMissing.kbNotTrusted`) |
| US-35 AC10 (corner) | `focus --help` | no option sets `stintCommand` in any help; the only way to set `kbWriteCommand` is `focus backend set kb <path> --write-command <path>` (section 0, Help; 2.18, 2.20) |
| US-35 AC11 (corner) | `focus add "Buy milk"` | exit 5 class `boardsListUnreadable` (`error.boardsListUnreadable`), nothing written (0.1, 2-V10) |
| US-35 AC12 (corner) | `focus boards --json`, then `focus add "Buy milk" --board Garden` | `health` `unreadable` for "Garden" and `ok` for "Errands" (2.2); `focus add` exit 5 class `unreadable` (`error.unreadable`) |
| US-35 AC13 (main) | `focus list --board Errands --json` | JSON `id` is the block id (2.6) |
| US-35 AC14 (main) | `focus show ^t-20261201-p7q2 --json` | JSON `due` from the leading date (2.7) |
| US-35 AC15 (main) | `focus list --board Errands --json`, `focus completed --json` | not in the first, in the second (2.6, 2.9) |
| US-35 AC16 (corner) | `focus edit <id of X> --tick-subtask 1` | exit 4 (2.8) |
| US-35 AC17 (corner) | `focus show ^t-20261201-p7q2 --json` | JSON `due` from `(due ...)` (2.7) |
| US-36 AC1 (main) | `focus boards` | the plain lines of 2.2 |
| US-36 AC2 (main) | `focus done <id of X>` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-36 AC3 (main) | `focus boards` | one stderr notice `notice.conflictCopy` naming Errands and the copy |
| US-36 AC4 (main) | `focus matrix Errands` | exit 5 class `notDownloaded`, no list printed (`error.notDownloaded`) |
| US-36 AC5 (main) | `focus add "Buy milk" --board Errands` | exit 5 (2.8) |
| US-36 AC6 (corner) |  | Core download timeout with the fake clock; observed as health `notAvailableOffline` in `focus boards --json` (`label.health.notAvailableOffline`) |
| US-36 AC7 (corner) | `focus boards` | both listed; one stderr line `notice.maybeCopy` |
| US-36 AC8 (corner) | `focus boards` | the plain lines of 2.2 |
| US-36 AC9 (corner) | `focus boards` | the plain lines of 2.2 |
| US-36 AC10 (corner) | `focus move <id of X> --board Garden` | the plain lines of 2.8 |
| US-36 AC11 (corner) | `focus done <id of X>` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-38 AC1 (main) | `focus list --board Errands --json` | JSON `id` of 10 characters (2.6) |
| US-38 AC2 (corner) | `focus list --board Errands --json` | exit 0; JSON `id` the same as after the first run (2.6); the board file is unchanged (checked in the file) |
| US-38 AC3 (main) | `focus add "Book the train" --id 7f3k9x2m4q --json` | JSON `id` (2.8) |
| US-38 AC4 (main) | `focus add "Book the train" --json` | JSON `id` (2.8) |
| US-38 AC5 (main) | `focus show 7f3k --json` | exit 0 (2.7) |
| US-38 AC6 (main) | `focus list --json` | exit 0; JSON `id` 7f3k9x2m4q listed once, with `board` Garden (2.6); the Errands file no longer holds it (checked in the file) |
| US-38 AC7 (main) | `focus list --json` | new id; one stderr notice `notice.duplicateId` naming both tasks |
| US-38 AC8 (corner) | `focus list --json` | the JSON of 2.6 |
| US-38 AC9 (corner) | `focus list --board Errands --json` | exit 0, task line without id; one stderr line `notice.idAssignFailed` |
| US-38 AC10 (corner) | `focus list --board Errands` | exit 0, read only; notice `notice.boardNewerFormat` |
| US-38 AC11 (corner) |  | Not CLI output: two writers at once, contract suite (ARCHITECTURE 5.1) |
| US-38 AC12 (corner) | `focus list --board Errands --json` | exit 0; the rewritten task has a new JSON `id`, and no task has `id` 7f3k9x2m4q (2.6) |
| US-38 AC13 (corner) | `focus add "Book the train" --id ABC` | exit 1, `error.usage.badValue` with `error.expected.id` |
| US-39 AC1 (main) | `focus add "Book the train" --json` | exit 0, JSON `board`, `quadrant`, `state`, `added` (2.8) |
| US-39 AC2 (main) | `focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45 --description - --note "window seat" --link https://example.org/trains --subtask "Compare prices" --json` | JSON `quadrant`, `due`, `durationMinutes`, `description`, `notes`, `links` (2.8) |
| US-39 AC3 (main) | `focus add "Book the train" --id 7f3k9x2m4q --json` | exit 0 (2.8) |
| US-39 AC4 (main) | `focus add` | exit 4, `field` title (`error.invalid.title.tooLong`) |
| US-39 AC5 (main) | `focus add` | exit 4, `field` title (`error.invalid.title.lineBreak`) |
| US-39 AC6 (corner) | `focus add "Plan the party" --description -`, then `focus show <id> --json` | JSON `quadrant` null (2.7); the board holds 4 task lines (checked in the file) |
| US-39 AC7 (corner) | `focus add "Read chapter (due 2026-01-01)" --json` | JSON `due` (2.8) |
| US-39 AC8 (corner) | `focus add "Ask about #urgent"`, then `focus show <id> --json` | JSON `title` "Ask about #urgent" and `quadrant` null (2.7) |
| US-39 AC9 (corner) | `focus add` | exit 4, `field` title (`error.invalid.title.control`) |
| US-39 AC10 (corner) | `focus add "Read the docs" --link ftp://example.org/file` | exit 4, `field` links (`error.invalid.links`) |
| US-39 AC11 (corner) | `focus add "Read the docs"` | exit 4, `field` notes (`error.invalid.notes.tooMany`) |
| US-39 AC12 (corner) | `focus add "Learn the flute" --quadrant someday` | exit 4, `field` quadrant (`error.invalid.quadrant`) |
| US-39 AC13 (corner) | `focus add "Learn the flute" --board Nosuch` | exit 2 (`error.boardNotFound`) |
| US-39 AC14 (corner) | `focus add -- "--help"` | exit 0 (2.8) |
| US-40 AC1 (main) | `focus edit <id of X> --title "Pay the rent" --expect H --json` | exit 0, JSON `hash` (2.8) |
| US-40 AC2 (main) | `focus edit <id of X> --clear-due --clear-notes --clear-links --clear-subtasks --json` | JSON `due`, `notes`, `links`, `subtasks` (2.8) |
| US-40 AC3 (main) | `focus move <id of X> --quadrant important` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC4 (main) | `focus move <id of X> --quadrant none` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC5 (main) | `focus move 7f3k9x2m4q --board Garden` | exit 0 (2.8) |
| US-40 AC6 (main) | `focus state <id of X> in-progress --json` | JSON `state` (2.8) |
| US-40 AC7 (corner) | `focus state <id of X> in_progress` | exit 0 (2.8) |
| US-40 AC8 (main) | `focus state <id of X> open` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC9 (main) | `focus due <id of X> 2027-01-10` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC10 (main) | `focus due <id of X> --clear-due` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC11 (main) | `focus delete <id of X>` | exit 1, `error.usage.unknownCommand` |
| US-40 AC12 (corner) | `focus edit <id of X> --tick-subtask 2` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC13 (corner) | `focus edit <id of X> --tick-subtask 5` | exit 4, `field` subtasks (`error.invalid.subtasks`) |
| US-40 AC14 (corner) | `focus edit <id of X>` | exit 4, `field` title (`error.invalid.title.lineBreak`) |
| US-40 AC15 (corner) | `focus edit <id of X> --add-note "Bring the receipt"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-40 AC16 (corner) | `focus edit <id of X> --untick-subtask 1 --add-link https://example.org/a --add-subtask "Three"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-41 AC1 (main) | `focus boards --json` | exit 0; `boards` holds exactly Kitchen, Bikes and Choir, in that order (2.2) |
| US-41 AC2 (main) | `focus matrix Kitchen` | headings with the default labels Do first, Schedule, Delegate and Eliminate (U55, D50), then `label.unsorted`, each with its task (2.4) |
| US-41 AC3 (main) | `focus matrix Kitchen` | the plain lines of 2.4 |
| US-41 AC4 (corner) | `focus edit <id of T> --title "Fix the tap"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-41 AC5 (main) | `focus matrix Kitchen` | label from settings as the quadrant heading (2.4) |
| US-41 AC6 (main) |  | Core settings (app); then `focus move ... --quadrant waiting-on` (2.8) |
| US-41 AC7 (corner) |  | Not CLI output: core settings key rule |
| US-41 AC8 (corner) |  | Not CLI output: core settings key rule |
| US-41 AC9 (corner) |  | Not CLI output: core settings refusal (the app shows it) |
| US-41 AC10 (corner) |  | Not CLI output: core settings refusal (the app shows it) |
| US-41 AC11 (corner) | `focus due 7f3k9x2m4q 2027-01-05 --json` | JSON `quadrant` (2.8) |
| US-41 AC12 (corner) | `focus matrix --json` | JSON `quadrants[].label` "Do first", "Schedule", "Delegate", "Eliminate" in settings order, keys `#do`, `#schedule`, `#delegate`, `#eliminate` (2.4; Eisenhower preset, ARCHITECTURE 6.12); board files unchanged |
| US-42 AC1 (main) | `focus done <id of X> --json` | exit 0, JSON `state`, `completedAt` (2.8) |
| US-42 AC2 (main) | `focus completed --json` | exit 0; `tasks` holds X and Y (2.9) |
| US-42 AC3 (corner) | `focus completed` | not in the Done list (2.9) |
| US-42 AC4 (main) | `focus restore <id of X> --json` | exit 0, JSON `state` (2.8) |
| US-42 AC5 (main) | `focus restore <id of X>` | exit 4 class `restoreWindowPassed` (`error.restoreWindowPassed`) |
| US-42 AC6 (main) | `focus done <id of X> --json` | exit 0, JSON `completedAt` (2.8) |
| US-42 AC7 (main) | `focus state <id of X> done --json` | JSON `state`, `completedAt` (2.8) |
| US-42 AC8 (main) | `focus restore <id of X>` | exit 4 class `boardGone`, names Errands (`error.boardGone`) |
| US-42 AC9 (main) | `focus completed --json` | the JSON of 2.9 |
| US-42 AC10 (corner) | `focus show <id of X> --json` | JSON `completedAt` (2.7) |
| US-42 AC11 (corner) | `focus restore <id of X>` | exit 0 (2.8) |
| US-42 AC12 (corner) | `focus restore <id of X>` | exit 0 (2.8) |
| US-42 AC13 (corner) | `focus restore <id of X>` | exit 0, `done.alreadyRestored` |
| US-42 AC14 (corner) | `focus restore <id of X>` | exit 4 class `restoreWindowPassed` |
| US-42 AC15 (corner) | `focus list --json` | the JSON of 2.6 |
| US-42 AC16 (corner) | `focus show <id of X> --json`, then `focus restore <id of X>` | `focus show` exit 0 with JSON `completedAt` unchanged (2.7); `focus restore` at 2026-12-22 08:01 exit 4, class `restoreWindowPassed` (`error.restoreWindowPassed`, 2.8) |
| US-42 AC17 (corner) | `focus state <id of X> open --json` | exit 0, JSON task `state` `open`; `done.restored` in plain (2.8, 2-V12) |
| US-42 AC18 (corner) | `focus state <id of X> in-progress` | exit 4 class `restoreWindowPassed` (`error.restoreWindowPassed`) (2.8, 2-V12) |
| US-42 AC19 (corner) | `focus show <id of X> --json` twice, then `focus edit <id of X> --add-note "n"` | JSON `completedAt` unchanged on the second read (2.7); the board line holds the `(done ...)` token after the write (2.8) |
| US-43 AC1 (main) | `focus edit <id of X> --title "My title" --expect H --json` | exit 3, one JSON error line with `taskId` and `hash`, stdout empty (`error.conflict`, 0.2) |
| US-43 AC2 (main) | `focus edit <id of X> --title "My title" --expect H` | exit 0 (2.8) |
| US-43 AC3 (main) | `focus edit <id of X> --title "My title" --expect H` | exit 3, `error.conflict` names X and `cli:nightly` (`writer`) |
| US-43 AC4 (corner) | `focus edit <id of X> --title "My title" --expect H` | exit 3, `error.conflict` with `error.writer.unknown` ("another program") |
| US-43 AC5 (main) | `focus edit <id of X> --title "My title" --expect H` | exit 0, `done.unchanged` |
| US-43 AC6 (corner) | `focus edit <id of X> --add-note "Call first" --expect H` | exit 0 (2.8) |
| US-43 AC7 (corner) | `focus move <id of X> --board Garden --expect H` | exit 0 (2.8) |
| US-43 AC8 (corner) | `focus done <id of X> --expect H` | exit 0 (2.8) |
| US-43 AC9 (corner) | `focus edit <id of X> --title "My title"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-43 AC10 (corner) | `focus edit <id of X> --title "My title"` | exit 0 (2.8) |
| US-43 AC11 (corner) | `focus edit <id of X> --title "My title"` | exit 5 class `writeFailed` after 4 merges (`error.writeFailed`) |
| US-43 AC12 (main) |  | Not CLI output: store change stream (core, through the file events seam) |
| US-44 AC1 (main) | `focus add "Buy milk" --id 7f3k9x2m4q --json` | exit 5, one JSON error line with `schema` 1 and `class`, stdout empty |
| US-44 AC2 (main) | `focus add "Buy milk" --id 7f3k9x2m4q` | exit 0 (2.8) |
| US-44 AC3 (main) | `focus add "Buy milk"` | exit 5, class `timedOut` (`error.timedOut`) (2.8) |
| US-44 AC4 (main) | `focus edit <id of X> --title "New"` | exit 5 class `busy`, message "Errands is busy, try again." (`error.busy`) |
| US-44 AC5 (main) | `focus add "Buy milk"` | exit 5 class `commandMissing`, message names `kbWriteCommand` (`error.commandMissing.kb`) |
| US-44 AC6 (main) | `focus add "Store the key abc" --json` | exit 6, class `quarantined` (`error.quarantined`) (2.8) |
| US-44 AC7 (corner) | `focus add "Buy milk"` | exit 5 class `writeFailed` (`error.writeFailed`) |
| US-44 AC8 (corner) | `focus add "Buy milk" --board Errands` | exit 5, class `newerVersion` (`error.newerVersion`) (2.8) |
| US-44 AC9 (corner) | `focus list --board Errands` | exit 0; notice `notice.boardNewerFormat` |
| US-44 AC10 (corner) | `focus add "Buy milk"` | stderr holds only the error class, never the command's output (section 0, Stint messages; `error.writeFailed`) |
| US-44 AC11 (main) |  | Not CLI output: the app's failed-save notice (macOS design) |
| US-44 AC12 (corner) |  | Not CLI output: the core's `focus` runner limit of the app (ARCHITECTURE 5.5, 2-V16) |
| US-45 AC1 (main) | `focus edit <id of X> --title "New title"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-45 AC2 (main) | `focus matrix Errands` | exit 0; one stderr line `notice.unreadableLine` with board and line 4 |
| US-45 AC3 (main) | `focus due 7f3k9x2m4q 2027-01-05` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-45 AC4 (main) | `focus edit <id of X> --add-note "call first"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-45 AC5 (main) | `focus boards --json` | health `unreadable` in `focus boards --json` |
| US-45 AC6 (main) | `focus add "Buy milk" --board Errands` | exit 5, class `unreadable` (`error.unreadable`) (2.8) |
| US-45 AC7 (corner) | `focus boards --json` | health `unreadable` in `focus boards --json` |
| US-45 AC8 (corner) | `focus edit <id of X> --title "New title"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-45 AC9 (corner) | `focus boards --json` | health `unreadable` in `focus boards --json` |
| US-45 AC10 (corner) | `focus matrix Errands` | exit 0; one stderr line `notice.overCapacityBoard` |
| US-45 AC11 (corner) | `focus boards` | exit 0; one stderr line `notice.overCapacityBoards` |
| US-45 AC12 (corner) | `focus completed` | exit 0; one stderr line `notice.overCapacityDone` |
| US-45 AC13 (corner) | `focus edit <id of X> --title "New title"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-45 AC14 (corner) | `focus add "Buy milk" --board Errands` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-46 AC1 (main) | `focus plan <id of X> --at 10:00` | `day.json` entry; `focus day` line (2.10, 2.11) |
| US-46 AC2 (main) | `focus boards hide Garden` | exit 0 after the lock wait (2.3) |
| US-46 AC3 (main) | `focus day` | exit 0, empty plan; one stderr line `notice.stateReset.day` |
| US-46 AC4 (main) | `focus boards hide Garden` | exit 5 class `newerVersion` (`error.newerVersion`) |
| US-46 AC5 (corner) | `focus boards` | exit 0; notice `notice.settingsNewer` |
| US-46 AC6 (main) | `focus plan <id of X> --at 10:00` | exit 5 class `busy` after the 2 s wait (`error.busyState`) |
| US-46 AC7 (corner) | `focus day` | Not CLI output: `.bad-` file retention; notice `notice.stateReset.day` |
| US-46 AC8 (corner) | `focus boards hide Garden` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.3 |
| US-46 AC9 (corner) | `focus plan <id of X> --at 10:00` | exit 5 class `writeFailed` (`error.writeFailed`) |
| US-46 AC10 (corner) | `focus backend set kb <test KB folder>` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.18 |
| US-46 AC11 (corner) | `focus plan <id of Z> --at 12:00` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.11 |
| US-47 AC1 (main) | `focus add "Private title" --source test` | `focus log --json` newest event `write`, `source` `cli:test` (2.19) |
| US-47 AC2 (main) | `focus done <id of X>`, then `focus log --json` | newest event `source` `cli:nightly` (2.19) |
| US-47 AC3 (corner) | `focus add "Buy milk" --source "bad name!"`, then `focus log --json` | newest event `source` `cli:cli`, as a write without `--source` (2.19) |
| US-47 AC4 (main) | `focus add "Buy milk"` | exit 0; stored as I3 or I4 (checked in the files); main line as 2.8 |
| US-47 AC5 (main) | `focus add "Buy milk"` | exit 0; `focus status --json` `failedLogAppends` 1 (2.16) |
| US-47 AC6 (corner) | `focus log --limit 2 --json` | the JSON of 2.19 |
| US-47 AC7 (corner) |  | Not CLI output: credential scan of the files |
| US-47 AC8 (corner) | `focus day` | one `permissionRefused` event; notice `day.calendar.notAllowed` (2.10) |
| US-47 AC9 (corner) | `focus backend set kb <test KB folder> --write-command <path>`, then `focus log --json` | events `backendSwitched` and `commandPathSet` (setting name only, no path text) (2.18, 2.19, 2-V14) |
| US-50 AC1 (main) | `focus plan <id of X>` | the plain lines of 2.11 |
| US-50 AC2 (main) | `focus plan <id of X> --at 14:00 --length 45` | the plain lines of 2.11 |
| US-50 AC3 (main) | `focus plan <id of X> --date 2026-12-23 --at 10:00` | the plain lines of 2.11 |
| US-50 AC4 (main) | `focus unplan <id of X>` | exit 0 (2.12) |
| US-50 AC5 (main) | `focus unplan <id of X>` | exit 0; one stderr line `notice.notOnDay` |
| US-50 AC6 (main) | `focus plan <id of X> --at 11:00` | the plain lines of 2.11 |
| US-50 AC7 (main) | `focus done <id of X>` | entry with `state` done and the title at completion in `focus day --json` (2.10, U51) |
| US-50 AC8 (corner) | `focus plan <id of X>` | the plain lines of 2.11 |
| US-50 AC9 (corner) | `focus plan <id of X> --date 2027-03-28 --at 02:30` | the plain lines of 2.11 |
| US-50 AC10 (corner) | `focus day` | the plain lines of 2.10 |
| US-50 AC11 (corner) | `focus day --date 2026-12-21` | exit 0; no line for Lunch (2.10); `day.json` no longer holds it (checked in the file) |
| US-50 AC12 (corner) | `focus plan <id of X> --at 09:30` | exit 0; both listed, marker `overlaps` (`label.overlaps`) |
| US-50 AC13 (corner) | `focus plan <id of X> --at 10:00` | exit 0 (2.11) |
| US-50 AC14 (corner) | `focus plan <id of X> --at 25:00` | exit 1, `error.usage.badValue` with `error.expected.time` |
| US-50 AC15 (corner) | `focus plan zzzz9999zz` | exit 2, `error.notFound` |
| US-50 AC16 (corner) | `focus unplan <id of X> --date 2026-12-22` | exit 0 (2.12) |
| US-50 AC17 (corner) | `focus plan <id of X>` | exit 0 (2.11) |
| US-51 AC1 (main) | `focus start <id of X>` | exit 7 class `commandMissing`, `setting` `stintCommand` (`error.commandMissing.stint`, U62); `arm` missed |
| US-51 AC2 (main) | `focus start <id of X> --json` | exit 7, one JSON error line with `class` `stintNoAnswer` and `taskId` (`error.stintNoAnswer`); `arm` missed |
| US-51 AC3 (main) | `focus start <id of X>` | exit 7, stderr `Stint refused: bad end time` (`error.stintRefused`) |
| US-51 AC4 (main) | `focus start <id of X>` | exit 0, JSON `arm` (2.13) |
| US-51 AC5 (corner) | `focus start <id of X>` | JSON `arm` (2.13) |
| US-51 AC6 (main) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-51 AC7 (corner) | `focus start <id of X>` | exit 7 class `stintFailed` (`error.stintFailed`); `arm` missed |
| US-51 AC8 (main) | `focus status --json` | exit 0; `timer.state` `notInstalled` (`status.timer.notInstalled`); backend part as usual (U52) |
| US-51 AC9 (corner) | `focus start <id of X>` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.13 |
| US-52 AC1 (main) | `focus show zzzz9999zz --json` | exit 2, one JSON error line with `class`, `message`, `taskId`, stdout empty |
| US-52 AC2 (main) | `focus show 7f3k` | exit 2, `error.ambiguousId` lists both ids on one line |
| US-52 AC3 (main) | every command of I2 with `--help` | help on stdout, exit 0 (`help.*`, 2.20) |
| US-52 AC4 (main) | `focus --version` | `version.line`, exit 0 |
| US-52 AC5 (main) | every command of I2 with valid arguments, stdin closed | no command reads stdin or asks (section 0, No questions; U53) |
| US-52 AC6 (main) | `focus matrix Errands` | no escape sequence (section 0, Colour) |
| US-52 AC7 (corner) | `focus matrix Errands` | no escape sequence with `NO_COLOR` (section 0, Colour) |
| US-52 AC8 (corner) | `focus matrix Errands --no-color` | no escape sequence with `--no-color` (section 0, Colour) |
| US-52 AC9 (main) | `focus list --bogus` | exit 1, one line `error.usage.unknownOption`, stdout empty |
| US-52 AC10 (main) | `focus list --json` | JSON `schema` 1, `hiddenCount`, the 14 task fields (2.6) |
| US-52 AC11 (main) | `focus add "Buy milk" --json` | JSON `gate`, `notices`, `effects` (2.8) |
| US-52 AC12 (main) | `focus done <id of X>` | exit 0 twice, `done.alreadyCompleted`; first `completedAt` kept |
| US-52 AC13 (main) | every writing command of I2, 20 times each | timing NFR FOC-R73 for every write (section 0, Timing) |
| US-52 AC14 (corner) | `focus edit <id of X> --title "New" --json` | newest event `source` `cli:cli` (2.19) |
| US-53 AC1 (main) | `focus list --within week` | last line `1 later task hidden` (`list.hiddenLine.one`) |
| US-53 AC2 (main) | `focus list --json` | JSON `hiddenCount` (2.6) |
| US-53 AC3 (corner) | `focus list` | no hidden line when nothing is hidden (2.1) |
| US-53 AC4 (main) | `focus list --within week --json` | JSON `hiddenCount` (2.6) |
| US-53 AC5 (main) | `focus day --within week` | exit 1, `error.usage.withinNotHere`, stdout empty |
| US-53 AC6 (main) | `focus completed --within week` | exit 1, `error.usage.withinNotHere` |
| US-53 AC7 (corner) | `focus home --within 10d` | the plain lines of 2.5 |
| US-53 AC8 (corner) | `focus list --within 0d` | exit 1, `error.expected.within` |
| US-53 AC9 (corner) | `focus list --within 3651d` | exit 1, `error.expected.within` |
| US-53 AC10 (corner) | `focus list --within 3650d` | exit 0 (2.6) |
| US-53 AC11 (corner) | `focus matrix Errands --within week` | overdue and undated always listed; no hidden line (2.1) |
| US-54 AC1 (main) | `focus day` | event, task and quick lines in time order with `HH:MM-HH:MM` (2.10) |
| US-54 AC2 (main) | `focus day` | exit 0; one stderr line `day.calendar.notAllowed` ("calendar access is not granted to focus"); no access request |
| US-54 AC3 (corner) | `focus day` | exit 0; one stderr line `day.calendar.notAllowed` |
| US-54 AC4 (main) | `focus start <id of X>` | exit 0, JSON `arm` (2.13) |
| US-54 AC5 (main) | `focus start <id of X>` | exit 0, JSON `arm` (2.13) |
| US-54 AC6 (main) | `focus start <id of X>` | exit 4, `error.notPlanned` ("Plan it first") |
| US-54 AC7 (main) | `focus stop`, then `focus day --json` | exit 0; one stop request; JSON `arm` `unarmed` in `focus day --json` (2.14, 2.10) |
| US-54 AC8 (main) | `focus stop` | exit 0; one stderr line `notice.noTimer` |
| US-54 AC9 (main) | `focus disarm <id of X>` | exit 0, JSON `arm` (2.15) |
| US-54 AC10 (corner) | `focus disarm <id of X>` | exit 0; one stderr line `notice.notArmed` |
| US-54 AC11 (main) | `focus status --json` | `timer` phase focus, `remaining` 1200; `backend`, `folder`, `watching`, `events`, `failedLogAppends`, `versions` (2.16, U52) |
| US-54 AC12 (corner) | `focus stop` | exit 0; the Stint request of 3.4 (no extra output); main line as 2.14 |
| US-54 AC13 (corner) | `focus start <id of X>` | exit 0 (2.13) |
| US-54 AC14 (corner) | every command of I2 that acts on the timer | no command sends pause or resume (2.13, 2.14) |
| US-59 AC1 (main) | `focus boards add Music --json` | exit 0, JSON `board` (2.3a) |
| US-59 AC2 (main) | `focus boards delete Music` | exit 0; file in `_archive` (2.3a) |
| US-59 AC3 (main) | `focus boards delete Work` | exit 4, `error.invalid.boardOpen.other` (2.3a) |
| US-59 AC4 (main) | `focus boards add Music` | one request `addBoard` to the KB write stand-in (2.3a) |
| US-59 AC5 (corner) | `focus boards add work --json` | exit 4, `error.invalid.boardTaken`, field `title` (2.3a) |
| US-59 AC6 (corner) | `focus boards add "a/b"` | exit 4, `error.invalid.boardTitle` (2.3a) |
| US-59 AC7 (corner) | `focus boards delete Nosuch` | exit 2 (2.3a) |
| US-59 AC8 (corner) | `focus boards delete Work` | exit 4, `error.invalid.boardLast` (2.3a) |
| US-59 AC9 (corner) | `focus boards delete Music` | both files in one folder under `_archive` (2.3a) |
