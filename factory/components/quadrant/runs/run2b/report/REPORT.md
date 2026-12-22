# Build report: Quadrant, run 2b (patch of run 2, the macOS app)

## 1. In short

**Verdict: GOOD ENOUGH** (`acceptance.md`). The run is recorded as made by the factory alone, with no hand fix.

**What was built.** This is a patch on run 2's macOS app, which sits on run 1c's core, `focus` CLI and stores. It adds the test seams of decisions E6 to E10 and E13, and the hour labels of FD23. The UI writer also automated the screen criteria these unlock.

**How it scored.**

| Measure | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| Scenarios, engine figures | 693 | 15 | 94 | 802 |
| Live criteria in scope, engine figures | 566 | 15 | 48 | 629 |
| Scenarios, both runs of this build | 701 | 7 | 94 | 802 |
| Live criteria, both runs of this build | 574 | 7 | 48 | 629 |

**Read this before using the engine figures.**
- The 8 "unstable" scenarios are not unstable. `verify.py` also read old result files left in `tests/work/reports/`.
- In both runs of this build (`ui.json` and `rerun/ui.json`) those 8 passed.
- The third and fourth rows leave the old files out. I computed them with the engine's own merge function. The official reports are unchanged.

**What it means.**
- The bar is 90 % of live criteria passing. The engine's 566 of 629 is 89.98 %, which it rounds to 90.0 %. It therefore counts as met with no margin. On this build's own two runs it is 91.3 %.
- Of the 7 real failures, I sort 5 as test bugs and 2 as likely build bugs.
- The design review found serious problems that no scenario tests. The first is that test hooks are live in the release app.

## 2. Results

Tables in this section use the engine figures, so the 8 count as failed.

### Per feature

| Feature | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| US-02 | 8 | 3 | 6 | 17 |
| US-04 | 11 | 0 | 4 | 15 |
| US-08 | 11 | 0 | 1 | 12 |
| US-10 | 8 | 2 | 5 | 15 |
| US-11 | 9 | 1 | 1 | 11 |
| US-13 | 13 | 1 | 0 | 14 |
| US-14 | 10 | 1 | 1 | 12 |
| US-15 | 9 | 5 | 0 | 14 |
| US-18 | 10 | 1 | 0 | 11 |
| US-19 | 19 | 0 | 4 | 23 |
| US-20 | 1 | 1 | 12 | 14 |
| US-21 | 5 | 0 | 5 | 10 |
| US-23 (widget, out of v2) | 0 | 0 | 13 | 13 |
| US-25 | 6 | 0 | 6 | 12 |
| US-26 | 16 | 0 | 1 | 17 |
| US-31 | 12 | 0 | 1 | 13 |
| US-34 | 9 | 0 | 1 | 10 |
| US-36 (folder backend, phase 3) | 0 | 0 | 11 | 11 |
| US-37 | 10 | 0 | 7 | 17 |
| US-38 | 12 | 0 | 1 | 13 |
| US-43 | 8 | 0 | 4 | 12 |
| US-44 | 10 | 0 | 2 | 12 |
| US-49 | 8 | 0 | 7 | 15 |
| Own: screen reader on every main view | 13 | 0 | 1 | 14 |

These features had every scenario pass, with 0 failed and 0 not run (passed out of total):

- US-01 (13 of 13), US-03 (8 of 8), US-05 (9 of 9), US-06 (10 of 10), US-07 (9 of 9), US-09 (25 of 25), US-12 (8 of 8)
- US-16 (9 of 9), US-17 (23 of 23), US-22 (6 of 6), US-27 (11 of 11), US-28 (10 of 10), US-29 (9 of 9), US-30 (10 of 10)
- US-32 (13 of 13), US-33 (8 of 8), US-35 (12 of 12), US-39 (14 of 14), US-40 (16 of 16), US-41 (12 of 12), US-42 (19 of 19)
- US-45 (14 of 14), US-46 (11 of 11), US-47 (9 of 9), US-48 (8 of 8), US-50 (17 of 17), US-51 (9 of 9), US-52 (14 of 14), US-53 (11 of 11), US-54 (14 of 14)
- Own: CLI contract (44 of 44), limits (28 of 28), outside writers (19 of 19), owner decisions (14 of 14), data integrity (8 of 8), scheduler (1 of 1)

