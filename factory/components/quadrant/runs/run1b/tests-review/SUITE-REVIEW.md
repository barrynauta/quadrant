# Suite review

**Mon 21 Dec 2026 23:14:41 CET**

## 1. In short

- **Reviewed:** the scenarios that run by default (285 specified, 73 own, counted with outline rows) and the 2 load scenarios, with their step code and stand-ins. The 40 `@wip` scenarios were checked only for their reasons and tags.
- **Dry run:** done on a temporary copy. No undefined steps. The suite was not run against a build.
- **Files:** specified feature files differ from the step 3 originals only in tag lines.
- **Regressions:** `input/regressions/REGRESSIONS.md` does not exist, so there was no REG id to check.

| Severity | Count |
|---|---|
| Blocker | 4 |
| Major | 13 |
| Minor | 11 |

| Kind | Count |
|---|---|
| Over-assertion | 5 |
| Under-assertion | 8 |
| Misreading | 2 |
| Proof that cannot work | 3 |
| Fragile | 4 |
| Traceability | 1 |
| Gap | 5 |

**Read question 1 in section 3 first.** As the inputs stand, a build that follows them may not let any scenario run.

## 2. Findings

Paths are relative to `work/features/`.

| Id | Severity | Kind | Scenario | Decision or criterion | What is wrong | What it should check instead |
|---|---|---|---|---|---|---|
| SR-01 | blocker | misreading | `own/integrity.feature:91`, "a running status counts as ended only more than 5 seconds past its end" | FD4, 2-V6, COMMANDS 2.13 | The 5 s row expects exit 0 and no Stint request from an explicit `focus start`. An explicit start always sends the request. A correct build sends it, the stand-in refuses, and the exit is 7. The 6 s row also proves nothing: the build sends either way, and the stand-in applies the 5 s rule itself. | Observe the build's own reading of the status. Run a Quadrant timer, then read `focus day --json`: the arm is `running` at `ends` + 5 s and `ended` at `ends` + 6 s. |
| SR-02 | blocker | proof that cannot work | `specified/US-52.feature:75`, US-52 AC10 | US-52/AC10 | "A backend is set" creates two empty boards. The step asserts that the task list is not empty. Every correct build fails. | Add tasks in the step first, at least one done task and one with a due date, so the date formats are checked too. |
| SR-03 | blocker | misreading | `own/contract.feature:98`, "the extra fields of the JSON error line (U61)" | FD1 step 2, COMMANDS 0 (Ids) | `show b` expects exit 2. `b` is outside the id grammar (at least 4 characters), so a correct build exits 1. | Use a well formed unknown id such as `zzzz9999zz`. |
| SR-04 | blocker | over-assertion | `specified/US-46.feature:18`, US-46 AC2 | US-46/AC2, FD6 | The step needs a top-level `settings.json` key whose name holds "hidden". No input fixes that name or the nesting. A per-backend nested set fails. | Check that `focus boards` marks Garden hidden, that "Garden" is somewhere in the file, and that `pollInterval` is 120. |
| SR-05 | major | under-assertion | `specified/US-29.feature:53` and `:61`, `US-42.feature:99`, `US-44.feature:29` | US-29/AC6, AC7, US-42/AC11, US-44/AC3, E3 | The settings key is guessed from words in `settings.json`. A build that stores only changed values has no such key, so the scenario is skipped and a wrong build passes. In AC6, `pomodoroBreakMinutes` can match "break minutes" while the slot break key is missed, so a correct build fails. | Fix the key names (question 3) and write them directly. Never skip. |
| SR-06 | major | under-assertion | `own/integrity.feature:62`, "the restore window counts absolute time across a time zone change" | Q8, US-42 | No time passes between `done` and `restore`. A build that compares wall-clock times sees 12 hours and also passes. | Advance close to 24 h and change zone so that wall-clock and absolute age fall on different sides. Check one accepted and one refused restore. |
| SR-07 | major | over-assertion | `specified/US-31.feature:44`, US-31 AC5 | US-31/AC5, COMMANDS 5 mapping | The step needs "Stint" in the plain output of `focus plan`. The contract mapping says this notice has no CLI output. Its only text key is about a completed task. | Keep the `ends` check. Check the notice only after question 7 is answered, for example by `kind` in `--json`. |
| SR-08 | major | under-assertion | `specified/US-31.feature:88`, US-31 AC10 | US-31/AC10 | "A notice that names X" passes if the id is anywhere in the output. The "Planned <id>" line always holds it. | Look for the id in a notice only (stderr or `notices`), not in the main line. |
| SR-09 | major | proof that cannot work | `specified/US-51.feature:63`, US-51 AC7 | US-51/AC7, 2-V6 | The stand-in treats a broken status file as idle, accepts the start and rewrites the file as valid. A build that sends the request then ends `running` with exit 0. | Script the stand-in to fail, or to leave the file broken, so the status stays unreadable. |
| SR-10 | major | under-assertion | `specified/US-51.feature:47`, US-51 AC5 | US-51/AC5, AD-26 | The Given says `started` is 3 s after the request. The stand-in writes the request time itself. A build that needs equal times passes. | Make the stand-in write `started` = request time + 3 s. |
| SR-11 | major | over-assertion | `specified/US-51.feature:55`, US-51 AC6 | US-51/AC6, ARCH 5.6 | It depends on an invented `stint --version` output ("contract 2" on a second line). No input gives the format. A correct build with another parser fails. | Fix the format (question 6) and use it in the stand-in. |
| SR-12 | major | proof that cannot work | `specified/US-38.feature:49`, US-38 AC6 | US-38/AC6, AD-06, I5 | To drop the Errands copy, a build can only send `move`. The stand-in then appends a second copy to Garden without checking that the id is there. The task can then be listed twice. | On `move`, if the target already holds the id, only remove the source copy. |
| SR-13 | major | over-assertion | `specified/US-40.feature:19`, US-40 AC2, and other KB writes | I5, ARCH 5.5 | The stand-in assumes one meaning of `fields`: a present key replaces, an absent key keeps, with a special case for a full snapshot. I5 does not say this. A build that sends deltas, or omits cleared values in a partial request, fails. | Fix the I5 meaning (question 4) and state it in the stand-in. |
| SR-14 | major | over-assertion | `specified/US-41.feature:41` and `:95`, US-41 AC5, AC12 | US-41/AC5, AC12 | The suite writes `quadrants` as a list of `key`, `label`, `order`, `onHome`. The key and shape are not fixed. A correct build may read another shape or reset the file. | Fix the shape (question 3). |
| SR-15 | major | gap | No scenario | FD3, C4 | FD3 fixes that with Stint v1 a late start after the focus end asks nothing and the entry is missed. Nothing tests it. US-17 is `@ui`. | v1 stand-in, clock 10:57, slot 10:00 to 11:00, `focus start`: no request, arm `missed`. |
| SR-16 | major | under-assertion | `own/contract.feature:39`, row `add TITLE201 --quadrant someday` | FD1 step 6 | FD1 says the title is reported first. Only the class is checked, so a build that reports `quadrant` passes. | Also check `field` = `title`. |
| SR-17 | major | gap | `own/contract.feature:39` | FD1 steps 4, 5, 7 | Two orders are never tested: read failure (5) before not found (2), and `--expect` conflict (3) before write failure (5, 6). | Broken `boards.json` plus an unknown id gives 5. Stale `--expect` plus a stand-in scripted `busy` or `quarantined` gives 3. |
| SR-18 | minor | traceability | `own/contract.feature:82`, "the usage error with --json is one JSON error line" | D28 | D28 is the performance decision. `COVERAGE.md` repeats the error. | Tag `@FD1 @NAT-15`. |
| SR-19 | minor | gap | `own/limits.feature` | Q2 | No scenario for a link over 2,048 characters, a subtask over 200, a task block over 16 KB, or a `--source` over 32 characters. | Add them. |
| SR-20 | minor | gap | `specified/US-27.feature:80`, `US-52.feature:99` (`load/perf.py`) | Q1 | The throughput of 2 commands per second is recorded but never asserted. The measured window also includes setup calls. | Time sequential commands only and assert at least 2 per second. |
| SR-21 | minor | fragile | `own/contract.feature:39`, row `--expect 00` | FD1 steps 2 and 6 | A build that checks the hash format at parse time exits 1. | Use 64 zeros. |
| SR-22 | minor | under-assertion | `own/integrity.feature:50`, "the KB write command reports a conflict after the board changed" | COMMANDS 0.1 | The board does not change. The CLI can exit 3 from its own hash compare without ever calling the stand-in. | Give the current hash, script exit 3, and check that one request arrived. |
| SR-23 | minor | gap | No scenario | FOC-R47, 3-V4 | "No request for an armed slot while a timer runs" can be seen through the CLI, but is not tested. | With another timer running, move an armed entry into the current time with `focus plan`: arm `waiting`, no request. |
| SR-24 | minor | fragile | For example `specified/US-47.feature` AC7, `US-52.feature` AC5 | I6 | Some timer starts run with no status file. The inputs do not say that a missing file means idle. | Write an idle status when each world is created. |
| SR-25 | minor | fragile | `specified/US-50.feature` AC11, `US-54.feature` AC1 (`World.quick_item`) | I4 | The quick item is made by rewriting `day.json`, with an assumed layout and a made-up `entryId`. A build that validates them may reset the file. | Use an id of the same form as the build's own. Note the assumed layout. |
| SR-26 | minor | under-assertion | `own/limits.feature`, "a value at the limit is stored" | Q2 | Only exit 0 is checked. A build that cuts the value passes. | Read the task back and compare. |
| SR-27 | minor | under-assertion | `specified/US-52.feature`, US-52 AC6 | US-52/AC6 | The matrix is empty, so there is little that could be coloured. | Add an overdue task in progress, as AC7 does. |
| SR-28 | minor | fragile | `specified/US-05.feature`, US-05 AC3 (`environment.py` probe) | US-05/AC3 | Two candidate `boards.json` shapes are objects keyed by id. If a build accepts one, board order is not reliable between runs. The probe could also pass by chance. | Use the fixed format with a list (question 2). |

