# Coverage

Every live criterion of `input/ids.json` has its specified scenario in `features/specified/US-xx.feature`, tagged `@AC_US-xx_ACn`.
Totals: 674 live criteria; 283 run by default, 2 load, 40 `@wip`, 348 `@ui`, 1 `@manual`.
Own scenarios are in `features/own/`. The patch round (21 Dec 2026) added `features/own/patch_round.feature` (8 scenarios, see below).

No scenario has run against a build yet. The step code is checked by a dry run and a smoke run against a fake CLI only.

## Criteria

| Story | run by `./run.sh api` | `@load` | `@wip` | `@ui` | `@manual` |
|---|---|---|---|---|---|
| US-01 | - | - | - | all 13 | - |
| US-02 | - | - | - | all 17 | - |
| US-03 | - | - | - | all 8 | - |
| US-04 | - | - | - | all 15 | - |
| US-05 | all 9 | - | - | - | - |
| US-06 | - | - | - | all 10 | - |
| US-07 | - | - | - | all 9 | - |
| US-08 | - | - | - | all 12 | - |
| US-09 | - | - | - | all 25 | - |
| US-10 | - | - | - | all 15 | - |
| US-11 | - | - | - | all 11 | - |
| US-12 | - | - | - | all 8 | - |
| US-13 | - | - | - | all 14 | - |
| US-14 | - | - | - | all 12 | - |
| US-15 | - | - | - | all 14 | - |
| US-16 | all 9 | - | - | - | - |
| US-17 | - | - | - | all 23 | - |
| US-18 | - | - | - | all 11 | - |
| US-19 | - | - | - | all 23 | - |
| US-20 | - | - | - | 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14 | 9 |
| US-21 | - | - | - | all 10 | - |
| US-22 | - | - | - | all 6 | - |
| US-23 | - | - | - | all 13 | - |
| US-25 | 1, 2, 3, 9, 11, 12 | - | 4, 5, 6, 7, 8, 10 | - | - |
| US-26 | - | - | - | all 17 | - |
| US-27 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 11 | 10 | - | - | - |
| US-28 | all 10 | - | - | - | - |
| US-29 | all 9 | - | - | - | - |
| US-30 | 7, 9 | - | 1, 2, 3, 4, 5, 6, 8, 10 | - | - |
| US-31 | 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12 | - | 9, 13 | - | - |
| US-32 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | - | 13 | - | - |
| US-33 | - | - | - | all 8 | - |
| US-34 | 1, 2, 3, 4, 5, 6, 8, 9, 10 | - | 7 | - | - |
| US-35 | all 12 | - | - | - | - |
| US-36 | - | - | all 11 | - | - |
| US-37 | - | - | - | all 17 | - |
| US-38 | all 13 | - | - | - | - |
| US-39 | all 14 | - | - | - | - |
| US-40 | all 16 | - | - | - | - |
| US-41 | 1, 2, 3, 4, 5, 11, 12 | - | 6, 7, 8, 9, 10 | - | - |
| US-42 | all 19 | - | - | - | - |
| US-43 | 1, 2, 3, 4, 5, 6, 7, 8 | - | 9, 10, 11, 12 | - | - |
| US-44 | 1, 2, 3, 4, 5, 6, 8, 9, 10 | - | 7, 12 | 11 | - |
| US-45 | all 14 | - | - | - | - |
| US-46 | all 11 | - | - | - | - |
| US-47 | all 9 | - | - | - | - |
| US-48 | - | - | - | all 8 | - |
| US-49 | - | - | - | all 15 | - |
| US-50 | all 17 | - | - | - | - |
| US-51 | all 9 | - | - | - | - |
| US-52 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14 | 13 | - | - | - |
| US-53 | all 11 | - | - | - | - |
| US-54 | all 14 | - | - | - | - |

## Why `@ui`

macOS app, widget or app settings screens. Run 1 has no app (`input/build.yaml`: `APP_BUNDLE: none`).

Step 60 (UI test writer, 21 Dec 2026) therefore automated none of them. No XCUITest target and no accessibility (`@a11y`, NAT-13) tests were written. `./run.sh ui` writes an empty report (`[]`). An empty report means not tested, not passed. The scenarios keep `@ui` and are not `@manual`: they wait for the run that builds the app.

## Why `@wip`