### Per tag kind

A scenario can carry several tags, so rows overlap.

| Tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| main | 310 | 8 | 54 | 372 |
| corner | 256 | 7 | 39 | 302 |
| negative | 128 | 0 | 5 | 133 |
| ui | 285 | 15 | 69 | 369 |
| app | 11 | 0 | 0 | 11 |
| load | 2 | 0 | 0 | 2 |
| manual | 0 | 0 | 44 | 44 |
| wip | 0 | 0 | 50 | 50 |
| P1 | 252 | 1 | 31 | 284 |
| P2 | 306 | 11 | 43 | 360 |
| P3 | 8 | 3 | 19 | 30 |
| own scenarios | 127 | 0 | 1 | 128 |

All 94 scenarios that did not run are `@manual` (44) or `@wip` (50).

### Criteria

- **Engine figures:** 566 passed, 15 failed, 48 not run, of 629.
- **This build's runs:** 574 passed, 7 failed, 48 not run, of 629.
- All 629 have a scenario. 45 more criteria are out of the run's scope.
- Of the 48 not run, 43 are `@manual` and 5 are `@wip` (US-04 AC14 and AC15, US-25 AC8, US-31 AC9, US-43 AC12).

### Decisions

| Source | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| `verification.md` | 5 | 0 | 40 | 45 |
| Tags in the results | 21 | 0 | 24 | 45 |

- `verification.md` counts only Q1, Q2, Q4, Q8 and Q9. `verify.py` matches only `D`, `E` and `Q` ids, so it misses every `FD` tag.
- By tags, these also pass: FD1, FD3, FD4, FD9 to FD13 and FD15 to FD22.
- FD6 is partly run (9 passed, 0 failed, 1 not run, of 10). I count it as not run.
- Not run or untagged: FD2, FD5 to FD8, FD14, FD23, E1 to E13, Q3, Q5, Q6, Q7. Several seams (E6 to E10) are used by passing scenarios but carry no tag.

### Fix round (step 55)

| | Count |
|---|---|
| Failing before the round | 35 (1 command line, 34 screen) |
| Passing after | 28 |
| Still failing | 7 |
| Passed before the round and failed after it | 0 |

- **What it did:** it built the clock, network, handoff, calendar and notification seams and the hour labels. It also fixed a double weather request at wake, and a missing outside-change notice.
- **Left failing:** US-02 AC10, AC13 and AC15, US-10 AC3 and AC15, US-11 AC5, US-18 AC9.
- **Why they were left:** they were not left on purpose. The code writer reported 34 fixed and 1 "not a build bug" (US-52 AC8). The Mac was locked, so the writer could not see any window. Of the 34, 27 pass and 7 fail.
- US-52 AC8 now passes too. No code change was made for it.
- **No fix broke a scenario.** No scenario that passed before the round fails in either later run.
- **Suite history:** `RUNLOG.md` records a reseal. The UI writer of a first, stopped attempt at run 2b had changed three test files. The log calls them test side changes.

## 3. Failures

### The 7 scenarios that fail in both runs

Step 45 flagged none of them. None is caused by an unread input, except US-11 AC5, where the suite did not follow ARCHITECTURE 5.10. Causes come from reading results and code. I ran no app.

| Scenario | What happens | Sorted as | Confidence |
|---|---|---|---|
| US-02 AC10 | The step waits in real time for midnight and stops with "test error: the clock is 58 s short". It should jump with the E6 clock seam. The app's behaviour was never reached. | Test bug | High |
| US-02 AC13 | Same helper: "test error: the clock is 1797 s short" of 10:30. | Test bug | High |
| US-02 AC15 | An oversized weather answer arrives. The tile keeps the old weather but shows no "as of 09:30". The failed flag lives in `@ObservationIgnored var extras` (`AppModel.swift:147`), so setting it likely does not redraw the tile. | Build bug | Medium |
| US-10 AC3 | The text "Starting Claude Code…" is on screen, but no button of that name is found. The busy button (`ItemPage.swift:170`) seems not to be exposed as a button. | Build bug | Low to medium: timing in the test is not ruled out |
| US-10 AC15 | The step looks for "Back" as a button. The control is a link, and other steps press it as `AXLink` (`ui_item.py:125`). The 8,000 character check was never reached. | Test bug | High |
| US-11 AC5 | The suite writes a log line with event `updated`. ARCHITECTURE 5.10 has no such class; a write is `write`, and the app reads only that. So `cli:nightly` cannot be found. | Test bug | High for the writer name |
| US-18 AC9 | The app shows "Focus, 10 min left". The check takes the first clock-like text, which is now the FD23 hour label "00:00", and fails. | Test bug | High |