## 3. Questions for the decisions

Ordered by impact.

1. **Release or test build (E1, `build.yaml`).** The profile puts a release build (`swift build -c release`) at `APP_CLI`. E1 says release builds ignore the test variables. The suite then stops before any scenario. Which build does the test run use?
2. **`boards.json` format.** No input gives it. If it is not one of the five guessed shapes, nearly every scenario fails.
3. **`settings.json` keys and shapes.** Needed for default block, short-task threshold, break length, restore window, KB write time limit, hidden boards per backend, and quadrants.
4. **I5 `fields`.** Does a key replace the value? What do an absent key and a cleared value look like?
5. **I5 and AD-06.** No operation drops a duplicate copy or gives a task a new id. How does the KB backend do US-38 AC6 to AC8?
6. **Stint and fixtures.** What does `stint --version` print? What is the status field for the contract version? Is a missing status file idle? What is the calendar fixture format?
7. **Retime or restart failure (US-31 AC5, AC10).** Does `focus plan` print a notice? With which text and exit code? FD1 step 8 says exit 7, but COMMANDS 2.11 lists no 7 for `plan`.
8. **Calendar line (US-54 AC2, AC3).** The criteria say "open Quadrant to allow the calendar". COMMANDS and `texts.json` say "calendar access is not granted to focus". The suite follows the criteria, as the source order says. A build that follows `texts.json` will fail.
9. **FD1 and `--version` or `--help`.** FD1 says "anywhere". COMMANDS puts `--version` on `focus` only. US-39 AC14 needs `add -- "--help"` to add a task.
10. **US-42 AC8.** If a board has left `boards.json`, how does the CLI find its done file and answer `boardGone` rather than `notFound`?

