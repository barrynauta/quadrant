# API guide: the `focus` commands

There is no HTTP API and no OpenAPI in this run. The interface is the command line. This guide follows `work/docs/CLI.md` and was checked against the built binary. The only "scope" is your own user account: whoever can run `focus` can run every command.

Examples use a test backend at `/Users/me/kb` and a clock fixed at 2026-12-22 09:00.

## Common rules

**Options:** `--json`, `--source <name>`, `--no-color`, `-h`/`--help` go after the command. `--version` is on `focus` only.

**Success:** exit 0. With `--json`, one document on stdout, starting `"schema": 1`.

**Errors:** one line on stderr. Plain: `focus: <message>`. With `--json`:

```json
{"schema":1,"error":{"class":"notFound","message":"No task has the id zzzz9999zz.","taskId":"zzzz9999zz"}}
```

The problem type is `class`:

| Exit | Classes | Extra fields |
|---|---|---|
| 1 | `usage` | |
| 2 | `notFound`, `ambiguousId`, `boardNotFound`, `ambiguousBoard` | `matches` (ambiguous), `board` |
| 3 | `conflict` | `hash`, `writer` |
| 4 | `invalid`, `noShownBoard`, `restoreWindowPassed`, `boardGone`, `notPlanned` | `field` (invalid), `board` |
| 5 | `folderGone`, `unreadable`, `notDownloaded`, `writeFailed`, `busy`, `timedOut`, `commandMissing` (KB), `boardsListUnreadable`, `newerVersion` | `board`, `errorClass`, `setting` |
| 6 | `quarantined` | |
| 7 | `stintRefused`, `stintFailed`, `stintNoAnswer`, `commandMissing` (Stint) | `errorClass`, `setting` |
| 8 | `notConfigured` | |

**Errors any task command can give:** 1 (bad usage), 5 (storage), 8 (no backend). The tables below list the others.

**Notices:** on stderr, never change the exit code: `{"schema":1,"notice":{"kind":..,"taskId":..,"message":..}}`.

**Task object** (14 fields, always present):

```json
{"id":"9b3k9x2m4q","title":"Call the bank","description":[],"due":"2026-12-23",
 "durationMinutes":null,"quadrant":null,"state":"open","added":"2026-12-22",
 "completedAt":null,"board":"Errands","notes":[],"links":[],"subtasks":[],
 "hash":"b32fd36024b83b074ba4ff198c3d9ff5b45b35441fcc147c1a37bf213cdc0c7b"}
```

`state` is `open`, `in_progress` or `done`. `subtasks` items are `{"text","done"}`.

**Task write answer** (`add`, `edit`, `move`, `state`, `done`, `restore`, `due`): `{"schema":1,"task":{…},"gate":"unchanged"|"changed","notices":[],"effects":[]}`.

**Day entry:**

```json
{"entryId":"e1","kind":"task","taskId":"bbbbbbbbbb","board":"Errands","title":"Book",
 "date":"2026-12-22","start":"09:00","end":"09:30","arm":"unarmed","state":"open","overlaps":false}
```

`arm`: `unarmed`, `armed`, `requested`, `waiting`, `running`, `missed`, `ended`.

**Effects:** `{"kind":"entryDisarmed"|"entryRemoved"|"timerStopped","taskId":…,"date":…}`.

## Boards

### `focus boards`
Lists the boards.
```
$ focus boards
Errands
Garden  hidden
```
`--json`: `{"schema":1,"backend":"kb","boards":[{"id":"Errands","title":"Errands","hidden":false,"health":"ok"}]}`
Errors: 5 `folderGone`, `boardsListUnreadable`; 8.

### `focus boards show <board>`, `focus boards hide <board>`
Show or hide a board. Never touches board files.
```
$ focus boards hide Garden
Garden is hidden. Its file is untouched.
```
`--json` (hide, with an armed entry):
```json
{"schema":1,"board":{"id":"Garden","title":"Garden","hidden":true,"health":"ok"},
 "effects":[{"kind":"entryDisarmed","taskId":"gggggggggg","date":"2026-12-22"},
            {"kind":"entryRemoved","taskId":"gggggggggg","date":"2026-12-22"}],
 "notices":[{"kind":"entriesLeftDay","taskId":null,"message":"1 entry left the day plan: their board is hidden."}]}
```
Errors: 2 `boardNotFound` (`There is no board Nosuch. See focus boards.`); 5 `busy`, `newerVersion`.

