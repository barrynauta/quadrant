# Coverage

Every live criterion of `input/ids.json` has its specified scenario in `features/specified/US-xx.feature`, tagged `@AC_US-xx_ACn`.
Specified totals: 674 criteria; 282 run through the CLI, 10 run with the app (`@app`), 2 load, 50 `@wip`, 330 screen criteria (`@ui`, 43 of them `@manual`).
Own scenarios are in `features/own/` (114, one of them `@app`).

This file was extended for run 2. See "Run 2" below for what changed. The `@app` scenarios have not run against a build yet.

## Run 2: what changed

| Change | Why |
|---|---|
| US-30 AC1 to AC6, AC8, AC10; US-31 AC13; US-32 AC13: `@wip` removed, `@app` added, new steps in `features/steps/app.py` | back in scope: the app's scheduler and watcher |
| US-41 AC6 to AC10, US-44 AC12: `@wip` replaced by `@ui` | they need the app's settings screen or a save in the app (step 60) |
| US-38 AC7: `@wip` added | FD14, `build.yaml` left_out |
| US-23 (13), US-04 AC13, US-19 AC9, US-37 AC2, AC4, AC5, AC9, AC15, US-49 AC2, AC8, AC11: `@wip` added | widget out of v2 (D48) and folder backend (phase 3); step 60 must not count them |
| own `after_run1b.feature`: the two FD18 scenarios now accept exit 0 or 3, and have new names and the tag `@FD22` | FD22 changed FD18 for the KB backend |
| own `after_run2.feature`, one scenario | FD19 and FD20 with the app's scheduler |
| `set_arm` moved to `support/helpers.py`; `arm` checks wait when the app runs; the Stint stand-in clock runs on while the app runs | harness for `@app` |
| `run.sh` sets `APP_BUNDLE` and rebuilds a `.venv` copied from another folder | the copied `.venv` pointed into the run 1 folder |

No step or story tag of a specified scenario was changed. Checked against `input/specs/stories/features/`: 0 differences.

## Criteria

