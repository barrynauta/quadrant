# Operator guide

## Build, start and stop

Needs macOS 27 and Swift 6 (Xcode 27). From `work/`:

| Step | Command |
|---|---|
| Build and place the CLI | `./stack.sh up` (makes `build/focus`, `build/kb-write-standin`, `build/stint-standin`) |
| Stop | `./stack.sh down`. Nothing runs in the background, so it does nothing. |
| Smoke test | `./smoke.sh` (uses its own folders under `checks/smoke`) |
| Own tests | `swift test` |

`focus` is a one-shot program. The stand-ins are for tests only. Do not use them for real data.

## First setup

1. `focus backend set kb <folder> --write-command <path>`. This creates the state folder and `settings.json`.
2. If Stint is not at `~/.local/bin/stint`, set `stintCommand` in `settings.json`. No command sets it.

Both command paths must be absolute, a regular file owned by you, not writable by group or others, in folders others cannot write to (a sticky folder such as `/tmp` is accepted).

## Where data lives

| Data | Place |
|---|---|
| State folder | `~/Library/Application Support/Quadrant/` (or `QUADRANT_STATE_DIR`), mode 0700 |
| `settings.json`, `day.json`, `state.lock` | State folder, files 0600 |
| Event log | `log/events.jsonl` and `log/events.1.jsonl` |
| Tasks | Backend folder: `boards.json`, one `.md` file per board, `<stem>-done.md` for completed tasks |
| Board locks | `$TMPDIR/quadrant-locks/` |
| Stint status (read only) | `~/Library/Application Support/Stint/status.json` |

`boards.json` example: `{"boards": [{"id": "Errands", "title": "Errands"}]}`. The board file is `Errands.md`. A board may name another `file`.

## Settings (`settings.json`)

A number outside its range counts as the default. Unknown keys in this file are kept. Some keys also accept other spellings (see `Settings.swift`).

| Key | Default | Range | Meaning |
|---|---|---|---|
| `schema` | 1 | | Above 1: the file is read only |
| `backend` | none | `kb`, `folder` | Storage in use |
| `folder` | none | path | Backend folder |
| `kbWriteCommand` | none | path | Program that writes KB boards |
| `stintCommand` | `~/.local/bin/stint` | path | The Stint program |
| `hiddenBoards` | none | per backend list | Hidden board ids |
| `quadrants` | `#urgent` Urgent, `#important` Important, `#followup` Follow-up, `#low` Low; first two on home | 1 to 6, label 1 to 30, at least one `onHome` | List of `{key,label,onHome}`. An invalid list gives the defaults |
| `restoreWindowHours` | 24 | 1 to 168 | How long a done task can be restored |
| `defaultBlockMinutes` | 30 | 5 to 480 | Slot length for a task without a duration |
| `shortTaskThresholdMinutes` | 20 | 5 to 120 | Below this, short task rules apply to the focus and break split |
| `breakLengthMinutes` | 5 | 1 to 30 | Break length. If not below the threshold, 5 |
| `minimumDayItemMinutes` | 15 | 15 to 60 | Smallest `--length` |
| `kbWriteTimeoutSeconds` | 10 | 1 to 60 | Limit for one write command call |
| `focusCallTimeoutSeconds` | 15 | 1 to 60 | For the app, which is not built |
| `boardLockWaitSeconds` | 2 | 0.5 to 10 | Wait for a board lock |
| `stateLockWaitSeconds` | 2 | 0.5 to 10 | Wait for the state lock |
| `pollInterval` | 60 | 15 to 3600 | For the app; shown by `status` if the app polls |
| `calendarInclusion` | true | true, false | Show calendar events in `focus day` |
| `copyAnswers` | none | file name to `copy` or `board` | Folder backend: files that look like copies |

Fixed limits, not settings: Stint answer 3 s; event log 1 MB per file.

## Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `QUADRANT_STATE_DIR` | see above | Other state folder |
| `QUADRANT_NOW` | real clock | Fixed "now" (ISO 8601 with offset) |
| `QUADRANT_CLOCK` | `fixed` when NOW is set | `running` lets the clock run from NOW |
| `TZ` | system zone | Time zone |
| `QUADRANT_STINT_STATUS` | Stint's status file | Other status file |
| `QUADRANT_CALENDAR_FIXTURE` | macOS calendar | `refused`, `notDetermined` or a JSON event file |
| `FOCUS_SOURCE` | `cli` | Writer label in the log |
| `NO_COLOR` | unset | Turns colour off |
| `STANDIN_DIR` | none | Stand-ins only: script and request logs |
| `KB_DIR` | `folder` in settings | KB stand-in only |

The test variables (`QUADRANT_*`, `TZ`) also work in the release build (deviation D1). Check your shell does not set them by accident: they change where `focus` reads and writes.

Calendar: `focus` only reads an access already granted. It never asks. How to grant it to a command line tool is not settled in this build.

## Health, metrics and logs

- There are no health or metrics endpoints. `focus` has no server.
- Health check: `focus status` (exit 0, even without a backend) and `focus boards` (board health).
- Logs: `focus log [--limit N] [--json]`. One JSON object per line with `t`, `event`, `source`, `taskId`, `boardId`, `hash`, `error` (and `version` on `started`). No task titles. Rotated at 1 MB to one older file.
- If the log cannot be written, the command still succeeds. `status` counts it: `Failed event log appends: {count}`.