## Views

### `focus matrix [<board>] [--within W]`
One board by quadrant.
```
$ focus matrix Errands
Errands

Urgent
  (no tasks)

Important
  7f3k9x2m4q  [ ]  Pay the invoice  due 2026-12-20  overdue 2d  45m
…
Unsorted
  9b3k9x2m4q  [ ]  Call the bank  due 2026-12-23
```
`--json`: `{"schema":1,"board":{…},"quadrants":[{"key":"#urgent","label":"Urgent","tasks":[]},…],"unsorted":[task…],"hiddenCount":0}`
Errors: 2 `boardNotFound`, `ambiguousBoard`; 4 `noShownBoard`; 5 `unreadable`, `notDownloaded`.

### `focus home [--within W]`
Home quadrants of every shown board.
```
$ focus home
Urgent
  8a3k9x2m4q  [ ]  Plant bulbs  Garden

Important
  7f3k9x2m4q  [ ]  Pay the invoice  Errands  due 2026-12-20  overdue 2d  45m
```
`--json`: `{"schema":1,"quadrants":[{"key","label","tasks":[…]}],"hiddenCount":0}`
Errors: 1 (bad `--within`), 5.

### `focus list [--board B] [--quadrant K] [--state S] [--due-before D] [--within W] [--limit N]`
Filtered list over all boards.
```
$ focus list --board Errands --limit 1
7f3k9x2m4q  [ ]  Pay the invoice  Errands  Important  due 2026-12-20  overdue 2d  45m
1 more not shown
```
`--json`: `{"schema":1,"tasks":[task…],"hiddenCount":0,"truncated":true,"total":3}`
Errors: 1 (`--within cannot be 0d: …`, `There is no option --bogus. …`), 2 board, 5.

### `focus show <id>`
One task, every field.
```
$ focus show 7f3k
Pay the invoice
id           7f3k9x2m4q
board        Errands
quadrant     Important (#important)
state        open
due          2026-12-20
duration     45m
added        2026-12-22
completed    none
hash         f2d5e16a3339f1ce920613847a516e42fc8bc095f44332902f09f4f7fe4a25e6
subtasks
  1  [ ]  Find it
links
  https://example.org/i
notes
  Ref 12
```
`--json`: `{"schema":1,"task":{…}}`
Errors: 2 `notFound`, `ambiguousId` (`The id qqqq matches qqqqaaaaaa, qqqqbbbbbb. Give more characters.`); 5.

### `focus completed`
Tasks done within the restore window.
```
$ focus completed
7f3k9x2m4q  [x]  Pay the rent invoice  Errands  Unsorted  due 2026-12-22  45m  done 2026-12-22 09:00
```
`--json`: `{"schema":1,"tasks":[task…],"hiddenCount":0}` with `completedAt` like `2026-12-22T09:00:00+01:00`.
Errors: 1 (`--within does not apply to focus completed; …`), 5.

## Task writes

All can also give 5 `busy`, `timedOut`, `writeFailed`, `commandMissing`, `newerVersion`, `unreadable`.

### `focus add <title> [--id --board --quadrant --due --duration --description - --note --link --subtask]`
```
$ focus add "Pay the invoice" --id 7f3k9x2m4q --board Errands --quadrant important --due 2026-12-20 --duration 45
Added 7f3k9x2m4q to Errands: Pay the invoice
```
`--json`: `{"schema":1,"task":{…},"gate":"unchanged","notices":[],"effects":[]}`. If the KB changed the text, `gate` is `changed` with a `gateChanged` notice.
Errors: 1 (`<title> is missing. …`, bad id); 2 `boardNotFound`; 4 `invalid` (`field` title, quadrant, notes, links, subtasks, duration), `noShownBoard`; 6 `quarantined`.

