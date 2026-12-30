# Changes to the accepted parts of run 1c

Run 2 adds the macOS app on top of run 1c. The `focus` commands, options, output and exit codes are
the same. Every change to a file of run 1c is listed here with the story that needs it. New files are
not listed (docs/ARCHITECTURE.md has them).

## Core (`Sources/QuadrantCore`)

| File | Change | Needed by | Old behaviour kept |
|---|---|---|---|
| `ArmEngine.swift` | `start(entryId:onlyIf:)` and `transition(_:onlyIf:_:)`: the change is made only when the entry still has the expected arm state, else `EntryChanged`. | US-31 AC13 (disarm at the moment the scheduler starts) | Calls without `onlyIf` work as before. |
| `ArmEngine.swift` | A task planned on two days: its timer stops only for the entry it belongs to, and at most once per command. | US-32 AC1, AC4 | One entry per task behaves as before; run 1c had no case for two. |
| `ArmEngine.swift` | A start that fails while a running slot is replanned gives a `stintRequestFailed` notice. | US-31 AC2 | Same exit code; the notice was missing. |
| `BoardFormat.swift` | A description line is escaped only when it would read as a subtask, a link or a note (or as the escaped form of one). Before, a line that began with a backslash got one more backslash at every rewrite. | US-09 AC9 (the item view edits descriptions), FOC-R94 | Subtask look-alikes are written as before. A line such as `\\server\share` now reads back as typed. |
| `BoardEngine.swift` | Restore gives a conflict when a done task that still stands on the board has another hash than `--expect`. | US-08 AC8 | Without `--expect` nothing changes. |
| `ArmEngine.swift` | `lastAnswer` and the `beforeRequest` hook; `Removal` is `Sendable`. | US-51 (the notice names the reason), US-31 AC13 test | Additive. |
| `Timer.swift` | Public initialiser of `StartRequest`; `StartRequest.pomodoro`. | US-03 AC1 | Additive. |
| `DayRules.swift` | `DayEvent.calendar`, the name of the calendar. | US-12 AC1 | Optional, nil in the CLI output path; the JSON of `focus day` is unchanged. |
| `Workspace.swift` | The source is `app` when the app's own call says so (`QUADRANT_APP_CALL=1` with `--source app`). | US-08 AC12, I13 | `--source app` typed in a terminal still becomes `cli:app`. |
| `Clock.swift` | `QUADRANT_NOW_FILE`: a clock the test moves while the app runs (`FileClock`). | E1, E3, NAT-09 | Without the variable nothing changes. |
| `Store.swift` | `BoardCatalog.copyFiles`: files that look like copies, with the answer given. | US-49 AC12 to AC15 | Additive; `list` is unchanged. |
| `Views.swift` | `MatrixView.homeList`: the home tasks of all boards and how many the horizon hides. | US-01 AC2, US-28 | Additive; `focus home` still uses its own path. |

## CLI layer (`Sources/FocusCLIKit`)

| File | Change | Needed by | Old behaviour kept |
|---|---|---|---|
| `Runner.swift` | Planning a task, hiding a board, switching the backend, pruning old day items and following a title change moved to `DayPlanner` in the core. | NAT-04: the app needs the same rules (US-13, US-14, US-25, US-34) | Same output and exit codes: the 99 tests of run 1c pass unchanged. |
| `Commands.swift`, `Runner.swift` | Three hidden options of `edit`: `--set-notes`, `--set-links`, `--set-subtasks` (a JSON list). They are not in the help. | US-09 AC9 to AC25: the item view changes, removes and reorders lines, which the visible options cannot | The help text and all visible options are the same. |

## System layer (`Sources/QuadrantSystem`)

| File | Change | Needed by | Old behaviour kept |
|---|---|---|---|
| `Adapters.swift`, `Runner.swift` | `focus day` and `focus plan` read only the calendars chosen in the settings (`calendars`, `calendarNames`). | US-12 AC1, AC2 | Without a choice every calendar is read, as in run 1c. |
| `Adapters.swift` | A status file that exists but may not be read is reported as unreadable, not as "no timer". | US-18 AC8, FD16 | A missing file is still "no timer". |
| `Adapters.swift` | The times of a Pomodoro keep their seconds. | US-03 AC1 | Slot times were always whole minutes; unchanged. |
| `Adapters.swift` | `CalendarReader.systemEvents` split out, events carry their calendar. | US-12 AC1, AC6 | `focus day` output unchanged. |

## Build files and tools

| File | Change | Needed by |
|---|---|---|
| `Package.swift` | Targets `Quadrant`, `QuadrantAppKit`, `QuadrantAppTests`. | The app |
| `stack.sh` | Also builds, assembles, signs and places `build/Quadrant.app`; `down` stops it. `build/focus` is signed too, with the calendar entitlement. | Finish line 1 |
| `smoke.sh` | The app part is new. The CLI steps are the same. | Finish line 2 |
| `tools/gen_texts.py` | Third argument `cli` or `app`: which text table to write. | The app's texts from texts.json |
| `tools/mutation.sh`, `tools/mutation_watch.sh` | New: the mutation score. | FOC-R80 |
| `tools/coverage.sh` | Counts the app tests too. | Finish line 3 |

## Fix round after the black box suite

| File | Change | Needed by | Old behaviour kept |
|---|---|---|---|
| `Workspace.swift`, `Store.swift`, `BoardEngine.swift`, `Runner.swift` | A task open on its board and in its done file: reads show the done copy with a notice of kind `duplicateId`; the next write to the board or a repeated `done` removes the open copy; an open copy edited since it was read is a conflict. | FD13, FD18, AD-06 | A restore that stopped halfway still shows the open copy. Without a double state the output is the same. |
| `DayPlanner.swift`, `Runner.swift` | `focus plan` on a day with a done entry of the task changes nothing: exit 0 and a notice of kind `doneEntryKept`. | FD9 | Every other plan is the same. |
| `ArmEngine.swift`, `AppScheduler.swift` | The Stint events carry `taskId` and `boardId`. | US-31 AC5, AC10, I13 | Same events, same order. |

## Second fix round (decisions E6 to E10, E13, FD23)

| File | Change | Needed by | Old behaviour kept |
|---|---|---|---|
| `Clock.swift` | `JumpClock` and `ClockFactory.app`: the clock of the app follows `QUADRANT_CLOCK_FILE`. | E6 | `focus` does not read the variable; the app hands it the present time and zone. |
| `Adapters.swift` (`CalendarReader`) | The calendar fixture of E9: ids with names, ISO times, events cut at the day. Also seen by `focus day`. | E9, US-12 | The older fixture forms work as before; the real calendar is not touched. |