| Story | run by `./run.sh api` (CLI; `app:` needs the app) | `@load` | `@wip` | `@ui` | `@manual` |
|---|---|---|---|---|---|
| US-01 | - | - | - | 1 to 13 | - |
| US-02 | - | - | - | 1 to 4, 8, 10 to 15 | 5 to 7, 9, 16, 17 |
| US-03 | - | - | - | 1 to 8 | - |
| US-04 | - | - | 13, 14, 15 | 1 to 7, 9 to 12 | 8 |
| US-05 | all 9 | - | - | - | - |
| US-06 | - | - | - | 1 to 10 | - |
| US-07 | - | - | - | 1 to 9 | - |
| US-08 | - | - | - | 1 to 11 | 12 |
| US-09 | - | - | - | 1 to 25 | - |
| US-10 | - | - | - | 1 to 5, 9, 11, 12, 14, 15 | 6 to 8, 10, 13 |
| US-11 | - | - | - | 1 to 3, 5 to 11 | 4 |
| US-12 | - | - | - | 1 to 8 | - |
| US-13 | - | - | - | 1 to 14 | - |
| US-14 | - | - | - | 1 to 6, 8 to 12 | 7 |
| US-15 | - | - | - | 1 to 14 | - |
| US-16 | all 9 | - | - | - | - |
| US-17 | - | - | - | 1 to 23 | - |
| US-18 | - | - | - | 1 to 11 | - |
| US-19 | - | - | 9 | 1, 3 to 8, 11 to 20, 22, 23 | 2, 10, 21 |
| US-20 | - | - | - | 7, 11 | 1 to 6, 8 to 10, 12 to 14 |
| US-21 | - | - | - | 1, 4, 6, 9, 10 | 2, 3, 5, 7, 8 |
| US-22 | - | - | - | 1 to 6 | - |
| US-23 | - | - | all 13 | 1 to 13 | - |
| US-25 | 1, 2, 3, 9, 11, 12 | - | 4, 5, 6, 7, 8, 10 | - | - |
| US-26 | - | - | - | 1 to 14, 16, 17 | 15 |
| US-27 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 11 | 10 | - | - | - |
| US-28 | all 10 | - | - | - | - |
| US-29 | all 9 | - | - | - | - |
| US-30 | 7, 9; app: 1, 2, 3, 4, 5, 6, 8, 10 | - | - | - | - |
| US-31 | 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12; app: 13 | - | 9 | - | - |
| US-32 | 1 to 12; app: 13 | - | - | - | - |
| US-33 | - | - | - | 1 to 8 | - |
| US-34 | 1, 2, 3, 4, 5, 6, 8, 9, 10 | - | 7 | - | - |
| US-35 | all 12 | - | - | - | - |
| US-36 | - | - | all 11 | - | - |
| US-37 | - | - | 2, 4, 5, 9, 15 | 1, 3, 7, 8, 10, 12 to 14, 16, 17 | 6, 11 |
| US-38 | all but 7 | - | 7 | - | - |
| US-39 | all 14 | - | - | - | - |
| US-40 | all 16 | - | - | - | - |
| US-41 | 1, 2, 3, 4, 5, 11, 12 | - | - | 6 to 10 | - |
| US-42 | all 19 | - | - | - | - |
| US-43 | 1, 2, 3, 4, 5, 6, 7, 8 | - | 9, 10, 11, 12 | - | - |
| US-44 | 1, 2, 3, 4, 5, 6, 8, 9, 10 | - | 7 | 11 | 12 |
| US-45 | all 14 | - | - | - | - |
| US-46 | all 11 | - | - | - | - |
| US-47 | all 9 | - | - | - | - |
| US-48 | - | - | - | 1 to 8 | - |
| US-49 | - | - | 2, 8, 11 | 1, 3 to 6, 9, 10, 15 | 7, 12 to 14 |
| US-50 | all 17 | - | - | - | - |
| US-51 | all 9 | - | - | - | - |
| US-52 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14 | 13 | - | - | - |
| US-53 | all 11 | - | - | - | - |
| US-54 | all 14 | - | - | - | - |

## Why `@ui`

macOS screens and app settings screens. `./run.sh ui` drives them through the accessibility interface of the test build. Result of the last run: see "UI run" below.

How the steps work:

- Controls are found by the visible texts and accessibility labels of the screen spec (`SURFACES.md`, `texts.json`). No accessibility identifier and no position is taken from the build. Drags and date fields use the position or value that the found control reports.
- Each scenario starts its own app process with its own state folder and quits it in `after_scenario`.
- The app gets fixed photo and weather fixtures and record files for notifications, the handoff and the network, so it uses no network where the build honours the seams.

## Round 3: seams of E6 to E13 and FD23

The nine questions of the last round are answered. 47 criteria moved from `@manual` to automated:

| Seam | Criteria moved |
|---|---|
| E6 clock file, sleep and wake | US-01 AC9, AC10; US-11 AC11; US-13 AC9; US-17 AC6, 7, 17, 21, 23; US-18 AC9 |
| E7 weather, photo, network | US-01 AC5; US-02 AC1, 2, 3, 10, 11, 13, 14, 15 |
| E8 handoff record | US-10 AC1 to AC5, AC11, AC12, AC15 |
| E9 calendar | US-12 AC1, 2, 4, 6, 7 |
| E10 notification record | US-03 AC5; US-17 AC13, AC19; US-49 AC10 |
| E11 watcher | US-11 AC2, 3, 7 |
| FD23 hour labels | US-13 AC3 |
| E13 places and albums | US-19 AC3, AC4 |
| E3 and E6 (folder gone, clock file) | US-37 AC8, 10, 16; US-21 AC6 (a gone folder gives the loading state) |
| E1, E7 (refused photo access) | US-37 AC12 |

