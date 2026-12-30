# Build run report: Quadrant, run 1 (quadrant-quadrant-run1)

**Mon 21 Dec 2026, 23:42:54 CET.** Engine 47e6f4d.

## 1. In short

**What was built.** The shared core and the `focus` command line tool, in Swift 6. It includes the KB backend, the Stint adapter and two stand-ins. The folder backend was also built, although run 1 did not ask for it (deviation D2). The macOS app and the widget are not in run 1.

**How it scored.**

| Measure | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| All scenarios | 366 | 6 | 389 | 761 |
| All live criteria | 279 | 6 | 389 | 674 |
| Criteria of the 27 stories in run 1 scope | 279 | 6 | 41 | 326 |

**Verdict: NOT GOOD ENOUGH.**

**What it means.**

- None of the 6 failures is primarily a build bug. 3 are test bugs and 3 are spec gaps. One of the spec gap cases also shows a weakness in the build.
- The blocking criteria check cannot be met by patching this build. It counts all 674 criteria, and 348 of them belong to the app, which run 1 does not build. If every in-scope criterion passed, the result would be 326 of 674 (48.4 %), against a minimum of 90 %.
- The design review found paths to data loss by reading the code. No scenario covers them.
- The static security scanners give no evidence about the Swift code (section 5).

## 2. Results

A fix round ran. Before it: 354 passed, 16 failed, 391 not run, of 761. The after figures above include the 2 load scenarios, which passed in the load step.

### Per feature

| Feature | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| US-05 | 9 | 0 | 0 | 9 |
| US-16 | 9 | 0 | 0 | 9 |
| US-25 | 6 | 0 | 6 | 12 |
| US-27 | 11 | 0 | 0 | 11 |
| US-28 | 10 | 0 | 0 | 10 |
| US-29 | 9 | 0 | 0 | 9 |
| US-30 | 2 | 0 | 8 | 10 |
| US-31 | 11 | 0 | 2 | 13 |
| US-32 | 12 | 0 | 1 | 13 |
| US-34 | 9 | 0 | 1 | 10 |
| US-35 | 12 | 0 | 0 | 12 |
| US-36 (folder backend) | 0 | 0 | 11 | 11 |
| US-38 | 12 | 1 | 0 | 13 |
| US-39 | 14 | 0 | 0 | 14 |
| US-40 | 15 | 1 | 0 | 16 |
| US-41 | 7 | 0 | 5 | 12 |
| US-42 | 19 | 0 | 0 | 19 |
| US-43 | 8 | 0 | 4 | 12 |
| US-44 | 9 | 0 | 3 | 12 |
| US-45 | 13 | 1 | 0 | 14 |
| US-46 | 11 | 0 | 0 | 11 |
| US-47 | 9 | 0 | 0 | 9 |
| US-50 | 16 | 1 | 0 | 17 |
| US-51 | 9 | 0 | 0 | 9 |
| US-52 | 14 | 0 | 0 | 14 |
| US-53 | 11 | 0 | 0 | 11 |
| US-54 | 12 | 2 | 0 | 14 |
| 26 macOS stories (US-01 to 04, 06 to 15, 17 to 23, 26, 33, 37, 48, 49) | 0 | 0 | 348 | 348 |
| Own: contract | 44 | 0 | 0 | 44 |
| Own: integrity | 19 | 0 | 0 | 19 |
| Own: limits | 24 | 0 | 0 | 24 |
| **Total** | **366** | **6** | **389** | **761** |

### Per tag kind (tags can overlap)

| Tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| `@main` | 146 | 4 | 222 | 372 |
| `@corner` | 133 | 2 | 167 | 302 |
| `@negative` | 108 | 0 | 5 | 113 |
| `@load` | 2 | 0 | 0 | 2 |
| `@wip` | 0 | 0 | 40 | 40 |
| `@ui` | 0 | 0 | 349 | 349 |
| `@manual` | 0 | 0 | 1 | 1 |

| Rule tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| NAT-06 | 14 | 0 | 4 | 18 |
| NAT-07 | 9 | 0 | 2 | 11 |
| NAT-08 | 1 | 0 | 0 | 1 |
| NAT-09 | 95 | 1 | 13 | 109 |
| NAT-15 | 299 | 6 | 26 | 331 |
| NAT-16 | 6 | 1 | 0 | 7 |
| NAT-18 | 40 | 0 | 0 | 40 |
| NAT-19 | 0 | 0 | 1 | 1 |
| NAT-20 | 0 | 0 | 1 | 1 |