| Criteria | Reason |
|---|---|
| US-36 AC1 to AC11; US-25 AC4 to AC7 and AC10; US-34 AC7; US-43 AC9 to AC11; US-44 AC7 | The iCloud folder backend is not built in run 1. |
| US-30 AC1 to AC6, AC8, AC10 | They need the app's scheduler to act when the clock moves. No CLI command triggers it and no option of the build profile does. |
| US-31 AC9, AC13 | No CLI path moves an entry across days or races the app. |
| US-32 AC13 | Reload has no CLI command. |
| US-25 AC8; US-41 AC6 to AC10; US-43 AC12; US-44 AC12 | They need a test seam of the core (suite runner, core settings or the app's `focus` runner) that black-box tests do not have. |

Some `@wip` scenarios may still have steps without code. They are never selected by `./run.sh`.

## Decisions of step 30a

| Decision | Coverage |
|---|---|
| FD1 | US-16 AC8, US-16 AC9, US-25 AC1, US-25 AC3, US-25 AC9, US-27 AC11, own: "the order of the checks (FD1) with no backend set", own: "help and version win over every other check", own: "the order of the checks (FD1) with a backend" and 28 more (all tagged `@FD1`) |
| FD2 | Not covered. The widget is not in run 1. |
| FD3 | US-29 AC5, US-31 AC8, own: "with Stint v1 a start after the focus end asks nothing and the entry is missed" |
| FD4 | own: "a running status counts as ended only more than 5 seconds past its end", read through `focus day --json`. Specified US-30 AC8 is @wip. |
| FD5 | US-20 AC9 carries `@manual`. Outside the automated count. |
| FD6 | US-34 AC1, US-34 AC2, US-34 AC3, US-34 AC4, US-34 AC5, US-34 AC6 and 4 more (all tagged `@FD6`) |
| FD7 | Not covered. Weather is app only (step 60); no CLI path and no weather fixture format. |
| FD8 | Its items are covered by FD1 and E1. FD2 is not in run 1. |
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

## Quality targets

Q1 to Q9 are in the decision table above.

## Rules

NAT-06 (concurrent writes), NAT-07 (outside changes), NAT-08 (offline), NAT-09 (time), NAT-15 (CLI contract), NAT-16 (format versions) and NAT-18 (input from others) are tags on specified and own scenarios. NAT rules on code, build or signing are not observable here.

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

- The two outside-edit scenarios accept either outcome the specs allow: the edit survives in a board or done file, or the command exits 3 and the source keeps the edit. Dropping the edit silently fails them. On the KB backend the KB write stand-in does the two writes, so these scenarios mostly check that the CLI neither drops the copy itself nor reports success over a lost edit. The folder backend (FolderStore, where the design review found the write order) is not in run 1.
- The done file scenarios use invalid UTF-8 (I3 says it is unreadable). A done file made unreadable by permissions is not tested (spec gap 1).
- The stuck `requested` scenario sets `arm` to `requested` in `day.json`, assuming entries are objects with `taskId` and `arm`, as `quick_item` already does.

Spec gaps, not tested:

1. A state file or done file that exists but cannot be read for a reason other than its content (permissions, I/O error): ARCHITECTURE 5.4 only covers files that do not parse (set aside, defaults). It does not say whether `day.json` or `settings.json` may then be replaced, or which exit code a `focus done` gets.
2. `boards hide` on a board that is already hidden: COMMANDS 2.3 says `done.boardAlready`, exit 0, and nothing about finishing earlier effects. FOC-R98 even lets a task of a hidden board be on the day (put there through the CLI), so a retry that removes entries could be wrong. Not tested.
3. An entry left in `requested` that Stint's status does not show (crash before the request): ARCHITECTURE 3.4 names only adoption of a matching timer. What happens to the entry otherwise (missed, back to armed) is not said.
4. An entry left in `requested` that blocks other due entries: the arming of due slots is done by the core scheduler (US-30 is `@wip`, "no CLI output"). The CLI has no tick, so it cannot be observed from outside.
5. `focus done` on a task that was already completed: COMMANDS 2.8 gives the text `done.alreadyCompleted` only. That the repeat also stops the timer rests on FOC-R85 ("a timer must not run for a task that is gone"). The scenario tests that reading. If the owner reads it as status-read retry only, drop it.
6. Move and complete when the source was edited outside between the writes: AD-06 says keep the target copy, FOC-R30 says the outside change wins, and FOC-R75 says an intermediate change is "never overwritten". The scenarios take the common ground (no silent loss). The exact outcome (conflict exit 3 or outside wins with a notice) is open.
