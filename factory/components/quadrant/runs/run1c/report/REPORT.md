# Build run report: Quadrant, run 1c (quadrant-quadrant-run1c)

**Tue 22 Dec 2026 02:42:47 CET.** Patch round 2 on the baseline of run 1. Engine f5c2c27.

## 1. In short

**What was built.** The shared core and the `focus` command line tool, in Swift 6, with the KB backend, the Stint adapter and two stand-ins. The folder backend was also built, although run 1 did not ask for it (D2). The macOS app and the widget are out of scope.

**How it scored.**

| Measure | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| All scenarios | 387 | 4 | 389 | 780 |
| Live criteria in the run's scope | 283 | 1 | 1 | 285 |
| All live criteria | 283 | 1 | 390 | 674 |

**Verdict: GOOD ENOUGH** (`acceptance.md`).

**What it means.**

- None of the four failures is a proven build bug. Two turn on an open reading of FD18. One is a scenario that FD14 leaves out. One is unstable, most likely because of the test harness.
- **The fix round fixed 2 of the 5 failures it was given, not 4 as its answer says.** Both FD18 scenarios still fail.
- The design review finds, by reading the code, paths to half-done or overwritten state, lost day plan data and crashes on input. The verdict does not look at these.

## 2. Results

The API suite and the load step are combined. The unstable scenario counts as failed.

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
| US-40 | 16 | 0 | 0 | 16 |
| US-41 | 7 | 0 | 5 | 12 |
| US-42 | 19 | 0 | 0 | 19 |
| US-43 | 8 | 0 | 4 | 12 |
| US-44 | 9 | 0 | 3 | 12 |
| US-45 | 14 | 0 | 0 | 14 |
| US-46 | 11 | 0 | 0 | 11 |
| US-47 | 9 | 0 | 0 | 9 |
| US-50 | 17 | 0 | 0 | 17 |
| US-51 | 9 | 0 | 0 | 9 |
| US-52 | 13 | 1 | 0 | 14 |
| US-53 | 11 | 0 | 0 | 11 |
| US-54 | 14 | 0 | 0 | 14 |
| 26 macOS stories | 0 | 0 | 348 | 348 |
| Own: contract | 44 | 0 | 0 | 44 |
| Own: outside writers, concurrency, offline, time | 19 | 0 | 0 | 19 |
| Own: limits | 24 | 0 | 0 | 24 |
| Own: data integrity (patch round 1) | 8 | 0 | 0 | 8 |
| Own: owner decisions (patch round 2) | 9 | 2 | 0 | 11 |
| **Total** | **387** | **4** | **389** | **780** |

### Per tag kind (tags can overlap)

| Tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| `@main` | 149 | 1 | 222 | 372 |
| `@corner` | 134 | 1 | 167 | 302 |
| `@negative` | 119 | 2 | 5 | 126 |
| `@load` | 2 | 0 | 0 | 2 |
| `@wip` | 0 | 0 | 40 | 40 |
| `@ui` | 0 | 0 | 349 | 349 |
| `@manual` | 0 | 0 | 1 | 1 |

| Rule tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| NAT-06 | 16 | 0 | 4 | 20 |
| NAT-07 | 9 | 0 | 2 | 11 |
| NAT-08 | 1 | 0 | 0 | 1 |
| NAT-09 | 96 | 0 | 13 | 109 |
| NAT-15 | 303 | 2 | 26 | 331 |
| NAT-16 | 8 | 0 | 0 | 8 |
| NAT-18 | 40 | 0 | 0 | 40 |
| NAT-19 | 0 | 0 | 1 | 1 |
| NAT-20 | 0 | 0 | 1 | 1 |
| OWT-A09 | 1 | 0 | 0 | 1 |

### Criteria and decisions

- **Criteria in scope:** 283 passed, 1 failed (US-52 AC8), 1 not run (US-44 AC11, `@ui` only), of 285.
- **Decisions as `verification.md` counts them:** 4 passed, 1 failed (Q4), 30 without a scenario, of 35. This count does not pick up the `FD` tags.
- **Decisions by the tags in the suite:** 15 passed, 2 failed, 18 not run or not fully run, of 35.
  - Passed: FD1, FD3, FD4, FD9 to FD13, FD16, FD17, FD19, Q1, Q2, Q8, Q9.
  - Failed: FD18, Q4.
  - FD6: 9 scenarios passed, 0 failed, 1 not run.
  - No tagged scenario: FD2, FD5, FD7, FD8, FD14, FD15, FD20, FD21, E1 to E5, Q3, Q5, Q6, Q7.

