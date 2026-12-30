# Build report: Quadrant, run 2 (the macOS app on top of run 1c)

## 1. In short

**Verdict: NOT GOOD ENOUGH** (`acceptance.md`). The run was made by the factory alone, with no hand fix recorded.

**What was built.** The macOS app: menu bar item and popover, detachable window, views, quick capture, handoff to Claude Code in Warp, settings, first run, and the timers that drive the core. It sits on run 1c's core, command line tool `focus`, knowledge base store and Stint adapter.

**How it scored.**

| Measure | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| All scenarios | 652 | 9 | 141 | 802 |
| Live criteria in scope | 525 | 9 | 95 | 629 |

**What it means.**
- The bar is 90 % of live criteria with all scenarios passing. The result is 525 of 629, or 83.5 %.
- Most of the shortfall is criteria that were not run, not criteria that failed. Fixing all 9 failing scenarios would give at most 534 passing criteria (84.9 %). The bar needs 567.
- So a patch on the build alone cannot reach the bar. Some criteria that are now `@manual` or `@wip` must also become testable (see section 7).
- All 9 failures are screen scenarios. No command line or load scenario failed.
- The fix round made 33 failing scenarios pass. It left 2 failing. 7 scenarios that passed before it failed after it (6 in both later runs, 1 in one).

## 2. Results

### Per feature

| Feature | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| US-01 | 10 | 0 | 3 | 13 |
| US-02 | 3 | 0 | 14 | 17 |
| US-03 | 7 | 0 | 1 | 8 |
| US-04 | 11 | 0 | 4 | 15 |
| US-05 | 9 | 0 | 0 | 9 |
| US-06 | 9 | 1 | 0 | 10 |
| US-07 | 9 | 0 | 0 | 9 |
| US-08 | 11 | 0 | 1 | 12 |
| US-09 | 25 | 0 | 0 | 25 |
| US-10 | 2 | 0 | 13 | 15 |
| US-11 | 5 | 1 | 5 | 11 |
| US-12 | 3 | 0 | 5 | 8 |
| US-13 | 12 | 0 | 2 | 14 |
| US-14 | 10 | 1 | 1 | 12 |
| US-15 | 9 | 5 | 0 | 14 |
| US-16 | 9 | 0 | 0 | 9 |
| US-17 | 16 | 0 | 7 | 23 |
| US-18 | 10 | 0 | 1 | 11 |
| US-19 | 17 | 0 | 6 | 23 |
| US-20 | 1 | 1 | 12 | 14 |
| US-21 | 4 | 0 | 6 | 10 |
| US-22 | 6 | 0 | 0 | 6 |
| US-23 (widget, out of v2) | 0 | 0 | 13 | 13 |
| US-25 | 6 | 0 | 6 | 12 |
| US-26 | 16 | 0 | 1 | 17 |
| US-27 | 11 | 0 | 0 | 11 |
| US-28 | 10 | 0 | 0 | 10 |
| US-29 | 9 | 0 | 0 | 9 |
| US-30 | 10 | 0 | 0 | 10 |
| US-31 | 12 | 0 | 1 | 13 |
| US-32 | 13 | 0 | 0 | 13 |
| US-33 | 8 | 0 | 0 | 8 |
| US-34 | 9 | 0 | 1 | 10 |
| US-35 | 12 | 0 | 0 | 12 |
| US-36 (folder backend, phase 3) | 0 | 0 | 11 | 11 |
| US-37 | 6 | 0 | 11 | 17 |
| US-38 | 12 | 0 | 1 | 13 |
| US-39 | 14 | 0 | 0 | 14 |
| US-40 | 16 | 0 | 0 | 16 |
| US-41 | 12 | 0 | 0 | 12 |
| US-42 | 19 | 0 | 0 | 19 |
| US-43 | 8 | 0 | 4 | 12 |
| US-44 | 10 | 0 | 2 | 12 |
| US-45 | 14 | 0 | 0 | 14 |
| US-46 | 11 | 0 | 0 | 11 |
| US-47 | 9 | 0 | 0 | 9 |
| US-48 | 8 | 0 | 0 | 8 |
| US-49 | 7 | 0 | 8 | 15 |
| US-50 | 17 | 0 | 0 | 17 |
| US-51 | 9 | 0 | 0 | 9 |
| US-52 | 14 | 0 | 0 | 14 |
| US-53 | 11 | 0 | 0 | 11 |
| US-54 | 14 | 0 | 0 | 14 |
| Own: CLI contract corners | 44 | 0 | 0 | 44 |
| Own: field limits and capacity | 28 | 0 | 0 | 28 |
| Own: outside writers, concurrency, offline, time | 19 | 0 | 0 | 19 |
| Own: owner decisions after run 1b | 14 | 0 | 0 | 14 |
| Own: screen reader on every main view | 13 | 0 | 1 | 14 |
| Own: data integrity and half done states | 8 | 0 | 0 | 8 |
| Own: scheduler, FD19 and FD20 | 1 | 0 | 0 | 1 |