Settings that no decision names (calendar choice, photo source, album, weather place) are set through the settings window.

## Why a screen criterion is `@manual`

287 screen criteria are automated, 43 are `@manual`. The list is also in `support/manual.py`.

| Criteria | Reason |
|---|---|
| US-02 AC5, 6, 7, 17 | needs to know which album photo is drawn. The tree names every photo "Photo of the day". A screen capture fails in the suite's VM (no screen recording permission) |
| US-02 AC9, AC16 | E7 gives no way to fake the Wikimedia picture with photo access refused, or an image URL on another host |
| US-10 AC6, 7, 8, 10, 13 | E8 cannot refuse the paste, put another app in front or hold Barry's own copied text, and names no record for a clear or a deletion |
| US-04 AC8, US-11 AC4, US-21 AC2, 3, 7, 8 | timing and idle cost, manual in v2 (E12) |
| US-08 AC12, US-37 AC11, US-44 AC12 | needs a record of the app's file writes and reads, or a `focus` stand-in for the app; no decision names one |
| US-37 AC6 | E9 has no field that marks the default calendar of macOS |
| US-14 AC7, US-19 AC10, 21, US-49 AC7, 12, 13, 14 | needs the folder backend (phase 3) |
| US-20 AC1 to 6, 10, 14 | colour, theme, motion, text size, grayscale or screenshots; the tree cannot show it |
| US-20 AC8, 12 | a spoken announcement cannot be observed through the tree |
| US-20 AC13 | a scan of the build's source; the suite is black box |
| US-19 AC2, US-26 AC15, US-21 AC5 | needs the hotkey recorder (manual by E13), another program holding the hotkey, or changes the login items |
| US-20 AC9 | manual by FD5 |
| own: `ui_a11y.feature`, last scenario | text size, light and dark mode and colour-only states cannot be read from the tree |

## Missing decisions (questions)

1. How can the suite tell which photo is shown? For example an accessibility value on the photo with the sidecar title or the file name.
2. In E7, how is the Wikimedia picture faked while photo access is refused, and which sidecar field is the image URL?
3. In E8, how does a test make the paste refused, put another app in front, or hold other text on the pasteboard? Which record lines show a pasteboard clear and the deletion of the marker and launch configuration? What are the field names of each line?
4. In E9, how is the default calendar of macOS marked? Is `events[].calendar` the calendar id or its name? The suite assumes the id.
5. Which seam records the app's file access, and which gives the app a `focus` stand-in?

## Checked only in part

- The overdue colour and "draws no tomato" are not checked. Only texts and labels are.
- The 200 ms move target is not timed. The capture box time includes the polling of the suite.
- VoiceOver announcements are checked as text that is present, not as spoken.
- US-01 AC5, US-02 AC10, AC11: a photo is present, with or without the Wikimedia credit. Which picture it is cannot be read.
- US-10: E8 names no content fields. The suite takes the longest string of a record line as its text. "This Mac only" is not checked.
- US-17 AC19 passes while the build writes no notification record at all, so it proves nothing until E10 is built.
- US-11 AC11, US-37 AC10, AC16, US-19 AC3 and US-21 AC6 pass although the clock, sleep, network and probably place seams do not work in this build. Recheck them when the seams are built.
- Some setups write `settings.json` or `day.json` directly, with a guessed shape for quadrant settings.

## UI run

`./run.sh ui` against the build, in a throwaway VM (22 Dec 2026): 300 scenarios ran (287 specified criteria and 13 own accessibility views), 265 passed, 35 failed. One failure (US-13 AC12) was a test bug: the stop request was read without waiting. It passes after the fix, checked alone. So 266 pass and 34 differ from the specs or decisions. `reports/ui.json` is the full run before that fix.

A probe showed that the app process receives every seam variable and then ignores the clock file, the sleep and wake notifications and the handoff and network records.