### `focus edit <id> [field options] [--expect H]`
```
$ focus edit 7f3k --title "Pay the rent invoice" --tick-subtask 1
Changed 7f3k9x2m4q: Pay the rent invoice
```
`--json`: task write answer.
Errors: 1 (`Give at least one change. …`, `--due and --clear-due cannot be given together. …`); 2; 3 `conflict`:
```json
{"schema":1,"error":{"class":"conflict","message":"7f3k9x2m4q was changed by cli:cli since you read it; …","taskId":"7f3k9x2m4q","hash":"09b2…","writer":"cli:cli"}}
```
4 `invalid` (field limits, `subtasks`); 6.

### `focus move <id> (--quadrant K|none | --board B) [--expect H]`
```
$ focus move 7f3k --quadrant urgent
Moved 7f3k9x2m4q to Urgent.
```
`--json`: task write answer. Errors: 1; 2; 3; 4 `quadrant`.

### `focus state <id> <open|in-progress|done> [--expect H]`
```
$ focus state 7f3k in-progress
7f3k9x2m4q is now in_progress.
```
`done` acts as `focus done`; `open` on a done task restores it.
`--json`: task write answer. Errors: 1 (`state cannot be later: use open, in-progress or done. …`); 2; 3; 4 `restoreWindowPassed`, `boardGone`.

### `focus done <id> [--expect H]`
```
$ focus done 7f3k
Done: 7f3k9x2m4q Pay the rent invoice
$ focus done 7f3k
7f3k9x2m4q was already done at 2026-12-22 09:00; nothing changed.
```
`--json`: task write answer; `effects` may hold `timerStopped`. A failed stop is the notice `stintRequestFailed`, still exit 0.
Errors: 2; 3.

### `focus restore <id> [--expect H]`
```
$ focus restore 7f3k
Restored 7f3k9x2m4q to Errands: Pay the rent invoice
```
`--json`: task write answer. A repeat prints `… is already open on Errands; nothing changed.`
Errors: 2; 3; 4 `restoreWindowPassed`, `boardGone`.

### `focus due <id> (<date> | --clear-due) [--expect H]`
```
$ focus due 7f3k 2027-01-05
7f3k9x2m4q is now due 2027-01-05.
```
`--json`: task write answer. Errors: 1 (`date cannot be 2026-13-01: use YYYY-MM-DD, today or tomorrow. …`); 2; 3.

## Day plan and timer

### `focus day [--date D]`
```
$ focus day
Tuesday 2026-12-22
09:00-09:30  task   8a3k9x2m4q  [ ]  Plant bulbs  Garden
09:30-10:00  event  Dentist
```
`--json`: `{"schema":1,"date":"2026-12-22","calendar":"shown","events":[{"title":"Dentist","start":"09:30","end":"10:00","allDay":false,"overlaps":false}],"entries":[entry…]}`. `calendar` is `shown`, `off` or `notAllowed`.
Errors: 1 (`--within` is refused); 5.

### `focus plan <id> [--at HH:MM] [--date D] [--length M]`
```
$ focus plan 7f3k --at 10:00
Planned 7f3k9x2m4q on 2026-12-22 from 10:00 to 10:45.
```
`--json`: `{"schema":1,"entry":{…},"notices":[],"effects":[]}`
Errors: 1 (`--at cannot be 25:00: …`); 2; 4 `length` (`The length must be from 15 to 1,440 minutes.`); 5.
Note X1: does not clear the done mark of an entry whose task was restored.

### `focus unplan <id> [--date D]`
```
$ focus unplan 8a3k
Took 8a3k9x2m4q off 2026-12-22.
```
`--json`: `{"schema":1,"entry":{…},"notices":[],"effects":[{"kind":"entryRemoved","taskId":"bbbbbbbbbb","date":"2026-12-22"}]}`. Not planned: notice `notOnDay`, exit 0.
Errors: 2; 5.