### Per tag kind

A scenario can carry several tags, so rows overlap.

| Tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| main | 287 | 6 | 79 | 372 |
| corner | 238 | 3 | 61 | 302 |
| negative | 128 | 0 | 5 | 133 |
| ui | 244 | 9 | 116 | 369 |
| app | 11 | 0 | 0 | 11 |
| load | 2 | 0 | 0 | 2 |
| manual | 0 | 0 | 91 | 91 |
| wip | 0 | 0 | 50 | 50 |
| P1 | 240 | 1 | 43 | 284 |
| P2 | 282 | 8 | 70 | 360 |
| P3 | 3 | 0 | 27 | 30 |
| own scenarios | 127 | 0 | 1 | 128 |

All 141 scenarios that did not run are `@manual` (91) or `@wip` (50).

### Criteria

| | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| Live criteria in scope | 525 | 9 | 95 | 629 |

- All 629 have a scenario. 45 more criteria are out of the run's scope.
- Of the 95 not run, 90 are `@manual` and 5 are `@wip` (US-04 AC14 and AC15, US-25 AC8, US-31 AC9, US-43 AC12).

### Decisions

| Source | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| `verification.md` | 5 | 0 | 31 | 36 |
| Tags in the suite's results | 22 | 0 | 14 | 36 |

- `verification.md` counts only Q1, Q2, Q4, Q8 and Q9.
- The suite's results also carry passing `@FD` tags: FD1, FD3, FD4, FD6, FD9 to FD13 and FD15 to FD22.
- The verification script seems not to match `FD` ids. This is a likely tool gap to check. I did not read the script.
- No passing scenario: FD2, FD5, FD7, FD8, FD14, E1 to E5, Q3, Q5, Q6, Q7.

### Fix round (step 55)

| | Count |
|---|---|
| Failing before the round | 35 (6 command line, 29 screen) |
| Of these, passing after | 33 |
| Of these, still failing | 2 (US-11 AC5, US-14 AC11) |
| Passed before, failed after | 7 (US-06 AC10, US-15 AC2, AC3, AC6, AC10, AC12, US-20 AC7) |

- The build log lists eight fixes: popover closing, tasks both open and done (FD13), planning a done entry (FD9), event log ids (US-31 AC5 and AC10), matrix rows (US-04 AC12), settings after a failed save (US-19 AC18), the capture line (US-26 AC5), and context menus on buttons.
- No reason is recorded for leaving US-11 AC5 and US-14 AC11. The code writer's saved answer is only a note about a background command that hung.
- **The fix round broke scenarios.** Six of the seven fail in both later runs.
- The screen results also moved a lot between two runs before the fix. The test writer's `COVERAGE.md` reports 250 passed, 3 failed, 0 not run, of 253. The engine's run that fed the fix round had 224 passed, 29 failed, 0 not run, of 253. The build log traces part of this to the popover closing when another app came to the front.

## 3. Failures

None of these nine was flagged by step 45. None is caused by an unread input.