| Difference | Scenarios |
|---|---|
| E6 not built: clock file, sleep, wake and time zone have no effect | US-01 AC9, AC10; US-11 AC2; US-17 AC6, 7, 17, 21, 23; US-18 AC9; US-37 AC8 |
| E7 not built: no network record, `QUADRANT_NETWORK=offline` not honoured | US-02 AC2, 3, 13, 14, 15 |
| E7: no Wikimedia picture from the photo fixture | US-02 AC10 |
| E8 not built: no handoff record, no busy state seen | US-10 AC1, 2, 3, 4, 5, 11, 12, 15 |
| E10 not built: no notification record | US-03 AC5, US-17 AC13, US-49 AC10 |
| E9: the event shows the calendar id (`cal-home`), not its name | US-12 AC1, 2, 4, 7 |
| FD23 not built: no hour row has an `HH:00` label | US-13 AC3, AC9 |
| Spec: the outside-change notice should name `cli:nightly`; the build says "another program" | US-11 AC5 |

Accessibility: all 13 main views have no control without a name.

## Why `@wip`

| Criteria | Reason |
|---|---|
| US-36 AC1 to AC11; US-25 AC4 to AC7 and AC10; US-34 AC7; US-43 AC9 to AC11; US-44 AC7; US-04 AC13 to AC15; US-19 AC9; US-37 AC2, AC4, AC5, AC9, AC15; US-49 AC2, AC8, AC11 | The iCloud folder backend is phase 3. |
| US-23 (13) | The widget is out of v2 (D48). |
| US-38 AC7 | FD14: no operation gives a stored task a new id on the KB backend. |
| US-25 AC8 | It runs a code-level contract suite on both backends. Black box cannot, and the folder backend is not built. The build's `swift test` covers it. |
| US-31 AC9 | It moves an entry to another day "through the core day plan". `focus plan --date` adds an entry on that date and no screen of the design moves one to another day. No black-box path. |
| US-43 AC12 | It counts events on the store's change stream, a seam inside the code. The visible effect is covered by US-32 AC13 and step 60. |

## How the `@app` scenarios work

The app binary of `APP_BUNDLE` starts with `QUADRANT_CLOCK=running`, a few seconds before the moment the scenario names. The suite reads only stand-in requests, `day.json`, the event log and the CLI. No scenario waits more than 5 s at once (E3). Accessibility permission is not needed.

Limits and assumptions:

- `day.json` entries are objects with `taskId` and `arm` (as before).
- "no notice is raised" (US-30 AC1): the app's notice list is a screen. The step checks that the event log holds no `slotMissed` or `stintRequestFailed` for the task.
- "a sticky notice of kind `stintStatusStale`" (US-30 AC10): read through `focus day --json` or `focus status --json` on the same stale status. That the app shows it and keeps it is not proven (step 60).
- "no Stint process runs": the suite starts none. A real Stint app running on the test Mac could change the outcome of US-30 AC10.
- "the timer counts as ended" and "the core re-reads `day.json` and plans again" have no effect of their own. The next steps show the first. The second only checks that the app runs and left the entry as written.
- US-31 AC13: the test holds `state.lock` (`flock`, AD-16) over the slot start, writes `unarmed` into `day.json`, then releases it. If the app's timer fires later than 0.8 s after the slot start, the scenario still passes but does not prove the race.
- US-32 AC13: the other program writes the done file and the board file directly.
- The app gets `QUADRANT_PHOTO_FIXTURE=empty` and `QUADRANT_WEATHER_FIXTURE=timeout`, so it uses no network.

## Decisions of step 30a