## 3. Failures

### Failing scenarios

**1 and 2. "move after an outside edit between its two writes is a conflict and loses nothing", and the same for `done`. Spec gap.** (FD18, Q4, FOC-R75, FOC-R30, AD-06)

- **What happens.** The setup runs `focus move` (or `done`) once. The KB stand-in stops after the first write, and `focus` exits 5. Another program then edits the source board. The user's second `focus move` (or `done`) exits 0. The scenario expects exit 3, with the edit still on the source board.
- **Why.** The edit happens before the second command reads the task. Its hash therefore matches. The suite's stand-in then finishes the interrupted write and keeps the edit in the target or done file.
- **The open question.** FD18 says "exit 3, nothing lost, user runs it again". It does not say that the run after a crashed command must also refuse. The scenario takes that reading. The suite's own stand-in implements "the outside change wins" (FOC-R30).
- **Is data lost?** The second new scenario step did not run. The patch round 1 scenarios with the same setup accept either outcome, and both pass. So the edit is not dropped.
- If the owner says the second run must refuse, this becomes a build bug of major severity. The build keeps a move journal and could detect the case.
- **The fix round did not fix these.** Its explanation was that the suite's command does not compare `expect`. The stand-in does compare it. The build's new tests place the edit during a command, not between two commands. The undo the build added (move back, or restore) is not exercised by these scenarios.

**3. US-38 AC7 (main). Test bug (scope not applied).** (AD-06, FOC-R02, FD14)

- The scenario expects a new id for the duplicate on "Garden". It keeps the old one.
- FD14 leaves US-38 AC7 out on the KB backend, and `build.yaml` lists it under `scope.left_out`. The criterion is not counted, but the suite still runs its scenario. It should be skipped.
- The build follows FD14 (D17): it lists both copies with a notice.
- Step 45 had asked how the KB backend can do US-38 AC6 to AC8 (question 5). FD14 has now answered it.

**4. US-52 AC8 (corner). Unstable, likely a test bug.** (FOC-R83)

- It passed before the fix round, failed in the run after it ("waited on the terminal"), and passed in the second run.
- The failing step took about 17 ms. The harness timeout is 15 s. So this was not a real wait.
- In `support/world.py` (`run_tty`), the read loop stops at end of output and then kills the process at once if it has not yet exited. The harness should wait for the process first.

**Fuzz findings:** none. Fuzzing was skipped because there is no HTTP API. `server_errors` is not measured.

### The fix round

It received 5 failures.

| Scenario | Result after the fix | Note |
|---|---|---|
| US-32 AC11 | Fixed | Build bug. A regression from the FD19 change earlier in this patch round |
| US-32 AC12 | Fixed | Same cause |
| move after an outside edit between its two writes | Still fails | The fix round reports it as fixed |
| done after an outside edit between its two writes | Still fails | The fix round reports it as fixed |
| US-38 AC7 | Still fails | Left on purpose, correctly (FD14) |

One scenario that passed before failed in the first run after the fix: US-52 AC8. It passed again in the second run. The cause is more likely the harness than the fix.

## 4. Traceability

| Share of criteria | Of 285 in scope | Of 674 live |
|---|---|---|
| With a passing scenario | 283 (99.3 %) | 283 (42.0 %) |
| With a scenario at all | 285 (100 %) | 674 (100 %) |
| In a story that `TRACEABILITY.md` marks "built" | 285 (100 %) | 326 (48.4 %) |

- The third row is at story level. `TRACEABILITY.md` does not map single criteria, so it can overstate coverage. US-30 is marked built, but 8 of its scenarios did not run. Its scheduler runs only in tests (D9).
- **No live criterion lacks a scenario.** The criteria of the macOS stories have no code and no scenario that ran.
- 41 criteria of in-scope stories are left out by `scope.left_out` (owner decision of 21 Dec 2026): the folder backend, the app's scheduler, missing test seams and US-38 AC7.
- US-44 AC11 is in scope but needs the app.