| Scenario | What happens | Sorted as | Confidence |
|---|---|---|---|
| US-11 AC5 | A change from outside wins, but no notice naming task and writer `cli:nightly` is on screen. Failed before and after the fix round. Step 60 had seen "another program" as the writer, although the log held the entry. | Build bug | Medium high |
| US-14 AC11 | "Rename…" is chosen from the quick item's menu, and the title stays "Team mtg". Before the fix round the menu item was not found at all. | Build bug | Medium: cause not traced |
| US-15 AC2 | Dragging the end of a block does not change the length. Passed before the fix round. | Build bug (fix round) | Medium: see below |
| US-15 AC3 | Same, shortening to the minimum length. | Build bug (fix round) | Medium |
| US-15 AC6 | "Change length…" is chosen from the menu, and the length does not change. | Build bug (fix round) | Medium |
| US-15 AC10 | A drop with a 30 minute snap step does not move the block. The settings window is still on screen. | Build bug (fix round) | Low: could be a test bug |
| US-15 AC12 | Dragging the end past midnight does not lengthen the entry. | Build bug (fix round) | Medium |
| US-20 AC7 | The menu read for the day view is the matrix row menu, so "Take off my day" is missing. The day menu has that item in code. | Test bug (likely) | Medium |
| US-06 AC10 | "Retry" could not be pressed in one run and passed in the next. | Unstable: test or environment more likely | Low |

**About the US-15 group.** The cause is not proven.
- The resize step takes the parent of the block's button and drags its bottom edge (`ui_day.py`, `resize_block`).
- The fix round added a context menu to that button (`DayPage.swift:309`). This may have changed which element is the parent.
- The fix round also changed when the popover closes (`Shell.swift`). In some of these failures nothing is on screen.
- Moving a block still passes (US-15 AC1, AC5, AC11, AC13).
- Before any code change, run US-15 AC2 and AC6 once by hand. That separates a harness problem from a broken resize.

**Fuzz findings.** None. The fuzz step was skipped: "no HTTP API to fuzz". The `server_errors` check is therefore "not measured". There is no `fuzz-summary.md`.

## 4. Traceability

| Share of the 629 live criteria | Count | Share |
|---|---|---|
| With a passing scenario (all passing) | 525 | 83.5 % |
| With a failing scenario | 9 | 1.4 % |
| With a scenario that was not run | 95 | 15.1 % |
| With a scenario at all | 629 | 100 % |
| With code, fully or partly, by the build's `TRACEABILITY.md` | 628 | 99.8 % |

- **No code:** US-20 AC14 (no approved reference images, D27).
- **Partly built:** US-11 AC7, US-32 AC9, US-49 AC6.
- **No scenario:** none.
- **Neither a passing scenario nor an own test: 45.** US-01 AC5; US-02 AC6, AC7, AC9, AC10, AC11, AC17; US-04 AC8, AC14, AC15; US-10 AC4, AC5, AC8, AC10, AC13, AC15; US-11 AC3, AC4, AC11; US-12 AC6, AC7; US-17 AC19; US-18 AC9; US-19 AC4; US-20 AC1, AC3 to AC10, AC12, AC14; US-21 AC2, AC3, AC6, AC7, AC8; US-26 AC15; US-37 AC11, AC12; US-49 AC13, AC14.
- The build's statuses are its own reading. It says so itself.
- The build counts 32 criteria out of scope. The verification counts 45. The difference was not reconciled.

## 5. Quality of the build

### Quality targets