**Open point on US-11 AC5.** The screen shows no outside-change notice at all. An unknown writer should still give a notice saying "another program". Correcting the log line may not be enough. This could be a second, build-side bug.

### The 8 scenarios the engine counts as unstable

US-13 AC12, US-14 AC11, US-15 AC2, AC3, AC6, AC10, AC12 and US-20 AC7. Their cause is the verification tool (section 6). They passed in both runs of this build.

### Fuzz findings and runtime errors

- **Fuzz:** none. The step was skipped ("no HTTP API to fuzz"), so there is no `fuzz-summary.md`. `server_errors` is "not measured".
- **Runtime errors:** there is no `runtime-errors.md`, and no log was read. Nothing can be said about errors or warnings at run time.

## 4. Traceability

| Share of the 629 live criteria | Engine figures | This build's runs |
|---|---|---|
| With a passing scenario (all passing) | 566 (90.0 %) | 574 (91.3 %) |
| With a scenario at all | 629 (100 %) | 629 (100 %) |
| With code, fully or partly, by the build's `TRACEABILITY.md` | 628 | 628 |

- **No code:** US-20 AC14 (no approved reference images, D27).
- **Partly built:** US-11 AC7, US-32 AC9, US-49 AC6.
- **No scenario:** none.
- **Neither a passing scenario nor an own test (32, on this build's runs):**
  - US-02 AC6, AC7, AC9, AC10, AC17
  - US-04 AC8, AC14, AC15
  - US-10 AC8, AC10, AC13, AC15
  - US-11 AC4; US-18 AC9
  - US-20 AC1, AC3 to AC6, AC8 to AC10, AC12, AC14
  - US-21 AC2, AC3, AC7, AC8
  - US-26 AC15; US-37 AC11; US-49 AC13, AC14
- The build's statuses are its own reading, and it says so.
- The build counts 32 criteria out of scope; the verification counts 45. I did not reconcile the two.

## 5. Quality of the build

### Quality targets

| Id | Target | Measured | Verdict |
|---|---|---|---|
| Q1 | CLI under 500 ms p95; 2 sequential commands per second (provisional); 5 writers lose nothing | Suite load test: reads at most 241 ms (`completed`), writes at most 105 ms (`add`); 20.4 reads and 19.4 writes per second; 0 failed commands | Met. Writes use a stand-in without the real write gate delay. |
| Q1 | Capture 1 s and 2 s; popover 1 s; launch 2 s; board sort 200 ms; outside change 2 s | Build's figures: capture ready 28 ms, saved 303 ms; popover 29 ms; launch 124 ms; outside change 19 ms plus up to 0.3 s; sort 16 ms by CLI | Met by the build's figures only. Taken before the second fix round. Sort not timed in the app (NFR-13). |
| Q2 | Field and capacity limits, with a defined outcome beyond each | 25 tagged scenarios passed. 70c: some outside files and child output have no size cap | Partly |
| Q3 | RPO 1 h, RTO one working day, restore tested | US-35 AC8 passed. 70c found no restore test or recovery text | Partly. RPO and RTO not measured (NFR-13). |
| Q4 | No task lost under crash, two writers, full disk, change in between | 17 tagged scenarios passed. 70c: an unparsed `day.json` entry is lost at the next write | Partly |
| Q5 | 10 boards of 500 tasks, one user | Full load fixture, 0 failures | Met |
| Q6 | Core 80 % lines and 80 % mutation; no HIGH lint findings; complexity at most 10; strict concurrency | Lines 94.37 %; mutation 82.7 % (741 of 896 killed, measured before the fix rounds); 0 concurrency warnings | Lines and mutation met. Lint and complexity not measured: no linter ran (NFR-13). |
| Q7 | At rest under 0.2 % CPU and 120 MB; timer running under 0.5 % and 2 wake-ups per second | 0.122 % and 18 MB at rest; 0.133 % and 0 wake-ups with a timer | Met by the build's figures, taken before the last fixes. In use, up to about 290 MB for a moment. |
| Q8 | Time left within 1 s; right after sleep, wake, restart, zone change, DST | 5 tagged scenarios passed. US-18 AC9 fails through a test bug | Partly proven |
| Q9 | Works offline; macOS 27.0; only the listed hosts | Offline CLI scenario passed | Offline met for the CLI. Hosts and minimum version not measured by the suite. |

### Reuse

`REUSE.md`: one third party package, swift-argument-parser 1.8.2. The rest is Apple frameworks. Muter is used for mutation testing only.

| Rule | 70c verdict |
|---|---|
| REUSE-01 | met |
| REUSE-02 (SHOULD) | partly: own date parser, date arithmetic and YAML quoting |
| REUSE-03 | met |
| REUSE-04 | met |
| REUSE-05 (SHOULD) | partly: no catalogue; E4 names SwiftLint, which was not used |
| REUSE-06 (SHOULD) | partly: no transition table for the arm states |
| REUSE-07 (MUST) | partly: `REUSE.md` has a wrong calendar row and omissions |
| REUSE-09 | met |

### Main design review findings (70c)

The review read code and ran nothing. It reviewed 34 rules: 13 met, 15 partly, 5 not met, 1 not applicable.

1. **Test hooks are live in the release app** (OWT-A02 not met). `QUADRANT_FOCUS_COMMAND` runs any program with no trust check. Other variables answer file panels and write task text to any path.
2. **`day.json` loses data it does not understand** (NAT-16 not met).
3. **The folder backend is offered to the user** although the profile says it is not built (PRIN-02 not met).
4. **Domain logic sits in both front ends** (NAT-04 partly).
5. **The build's records are wrong in places.**

Also not met: NFR-06 (no recovery targets or restore test) and NAT-10 (no sandbox, accepted by ADR-001).

**Disagreements with the build's own documents.**
- D1 and D20 call the live test variables harmless. 70c calls this a security finding.
- `SECURITY-SCAN.md` does not mention the hooks.
- `ARCHITECTURE.md` says the CLI layer and `AppModel` hold no domain rules. Both do.
- `REUSE.md` says calendar access is never requested; it is. It also lists date parsing as reused; it is hand-written.
- `QUALITY.md` quotes a run 1 timing for the matrix sort.
- D35 (ad hoc signing) looks out of date.

### Own tests and deviations

- **Own tests:** 274 passed, 0 failed (165 core, 72 app, 37 CLI), by the build's report.
- **Coverage:** core lines 94.37 %, whole package 64.67 %. Views have no unit tests. 211 of 629 criteria have no own test.
- **Engine coverage check:** not checked (no `quality.line_coverage_min`).
- **Size:** 13,964 own lines, 22.2 per criterion. No target.

| Deviation | Rules |
|---|---|
| D1, D20: test variables work in release builds | Against E1 and the build profile |
| D2, D21: folder backend built and selectable | PRIN-02 (70c) |
| D7, D30: Gherkin files not run by the build | BDD-02 to BDD-04, DOD-03 |
| D8: own JSON writer | REUSE-02 |
| D10: no mutation score in run 1 (out of date) | NFR-09 |
| D11, D29: no sandbox | NAT-10 (ADR-001, D45) |
| D19: `NSStatusItem` instead of `MenuBarExtra` | NAT-01 |
| D27: no reference screenshots | NAT-20 |

### Security scans

| Target | CRITICAL | HIGH |
|---|---|---|
| Dependencies (Trivy, engine) | 0 | 0 |

- `SECURITY-SCAN.md` reports the same 0 and 0, so it had nothing to fix or accept.
- **Semgrep:** 5 findings (1 ERROR, 1 MEDIUM, 3 WARNING). The ERROR (`tools/perf_app.py:31`) and one WARNING (`tools/perf.py:37`) are in the build's timing scripts. The other 3 are in the downloaded dependency's CI files.
- **Gitleaks:** 10 hits, all in two plugin cache files under `.build/`. They are probably false positives; I did not open them.
- `SECURITY-SCAN.md` mentions neither scan's results.
- The fix round added no findings.
- **SonarQube** says OK but analysed only 143 lines. It says nothing about the Swift code.

## 6. Technology stack, stability, acceptance

### Technology stack

**Not checked.** `stack.md`: "No `technology_stack` in build.yaml or project.yaml". The build profile describes a stack in prose, but the check does not use it. There is neither a match nor a mismatch. The check does not block.

### Stability

The 8 scenarios below are listed as unstable ("failed, then passed") and counted as failed.

| Scenario | Likely cause |
|---|---|
| US-13 AC12 | Neither test nor build: old result file |
| US-14 AC11 | Neither test nor build: old result file |
| US-15 AC2 | Neither test nor build: old result file |
| US-15 AC3 | Neither test nor build: old result file |
| US-15 AC6 | Neither test nor build: old result file |
| US-15 AC10 | Neither test nor build: old result file |
| US-15 AC12 | Neither test nor build: old result file |
| US-20 AC7 | Neither test nor build: old result file |

**How it happens.**
- `verify.py` reads every `*.json` in `tests/work/reports/` (line 114), and the last real result wins (line 60).
- `ui.previous-round.json` sorts after `ui.json`. Its 9 failures are exactly the 9 that run 2 reported.
- So the "first run" for those screen scenarios was an earlier build's result.

**What to do.** Move the old files out of `reports/` and run the verification again. No new build or test run is needed. The `FD` matching in section 2 should be fixed at the same time.

### Acceptance

**Verdict: GOOD ENOUGH.**

| Check | Blocking | Result | Detail |
|---|---|---|---|
| regressions | yes | met | 0 of 0 regression scenarios passed |
| server_errors | yes | not measured | no fuzz result |
| criteria | yes | met | 566 of 629 live criteria with a scenario pass all their scenarios (90.0 %, minimum 90 %); 0 have no scenario |
| stack | observed | not measured | no technology stack in `project.yaml` |
| coverage | observed | not measured | no line coverage minimum |
| interfaces | observed | not measured | nothing to check against |
| size | observed | not measured | 13,964 own lines, 22.2 per criterion, no target |
| runtime_errors | observed | not measured | no container log read |
| unstable | observed | NOT MET | 8 unstable scenarios |
| security | observed | met | Semgrep 5, secrets 10, Opengrep 0; 0 new |

### Known issues

| Issue | Sorted as | Severity |
|---|---|---|
| Release app accepts test hooks, including `QUADRANT_FOCUS_COMMAND` (70c 1) | Build bug | High |
| Unparsed `day.json` entries and unknown values are lost on write (70c 2) | Build bug | High |
| Folder backend offered in first run and settings (70c 3) | Build bug (the frozen CLI also offers it: owner question) | Medium |
| Limits missing on some outside files and child output; a time limit does not cover grandchildren (70c) | Build bug | Medium |
| US-02 AC15: no "as of" line after a rejected weather answer | Build bug | Medium |
| US-10 AC3: busy state not exposed as a button | Build bug (to confirm) | Medium |
| US-11 AC5: no outside-change notice visible at all | Open: possible build bug behind the test bug | Medium |
| US-02 AC10, AC13: waits instead of moving the clock | Test bug | n/a |
| US-10 AC15: link looked up as a button | Test bug | n/a |
| US-11 AC5: log event `updated` instead of `write` | Test bug | n/a |
| US-18 AC9: hour label read as time left | Test bug | n/a |
| Test variables in release builds (D1, D20), against E1 and the profile | Spec gap: the inputs contradict each other | n/a |
| 8 false "unstable" results; `FD` decisions not counted | Environment (factory tooling) | n/a |
| Placed build signed ad hoc because the Mac was locked (D35); 70c sees a real signature now | Environment | n/a |

### Regressions

| Passed | Failed | Not run | Total |
|---|---|---|---|
| 0 | 0 | 0 | 0 |

The register has no live regression. No REG id failed, and none lacks a scenario. This check proves nothing yet.

**Candidate regressions**

| Failing scenario | Right behaviour |
|---|---|
| US-02 AC15 | After a weather answer that counts as unavailable, the tile keeps the last weather and shows its time. |
| US-10 AC3 | Right after the press, the send button is a disabled button named "Starting Claude Code…". |

The 70c build bugs have no failing scenario. Each needs a scenario before it can join the register.

## 7. New spec gaps

These are candidates for step 30, which assigns the `R-nnn` ids. I did not check them against the findings of steps 20 to 30.

1. Should a release build ignore the test variables (E1), when the finish line tests the release program with them? Should there be a separate test build?
2. How can a test tell which photo is shown (US-02 AC5 to AC7, AC17)?
3. In E7, how is the Wikimedia picture faked while photo access is refused, and which field holds the image URL (US-02 AC9, AC16)?
4. In E8, how does a test refuse the paste, put another app in front, or hold other clipboard text? Which record lines show a clipboard clear and file deletion, and what are their fields?
5. In E9, how is the default calendar marked, and is `events[].calendar` an id or a name?
6. Which seam records the app's file access, and which gives the app a `focus` stand-in (US-08 AC12, US-37 AC11, US-44 AC12)?
7. What are the key names and units in `settings.json` (ARCHITECTURE 6.12)?
8. Should US-25 AC8, US-31 AC9 and US-43 AC12 be left out? None has a black box path.
9. Is the `slotMissed` event the notice that FD19 asks for?
10. US-06 AC2 and FOC-R15 disagree on the order of undated tasks. Which holds?
11. What should the app say when "Send to my day" meets a done entry that stays (FD9)? What should the CLI say for a task that is open and done at once (FD13)?
12. What texts are needed when Stint does not stop a timer (US-32 AC9), beyond 10 boards or 20,000 done tasks (US-45 AC11, AC12), for controls waiting for a new id, and for notices next to a timer (D32)?
13. When does the popover close? The specs do not say, and it affects the screen tests.
14. What is the default capture board before one is chosen (ARCHITECTURE 6.12 against US-26 AC5)?
15. Is the folder backend in or out? The profile says not built, but the app offers it.
16. Who approves the reference images, and when (US-20 AC14, D27)?

## 8. Compared with earlier runs

**Run 2** (the base of this patch) was NOT GOOD ENOUGH.

| Run | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| Run 2, scenarios | 652 | 9 | 141 | 802 |
| Run 2b, engine figures | 693 | 15 | 94 | 802 |
| Run 2b, this build's runs | 701 | 7 | 94 | 802 |
| Run 2, criteria | 525 | 9 | 95 | 629 |
| Run 2b, engine figures, criteria | 566 | 15 | 48 | 629 |
| Run 2b, this build's runs, criteria | 574 | 7 | 48 | 629 |

- Most of the gain comes from 47 criteria moving from `@manual` to automated, made possible by E6 to E13 and FD23.
- Of run 2's 9 failures, 8 pass in this build. US-11 AC5 still fails.
- US-06 AC10, unstable in run 2, passed in both runs here.

**Run 1c** is recorded as GOOD ENOUGH with "283 of 285". The record gives no split into failed and not run, so I do not read it as a pass count. In this run, no command line scenario failed.

## AI use

Added by the engine (pipeline/run.py), not by an agent. Classification provisional, to confirm against the AI@EC risk-level guidance.

- EU AI Act tier of the system built: minimal
- Data level fed to AI: 1 (Publicly available (PA))
- Providers: anthropic-api (external-corporate)
- Models used by the agent steps: default, sonnet
- Confirmed by: Barry Nauta, 21 Dec 2026
- Last human eye: this report and the build are AI output until a person has checked them (CNECT condition 6).

© European Union 2026. Some content was created using Claude Code (Anthropic, models sonnet).

## Effort

Added by the engine (pipeline/effort.py), not by an agent. People log their own hours (`./factory effort`); the machine's time and cost come from RUN.json.

- People, specifications (shared by every run of the component): 0 h in 0 entries
- People, this run: 0 h in 0 entries
- Machine, this run: 5.3 h of step time, agent cost 115.09 USD
- Baseline without the factory: none in build.yaml (effort_baseline), so no ratio
- Note: nobody logged hours for this component; the people lines read 0 for that reason, not because nobody worked