| Decision | Coverage |
|---|---|
| FD1 | US-16 AC8, US-16 AC9, US-25 AC1, US-25 AC3, US-25 AC9, US-27 AC11, own: "the order of the checks (FD1) with no backend set", own: "help and version win over every other check", own: "the order of the checks (FD1) with a backend" and 28 more (all tagged `@FD1`) |
| FD2 | Not covered: the widget is out of v2 (D48). US-13 AC10 (`@ui`) is its app side, for step 60. |
| FD3 | US-29 AC5, US-31 AC8, own: "with Stint v1 a start after the focus end asks nothing and the entry is missed" |
| FD4 | own: "a running status counts as ended only more than 5 seconds past its end", read through `focus day --json`; US-30 AC8 (`@app`); US-18 AC11 (`@ui`). |
| FD5 | US-20 AC9 carries `@manual`. Outside the automated count. |
| FD6 | US-34 AC1, US-34 AC2, US-34 AC3, US-34 AC4, US-34 AC5, US-34 AC6 and 4 more (all tagged `@FD6`) |
| FD7 | Not covered. Weather is app only (step 60); no CLI path and no weather fixture format. |
| FD8 | Its items are covered by FD1 and E1. FD2 is out with the widget. |
| E1 | Used by every scenario (state folder, clock, status file, calendar). The suite stops if the build ignores them. That a release build ignores them is not tested. |
| E2 | Not tested as such. The suite uses its own stand-ins (see Findings). |
| E3 | Used everywhere: no scenario waits for a clock expiry. |
| E4 | Not covered. A reuse choice, not observable behaviour. |
| E5 | Invented data only. The load test builds the full fixture (load/perf.py). Over-capacity fixtures with an 11th board are in the specified scenarios. |
| Q1 | own: "five concurrent writers end in success or busy and nothing is lost". Load test: US-27 AC10 and US-52 AC13 (p95 of 20 runs). Sequential throughput is recorded in the report, not gated. Capture, popover, launch, board sort and outside change times need the app or a core benchmark. |
| Q2 | own: "a value at the limit is stored", own: "a value beyond the limit is refused and nothing is written", own: "a plan length beyond one day is refused". Field limits of AD-19 for title, description, notes, links, subtasks, duration and plan length. Weather, photo and handoff limits are app only. |
| Q3 | US-35 AC8 (restore from git in a fixture folder). Time Machine is a manual check. |
| Q4 | own: "five concurrent writers end in success or busy and nothing is lost", own: "concurrent day plan writes keep every entry". Concurrent writers and change between read and write. Crash between temporary write and replace, and full disk, need the FileWriter seam: not covered. |
| Q5 | Load test fixture. |
| Q6 | Not covered. Coverage and lint are code metrics, not black box. |
| Q7 | Not covered. Needs the running app. |
| Q8 | own: "the restore window counts absolute time across a time zone change", own: "time left is right across the autumn clock change", own: "a running status counts as ended only more than 5 seconds past its end". Clock change and time zone scenarios; US-50. |
| Q9 | own: "the commands work with the network denied". Offline with the network denied by `sandbox-exec`. Privacy hosts and OS version are not covered (app, build check). |

## Project decisions D1 to D47