| Id | Target | Measured | Verdict |
|---|---|---|---|
| Q1 | CLI under 500 ms p95; 2 sequential commands per second (provisional); 5 writers lose nothing | Suite load test: reads at most 290 ms (`completed`), writes at most 126 ms; 16.7 reads and 15.8 writes per second; the concurrent writer scenario passed | Met. The write figures use a stand-in, without the real write gate delay. |
| Q1 | Capture 1 s and 2 s; popover 1 s; launch 2 s; board sort 200 ms; outside change 2 s | Build's own figures: capture ready 28 ms, saved 303 ms; popover 29 ms; launch 124 ms; outside change 19 ms plus up to 0.3 s; sort 16 ms by CLI | Met by the build's figures only. Sort was not timed in the app. |
| Q2 | Field and capacity limits, a defined outcome beyond each | 25 tagged scenarios passed. 70c: a done file over 64 MB reads as empty; child output is unbounded | Partly |
| Q3 | RPO 1 h, RTO one working day, restore tested from a fixture git repository | US-35 AC8 passed. RPO and RTO were not measured. 70c found no restore test or recovery text in the build | Partly; RPO and RTO not measured (NFR-13) |
| Q4 | No task lost under crash, two writers, full disk, change between read and write | 17 tagged scenarios passed. Crash and full disk are covered only by own tests. 70c: an unparsed `day.json` entry is lost at the next write | Partly |
| Q5 | 10 boards of 500 tasks, one user | Load fixture answered with 0 failures | Met |
| Q6 | Core 80 % lines and 80 % mutation; no HIGH lint findings; complexity at most 10; strict concurrency | Lines 94.3 %; mutation 82.7 % (741 of 896 mutants killed, measured before the fix round); 0 concurrency warnings, 14 `@unchecked Sendable` types | Lines and mutation met. Lint and complexity not measured: no linter ran (NFR-13). |
| Q7 | At rest under 0.2 % CPU and 120 MB; timer running under 0.5 % and 2 wake-ups per second | 0.122 % and 18 MB at rest; 0.133 % and 0 wake-ups running | Met by the build's figures, taken before the last fixes. In use, up to about 290 MB for a moment. |
| Q8 | Time left within 1 s; correct after sleep, wake, restart, zone change, DST | 5 tagged scenarios passed. Sleep, wake and zone change in a running app are manual | Partly |
| Q9 | Works offline; macOS 27.0; only the listed hosts | Offline CLI scenario passed. Hosts and minimum version were not checked by the suite | Offline met for the CLI; rest not measured |

### Reuse

- `REUSE.md`: one third party package, swift-argument-parser 1.8.2. The rest is Apple frameworks. Muter is used for mutation testing only.

| Rule | 70c verdict |
|---|---|
| REUSE-01 | met |
| REUSE-02 (SHOULD) | partly: own ISO 8601 parser and date arithmetic, YAML built from strings |
| REUSE-03 | met |
| REUSE-04 | met |
| REUSE-05 | not applicable: no reuse catalogue among the inputs |
| REUSE-06 | partly: patterns named but often not where |
| REUSE-07 (MUST) | partly: `REUSE.md` has false claims and omissions |
| REUSE-09 | met |

### Main design review findings (70c)

The review read code and ran nothing.

| Level | Met | Partly | Not met | Not applicable |
|---|---|---|---|---|
| MUST (24) | 9 | 13 | 1 | 1 |
| SHOULD (10) | 4 | 5 | 0 | 1 |

1. The release app lets `QUADRANT_FOCUS_COMMAND` replace the bundled `focus`, with no test mode or trust check (OWT-A08). The app holds Calendar, Photos and Accessibility permissions.
2. Domain logic sits in both front ends (NAT-04).
3. Data can disappear without a word: the oversized done file and the unparsed `day.json` entry.
4. No recovery text and no restore test were found (NFR-06, not met).
5. Outside input can hang or crash the program: child output has no size limit, and a huge number in `boards.json` would trap (not run by the reviewer).

**Disagreements with the build's own documents.**
- The core does not hold every rule.
- EventKit does request access, although `REUSE.md` says it never does.
- Not every external command is trust checked, although `SECURITY-SCAN.md` says so.
- A board id is the board's name, so "only ids are public in logs" exposes names (NAT-11).
- D9 and D10 are out of date.
- 70c counts NAT-10 as met (ADR-001 approves no sandbox), where D29 calls it a deviation.

### Own tests, size and deviations

- **Own tests:** 255 pass by the build's report. Core line coverage 94.31 %, whole package 63.64 %. Views have no unit tests. 211 of 629 criteria have no own test.
- **Own coverage check by the engine:** not checked (no `quality.line_coverage_min`).
- **Size:** 13,722 own lines, 21.8 per criterion. No target.

