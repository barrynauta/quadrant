# Suite review

## 1. In short

**Reviewed:** 731 scenarios and outlines, their steps and stand-ins, `COVERAGE.md` and the load test.

- **Depth:** the `@ui` scenarios wait for step 60, so I checked mainly their text and tags.
- **Run:** nothing was run against a build. A dry run showed no undefined or ambiguous steps.
- **Regressions:** `input/regressions/REGRESSIONS.md` does not exist, so check 8 does not apply.
- **Story features:** the specified features match the input text. Every criterion that is not struck has a tagged scenario.
- **Verification:** the review was split over seven agents. I rechecked SR-01, SR-02 and the settings keys in the files. The other findings come from the agents' reading.

| Severity | Count |
|---|---|
| Blocker | 2 |
| Major | 16 |
| Minor | 25 |
| **Total** | **43** |

| Kind | Count |
|---|---|
| Over-assertion | 4 |
| Under-assertion | 20 |
| Misreading | 1 |
| Proof that cannot work | 5 |
| Fragile | 4 |
| Gap | 7 |
| Traceability | 2 |

## 2. Findings

Paths are under `work/`.

### Blockers

| Id | Severity | Kind | Scenario | Decision or criterion | What is wrong | Check instead |
|---|---|---|---|---|---|---|
| SR-01 | blocker | misreading | `features/specified/US-30.feature:94`, US-30 AC10; `support/stint_standin.py` | US-30 AC10, AD-24, V15 | A `paused` status that is 11 minutes old counts as no timer, so a correct build sends `start`. The stand-in treats any `paused` status as active and refuses with exit 2. B goes to `waiting`, and "`arm` running" fails. | The stand-in accepts `start` over a stale `paused` or `waiting` status, or this scenario scripts an accept. |
| SR-02 | blocker | over-assertion | `features/own/patch_round.feature:7` and `:15`, outside edit between the two writes of move and of done | FD18, FD22 | "X is stored once" always demands one copy. A build may answer exit 3, leaving the edited X on the source and the first copy in the target or done file. That build fails. `after_run1b.feature:66,74` allows exit 3. These two also check no exit code. | Require one copy only on exit 0. On exit 3, require the edit on "Errands". Or drop them as duplicates of the `after_run1b` scenarios. |

### Major