### `focus start <id>`
```
$ focus start 8a3k
Started focus on 8a3k9x2m4q until 09:25, break until 09:30.
```
Later slot: `Armed … Quadrant asks Stint at 10:00 while the app runs.` (there is no app). Already running: `The timer of … already runs; nothing changed.`
`--json`: `{"schema":1,"entry":{…,"arm":"running"},"notices":[],"effects":[]}`
Errors: 2; 4 `notPlanned` (not on today's plan, or slot over); 5; 7 `stintRefused`, `stintFailed`, `stintNoAnswer`, `commandMissing`.

When Stint refuses because a timer runs, stdout still carries the entry (`"arm":"waiting"`) and stderr carries:
```json
{"schema":1,"error":{"class":"stintRefused","message":"Stint refused: a timer is already running","taskId":"9b3k9x2m4q"}}
```

### `focus stop`
```
$ focus stop
Asked Stint to stop the timer.
Disarmed the slot of 8a3k9x2m4q on 2026-12-22.
```
`--json`: `{"schema":1,"notices":[],"effects":[{"kind":"timerStopped",…},{"kind":"entryDisarmed",…}]}`. Nothing running: notice `noTimer`, exit 0.
Errors: 7 (`Stint failed (exit1) to stop the timer.`).

### `focus disarm <id>`
```
$ focus disarm 7f3k
Disarmed 7f3k9x2m4q.
```
`--json`: `{"schema":1,"entry":{…,"arm":"unarmed"},"notices":[],"effects":[…]}`. Not armed: notice `notArmed`, exit 0.
Errors: 2; 5; 7 (the stop failed; the entry is disarmed anyway).

## Status, backend, log, version

### `focus status`
Works without a backend.
```
$ focus status
Timer: focus, 25m left, ends 09:25 (Plant bulbs, 8a3k9x2m4q)
Backend: kb /Users/me/kb
App: not running
Last events:
  09:00  stintRequest  cli:cli
  …
Failed event log appends: 0
Versions: app unknown, focus 1.0.0
```
`--json`:
```json
{"schema":1,"timer":{"state":"running","phase":"focus","ends":"2026-12-22T09:25:00+01:00","remaining":1500,
 "ref":"8a3k9x2m4q","from":"quadrant","taskId":"8a3k9x2m4q","title":"Plant bulbs","lastError":null},
 "backend":"kb","folder":"/Users/me/kb","watching":"appNotRunning","events":[…],
 "failedLogAppends":0,"versions":{"app":null,"cli":"1.0.0"}}
```
Errors: none for Stint problems (they show in the timer line). Note X2: with Stint missing but an old status file present, it says `Timer: none running`.

### `focus backend`
```
$ focus backend
kb /Users/me/kb
```
`--json`: `{"schema":1,"backend":"kb","folder":"/Users/me/kb"}`. Works without a backend.

### `focus backend set (kb|folder) <path> [--write-command P]`
```
$ focus backend set kb /Users/me/kb --write-command /Users/me/bin/kb-write
The backend is now kb /Users/me/kb.
```
`--json`: `{"schema":1,"backend":…,"folder":…,"effects":[],"notices":[]}`
Errors: 1 (`kind cannot be cloud: use kb or folder. …`; `--write-command` with `folder`); 2 `notFound` (`There is no folder {folder}. Nothing was changed.`); 4 `invalid`, field `boards.json`; 5 `commandMissing` (not trusted), `busy`, `newerVersion`, `writeFailed`.

### `focus log [--limit N]`
```
$ focus log --limit 1
2026-12-22 09:00:00  write  cli:cli  7f3k9x2m4q  Errands
```
`--json`: `{"schema":1,"events":[{"t":"2026-12-22T09:00:00+01:00","event":"write","source":"cli:cli","taskId":"7f3k9x2m4q","boardId":"Errands","hash":"0ec5…","error":null}]}`
Errors: 1.

### `focus --version`, `--help`
`focus --version` prints `focus 1.0.0` (also with `--json`). `focus`, `--help` and `<command> --help` print help, exit 0. `focus help <command>` prints only the top help (X3).
