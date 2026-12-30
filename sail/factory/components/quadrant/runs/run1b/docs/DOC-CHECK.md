# Documentation check (run 1b)

AI draft for the document owner. Checked on 22 Dec 2026 against `work/build/focus` (focus 1.0.0).

## 1. Operations

There is no OpenAPI in this run. The list is `input/INTERFACES.md` (it lists no operations: its header only, no OpenAPI files) and the commands of `work/docs/CLI.md`.

| Operation | Covered in |
|---|---|
| `boards` | API "Boards"; user 2 |
| `boards show`, `boards hide` | API "Boards"; user 2 |
| `matrix`, `home`, `list`, `show`, `completed` | API "Views"; user 3 and 7 |
| `add` | API "Task writes"; user 4 |
| `edit` | API "Task writes"; user 5 |
| `move`, `state`, `due` | API "Task writes"; user 6 |
| `done`, `restore` | API "Task writes"; user 7 |
| `day`, `plan`, `unplan` | API "Day plan and timer"; user 8 |
| `start`, `stop`, `disarm` | API "Day plan and timer"; user 9 |
| `status`, `log` | API "Status…"; user 10; operator "Health, metrics and logs" |
| `backend`, `backend set` | API "Status…"; user 1; operator "First setup" |
| `--version`, `--help`, `help <command>` | API last section; user 10 |

Covered: all 25 command forms of CLI.md (and `--version`, `--help`). Not covered: none.

## 2. Screens of the UX step

The macOS app and widget are out of scope of run 1 (build.yaml). No screen exists, so none is documented. The CLI has no screens; its texts are in the user and API guides.

| Screen (`ux/macos/wireframes`) | Covered |
|---|---|
| 01 menubar states, 02 home, 03 home empty, 04 notices and loading | Not covered: not built |
| 05 matrix, 06 matrix board states, 07 item view, 08 day, 09 done | Not covered: not built |
| 10 first run, 11 storage states, 12 window matrix, 13 settings | Not covered: not built |
| 14 capture box, 15 alerts, 16 day item editor, 17 widgets, 18 notifications | Not covered: not built |

## 3. Settings the build reads

All in operator-guide.md.

| Setting | Section |
|---|---|
| `schema`, `backend`, `folder`, `hiddenBoards`, `quadrants`, `stintCommand`, `kbWriteCommand`, `restoreWindowHours`, `defaultBlockMinutes`, `shortTaskThresholdMinutes`, `breakLengthMinutes`, `minimumDayItemMinutes`, `kbWriteTimeoutSeconds`, `focusCallTimeoutSeconds`, `boardLockWaitSeconds`, `stateLockWaitSeconds`, `pollInterval`, `calendarInclusion`, `copyAnswers` | Settings |
| `QUADRANT_STATE_DIR`, `QUADRANT_NOW`, `QUADRANT_CLOCK`, `TZ`, `QUADRANT_STINT_STATUS`, `QUADRANT_CALENDAR_FIXTURE`, `FOCUS_SOURCE`, `NO_COLOR`, `STANDIN_DIR`, `KB_DIR` | Environment variables |
| Alternative key spellings | Not listed one by one: see `Settings.swift` |
| Stand-in script files (`stint-script.json`, `kb-script.json`) | Not covered: test only, see `work/docs/FILE-FORMAT.md` |

## 4. Known failures and limits of the report

| Item | Covered in |
|---|---|
| US-38 AC7: no new id for a stored duplicate | operator "Known limits" and failures; user "Known limits" |
| US-44 AC11 not run (app) | operator "Known limits" |
| Folder backend selectable, out of scope (D2), data loss paths | user "Known limits"; operator |
| Outside edit lost between two writes | operator "Known limits" |
| Unreadable `settings.json` or `day.json` replaced | operator failures and limits |
| Unknown fields dropped (NAT-16) | operator "Known limits" |
| Raw terminal text, unchecked `boards.json` paths (NAT-18) | operator "Known limits"; user |
| Board mode 0644 | operator "Known limits" |
| Board written then `day.json` fails | operator "Known limits" |
| Huge number crash, hang on silent child | operator "Known limits" |
| Domain logic in the CLI (NAT-04) | Not covered: internal design, no effect for readers |
| Stale figures in build documents | Not covered: build documents, not these guides (`work/docs/README.md` says 75 tests; report says 89) |
| Test variables live in release (D1) | operator "Environment variables" |
| US-54 story text differs from the contract text | Not covered: story to correct |
| Security check not met | operator "Known limits" |
| Unconfirmed: throughput, restore by Time Machine, app timings, idle cost, mutation score, lint | Restore in operator "Backup"; the rest not covered (quality figures, see the report) |