| Id | Severity | Kind | Scenario | Decision or criterion | What is wrong | Check instead |
|---|---|---|---|---|---|---|
| SR-03 | major | fragile | `US-30.feature:94`, step "sticky notice `stintStatusStale`" (`features/steps/app.py:265`) | US-30 AC10 | The step stops the app, restores the stale status and runs `day` and `status` while B is `running`. A CLI that settles state on read may store B as `ended`. The next step then fails. | Check `arm` running first, or run the probe on a copy of the state folder. |
| SR-04 | major | fragile | US-30 AC2; `features/steps/app.py:180`, `support/world.py` status write | US-30 AC2, AD-24 | The status file is rewritten in place. A folder watch may see no event, so the build relies on the 5 s poll. The step also gives up at 5 s. The app can read a half-written file. | Write a temporary file and rename it, as the stand-in does. Or allow 6 s. |
| SR-05 | major | over-assertion | Scenarios that change defaults: US-29 AC6 and AC7, US-41 AC5 and AC12, US-42 AC11, US-44 AC3, US-17 setups; `support/world.py` `SETTING_NAMES` | ARCHITECTURE 6.12 | No input names the keys for default block, short-task limit, break length, restore window or KB write limit, nor the shape of `quadrants`. The suite guesses. A correct build with other names fails. It is not rated blocker only because run 2 extends the frozen run 1c core. | Fix the names in a decision or the build profile, then write exactly those. |
| SR-06 | major | over-assertion | `own/after_run1b.feature:82`; `own/patch_round.feature:61`; `own/integrity.feature:98` | FD19, FD4, ARCHITECTURE 3.4 | All three need `focus day` to read Stint status and change `arm`. No input says `focus day` does this. A build that settles only in the app or in timer commands fails. The frozen CLI may already do it. | Prove it through the app, as `after_run2` does for FD19, or have the owner fix that `focus day` settles. |
| SR-07 | major | fragile | `US-54.feature:18`, US-54 AC2 | US-54 AC2, COMMANDS 2.10 | The step demands exactly one `permissionRefused` event in the whole log. The setup runs `focus plan` without calendar access, which may log one too. | Count only the events that the `focus day` run adds. |
| SR-08 | major | under-assertion | `US-30.feature:37` and `:45`, US-30 AC4 and AC5 | FOC-R47, AD-27 | Only `waiting` is checked. A refused start also gives `waiting`. A build that ignores `paused` and sends a start passes. | Assert that no start request for B was received. |
| SR-09 | major | under-assertion | `US-31.feature:44` and `:88`, US-31 AC5 and AC10; `features/steps/stint.py:377` | FOC-R48, FOC-R97, I13 | "A notice names X" passes with no notice at all. AC5 also checks no `retime`, so a build that does nothing passes. | Require one `retime` in AC5. In both, require a `stintRequestFailed` event with X's id. |
| SR-10 | major | proof that cannot work | US-31 AC13; `features/steps/app.py:291` | AD-28 | The app clock starts later than the suite clock by the launch time. On a slow launch the app reads after the lock is free and no race happens. It then passes without compare-and-set. | Time the lock release from the app's `started` event, with a margin. |
| SR-11 | major | proof that cannot work | US-45 AC1, AC3, AC4, AC8, AC13; US-39 AC1, AC2, AC7; `support/kb_standin.py`, `support/kbfile.py` | FOC-R87, FOC-R32 | On the KB backend the stand-in writes the file. Kept lines, CRLF, unknown tokens and escaping are done by test code. These checks fail only if wrong fields are sent. | Assert the request the CLI sends. State in `COVERAGE.md` that only the I5 conformance run proves preservation. |
| SR-12 | major | under-assertion | `US-45.feature`, US-45 AC14 | US-45 AC14, FOC-R87 | Only the format 1 first line is checked. A build that refuses the add passes. | Also require exit 0 and the new task on the board. |
| SR-13 | major | under-assertion | `US-38.feature`, US-38 AC11; `features/steps/tasks.py` `both_same` | US-38 AC11 | An output with `id` null is accepted. The criterion says both programs show the same id. | Both outputs carry the stored id. |
| SR-14 | major | under-assertion | `own/after_run1b.feature:8`, restored task | FD9 | Only the workaround (unplan, plan, start) is tested. A build where restore or `plan` reopens the done entry passes. | Check the done entry is unchanged after restore and after `plan`. After unplan, plan and start, check `armed`. |
| SR-15 | major | proof that cannot work | `own/after_run1b.feature:36`, open and done at once | FD13, AD-06 | The two copies differ only in state, so "done copy wins" cannot be seen. The stand-in rewrites the done copy from the board copy. Reads of the double state and repair by another write are not tested. | Give the done copy its own `completedAt` or title and check it survives. Check `list`, `completed` and a repair by another write. |
| SR-16 | major | under-assertion | `own/after_run1b.feature:59`, hide a hidden board | FD17 | The first hide already removed the day entry. A build that cleans the day again passes. | After the first hide, plan X again. Then hide and check the entry stays. |
| SR-17 | major | gap | `own/after_run1b.feature:44` to `:57` | FD16 | Only the day file and a done file are tested. A build that replaces an unreadable `settings.json` with defaults passes. | Unreadable `settings.json` gives exit 5 naming it, bytes unchanged. |
| SR-18 | major | under-assertion | `US-51.feature`, US-51 AC9; `own/integrity.feature:88` | US-51 AC9, ARCHITECTURE 5.6 | The steps also accept `--title=<title>`. The criterion says the title comes only after `--`. | Require `--` followed by exactly the title. |

### Minor