## Answers of the test writer (45b)

**Mon 21 Dec 2026 23:20:48 CET.**

The edits are finished; here is the result per finding.

SR-01: fixed. It now runs a Quadrant timer and reads `focus day --json`: `running` at `ends` + 5 s, `ended` at + 6 s.
SR-02: fixed. A dated task and a done task are added for US-52 AC10.
SR-03: fixed. It uses `zzzz9999zz`.
SR-04: fixed. It checks "Garden" in `settings.json`, the hidden mark in `focus boards`, and `pollInterval` 120.
SR-05: fixed, with a limit. Nothing skips any more. No input names these keys, so the suite writes likely names plus any matching key the build wrote. A build using another name fails.
SR-06: fixed. One restore at 23 h is accepted and one at 25 h refused, with time zones that would fool a wall-clock comparison.
SR-07: fixed. No notice is required (COMMANDS 5 gives it no CLI output). The `ends` check stays.
SR-08: fixed. The main line no longer counts, and a printed Stint notice must name X. None is required, for the same reason as SR-07.
SR-09: fixed. The start fails and the status file stays unreadable.
SR-10: fixed. The stand-in writes `started` = request time + 3 s.
SR-11: rejected, because no decision fixes the `stint --version` format. ARCHITECTURE 5.6 only says it "reports contract 2", and the stand-in prints those words.
SR-12: fixed. A `move` to a board that already holds the id only removes the source copy.
SR-13: rejected, because FD8 adds nothing to I5, and ARCHITECTURE I5 does not say what absent or cleared `fields` mean. The stand-in now states its assumption.
SR-14: rejected, because no decision fixes the shape; ARCHITECTURE 6.12 gives only key, label and on home. As a mitigation, the suite reuses the build's own field names if it wrote a list.
SR-15: fixed. New v1 late-start scenario (FD3): no request, `missed`.
SR-16: fixed. It checks `field` = `title`.
SR-17: fixed. Added read failure before not found, and conflict before busy or quarantined. The stand-in now reports a stale hash first.
SR-18: fixed. Retagged, and `COVERAGE.md` corrected.
SR-19: fixed. Added link length, subtask length, 16 KB block and `--source` length.
SR-20: fixed. Only timed sequential commands count, and at least 2 per second is asserted.
SR-21: fixed. It uses 64 zeros.
SR-22: fixed. It gives the current hash and checks for one request.
SR-23: fixed. New scenario: the armed entry waits and no request is sent.
SR-24: fixed. Every world starts with an idle status. US-51 AC8 removes it.
SR-25: fixed. The build's own `entryId` is kept, and the assumed layout is noted.
SR-26: fixed. Values are read back and compared.
SR-27: fixed. An overdue task in progress is added for US-52 AC6.
SR-28: fixed. No input gives a fixed format, so the probe now uses three boards out of alphabetical order and requires that order.

**Dry run:**
- **Default run:** 370 scenarios untested and 391 skipped, with no undefined or ambiguous steps.
- **Load test:** its 2 scenarios resolve.
- **"2 features failed":** the dry run still prints this. It is the behave 1.3 quirk with scenario outlines.

A smoke run against a fake CLI raised only errors caused by its empty replies. The suite has still not run against a real build. The specified feature files were not touched in this round.