| Deviation | Rules |
|---|---|
| D7, D30: Gherkin files not run by the build | BDD-02 to BDD-04, DOD-03 |
| D8: own ordered JSON writer | REUSE-02 |
| D10: run 1 had no mutation score (now out of date) | NFR-09 |
| D11, D29: no sandbox | NAT-10 (approved by ADR-001, D45) |
| D19: `NSStatusItem` instead of `MenuBarExtra` | NAT-01 |
| D27: no reference screenshots | NAT-20 |

D1 and D20 matter most. The test variables work in release builds. The build profile says a release build ignores them.

### Security scans

| Target | CRITICAL | HIGH | Tool |
|---|---|---|---|
| Dependencies | 0 | 0 | Trivy, engine run |

- The build's `SECURITY-SCAN.md` reports the same (0 and 0). It had nothing to fix or accept.
- **Semgrep:** 5 findings (1 ERROR, 1 MEDIUM, 3 WARNING). The ERROR and one WARNING are in the build's timing scripts (`tools/perf_app.py:31`, `tools/perf.py:37`). The other three are in the downloaded dependency's CI files.
- **Gitleaks:** 10 hits, all in dependency plugin cache files under `.build/`. They look like false positives. I did not open them.
- `SECURITY-SCAN.md` does not mention the Semgrep or gitleaks results.
- No new findings came from the fix round.
- **SonarQube** says "OK" but analysed only 143 lines of code. It says nothing about the Swift code.

## 6. Technology stack, stability, acceptance

### Technology stack

**Not checked.** `stack.md`: "No `technology_stack` in build.yaml or project.yaml". The build profile does describe a stack in prose, but the check did not use it. So there is neither a match nor a mismatch. The check is observed, not blocking.

### Stability

One unstable scenario, counted as failed.

| Scenario | Results | Likely cause |
|---|---|---|
| US-06 AC10 (corner) | failed, then passed | Test or environment more likely (the press on "Retry" found no button). A build cause cannot be ruled out, as popover closing changed in the fix round. |

### Acceptance

**Verdict: NOT GOOD ENOUGH.**

| Check | Blocking | Result | Detail |
|---|---|---|---|
| regressions | yes | met | 0 of 0 regression scenarios passed |
| server_errors | yes | not measured | no fuzz result |
| criteria | yes | **NOT MET** | 525 of 629 pass all scenarios (83.5 %, minimum 90 %); 0 have no scenario |
| stack | observed | not measured | no technology stack in `project.yaml` |
| coverage | observed | not measured | no line coverage minimum |
| interfaces | observed | not measured | nothing to check against |
| size | observed | not measured | 13,722 own lines, 21.8 per criterion, no target |
| unstable | observed | NOT MET | 1 unstable scenario |
| security | observed | met | Semgrep 5, secrets 10, Opengrep 0; 0 new |

The next step named there is a patch on this build, not a new full run. See section 1: the patch must also make untested criteria testable.

### Known issues

| Issue | Sorted as | Severity |
|---|---|---|
| Release app accepts `QUADRANT_FOCUS_COMMAND` without a check (70c 1) | Build bug | High |
| US-15 AC2, AC3, AC6, AC12: resizing does not work in the suite | Build bug (cause to confirm) | High |
| US-15 AC10: drop with a 30 minute snap step | Build bug, possibly test bug | Medium |
| Done file over 64 MB reads as empty; unparsed `day.json` entry is lost (70c 3) | Build bug | High |
| Child output unbounded; write to child outside the time limit; huge number in `boards.json` (70c 5) | Build bug | Medium |
| US-11 AC5: no outside-change notice naming the writer | Build bug | Medium |
| US-14 AC11: rename of a quick item has no effect | Build bug | Medium |
| US-20 AC7: wrong menu read | Test bug | n/a |
| US-06 AC10 unstable | Test or environment | n/a |
| Test variables honoured in release builds (D1, D20), against the profile and E1 | Spec gap (inputs contradict each other) | n/a |
| Screen results depend on an idle desktop: focus changes and clicks can close the popover | Environment | n/a |

