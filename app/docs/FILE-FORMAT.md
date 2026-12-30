# File formats

## Board files (I3, version 1)

The grammar is ARCHITECTURE 5.3 of the specification; this build follows it. In short:

```
## This week
- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->
  Compare the two offers first.
  - [x] Get the train prices
  link: https://example.org/offer
  note: Ask before the 23rd.
- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->
```

- One task block: the task line and its child lines (indented 2 spaces): description lines,
  subtasks `- [ ]`/`- [x]`, `link: `, `note: `.
- Tokens are read from the right end of the task line: id mark, done time, added, duration, due,
  quadrant key (`#key`). Unknown tokens such as `(zone north)` stay where they are.
- Version 0 (the KB's earlier form, dates like `(done 2026-12-21)`) is read; writes keep a line's
  form unless the line changes.
- An optional first line `<!-- quadrant-board-format: N -->` with N above 1 makes the board read
  only (notice `newerVersion`, writes exit 5).
- The hash of a task is the sha256 of its block lines, each followed by LF.
- `<stem>-done.md` next to a board holds its completed tasks, under the same headings.

## State folder (I4)

`QUADRANT_STATE_DIR`, else `~/Library/Application Support/Quadrant`; folder mode 0700, files 0600.
`state.lock` (flock) guards every change of `settings.json` and `day.json`. A file that does not
parse is renamed to `<name>.bad-<yyyyMMddTHHmmss>.json` (at most 5 kept) and the notice `stateReset`
is printed. A `schema` above 1 is read only; a change exits 5 `newerVersion`.

### settings.json

The specification names the settings but not their JSON keys; these are the keys this build uses
(the readers also accept the aliases in `Settings.swift`).

```json
{
  "schema": 1,
  "backend": "kb",
  "folder": "/Users/me/kb",
  "kbWriteCommand": "/Users/me/bin/kb-write",
  "stintCommand": "/Users/me/.local/bin/stint",
  "hiddenBoards": {"kb": ["Books"], "folder": []},
  "quadrants": [{"key": "#urgent", "label": "Urgent", "onHome": true}],
  "restoreWindowHours": 24,
  "defaultBlockMinutes": 30,
  "shortTaskThresholdMinutes": 20,
  "breakLengthMinutes": 5,
  "minimumDayItemMinutes": 15,
  "kbWriteTimeoutSeconds": 10,
  "boardLockWaitSeconds": 2,
  "stateLockWaitSeconds": 2,
  "pollInterval": 60,
  "calendarInclusion": true,
  "copyAnswers": {"Errands 2.md": "copy"}
}
```

The app adds these keys. A missing or wrong value counts as the default.

| Key | Value | Default |
|---|---|---|
| `theme` | `system`, `light`, `dark` | `system` |
| `horizon` | `week`, `month`, `3months`, `all`, or 7, 30, 90 | `month` |
| `matrixColumns` | 1 to 3 | 2 |
| `snapMinutes` | 5, 10, 15, 30 | 15 |
| `pomodoroFocusMinutes`, `pomodoroBreakMinutes` | minutes | 25 and 5 |
| `calendars`, `calendarNames` | list of calendar ids; their names by id | no choice: all calendars; the app stores the default calendar when it is turned on |
| `photoSource`, `photoAlbum` | `photos`, `wikimedia`, `nasa` or `off`; the album id | `photos`, none |
| `weatherPlace` | `{"name", "latitude", "longitude"}` | Brussels |
| `captureHotkey` | `{"keyCode", "modifiers", "key"}` | Control Option Command Space |
| `captureBoard`, `captureQuadrant` | board id, quadrant key | the first board, none; when that board is not shown, the first shown board and no quadrant, and the capture box says so |
| `folderWaitSeconds` | wait for a folder that is gone | 60 |
| `handoffTimeLimitSeconds`, `handoffSettleSeconds`, `handoffTextLimit` | time limit, pause before the paste, longest text | 15, 2, 8000 |
| `waitingFile` | path of the waiting-on-me list, see below | none: no card |
| `handoffFolder` | path of the folder where Claude Code starts | the folder of the boards |
| `windowFrame` | `{"x", "y", "width", "height"}` | none |
| `firstRunOpen` | `true` while the first run is not finished | absent |

### The waiting-on-me list (`waitingFile`)

A JSON file that another program writes and Quadrant only reads: the card "Waiting on me" on Home. Quadrant reads it
when the popover or the window opens and every minute while it is open. Write it to a temporary file first and rename it.

```json
{
  "schema": 1,
  "sources": [{"name": "GitHub", "checkedAt": "2026-12-25T14:10:00+01:00"}],
  "items": [{"id": "github/me/app/7", "title": "Merge or close: Fix the bell", "source": "GitHub",
             "since": "2026-12-23T10:37:37Z", "target": "https://github.com/me/app/pull/7"}]
}
```

- `items`: `title` and `source` are needed. The longest waiting comes first; five are shown, the rest behind a link.
- `target`: an `https` address opens in the browser; an absolute path is shown in Finder and never opened. Anything else is ignored.
- `sources`: `checkedAt` is the last time the check worked. After an hour the card says that the source was not checked.
- At most 256 KB and 100 items; a title is cut at 200 characters. A file that breaks these rules shows as "cannot be read".

What the user ticks off with Done is kept in `waiting-done.json` in the state folder, never in the list itself:
`{"schema": 1, "done": {"<id>": "<time>"}}`. Such an item stays hidden for a day. It shows again when it is still listed
after that, or when its `since` is later than the time it was ticked off. So keep the `id` of an item the same.

### day.json

```json
{
  "schema": 1,
  "entries": [
    {"entryId": "e1", "kind": "task", "taskId": "m4n5p6q7r8", "boardId": "Errands", "title": "Pay the invoice",
     "date": "2026-12-21", "startMinute": 630, "lengthMinutes": 30, "arm": "armed", "done": false,
     "armedAt": "2026-12-21T09:00:00+01:00",
     "timer": {"from": "quadrant", "requestedAt": null, "ref": "m4n5p6q7r8", "started": null}}
  ],
  "moveJournal": [{"taskId": "m4n5p6q7r8", "fromBoard": "Errands", "toBoard": "Books", "op": "move", "at": "2026-12-21T10:00:00+01:00"}],
  "firstSeen": {"q9w8e7r6t5": "2026-12-21T10:00:00+01:00"},
  "failedLogAppends": 0
}
```

An entry can also hold `bell` (`true`: a sound at its start and end) and, for a quick item, `notes` (text). Both are
left out when not set.

`arm` is one of `unarmed`, `armed`, `requested`, `waiting`, `running`, `missed`, `ended`. The
reader also accepts `start`/`end` as `HH:MM`. `pendingStop` (a failed stop to retry once) may
appear at the top level. The app keeps missed slots in `notices` until they are dismissed:
`{"kind": "missedSlot", "entryId", "title", "date", "startMinute", "endMinute"}`, at most 50.

## Event log (I13)

`log/events.jsonl`, one JSON object per line: `t`, `event`, `source`, `taskId`, `boardId`, `hash`,
`error`, and `version` on `started` events only. Rotated to `events.1.jsonl` at 1 MB. No titles or
other task text. Events written by `focus`: `write`, `conflict`, `writeFailed`, `quarantined`,
`gateChanged`, `idsAssigned`, `notDownloaded`, `conflictCopy`, `stateReset`, `planned`,
`unplanned`, `disarmed`, `boardHidden`, `boardShown`, `backendSwitched`, `commandPathSet`,
`permissionRefused`, `stintRequest`, `stintRequestFailed`, `boardAdded`, `boardDeleted`. Written by the app too:
`started`, `quit`, `slotMissed`, `commandUntrusted`, `watcherFellBackToPolling`.

## Stand-in scripts (E2)

Both stand-ins read their script from `STANDIN_DIR` and log requests there.

`stint-script.json` (all keys optional; default contract 2, every request accepted):

```json
{"contract": 2,
 "start":  {"answer": "accept|refuse|refuseActive|fail|hang", "message": "a timer is already running", "exit": 3, "delaySeconds": 0},
 "retime": {"answer": "accept"},
 "stop":   {"answer": "fail", "exit": 1, "message": "status file locked"}}
```

A start while the status shows a running timer is refused with exit 2. Accepted start, retime and
stop rewrite the status file (`QUADRANT_STINT_STATUS`, else `STANDIN_DIR/status.json`).
`stint --version` prints `stint 1.0.0 (contract N)`. Requests go to `stint-requests.jsonl`.

`kb-script.json` (all keys optional):

```json
{"quarantineWords": ["abc"], "replace": {"teh": "the"}, "fail": "busy", "delaySeconds": 0}
```

The KB folder is `KB_DIR`, else the `folder` of `settings.json` in `QUADRANT_STATE_DIR`, else the
current folder. Requests go to `kb-requests.jsonl` without their `fields` (no task text).

## Calendar fixture

`QUADRANT_CALENDAR_FIXTURE` is `refused`, `notDetermined` or a JSON file:
`[{"title": "Dentist", "start": "09:00", "end": "09:30", "date": "2026-12-21"}]` (`allDay: true`
for all-day events; `start`/`end` may be ISO date-times; without `date` the event is on every day).
The object form (E9), for the app and `focus day`:
`{"calendars": [{"id", "name", "colour"}], "events": [{"calendar", "title", "start", "end", "allDay"}]}`,
with ISO 8601 times. `calendar` of an event is the id; the name is shown. An event over midnight is cut
at the day. The calendars chosen are ids (or names) in `settings.json`. A rewrite of the file is a
change of the calendar. `"calendars"` may also be a list of names, and `"default"` names the default one.

## Adding and deleting a board

Settings, Boards, or `focus boards add <title>` and `focus boards delete <board>`. A board can be deleted when it
has no open tasks; finished ones do not count. Nothing is erased.

- **Folder:** a new board is an empty `<title>.md`. A deleted one moves, with its done file, to
  `_archive/<title>-<date>/` in the same folder.
- **Knowledge base:** the KB write command gets one of these requests, next to those for tasks:

```json
{"version": 1, "op": "addBoard", "board": "Music", "fields": {"title": "Music"}, "source": "app"}
{"version": 1, "op": "deleteBoard", "board": "music", "fields": {}, "source": "app"}
```

It changes `boards.json` and its files itself and answers `{"board": {"id": "music", "title": "Music"}}`. Exit 4
with `{"field": "title", "reason": "taken"}` refuses a title, `{"field": "openTasks", "open": 3}` a board with open
tasks, and `{"field": "board"}` a board it needs. A command that does not know the request answers
`{"field": "op"}`.