| Decision | Coverage |
|---|---|
| D1 | iPhone access through the KB backend and Claude: outside this suite. |
| D2 | Data model: US-16, US-27, US-38 (add, show, list). |
| D3 | Child lines in the task block: US-38, US-39, US-40. |
| D4 | Version 0 lines are read: US-35 and US-45 scenarios with version 0 lines. The migration tool is not in run 1. |
| D5 | US-04 AC1 (@ui), US-41 AC2, US-41 AC12 |
| D6 | US-15 AC7 (@ui), US-50 AC12 |
| D7 | US-17 AC9 (@ui), US-17 AC10 (@ui) |
| D8 | US-26, app only (@ui). |
| D9 | US-10, app only (@ui). |
| D10 | US-17 AC4 (@ui), US-17 AC5 (@ui), US-29 AC3, US-31 AC4 |
| D11 | Task text not in the log: US-47. Keychain is app only. |
| D12 | Out of scope by the decision. |
| D13 | US-25. Folder backend parts are @wip (not built in run 1). |
| D14 | Design and publishing, not behaviour. |
| D15 | US-41 AC1 |
| D16 | US-11, app only (@ui). Outside changes between commands: own NAT-07 scenarios. |
| D17 | Ids: US-45. |
| D18 | One file per board: every KB scenario. |
| D19 | US-43 AC1 |
| D20 | US-42 AC3 |
| D21 | US-12; the calendar fixture drives `focus day` scenarios (US-50). |
| D22 | Build order. The suite tests through the CLI. |
| D23 | US-15 AC11 (@ui), US-31 AC1 |
| D24 | Migration of loose dates: not in run 1. |
| D25 | Weather, app only. |
| D26 | Photo, app only. |
| D27 | Success measure of the project, not behaviour. |
| D28 | Performance targets: CLI part is Q1, the load test. Capture and popover times need the app. |
| D29 | Signing, not behaviour. |
| D30 | iOS widget, outside the pipeline. |
| D31 | Process. |
| D32 | US-12 AC3 (@ui) |
| D33 | Quality targets: see Q6. |
| D34 | US-25 AC7 (@wip) |
| D35 | US-35 AC1, US-37 AC1 (@ui), US-37 AC13 (@ui) |
| D36 | US-35 AC8, US-49 AC10 (@ui) |
| D37 | US-40 AC6 |
| D38 | Story and Gherkin form: the specified files. |
| D39 | US-01 AC6 (@ui), US-04 AC7 (@ui), US-48 AC1 (@ui) |
| D40 | Process. |
| D41 | Publishing. |
| D42 | Stint as separate app: all Stint stand-in scenarios (US-29 to US-32). |
| D43 | Hidden boards: see FD6 and US-44. |
| D44 | Scope. Capacity: see Q2 and Q5. |
| D45 | US-06 AC9 (@ui), US-06 AC10 (@ui), US-10 AC7 (@ui), US-19 AC17 (@ui), US-19 AC20 (@ui), US-35 AC9 and 10 more (all tagged `@D45`) |
| D46 | US-38 AC12 |
| D47 | US-19 AC22 (@ui), US-19 AC23 (@ui) |

## Decisions after run 1b and 1c

| Decision | Coverage |
|---|---|
| FD9, FD10, FD11, FD12 | own `after_run1b.feature` |
| FD13, FD16, FD17, FD18 | own `after_run1b.feature` |
| FD14 | US-38 AC7 `@wip` |
| FD15 | US-54 AC2, AC3 assert the contract text (finding 7) |
| FD19 | own `after_run1b.feature` (CLI) and `after_run2.feature` (app) |
| FD20 | own `after_run2.feature` (app) |
| FD21 | own `patch_round.feature`, repeated done |
| FD22 | own `after_run1b.feature`, the two FD18 scenarios |

D48 and D49: the widget is left out. The CLI scenarios of run 1c run unchanged, apart from the changes listed under "Run 2".

The app's screens, the hotkey, settings and first run are covered by `@ui`, apart from the `@manual` ones above. The app timing targets (D28; FOC-R67, R68, R72) and idle cost (Q7) are not in `load/`, which times the CLI only: step 60 and step 70 measure them.

## Quality targets

Q1 to Q9 are in the decision table above.

## Rules

NAT-06 (concurrent writes), NAT-07 (outside changes), NAT-08 (offline), NAT-09 (time), NAT-15 (CLI contract), NAT-16 (format versions) and NAT-18 (input from others) are tags on specified and own scenarios. NAT rules on code, build or signing are not observable here.

## Suite review, run 2