## Background jobs

None. The scheduler that would start armed slots is part of the app, which is not built (deviation D9). The one deferred action: when a stop fails during `done` or removal, `focus` retries it once at a later status read. If that fails too, it gives up. Then run `focus stop` or stop the timer in Stint.

## What to do on each failure

| State | What you see (exit) | Do this |
|---|---|---|
| No backend | `No backend is set. …` (8) | `focus backend set …` |
| Backend folder gone | `The backend folder {folder} is gone.` (5) | Restore it, or set the backend again |
| `boards.json` unreadable | `The list of boards (boards.json) … cannot be read` (5) | Fix or restore `boards.json` |
| Board unreadable or missing | health `unreadable`; `… cannot be read …` (5) | Make it plain UTF-8, or restore it |
| Unreadable task line | `{board}, line {line}: this line cannot be read. It is kept as it is.` (0) | Fix the line by hand |
| Newer board or settings format | read only; `… newer version of Quadrant …` (5 on write) | Update `focus` |
| Board or state busy | `{board} is busy, try again.` / `The day plan and settings are busy, try again.` (5) | Retry |
| Write too slow | `The write took longer than 10 s and was stopped; nothing was written.` (5) | Retry. Check the write command |
| Write command not set or not trusted | (5) `commandMissing` | Fix `kbWriteCommand` and its permissions |
| Write failed (also full disk) | `The change could not be saved ({errorClass}); nothing was written.` (5) | Free space or fix the cause, then retry |
| KB gate held the text | `The KB gate held this text back; nothing was written.` (6) | Change the text |
| Conflict | (3) | Read the task again and retry |
| `day.json` does not parse | `The day plan could not be read and was reset to empty. The old file is kept as {badFile}.` | Plan again. The old file is in the state folder (at most 5 kept) |
| `settings.json` does not parse | `The settings could not be read and were reset to the defaults. …`, then exit 8 | Copy your values back from the `.bad-` file, or set the backend again **and** set `stintCommand` |
| `settings.json` not readable (permissions) | Looks like no backend (8), no warning | **Fix permissions first.** `backend set` now would replace the file and lose other settings |
| Stint missing or not trusted | (7) `commandMissing`; slot `missed` | Install Stint or fix `stintCommand` |
| Stint no answer in 3 s, or failure | (7); slot `missed` | Check Stint, then `focus start` again |
| Stint refuses, timer running | (7); slot `waiting` | Stop the other timer, then `focus start` again |
| Stop failed | `Stint failed ({errorClass}) to stop the timer.` (7) | Run `focus stop` again or stop in Stint |
| Stale Stint status | `Stint's status is stale … so no timer is counted.` (0) | Start Stint |
| Interrupted start (slot shows `starting`) | `focus day` shows `starting` | Run `focus start <id>` again, or `focus disarm <id>` |
| Interrupted `done` (task open on the board and done in the done file) | `focus list` and `focus completed` both show it (X5) | Run `focus done <id>` again. It removes the board copy |
| Interrupted move (task on two boards) | One copy is dropped, or a duplicate notice (not tested for identical copies) | Check `focus list` |
| Two different tasks with one id | notice `The id {id} was on …` | Check both. With a real KB write command the new id may not be stored (US-38 AC7) |
| iCloud not downloaded or conflict copy (folder backend) | `notDownloaded` (5) or a notice | Open in Finder. Not tested in this run |

## Backup and restore

`focus` makes no backups.

- **KB:** the KB's git history and Time Machine. Target: at most 1 hour of loss, back in one working day. To restore, take the board and its done file from git or Time Machine, then check with `focus list` and `focus completed`.
- **Folder backend:** Time Machine.
- **State folder:** Time Machine only. Losing the day plan is accepted.
- A git restore of a KB fixture passed (US-35 AC8). Time Machine restore was not tested.

## Upgrade

1. Back up the state folder and the KB.
2. Get the new source and run `./stack.sh up`. It replaces the binaries.
3. Run `./smoke.sh`, then `focus --version` and `focus boards`.

Files with a higher `schema` or board format than the build knows are read only. There is no migration step. Do not run an older build on newer files.

## Known limits

From the run report. Items marked "read" were found by reading the code and not reproduced.

| Limit | Effect |
|---|---|
| Outside edit or done history can be lost in the folder backend and between the two writes of `done` or `move` (read) | Data loss. Do not edit boards while commands run |
| Unreadable `settings.json`, `day.json` or done file (folder backend) can be replaced | Data loss. Settings case reproduced |
| Unknown fields and invalid entries can be dropped on write (read) | Keep backups. An unknown token on a task line was kept in our check |
| Board writes set file mode 0644 (reproduced) | Other local users may read the board |
| Outside text reaches the terminal unfiltered (reproduced) | Be careful with boards from others |
| Paths in `boards.json` may leave the backend folder (read) | Use only a trusted `boards.json` |
| `done`, `move`, `hide` can write the board and then fail on `day.json` (read) | Check the task and the day plan after such an error |
| Huge number in `boards.json` can crash `focus`; a child that never reads can hang it (read) | |
| No way to give a stored duplicate a new id (US-38 AC7, failing) | |
| US-44 AC11 (app failed-save notice) not run | Needs the app |
| Armed and waiting slots never fire | No app |
| Security check not met: scanner findings in the build cache; scanners say little about Swift | |