### Regressions

| Passed | Failed | Not run | Total |
|---|---|---|---|
| 0 | 0 | 0 | 0 |

The register has no live regression. So no REG id failed, and none lacks a scenario. This check proves nothing yet.

**Candidate regressions: still open**

| Failing scenario | Right behaviour |
|---|---|
| US-11 AC5 | The notice names the task and the writer from the event log, and VoiceOver reads it. |
| US-14 AC11 | Renaming a quick item from its menu changes the title and keeps the slot. |
| US-15 AC2, AC3 | Dragging a block's end changes its length, snapped and not below the minimum. The stored duration does not change. |
| US-15 AC6 | "Change length…" sets the new length. |
| US-15 AC10 | A dropped block snaps to the set step. |
| US-15 AC12 | A block dragged past midnight stays on its day and shows cut at midnight. |

**Candidate regressions: found and fixed in this run**

| Scenarios | Right behaviour |
|---|---|
| Own FD13 scenarios | A task both open and done reads as done, and the next write repairs it. |
| Own FD9 scenario | Planning never moves a done entry. |
| US-31 AC5, AC10 | Stint request events name the task and board. |
| US-04 AC12 | All 501 tasks of a board can be read in the matrix. |
| US-19 AC18 | After a failed save, the setting shows the stored value. |
| US-26 AC5 | The capture box says that the default board is unticked. |
| US-04 AC2 and others | The popover stays open when another app comes to the front without a click. |

## 7. New spec gaps

These are candidates for step 30, which assigns the `R-nnn` ids. I did not check them against the findings of steps 20 to 30.

1. Should a release build ignore the test variables (E1, build profile), when the finish line tests the release program with them? Should there be a separate signed test build?
2. Which seams let a black box test see the parts that are now `@manual`: a moving clock with sleep and wake; weather, photo and network fixtures; the Warp, marker, clipboard and paste seams; calendar fixtures; system notifications; a failing file watch; timing signposts? Without them the 90 % bar is hard to reach.
3. Should US-25 AC8, US-31 AC9 and US-43 AC12 be left out? None has a black box path.
4. What are the key names and units in `settings.json` (ARCHITECTURE 6.12)?
5. What element gives the time of day on the day view, so a test can drop a task onto a time (US-13 AC3)?
6. US-06 AC2 and FOC-R15 disagree on the order of undated tasks. Which holds?
7. What should the app say when "Send to my day" hits a done entry that stays (FD9)? What should the CLI say for a task that is open and done at once (FD13)?
8. What is the text when Stint does not stop a task's timer, and must it name the task (US-32 AC9)?
9. What should the app show beyond 10 boards or 20,000 done tasks (US-45 AC11, AC12)?
10. What reason do controls show while a new task waits for its id?
11. What is VoiceOver's name for a paused timer with waiting notices, and for one notice next to a running timer?
12. When does the popover close? The specs do not say, and the answer affects how reliable the screen tests are.
13. What is the default capture board before one is chosen (ARCHITECTURE 6.12 against US-26 AC5)?
14. Is the `slotMissed` event the notice that FD19 asks for?
15. Is the folder backend in or out? The profile says not built, but it exists and the app offers it (D2, D21).
16. Who approves the reference images, and in which run (US-20 AC14, D27)?

## 8. Compared with earlier runs

- The build profile names run 1c as the base, recorded as **GOOD ENOUGH**, with the figure "283 of 285". It gives no split into failed and not run, so I do not read it as a pass count. I could not read run 1c's reports (blocked by a deny rule).
- Run 2 is much larger: 802 scenarios, with the app added. The two scores are not like for like.
- Run 1c's command line behaviour was frozen. In run 2, no command line scenario failed (406 passed, 0 failed, 396 not run by that command, of 802). The 396 are mostly screen scenarios that run separately.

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
- Machine, this run: 6.3 h of step time, agent cost 110.06 USD
- Baseline without the factory: none in build.yaml (effort_baseline), so no ratio
- Note: nobody logged hours for this component; the people lines read 0 for that reason, not because nobody worked