| Id | Severity | Kind | Scenario | Decision or criterion | What is wrong | Check instead |
|---|---|---|---|---|---|---|
| SR-19 | minor | under-assertion | `US-05.feature:10`, AC1 | US-05 AC1 | Only the order of C, A, B after the word "Important" is checked. Tasks listed under a later quadrant pass. | The Important block holds exactly C, A, B. |
| SR-20 | minor | under-assertion | `US-16.feature:68` and `:76`, AC8 and AC9 | FD1 | The error format is only partly checked: no empty stdout, no `focus:` prefix, and AC9 no single line. | Assert all three. |
| SR-21 | minor | over-assertion | US-29 AC9; `features/steps/stint.py:208` | AD-26 | `started` must be an ISO 8601 string. No encoding is fixed. | Accept common encodings of that instant, or fix one. |
| SR-22 | minor | under-assertion | US-27 AC1, US-25 AC2 | COMMANDS 2.2 | The expected board order is also alphabetical. Sorting by name passes. | Add a case with a non-alphabetical `boards.json`. |
| SR-23 | minor | fragile | US-30 AC3; `features/steps/app.py` `LEAD = 4` | E3 | A launch of 4 s gives `missed` instead of `waiting`. | Use a larger lead or the app's clock. |
| SR-24 | minor | under-assertion | US-32 AC13; `features/steps/app.py:371` | FOC-R40 | "No `arm` state" passes if the entry was removed. | Require one entry, marked done. |
| SR-25 | minor | under-assertion | `own/after_run1b.feature:82`, `own/after_run2.feature:4` | FD19 | "With a notice" is not checked. | Check the `slotMissed` event for X, if the owner accepts that as the notice. |
| SR-26 | minor | under-assertion | US-41 AC4 | US-41 AC4 | No exit code or change check. Refusing the write passes. | Exit 0 and the new title. |
| SR-27 | minor | under-assertion | US-44 AC4; `features/steps/kbwrite.py` `busy_msg` | COMMANDS 0.1 | The match also accepts the state-lock busy text. | Require "Errands is busy, try again." |
| SR-28 | minor | under-assertion | US-42 AC8 | COMMANDS 2.8 | Any exit 4 message naming the board passes. | Require the `error.boardGone` text. |
| SR-29 | minor | under-assertion | US-39 AC13 | FD1 | Only exit 2. | Also no board file changes. |
| SR-30 | minor | under-assertion | `own/after_run1b.feature:30`, option before command | FD12, FD1 | Exit code only. | One stderr line, empty stdout, nothing written. |
| SR-31 | minor | under-assertion | `own/contract.feature:24`, help and version win | FD1 step 1 | Exit 0 with no output passes. | Stdout holds the help or version. |
| SR-32 | minor | gap | `own/after_run1b.feature:23` | FD11 | `help` with an unknown command is not tested. | `focus help frobnicate` exits 1. |
| SR-33 | minor | proof that cannot work | `own/contract.feature:76`, conflict before write failure | FD1 step 7 | The stand-in itself chooses exit 3. Only the pass-through is tested. | Say so in `COVERAGE.md`. |
| SR-34 | minor | under-assertion | US-54 AC11 | COMMANDS 2.16 | With the app closed, any `watching` and app version pass. | `appNotRunning` and null. |
| SR-35 | minor | under-assertion | US-52 AC10 | US-52 AC10 | The `completedAt` format check passes if all values are null. | List the done task and check its value. |
| SR-36 | minor | proof that cannot work | US-04 AC14 and AC15 (`@ui`) | E1, `build.yaml` | No seam makes a file "not downloaded". AC13 is `@wip` for this, but these are not. | Mark them `@wip`, or name how step 60 creates the state. |
| SR-37 | minor | gap | US-25 AC8, US-31 AC9, US-43 AC12; US-41 AC6 to AC10 and US-44 AC12 (`@ui`) | `build.yaml` `back_in` | These are back in scope but do not run now. `COVERAGE.md` gives reasons, partly "step 60". | Owner accepts each, or `build.yaml` is corrected. |
| SR-38 | minor | gap | none | Q1, FOC-R70 | "Outside change shown within 2 s" has no scenario. | Add an app timing scenario, or assign it to step 60. |
| SR-39 | minor | gap | `load/perf.py` | Q1, FOC-R73, ARCHITECTURE 7 | `day`, `status`, `log` and `backend` are not timed. The KB gate delay is not added. | Time them. Add the delay or note its absence. |
| SR-40 | minor | gap | none | Q2 | No scenario sends a 3-character id prefix. | `focus show 7f3` exits 1. |
| SR-41 | minor | gap | `COVERAGE.md:132` | Q4, FOC-R75 | Failed state writes are called untestable. A read-only state folder can show them. | Old `day.json` and `settings.json` are kept and the failure is reported. |
| SR-42 | minor | traceability | several | FD4, FD5, FD14, FD15, FD17, FD18, FD19, FD21 | Missing tags: `@FD4` (US-18 AC11), `@FD5` (US-20 AC9), `@FD18` and `@FD19` (`patch_round`), `@FD21` (`patch_round.feature:54`, US-42 AC6), `@FD14` and `@FD15` (US-38, US-54). The FD17 scenario is tagged `@US-31` but hiding is US-34. | Add the tags and use `@US-34`. |
| SR-43 | minor | traceability | `COVERAGE.md` | FD2, FD4, FD16 | Line 119 calls US-30 AC8 `@wip`, but it is `@app`. The FD2 row omits US-13 AC10. Line 269 still calls the unreadable-file case open, though FD16 closes it. | Update the three entries. |