`verification.md` also lists one passing scenario for OWT-A09.

### Criteria and decisions

- **Criteria:** 279 passed, 6 failed, 389 not run, of 674.
- **Decisions as `verification.md` counts them:** 5 passed, 0 failed, 17 without a scenario, of 22.
- **Decisions by the tags in the suite:** 8 passed, 0 failed, 14 not run or not fully run, of 22.
  - Passed: FD1, FD3, FD4, Q1, Q2, Q4, Q8, Q9.
  - FD6 has 9 passed, 0 failed and 1 not run.
  - No tagged scenario: FD2, FD5, FD7, FD8, E1 to E5, Q3, Q5, Q6, Q7.
  - The two counts differ because the verification does not count the FD tags.

## 3. Failures

### Failing scenarios

| # | Scenario | Sort | Cause |
|---|---|---|---|
| F1 | US-38 AC7 (main) | Spec gap | The Garden copy keeps the duplicate id. I5 has no operation that gives a stored task a new id. |
| F2 | US-40 AC2 (main) | Test bug | The suite's KB stand-in crashes. |
| F3 | US-45 AC13 (corner) | Test bug | The step checks a line written by the suite's own stand-in. |
| F4 | US-50 AC7 (main) | Test bug | The step expects the wrong title. |
| F5 | US-54 AC2 (main) | Spec gap | The story and the CLI contract give different text. |
| F6 | US-54 AC3 (corner) | Spec gap | Same as F5. |

**F1, US-38 AC7 (AD-06).** The build sends an `update` with `fields.id`. That is its own extension of I5. The build's own stand-in honours it. The suite's stand-in ignores it and reports success.

- Step 45 raised this as its question 5. It was not answered.
- **Secondary build weakness (major, from reading `Workspace.swift`):** after the call, the build does not check that the id changed. It then adds a notice that names a new id. Against a KB command that ignores `fields.id`, the notice would be false (US-44).

**F2, US-40 AC2.** The build exits 5 with `errorClass` `exit1`. The suite's `kbfile.py` sets removed child lines to `None`, then reads them again for the next kind. This raises a `TypeError` when several kinds are cleared at once. I reproduced it by calling `apply_fields` on its own. Step 45 flagged the meaning of `fields` (SR-13), not this crash.

**F3, US-45 AC13.** The line is `- [ ] New title (added 2026-12-01 via phone) #urgent <!-- id:... -->`. On the KB backend, the KB write command writes the line (ARCHITECTURE 5.5). Here that is the suite's stand-in, and it keeps the version 0 `added` token. The step rejects exactly that form. The exact version 1 form of `via phone` is also worth fixing (gap 9).

**F4, US-50 AC7.** The step requires the title `Task X`. The Given creates the task through `World.plan`, which gives it the title `X`. The build shows `done` and `X`, which is correct.

**F5 and F6, US-54 AC2 and AC3.** The story says "open Quadrant to allow the calendar". COMMANDS 2.10 and `texts.json` say "calendar access is not granted to focus", and COMMANDS maps both criteria to that text. The build follows the contract. The suite follows the story. Step 45 raised this (question 8) and the test writer kept the scenarios. In AC2, the step "received no access request" checks nothing.

**Fuzz findings:** none. Fuzzing was skipped because there is no HTTP API. Malformed files and CLI input are covered only by scenarios.

### The fix round

- It received 16 failures. The rerun confirms that it **fixed 10** and left 6.
- **No scenario that passed before failed after it.**
- The code writer reported 13 fixed. Its own list marks 12 as fixed.
- US-38 AC7 and US-40 AC2 were reported as fixed but still fail (F1, F2). The writer said it could not reproduce the US-40 error.
- It declared US-45 AC13 and US-54 AC2 and AC3 not to be build bugs. That agrees with this report.
- It could not explain US-50 AC7. The cause is F4.

## 4. Traceability

| Share of live criteria (674) | Count | Percent |
|---|---|---|
| With a passing scenario | 279 | 41.4 % |
| With a scenario at all | 674 | 100 % |
| In a story the build's traceability marks "built" | 326 | 48.4 % |