- KB backend: the stand-in writes the board files. US-45 and US-39 check the request the CLI sends; only the I5 conformance run on the real KB write command proves that lines, line ends and escapes are preserved.
- "a conflict is reported before a write failure": the stand-in chooses exit 3, so only the CLI passing it on is tested.
- Outside change shown within 2 s (Q1, FOC-R70) needs a screen: assigned to step 60.
- US-04 AC14 and AC15 are `@wip`: no seam makes a file "not downloaded" (folder backend, phase 3).
- The load test adds no KB write gate delay: the real gate was not measured by this suite.
- Back in scope but not run by `./run.sh api`: US-25 AC8, US-31 AC9, US-43 AC12 (`@wip`); US-41 AC6 to AC10 and US-44 AC12 (step 60). The owner has to accept this or correct `build.yaml`.
- Settings key names (ARCHITECTURE 6.12 gives none) stay the guesses that run 1c's suite used against the core frozen by D49.
- "With a notice" (FD19) is not checked: no decision says that the `slotMissed` event is that notice.

## Findings added in run 2

- `build.yaml` puts US-25 AC8 back in scope, but it needs the folder backend, which is not built, and a code seam.
- US-31 AC9 has no path through the CLI or the designed screens.
- The "Run 2" section of the decisions does not say how a black-box test can see the app's notices. Only screens show them.
- `build.yaml` gives no reason to read `APP_BUNDLE` other than E1. The app scenarios need a test build of the app (E1 seams).

## Findings (inputs that are unclear or contradict each other)

1. `build.yaml` builds a release binary at `APP_CLI`. E1 says release builds ignore the test variables. The suite needs a test build. It stops with a clear message otherwise. It also points `HOME` at a temporary folder to protect real data.
2. The format of `boards.json` is not specified. The suite tries five shapes and keeps the one the build reads with the board order kept.
3. The calendar fixture format is not specified. The suite tries four shapes.
4. Only `stintCommand`, `kbWriteCommand` and `matrixColumns` have a named settings key. For the default block, short-task limit, break length, restore window and KB write time limit the suite writes the likely names (`SETTING_NAMES` in `support/world.py`) and every matching key the build wrote. A build with another name fails those scenarios. The shape of `quadrants` and `stint --version` are guesses too.
5. The script formats of the stand-ins (E2) and the name of Stint's contract version field are not specified. The suite uses its own stand-ins in `support/`. It does not use `STINT_COMMAND` or `KB_WRITE_COMMAND` from the profile.
6. I5 does not say whether `fields` replaces or changes values, or what an absent field means. The stand-in treats it as a full snapshot.
7. US-54 AC2 and AC3 expect "open Quadrant to allow the calendar". The contract text (V10) says "calendar access is not granted to focus". The owner decided on 21 Dec 2026 that the contract wins. The scenarios are kept as written (BDD-04), and the step `one line says "..."` maps the story text to `day.calendar.notAllowed` of `texts.json` and asserts that text, exactly one line. The Gherkin text itself still quotes the story and should be corrected in the story.
8. US-44 AC4 expects "board busy, try again". The contract says "<board> is busy, try again.". The step checks "busy, try again".
9. US-43 AC8 expects the done file to hold the task once. A KB completion keeps the task on the board. The stand-in archives on completion for that scenario.
10. US-42 AC8 restores a task whose board is gone. The specs do not say how the CLI finds the done file of a removed board.
11. US-54 AC2 "the calendar source received no access request" has no direct view of the calendar source. Since the patch round the step checks what is observable: exit 0, exactly one `permissionRefused` event, and `focus day --json` with `calendar` `notAllowed` and no events.
12. US-31 AC5 and AC10 ask for a notice. COMMANDS 5 gives it no CLI output, so the steps require none. A printed one must name the task.

## Patch round, 21 Dec 2026

Fixes to the suite:

- US-40 AC2: `support/kbfile.py`, `apply_fields` drops the removed child lines after every kind, so the next kind never meets a `None`.
- US-45 AC13: the same function now writes version 1. A version 0 token `(added D via S)` of an edited line becomes `(added D)` followed by the extra token `(via S)` (ARCHITECTURE 5.3, O3). The step is unchanged.
- US-50 AC7: the step `task X is on today's day plan from .. to .. and the clock reads ..` (`steps/stint.py`, `x_day_and_clock`) now creates X with the suite's usual title `Task X` before planning, so it agrees with the Then step.
- US-54 AC2 and AC3: see finding 7 and 11 above. `steps/stint.py`: `one_says`, `no_access_request`.
- Stand-in `support/kb_standin.py` (new, used by the patch round): a move whose target already holds a different copy keeps the outside change (FOC-R30); a complete that archives removes an earlier copy in the done file first, can stop after the done file write (`crash`), and refuses a done file that is not valid UTF-8 with exit 5.

New scenarios, all in `features/own/patch_round.feature`, steps in `features/steps/patch.py`:

| Scenario | Tags | Design review finding |
|---|---|---|
| an outside edit of the source board between the two writes of move is not lost | Q4, FOC-R75, FOC-R30, AD-06, W1, NAT-06 | 2 |
| an outside edit of the source board between the two writes of done is not lost | Q4, FOC-R75, FOC-R30, AD-06, AD-12, W1, NAT-06 | 2 |
| a settings file that cannot be parsed is set aside, never overwritten | Q4, FOC-R93, NAT-16 | 2 |
| a done file that is not valid UTF-8 is never listed as empty | Q4, FOC-R87, I3 | 2 |
| a done file that is not valid UTF-8 is never overwritten by done | Q4, FOC-R87, I3 | 2 |
| a retried stop never stops a timer that is not Quadrant's own | FOC-R85, FOC-R49, AD-24 | 1 |
| done on a task that is already done still stops its timer and marks its entry | FOC-R85, FOC-R83, FOC-R40 | 3 |
| an entry left in requested is resolved when Stint runs the timer of that task | FOC-R93, AD-24, AD-28 | 3 |

Limits of these scenarios:

- The two outside-edit scenarios of the patch round accept either outcome the specs allow: the edit survives in a board or done file, or the command exits 3 and the source keeps the edit. Dropping the edit silently fails them. On the KB backend the KB write stand-in does the two writes, so these scenarios mostly check that the CLI neither drops the copy itself nor reports success over a lost edit. The folder backend (FolderStore, where the design review found the write order) is not in run 1.
- The done file scenarios use invalid UTF-8 (I3 says it is unreadable). A done file made unreadable by permissions is not tested (spec gap 1).
- The stuck `requested` scenario sets `arm` to `requested` in `day.json`, assuming entries are objects with `taskId` and `arm`, as `quick_item` already does.

Spec gaps, not tested:

1. Closed by FD16: an unreadable `day.json`, `settings.json` or done file is tested. The exact message is not fixed, so only exit 5 and the file name are checked.
2. `boards hide` on a board that is already hidden: COMMANDS 2.3 says `done.boardAlready`, exit 0, and nothing about finishing earlier effects. FOC-R98 even lets a task of a hidden board be on the day (put there through the CLI), so a retry that removes entries could be wrong. Not tested.
3. An entry left in `requested` that Stint's status does not show (crash before the request): ARCHITECTURE 3.4 names only adoption of a matching timer. What happens to the entry otherwise (missed, back to armed) is not said.
4. Closed in run 2: an entry left in `requested` that blocks other entries is tested with the app (FD19, FD20).
5. `focus done` on a task that was already completed: COMMANDS 2.8 gives the text `done.alreadyCompleted` only. That the repeat also stops the timer rests on FOC-R85 ("a timer must not run for a task that is gone"). The scenario tests that reading. If the owner reads it as status-read retry only, drop it.
6. Move and complete when the source was edited outside between the writes: AD-06 says keep the target copy, FOC-R30 says the outside change wins, and FOC-R75 says an intermediate change is "never overwritten". The scenarios take the common ground (no silent loss). The exact outcome (conflict exit 3 or outside wins with a notice) is open.