## 5. Claims checked against the running build

Method: a fresh `mktemp -d` sandbox with its own state folder, KB, stand-ins, status file, calendar fixture and fixed clock. `stintCommand` pointed to the stand-in or to a missing or untrusted test path. The real Stint and KB were not used.

| Guide | Claim | Result |
|---|---|---|
| README, API | No backend: task commands exit 8; `backend` and `log` work | Confirmed |
| User | Texts for add, repeat add, edit, move, state, due, done, restore, hide, plan, start, stop, disarm, unplan | Confirmed |
| User | Restore window of 24 h; board gone on restore | Confirmed |
| User | 30 minute slot gives focus and break; 15 minute slot gives no break | Confirmed |
| User | Hide removes entries with the notice | Confirmed |
| API | JSON and exit codes for usage, notFound, ambiguousId, ambiguousBoard, conflict, invalid, noShownBoard, notPlanned, busy, quarantined, stintRefused | Confirmed (1 to 7 and 8) |
| API | `<command> --help` exits 0 for 25 command forms | Confirmed |
| Operator | Stint missing, untrusted, no answer (3 s), failure, refusal | Confirmed with the stand-in |
| Operator | Failed stop on `done`: notice, one retry, then dropped | Confirmed |
| Operator | Start left in `requested`: shows `starting`; `start` again resolves it | Confirmed (state written by hand) |
| Operator | Write timeout 10 s, busy state lock, stale Stint status, log append failure | Confirmed |
| Operator | Bad `day.json` and `settings.json` set aside; newer settings read only | Confirmed |
| Operator | Unreadable `settings.json` looks like no backend; `backend set` replaces it and drops other keys | Confirmed |
| Operator | Unknown key in settings kept; `quadrants` and `defaultBlockMinutes` take effect | Confirmed |
| Operator | Unreadable, missing, newer board; unreadable line; bad `boards.json`; folder gone | Confirmed |
| Operator | Board file mode 0644; terminal codes printed | Confirmed (known limits) |

Not checked: `stack.sh`, `smoke.sh`, `swift test` (they write under `work/`), backup and restore, upgrade, real calendar access, iCloud states, `--description -` from a terminal, log rotation, the folder backend beyond switching to it, crash, hang and path limits.

## 6. Differences between build and specifications

### New (not named in the report): findings for the next round of step 30

| Id | Difference | Touches |
|---|---|---|
| X1 | Restore a task that was completed on today's plan: its day entry stays done. `focus plan` answers `Planned …`, but `focus day` still shows `[x]` and `focus start` answers "not on today's day plan. Plan it first". The advice loops. Workaround: `unplan`, then `plan`. The specs do not say what restore or plan do to a done entry: a decision is needed. | US-42 AC4, US-50 (one entry per task per date, S7), US-29, FOC-R40 |
| X2 | With no program at the Stint path but an old status file present, `focus status` says `Timer: none running`, not that Stint is not installed. Without a status file it says not installed. | US-51 AC8, COMMANDS 2.16 |
| X3 | `focus help <command>` prints the top help, though the top help says to use it. | COMMANDS 0 "Help", US-52 AC3 (the `--help` form works) |
| X4 | Options before the command are refused (`focus --json boards`, `focus --source x boards`, exit 1). The contract says options can come before or after the arguments; it is not clear whether that means before the command. | COMMANDS 0 "Global options" |
| X5 | A task open on its board and done in the done file (what an interrupted `done` leaves, hand-made here) shows in both `list` and `completed`. Reads do not settle it; a repeated `done` does. AD-06 says to keep the done copy. US-42 covers only the "both done" case. | AD-06, FOC-R02, US-42 |

### Known (named in the report or in DEVIATIONS.md)

| Difference | Source |
|---|---|
| New id for a duplicate is sent outside the I5 field list | US-38 AC7, D17 |
| Folder backend built and selectable | D2 |
| Test variables honoured in release | D1, E1 (E1 says test builds only) |
| Own JSON keys for state files | D3 |
| Own text and exit for a slot already over | D5 |
| Own usage texts for excluding options and extra words; reused texts for refused field and no-change | D6, D14, D15, D16 |
| No scheduler outside tests: armed and waiting slots never fire; stored arm states change only when a command touches them | D9, scope |
| Unreadable files replaced, unknown fields dropped, mode 0644, raw text, paths, half writes, crash and hang | Report 3 and 7 |
| Error texts point to "Quadrant Settings", which does not exist in this run | Scope (no app); texts as specified |