The third figure is at story level. `TRACEABILITY.md` does not map single criteria, so it overstates coverage. For example, US-30 is marked "built" although 8 of its 10 criteria did not run. The scheduler it needs runs only in tests (D9).

**No criterion lacks a scenario.** 348 criteria have no code and no run scenario: these are the macOS stories. A further 41 in-scope criteria did not run:

- US-25 AC4 to AC8 and AC10
- US-30 AC1 to AC6, AC8 and AC10
- US-31 AC9 and AC13
- US-32 AC13
- US-34 AC7
- US-36 AC1 to AC11
- US-41 AC6 to AC10
- US-43 AC9 to AC12
- US-44 AC7, AC11 and AC12

The reasons are: no folder backend in the suite's scope, no CLI path, or no black-box test seam. The build's own tests cover some of these areas, but they are not mapped to criteria.

## 5. Quality of the build

### Quality targets

| Target | Aim | Measured | Verdict |
|---|---|---|---|
| Q1 CLI response | Each command under 500 ms, p95 of 20 runs | Slowest p95: `completed` 250 ms; writes at most 109 ms | Met |
| Q1 throughput | At least 2 commands per second; 5 writers end in success or `busy` | 12.9 reads/s, 19.2 writes/s; concurrency scenario passed | Met |
| Q1 app times | Capture, popover, launch, sort, outside change | None | Not measured: no app (NFR-13) |
| Q2 limits | AD-19 field limits and capacity | 24 passed, 0 failed, 0 not run | Met for the CLI cases tested |
| Q3 recovery | Restore from git fixture; Time Machine by hand | US-35 AC8 passed. 70c found no restore test or text in the build (NFR-06) | Partly. Time Machine not measured (manual) |
| Q4 integrity | No task lost under crash, two writers, full disk, outside change | 2 concurrency scenarios passed; fault cases only in own tests | Not proven: real KB command not run; see 70c data loss |
| Q5 design load | 10 boards of 500, 20,000 done | Load fixture passed | Met for the CLI |
| Q6 core coverage | At least 80 % lines | 88.76 % (build's own figure) | Met |
| Q6 mutation score | At least 80 % | None | Not measured: by `build.yaml` for run 1 |
| Q6 lint and complexity | No HIGH SwiftLint; complexity at most 10 | None | Not measured: SwiftLint not run; no reason given for complexity |
| Q6 strict concurrency | Passes | 0 warnings (build's claim) | Met; 70c notes it rests partly on `@unchecked Sendable` |
| Q7 idle cost | CPU, memory, wake-ups | None | Not measured: needs the running app |
| Q8 time correctness | Clock change, time zone, sleep | 5 passed, 0 failed | Met for what the CLI shows |
| Q9 offline and privacy | Works offline; only listed hosts | Offline scenario passed | Offline met; hosts and OS version not measured |

### Reuse

`REUSE.md` lists swift-argument-parser 1.8.2, CryptoKit, Foundation, EventKit, `os.Logger` and swift-testing. It lists an own JSON writer (D8).

| 70c verdict | Rules |
|---|---|
| Met | REUSE-01, REUSE-03, REUSE-04, REUSE-09 |
| Partly | REUSE-02 (own date parser and JSON code), REUSE-05 (E4 names SwiftLint; not used), REUSE-06 (no transition table; intent has no recovery), REUSE-07 (no record for the board parser, state store, log, locks or trust checks) |

### Main 70c findings (read only, not reproduced)

70c reviewed 29 rules. MUST: 4 met, 7 partly, 5 not met, 4 not applicable. SHOULD: 3 met, 6 partly.

1. After a failed stop, `focus status` can stop whatever timer is active, including one that is not Quadrant's.
2. Data can be lost. An outside edit can vanish in `complete` or `move`. An unreadable done file, `day.json` or `settings.json` is treated as empty (OWT-A10).
3. Half-done states do not heal (`done`, `boards hide`, an entry left in `requested`).
4. Test variables work in the release binary (OWT-A02).
5. Domain rules sit in the CLI front end (NAT-04).

Also not met: NAT-16 (unknown keys and unreadable entries are dropped on write) and NFR-06. NAT-18 is partly met: outside text prints raw to the terminal.

**Disagreements with the build's documents:**

- The CLI layer does hold domain logic.
- The write-ahead intent has no recovery.
- Test counts, coverage and example counts in the documents are stale.
- `QUALITY.md` timings predate the last code change. The factory's load step did measure the final build.
- `DEVIATIONS.md` omits `rename` instead of `replaceItemAt`, the missing restore test and the unchecked retry stop.

### Own tests and deviations

- **Own tests:** 83 of 83 passed, 0 failed (`BUILD-LOG.md`). Core line coverage is 88.76 %. `coverage.txt` shows 85.42 % over a wider scope. `check_coverage` did not check it (no `quality.line_coverage_min`). Mutation score was not measured.

| Deviation | Rules | What |
|---|---|---|
| D7 | BDD-02 to BDD-04, DOD-03 | The build did not run the Gherkin files |
| D8 | REUSE-02 | Own JSON writer |
| D10 | NFR-09 | No mutation score, no linter |
| D11 | NAT-10 | CLI not sandboxed (ADR-001) |
| D1 | E1, OWT-A02 | Test variables honoured in release |

D2 to D6, D9 and D12 to D16 cover scope, formats, texts and design choices.

### Security scans

| Scan | Result | Build's `SECURITY-SCAN.md` |
|---|---|---|
| Trivy, dependencies | 0 CRITICAL, 0 HIGH | 0 and 0, nothing to fix or accept. Agrees. |
| Semgrep | 4: 1 MEDIUM, 3 WARNING | Not run by the build |
| gitleaks | 10 | Trivy secret scan reported 0 |
| Opengrep | 0 | Not run |
| SonarQube | Gate OK; 0 bugs, 0 vulnerabilities, 1 code smell | Not run |

- 3 Semgrep hits are in the downloaded dependency under `.build`. 1 is in `tools/perf.py`.
- All 10 gitleaks hits are in the `.build` plugin cache. They look like false positives, but I did not inspect the values.
- The fix round added no findings.
- **Limit:** SonarQube scanned 101 lines, "from sources only" as Java. The Semgrep and Opengrep rule sets target Java, TypeScript, JavaScript and OWASP. A green result says nothing reliable about the Swift code.

## 6. Technology stack, stability, acceptance, regressions

### Technology stack

`stack.md`: **not checked**. Neither `build.yaml` nor `project.yaml` has a `technology_stack`. So there is no match and no mismatch.

### Stability

No unstable scenarios. The rerun gave the same results.

### Acceptance

**Verdict: NOT GOOD ENOUGH.** Made by the factory alone, with no hand fix recorded.

| Check | Blocking | Result | Detail |
|---|---|---|---|
| regressions | yes | met | 0 of 0 regression scenarios passed |
| server_errors | yes | not measured | no fuzz result |
| criteria | yes | NOT MET | 279 of 674 live criteria with a scenario pass all their scenarios (41.4 %, minimum 90 %); 0 have no scenario |
| stack | observed | not measured | no `technology_stack` |
| coverage | observed | not measured | no `quality.line_coverage_min` |
| interfaces | observed | not measured | nothing to compare against |
| unstable | observed | met | 0 unstable |
| security | observed | met | Semgrep 4; secrets 10; Opengrep 0; 0 new |

`acceptance.md` proposes a patch run on this build. As computed in section 1, a patch alone cannot reach 90 % while app criteria are counted. The fuzz check also cannot be measured for a component with no HTTP API. Both need a decision by a person.

**Definition of Done** (does not change the verdict):

- **Not met:** every criterion met.
- **Met:** no known bug comes back; no critical or high finding.
- **Not measured:** unit coverage, stack.
- **To confirm by the user:** the other four items.

### Known issues

| Issue | Sort | Severity | Seen how |
|---|---|---|---|
| F2, F3, F4 | Test bug | - | Scenario |
| F1, F5, F6 | Spec gap | - | Scenario |
| New id reported without check (F1) | Build bug | major | Reading |
| Outside edit or done history can be lost | Build bug | blocker | 70c, reading |
| `status` can stop another timer | Build bug | major | 70c, reading |
| Half-done states do not heal | Build bug | major | 70c, reading |
| Unknown keys and entries dropped on write (NAT-16) | Build bug | major | 70c, reading |
| Raw outside text in terminal; unchecked `boards.json` paths (NAT-18) | Build bug | major | 70c, reading |
| Test variables live in release | Spec gap (conflict, gap 3) | - | D1 |
| Domain rules in the CLI (NAT-04) | Build bug | minor | 70c, reading |
| Stale figures in build documents | Build bug | minor | 70c |
| First suite attempt failed: `APP_CLI` "not an executable file"; passed on resume | Environment (cause not established) | - | Run log |

### Regressions

- **Passed 0, failed 0, not run 0, of 0.** The register does not exist yet.
- No REG id failed. No REG id lacks a scenario.

**Candidate regressions.** No failing scenario is primarily a build bug. These build bugs were found by the suite and fixed in this run. None is in the register.

| Failing scenario (before the fix) | Right behaviour | Severity |
|---|---|---|
| Own: plain output of the writes matches the contract | `add` with a stored id says it exists and writes nothing (I5) | major |
| Own: a task block over 16 KB is refused | Exit 4 (Q2, AD-19) | minor |
| US-32 AC1 | `done` stops the timer for that task (AD-26) | major |
| US-38 AC6 | The move journal is written before the KB call (AD-06) | major |
| US-38 AC8 | A list settles identical copies (AD-06) | major |
| US-42 AC19 | The next write stores the done time (AD-13) | minor |
| US-43 AC5 | A conflict where nothing would change is success (I2, W1) | major |
| US-43 AC6 | A repeated additive edit is kept once | major |
| US-44 AC8 | A board of a newer format refuses every write | blocker |
| US-50 AC11 | Quick items of earlier days are dropped (AD-22) | minor |

**Candidate from section 3, still open:** US-38 AC7. A new id is reported only after it is confirmed as stored (major). Its scenario can pass only after gap 1 is decided.

## 7. New spec gaps

I found no decision from steps 20 to 30 on these. Several were first raised by step 45 or the build.

1. **New id on the KB backend.** Which I5 operation gives a stored duplicate a new id (US-38 AC7, AD-06)?
2. **Calendar line.** Is it the story's text or the contract's text until the phase 0 spike (US-54 AC2 and AC3)? Which one changes?
3. **Test build.** E1 and ARCHITECTURE 6.10 say release builds ignore test variables. The finish line tests the release binary. Which build do the tests use?
4. **I5 `fields`.** What do an absent key, a cleared value and an added list item look like?
5. **File formats.** What are the exact keys and shapes of `settings.json` (including quadrants), `day.json` and `boards.json`?
6. **Outside formats.** What does `stint --version` print? What is the status file's version field? What is the calendar fixture format? What are the stand-in script formats?
7. **Missing CLI outcomes.** What are the exit code and text for `focus start` on a slot of today that has ended (D5)?
8. **Missing texts.** What should be printed for exclusive options, an extra argument, a KB refusal as invalid, and a `state`, `move` or `due` that changes nothing (D6, D14 to D16)?
9. **Version 0 tokens.** How is `via <source>` written in a version 1 line?
10. **Scheduler behaviour in run 1.** Are US-30 AC1 to AC6, AC8 and AC10, US-31 AC9 and AC13, and US-32 AC13 part of run 1? No CLI command triggers them.
11. **Retime notice.** Does `focus plan` print anything when a retime or restart fails, and with which exit code (US-31 AC5 and AC10)?
12. **Removed board.** How does the CLI find its done file and answer `boardGone` (US-42 AC8)?
13. **File safety.** Are a board's file permissions kept on rewrite? Must `boards.json` paths stay inside the KB folder?
14. **Reuse in run 1.** Which products of E4 apply now, for example SwiftLint?

A separate question for whoever owns the acceptance settings: should the criteria bar count only the criteria in the run's scope?

## 8. Compared with earlier runs

`RUN.json` names no earlier run, and I saw no other Quadrant run in the runs folder. This is the first, so there is nothing to compare. The estimated agent cost was 52.40 USD at API prices. All agents used models of one family, which the run recorded as an independence warning.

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
- Machine, this run: 1.2 h of step time, agent cost 52.40 USD
- Baseline without the factory: none in build.yaml (effort_baseline), so no ratio
- Note: nobody logged hours for this component; the people lines read 0 for that reason, not because nobody worked