## 3. Questions for the decisions

1. What are the `settings.json` key names and units for default block, short-task limit, break length, restore window and KB write limit? What is the shape of `quadrants`?
2. Which commands settle a stale `requested` or ended entry: `day`, `status`, timer commands, or only the app? May a read store `running` to `ended`?
3. A missed slot has no CLI notice kind. Is the `slotMissed` event enough for FD19? Is the event log enough for US-31 AC5 and AC10?
4. FD13: does the board copy still win after an interrupted restore (AD-06, US-42 AC15)? In what form do reads "report" the double state?
5. FD16: which message covers `day.json`, `settings.json` and a permission error?
6. US-32 AC11: is a disarm during `requested` applied at once, or after Stint answers?
7. US-42 AC8: how does the CLI find a task whose board left `boards.json`? Without a rule, exit 2 is also defensible.
8. Should `--` end the "`--help` anywhere" rule of FD1 and FD12, as US-39 AC14 assumes?
9. Do US-04 AC14 and AC15 apply to the KB backend in run 2?
10. Should US-25 AC8 and US-31 AC9 move to `left_out`, since neither has a black-box path?

## Answers of the test writer (45b)

SR-01: fixed (the Stint stand-in accepts `start` over a `paused` or `waiting` status more than 10 minutes old)
SR-02: fixed (one copy is required only on exit 0; exit 3 requires the edit on "Errands")
SR-03: fixed (`running` is checked first, and the notice probe uses a copy of the state folder)
SR-04: fixed (status file written by rename, 6 s poll)
SR-05: rejected, because D49 freezes the run 1c core and CLI, and run 1c's suite with these key names is the regression bar (no decision names other keys)
SR-06: rejected, because US-31 AC12 (specified) already requires `focus day` to settle `arm` from Stint's status, and under D49 these are run 1c scenarios; FD19 is also proven through the app in `after_run2`
SR-07: fixed (only `permissionRefused` events added by the run are counted)
SR-08: fixed (in app runs, `waiting` also requires that no start request was sent)
SR-09: fixed (a `stintRequestFailed` event naming X is required, and AC5 requires one `retime`)
SR-10: fixed (the suite follows the app's clock from its `started` event and times the lock from that)
SR-11: fixed (US-45 and US-39 check the request the CLI sends; `COVERAGE.md` says only the I5 conformance run proves preservation)
SR-12: fixed
SR-13: fixed
SR-14: fixed
SR-15: fixed (distinct done copy, plus scenarios for reads and for repair by the next write)
SR-16: fixed
SR-17: fixed
SR-18: fixed (the title must come after `--`, also in the own scenario)
SR-19: fixed
SR-20: fixed
SR-21: fixed
SR-22: fixed
SR-23: fixed (lead is now 6 s)
SR-24: fixed
SR-25: rejected, because FD19 says "with a notice" and no decision makes the `slotMissed` event that notice; the reviewer's check depends on the owner accepting it
SR-26: fixed
SR-27: fixed
SR-28: fixed
SR-29: fixed
SR-30: fixed
SR-31: fixed
SR-32: rejected, because FD11 only equates `focus help <command>` with `focus <command> --help`, and with FD1 and FD12 ("help wins anywhere") the exit for an unknown command is left open
SR-33: fixed (noted in `COVERAGE.md`)
SR-34: fixed
SR-35: fixed
SR-36: fixed (US-04 AC14 and AC15 are now `@wip`)
SR-37: rejected as a suite change, because only the owner can change `back_in` in `build.yaml`; `COVERAGE.md` now lists each item for acceptance
SR-38: fixed (assigned to step 60 in `COVERAGE.md`)
SR-39: fixed (`day`, `status`, `log` and `backend` are timed; the missing gate delay is noted)
SR-40: fixed (accepts exit 1 or 2, because no input clearly says which applies to a 3-character start of an id)
SR-41: fixed (read-only state folder scenarios for `day.json` and `settings.json`)
SR-42: fixed
SR-43: fixed

**Dry run:** 1,768 steps checked in the scenarios that run, 0 undefined. `contract.feature` and `limits.feature` still show "failed"; both hold a Scenario Outline, the known behave quirk. The specified steps and tags match the input (0 differences).

**Counts:** specified: 282 CLI, 10 app, 2 load, 50 `@wip`, 330 `@ui`. Own: 114.

Nothing has run against a build, so the new and tightened checks are untested against real behaviour.