## 5. Quality of the build

### Quality targets

| Target | Aim | Measured | Verdict |
|---|---|---|---|
| Q1 CLI response | Each command under 500 ms, p95 of 20 runs | Slowest read `completed` 237 ms. Slowest write `add` 101 ms. No failures | Met |
| Q1 throughput | At least 2 commands per second; 5 writers end in success or `busy` | 13.4 reads/s, 20.9 writes/s; concurrency scenario passed | Met |
| Q1 app times | Capture, popover, launch, sort, outside change | None | Not measured: no app |
| Q2 limits | AD-19 limits and capacity | 24 passed, 0 failed, 0 not run | Met for the CLI cases. 70c finds gaps (control characters, huge duration) |
| Q3 recovery | Restore from git; Time Machine by hand | US-35 AC8 passed. 70c finds no restore test or RPO and RTO text in the build | Partly. Time Machine not measured (manual) |
| Q4 integrity | No task lost under crash, two writers, full disk, outside change | 10 passed, 2 failed, 0 not run, of 12 | Open: see FD18. Real KB command not run |
| Q5 design load | 10 boards of 500, 20,000 done | Load fixture passed | Met for the CLI |
| Q6 core coverage | At least 80 % lines | 88.79 % (build's own figure) | Met, not checked by the engine |
| Q6 mutation score | At least 80 % | None | Not measured: `build.yaml`, run 1 |
| Q6 lint and complexity | No HIGH lint finding; complexity at most 10 | None | Not measured: no linter run (D10) |
| Q6 strict concurrency | Passes | 0 warnings (build's claim) | Met. 70c notes unguarded state in `@unchecked Sendable` types |
| Q7 idle cost | CPU, memory, wake-ups | None | Not measured: needs the running app |
| Q8 time correctness | Clock change, time zone, sleep | 5 passed, 0 failed, 0 not run | Met for what the CLI shows |
| Q9 offline and privacy | Works offline; only listed hosts | Offline scenario passed | Offline met. Hosts and OS version not measured |

70c marks NFR-13 "partly": some targets are neither measured nor listed as not measured.

### Reuse

`REUSE.md` lists swift-argument-parser 1.8.2, CryptoKit, Foundation, EventKit, `os.Logger` and swift-testing. It also lists an own JSON writer (D8).

| 70c verdict | Rules |
|---|---|
| Met | REUSE-01, REUSE-03, REUSE-04, REUSE-05, REUSE-09 |
| Partly | REUSE-06 (no transition table for the arm states), REUSE-07 (record leaves out several own parts) |
| Not met | REUSE-02 (own ISO 8601 parser and calendar arithmetic) |

### Main 70c findings (read only, not reproduced)

70c reviewed 29 rules. MUST: 4 met, 8 partly, 4 not met, 4 not applicable. SHOULD: 4 met, 3 partly, 1 not met, 1 not applicable.

1. Domain logic sits in the CLI front end (NAT-04). The app in the next run would have to copy it.
2. Changes can be left half done or overwritten (OWT-A10): `boards hide`, `backend set`, and a stale write-back in `ArmEngine.save`. `done` can write the board and then exit 5 `busy`.
3. `day.json` drops unknown fields below the top level and deletes entries that do not parse (NAT-16).
4. Outside input can crash the CLI (huge duration, huge number in `boards.json`) or reach the terminal with control codes (NAT-18).
5. No RPO, RTO or restore procedure (NFR-06).

Also: test variables work in the release build (OWT-A02); board writes use no `fsync` and set mode 0644; a done file over 64 MB reads as empty with no notice.

**Disagreements with the build's documents:**

- The CLI layer holds domain logic, against `docs/ARCHITECTURE.md`.
- `SECURITY-SCAN.md` says all input is checked before any write. Control characters are checked for titles only.
- `TRACEABILITY.md` marks US-45 and US-46 built. `day.json` loses unknown content, and the stale write-back breaks safe sharing.
- `REUSE.md` lists date parsing as reuse. It is own code.
- `QUALITY.md` is stale: 74 tests against 99, and old coverage and transcript figures.

### Own tests and deviations

**Own tests:** 99 passed, 0 failed (`BUILD-LOG.md`), with one timing probe not run. Core line coverage 88.79 %, whole package 85.91 %. The engine did not check coverage. Mutation score not measured. Size: 6,474 own lines, 22.7 per criterion, no target.

| Deviation | Rules | What |
|---|---|---|
| D1 | E1, OWT-A02 | Test variables honoured in release |
| D7 | BDD-02 to BDD-04, DOD-03 | The build did not run the Gherkin files (the factory suite did) |
| D8 | REUSE-02 | Own JSON writer |
| D10 | NFR-09 | No mutation score, no linter |
| D11 | NAT-10 | CLI not sandboxed (ADR-001) |
| D17 | AD-06, I5, FD14 | No new id for differing duplicates on the KB backend |

D2 to D6, D9, D12 to D16 and D18 cover scope, formats, texts and design choices.

### Security scans

| Target or scan | Result | Build's `SECURITY-SCAN.md` |
|---|---|---|
| Dependencies (Trivy) | 0 CRITICAL, 0 HIGH | 0 and 0; nothing to fix or accept. Agrees |
| Semgrep | 4: 1 MEDIUM, 3 WARNING | Not run by the build |
| gitleaks | 10 secrets | The build's Trivy secret scan reported 0 |
| Opengrep | 0 | Not run |
| SonarQube | Gate OK; 0 bugs, 0 vulnerabilities, 1 code smell | Not run |

- 3 Semgrep hits are in the downloaded dependency under `.build`. 1 is in `tools/perf.py`.
- All 10 gitleaks hits are in the `.build` plugin cache. They look like false positives. I did not inspect the values.
- 0 findings are new, against both the state before the fix round and run 1.
- **Limit:** SonarQube scanned 101 lines, and the Semgrep rule sets target other languages. A green result says little about the Swift code.

## 6. Technology stack, stability, acceptance, regressions

### Technology stack

`stack.md`: **not checked**. There is no `technology_stack` in `build.yaml` or `project.yaml`. So there is neither a match nor a mismatch.

### Stability

One unstable scenario: **US-52 [CLI], US-52 AC8 (corner)**, failed then passed. It counts as failed. The test is the likely cause (see section 3).

### Acceptance

**Verdict: GOOD ENOUGH.** Made by the factory alone, with no hand fix recorded.

| Check | Blocking | Result | Detail |
|---|---|---|---|
| regressions | yes | met | 0 of 0 regression scenarios passed |
| server_errors | yes | not measured | no fuzz result |
| criteria | yes | met | 283 of 285 live criteria with a scenario pass all their scenarios (99.3 %, minimum 90 %); 0 live criteria have no scenario |
| stack | observed | not measured | no `technology_stack` |
| coverage | observed | not measured | no `quality.line_coverage_min` |
| interfaces | observed | not measured | no mappings, journal or neighbour contract |
| size | observed | not measured | 6474 own lines, no target |
| unstable | observed | NOT MET | 1 unstable scenario |
| security | observed | met | Semgrep 4; secrets 10; Opengrep 0; 0 new |

**Definition of Done** (does not change the verdict):

- **Not met:** every criterion met. One criterion failed and one was not run.
- **Met:** no known bug comes back; no critical or high finding.
- **Not measured:** unit coverage (by the engine), technology stack.
- **To confirm by the user:** the other four items.

### Known issues

The severities are my judgement.

| Issue | Sort | Severity | Seen how |
|---|---|---|---|
| FD18: run after an interrupted `move` or `done` exits 0 (2 scenarios) | Spec gap | - | Scenario |
| US-38 AC7 still run although left out | Test bug | - | Scenario |
| US-52 AC8 unstable | Test bug (likely) | - | Scenario |
| US-44 AC11 not run (needs the app) | Environment | - | Suite |
| `boards hide`, `backend set`, `done` can stop half done | Build bug | major | 70c, reading |
| `ArmEngine.save` can undo a concurrent disarm or restore a removed entry | Build bug | major | 70c, reading |
| `day.json` drops unknown fields and invalid entries | Build bug | major | 70c, reading |
| Control characters accepted and printed raw | Build bug | major | 70c, reading |
| Crash on a huge duration or number | Build bug | minor | 70c, reading |
| Writes without `fsync`, mode 0644 | Build bug | minor | 70c, reading |
| Large done file reads as empty | Build bug | minor | 70c, reading |
| Domain logic in the CLI; no `TaskStore` interface | Build bug | minor now, costly for run 2 | 70c, reading |
| No restore procedure, RPO or RTO; stale build documents | Build bug | minor | 70c |
| Test variables live in release | Spec gap (E1 against the finish line) | - | D1 |

### Regressions

- **Passed 0, failed 0, not run 0, of 0.** The register holds no regressions.
- No REG id failed. No REG id lacks a scenario.

**Candidate regressions.** None is in the register.

| Failing scenario (before its fix) | Right behaviour | Severity |
|---|---|---|
| US-32 AC11 | While Stint has not answered, the entry shows `requested`; after `disarm`, a late accept is followed by one stop | major |
| US-32 AC12 | The same for `done` during the delay | major |
| a done file that is not valid UTF-8 is never listed as empty (run 1b) | Exit 5, class `unreadable` | major |
| a retried stop never stops a timer that is not Quadrant's own (run 1b) | The retry stops only the timer it failed to stop | major |
| done on a task that is already done still stops its timer and marks its entry (run 1b) | The task's timer stops and its entry is done | major |
| an entry left in requested is resolved when Stint runs the timer of that task (run 1b) | The entry becomes `running` | major |

The candidates listed in run 1's report should also be checked against the register.

## 7. New spec gaps

FD16 to FD19 and FD21 answered the five new gaps of run 1b. These are new.

1. **FD18 after a crash.** A `move` or `done` stopped between its writes (exit 5), and the source was then edited. Does the next run refuse with exit 3, or finish and carry the edit (FOC-R30)? For `done`, FD13 says the done copy wins. Would that drop the edit, against FD18?
2. **FD18 on the KB backend.** Both writes happen inside the KB write command (I5). Must that command refuse an edit made between them? Or must `focus` detect it and undo the change? The build now moves back or restores, which no decision asks for.
3. **Recovery of multi-file changes.** How do `boards hide` and `backend set` repair a half-done run? FD17 says hiding a hidden board changes nothing, so running it again cannot repair it.
4. **Board names in logs.** Are board names user content? They are logged as public (NAT-11).
5. **`TaskStore` (I1).** Is this interface binding for the build?

Still open from earlier runs, listed so they are not lost: which build the tests use (E1 against `build.yaml`); the meaning of I5 `fields`; the formats of `settings.json`, `day.json`, `boards.json` and the outside tools.

## 8. Compared with earlier runs

| Measure | Run 1 | Run 1b | Run 1c |
|---|---|---|---|
| Verdict | NOT GOOD ENOUGH | GOOD ENOUGH | GOOD ENOUGH |
| Scenarios passed / failed / not run / total | 366 / 6 / 389 / 761 | 379 / 1 / 389 / 769 | 387 / 4 / 389 / 780 |
| Criteria counted by the check | 674 | 285 | 285 |
| Criteria passed / failed / not run | 279 / 6 / 389 | 284 / 0 / 1 | 283 / 1 / 1 |
| Own tests passed | 83 | 89 | 99 |
| Core line coverage | 88.76 % | 88.73 % | 88.79 % |
| Slowest p95 | 250 ms | 243 ms | 237 ms |
| Unstable scenarios | not compared | 0 | 1 |
| New security findings | 0 | 8 (build cache) | 0 |

- The change from run 1's verdict comes mainly from the narrower criteria scope set for run 1b.
- The higher failure count against run 1b comes mostly from new or unstable items: two new FD18 scenarios and one unstable scenario. US-38 AC7 failed before too.
- The 11 new owner decision scenarios: 9 passed, 2 failed, 0 not run.
- The specified Gherkin is unchanged. A person resealed the suite with the new scenarios.
- All agents used one model family. The run records this as an independence warning.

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
- Machine, this run: 1.1 h of step time, agent cost 62.43 USD
- Baseline without the factory: none in build.yaml (effort_baseline), so no ratio
- Note: nobody logged hours for this component; the people lines read 0 for that reason, not because nobody worked
