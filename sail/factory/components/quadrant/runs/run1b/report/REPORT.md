# Build run report: Quadrant, run 1b (quadrant-quadrant-run1b)

**Tue 22 Dec 2026, 00:16:00 CET.** Patch round 1 on the build of run 1. Verification and acceptance by engine 1a26d6e (`RUN.json` names 47e6f4d as the run's engine).

## 1. In short

**What was built.** The shared core and the `focus` command line tool, in Swift 6, with the KB backend, the Stint adapter and two stand-ins. The folder backend was also built, although run 1 did not ask for it (D2). The macOS app and the widget are not in scope.

**How it scored.**

| Measure | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| All scenarios | 379 | 1 | 389 | 769 |
| Live criteria in the run's scope | 284 | 0 | 1 | 285 |
| All live criteria | 284 | 1 | 389 | 674 |

**Verdict: GOOD ENOUGH.**

**What it means.**

- The one failing scenario, US-38 AC7, is a spec gap. Its criterion was left out of the run's scope, so it does not count in the criteria check.
- **The change from run 1's NOT GOOD ENOUGH comes mainly from the scope, not from the build.** Run 1 counted all 674 criteria. This run counts 285. Run 1's own results, counted over these 285, give 279 passed, 5 failed and 1 not run (97.9 %). That is already above the 90 % minimum.
- The fix round fixed 4 of 5 failures and broke nothing.
- The design review still finds paths to data loss by reading the code. The verdict does not look at these.
- The security check is not met. It does not block. The static scanners say little about Swift code.

## 2. Results

The fix round ran. Before it, the API suite had 373 passed, 5 failed and 391 not run, of 769. The final figures include the 2 load scenarios, which passed in the load step.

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
| US-52 | 14 | 0 | 0 | 14 |
| US-53 | 11 | 0 | 0 | 11 |
| US-54 | 14 | 0 | 0 | 14 |
| 26 macOS stories | 0 | 0 | 348 | 348 |
| Own: contract | 44 | 0 | 0 | 44 |
| Own: outside writers, concurrency, offline, time | 19 | 0 | 0 | 19 |
| Own: limits | 24 | 0 | 0 | 24 |
| Own: data integrity (patch round) | 8 | 0 | 0 | 8 |
| **Total** | **379** | **1** | **389** | **769** |

### Per tag kind (tags can overlap)

| Tag | Passed | Failed | Not run | Total |
|---|---|---|---|---|
| `@main` | 149 | 1 | 222 | 372 |
| `@corner` | 135 | 0 | 167 | 302 |
| `@negative` | 114 | 0 | 5 | 119 |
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
| NAT-15 | 304 | 1 | 26 | 331 |
| NAT-16 | 8 | 0 | 0 | 8 |
| NAT-18 | 40 | 0 | 0 | 40 |
| NAT-19 | 0 | 0 | 1 | 1 |
| NAT-20 | 0 | 0 | 1 | 1 |
| OWT-A09 | 1 | 0 | 0 | 1 |

### Criteria and decisions

- **Criteria in scope:** 284 passed, 0 failed, 1 not run, of 285. The one not run is US-44 AC11. Its only scenario is `@ui`.
- **Decisions as `verification.md` counts them:** 5 passed, 0 failed, 17 without a scenario, of 22.
- **Decisions by the tags in the suite:** 8 passed, 0 failed, 14 not run or not fully run, of 22.
  - Passed: FD1, FD3, FD4, Q1, Q2, Q4, Q8, Q9.
  - FD6 has 9 passed, 0 failed, 1 not run.
  - No tagged scenario: FD2, FD5, FD7, FD8, E1 to E5, Q3, Q5, Q6, Q7.

## 3. Failures

### Failing scenario

**US-38 AC7 (main). Spec gap.** (AD-06, FOC-R02)

- The scenario expects the duplicate on "Garden" to get a new id. It keeps the old one.
- I5 (ARCHITECTURE 5.5) has no field or operation that changes a stored task's id. The build sends `fields.id` (D17). Its own stand-in applies it. The suite's KB stand-in does not.
- This is not a reading gap. The input does not hold the answer.
- Step 45 asked about it (question 5, US-38 AC6 to AC8). The question was not answered and the scenario was kept.
- The build no longer claims a new id that was not stored. It says so in a notice and lists both copies.
- **Question for the owner:** which I5 operation gives a stored duplicate a new id?

**Fuzz findings:** none. Fuzzing was skipped because there is no HTTP API. `server_errors` is therefore not measured. Malformed files and CLI input are covered only by scenarios.

### The fix round

It received 5 failures. It **fixed 4** and left 1 (US-38 AC7). **No scenario that passed before failed after it.** All four fixed failures were build bugs, found by new scenarios of the patch round.

| Scenario (failed before the fix) | What was wrong |
|---|---|
| a done file that is not valid UTF-8 is never listed as empty | `focus completed` exited 0 with an empty list |
| a retried stop never stops a timer that is not Quadrant's own | The retry stopped whatever timer was running |
| done on a task that is already done still stops its timer and marks its entry | `done` returned early and the timer kept running |
| an entry left in requested is resolved when Stint runs the timer of that task | The entry stayed `requested` |

## 4. Traceability

| Share of criteria | Of 285 in scope | Of 674 live |
|---|---|---|
| With a passing scenario | 284 (99.6 %) | 284 (42.1 %) |
| With a scenario at all | 285 (100 %) | 674 (100 %) |
| In a story the build's traceability marks "built" | 285 (100 %) | 326 (48.4 %) |

- The third row is at story level. `TRACEABILITY.md` does not map single criteria, so it overstates coverage. US-30 is marked "built", but 8 of its 10 criteria did not run. Its scheduler runs only in tests (D9).
- **No live criterion lacks a scenario.** The 348 criteria of the macOS stories have no code and no run scenario.
- **41 criteria of in-scope stories are left out** (`scope.left_out`, recorded as the owner's decision of 21 Dec 2026):

| Reason | Criteria |
|---|---|
| Folder backend is phase 3 | US-36 AC1 to AC11; US-25 AC4 to AC7, AC10; US-34 AC7; US-43 AC9 to AC11; US-44 AC7 |
| Needs the app's scheduler or the app | US-30 AC1 to AC6, AC8, AC10; US-31 AC9, AC13; US-32 AC13 |
| Needs a test seam of the core | US-25 AC8; US-41 AC6 to AC10; US-43 AC12; US-44 AC12 |
| F1: I5 cannot give a new id | US-38 AC7 |

US-44 AC11 is not on this list. It is in scope but needs the app.

## 5. Quality of the build

### Quality targets

| Target | Aim | Measured | Verdict |
|---|---|---|---|
| Q1 CLI response | Each command under 500 ms, p95 of 20 runs | Slowest read `completed` 243 ms; slowest write `start` (timer) 144 ms; no failures | Met |
| Q1 throughput | At least 2 commands per second; 5 writers end in success or `busy` | 13.2 reads/s, 20.2 writes/s; concurrency scenario passed | Met |
| Q1 app times | Capture, popover, launch, sort, outside change | None | Not measured: no app |
| Q2 limits | AD-19 limits and capacity | 24 passed, 0 failed, 0 not run | Met for the CLI cases |
| Q3 recovery | Restore from git; Time Machine by hand | US-35 AC8 passed. 70c found no restore test or RPO and RTO text in the build | Partly. Time Machine not measured (manual) |
| Q4 integrity | No task lost under crash, two writers, full disk, outside change | 7 passed, 0 failed, 0 not run | Not proven: real KB command not run; see 70c |
| Q5 design load | 10 boards of 500, 20,000 done | Load fixture passed | Met for the CLI |
| Q6 core coverage | At least 80 % lines | 88.73 % (build's own figure) | Met, not checked by the engine |
| Q6 mutation score | At least 80 % | None | Not measured: `build.yaml`, run 1 |
| Q6 lint and complexity | No HIGH lint finding; complexity at most 10 | None | Not measured: no linter run (D10); no reason given for complexity |
| Q6 strict concurrency | Passes | 0 warnings (build's claim) | Met; 70c notes unguarded state in an `@unchecked Sendable` type |
| Q7 idle cost | CPU, memory, wake-ups | None | Not measured: needs the running app |
| Q8 time correctness | Clock change, time zone, sleep | 5 passed, 0 failed, 0 not run | Met for what the CLI shows |
| Q9 offline and privacy | Works offline; only listed hosts | Offline scenario passed | Offline met; hosts and OS version not measured |

70c marks NFR-13 not met: the build has no table of all targets with reasons for those not measured. NFR-06 is also not met.

### Reuse

`REUSE.md` lists swift-argument-parser 1.8.2, CryptoKit, Foundation, EventKit, `os.Logger` and swift-testing. It lists an own JSON writer (D8).

| 70c verdict | Rules |
|---|---|
| Met | REUSE-01, REUSE-03, REUSE-04, REUSE-09 |
| Partly | REUSE-02 (own date code and a second JSON parser), REUSE-06 (no transition table for the arm state machine), REUSE-07 (record leaves out Stint, the KB command and more) |
| Not applicable | REUSE-05 (no catalogue) |

### Main 70c findings (read only, not reproduced)

70c reviewed 29 rules. MUST: 4 met, 7 partly, 5 not met, 4 not applicable. SHOULD: 3 met, 4 partly, 0 not met, 2 not applicable.

1. A file that cannot be read is treated as empty, and the next write replaces it. This affects `settings.json` and `day.json` for every user, and the done file in the folder backend (OWT-A10).
2. An outside edit can be lost between the two writes of `done` or `move` (folder backend and the build's stand-in).
3. Paths in `boards.json` may leave the backend folder. Outside text prints with terminal escape codes (NAT-18).
4. Domain logic sits in the CLI front end (NAT-04).
5. Test variables work in the release binary (OWT-A02).

Also: unknown fields are dropped on write (NAT-16); every board write sets file mode 0644; a huge number in `boards.json` crashes the tool; a child that never reads can hang `focus`.

**Why the suite does not catch findings 1 and 2.** On the KB backend the suite's own stand-in does the board and done file writes. The build's engine for those writes is not exercised there. The integrity scenarios say so themselves.

**Disagreements with the build's documents:**

- The CLI layer does hold domain logic, against `docs/ARCHITECTURE.md`.
- "All input is checked before any write" holds for typed values, not for file content.
- D1: the test variables also change where `focus` writes, the time and calendar access.
- Test counts in `QUALITY.md` are stale (74; the build log says 89). Its timing table leaves out several commands.
- `REUSE.md` overstates reuse for dates.
- `DEVIATIONS.md` omits unemitted log events, `rename` instead of `replaceItemAt`, and the missing restore test.

### Own tests and deviations

**Own tests:** 89 passed, 0 failed (`BUILD-LOG.md`, plus one probe skipped by default). Core line coverage 88.73 %. The engine did not check coverage (no `quality.line_coverage_min`). Mutation score not measured.

| Deviation | Rules | What |
|---|---|---|
| D1 | E1, OWT-A02 | Test variables honoured in release |
| D7 | BDD-02 to BDD-04, DOD-03 | The build did not run the Gherkin files (the factory suite did) |
| D8 | REUSE-02 | Own JSON writer |
| D10 | NFR-09 | No mutation score, no linter |
| D11 | NAT-10 | CLI not sandboxed (ADR-001) |
| D17 | AD-06, I5 | New id sent as `fields.id`, outside the published field list |

D2 to D6, D9 and D12 to D16 cover scope, formats, texts and design choices.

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
- The acceptance table reports 8 new findings. They are gitleaks hits in that cache, new compared with the scan before the fix round. Against run 1 there are 0 new.
- **Limit:** SonarQube scanned 101 lines, and the rule sets target other languages. A green result says nothing reliable about the Swift code.

## 6. Technology stack, stability, acceptance, regressions

### Technology stack

`stack.md`: **not checked**. There is no `technology_stack` in `build.yaml` or `project.yaml`. So there is neither a match nor a mismatch.

### Stability

No unstable scenarios. The second run gave the same results.

### Acceptance

**Verdict: GOOD ENOUGH.** Made by the factory alone, with no hand fix recorded.

| Check | Blocking | Result | Detail |
|---|---|---|---|
| regressions | yes | met | 0 of 0 regression scenarios passed |
| server_errors | yes | not measured | no fuzz result |
| criteria | yes | met | 284 of 285 live criteria with a scenario pass all their scenarios (99.6 %, minimum 90 %); 0 live criteria have no scenario |
| stack | observed | not measured | no `technology_stack` in `project.yaml` |
| coverage | observed | not measured | no `quality.line_coverage_min` |
| interfaces | observed | not measured | no mappings, journal or neighbour contract |
| size | observed | not measured | 6369 own lines, 22.3 per criterion, no target |
| unstable | observed | met | 0 unstable scenarios |
| security | observed | NOT MET | Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0; 8 new since the start of the cycle |

**Definition of Done** (does not change the verdict):

- **Not met:** every criterion met (284 of 285); no critical or high finding (as the security check reads it).
- **Met:** no known bug comes back.
- **Not measured:** unit coverage, technology stack.
- **To confirm by the user:** the other four items.

This build is now the baseline of the cycle.

### Known issues

The severities are my judgement.

| Issue | Sort | Severity | Seen how |
|---|---|---|---|
| US-38 AC7: no way to store a new id | Spec gap | - | Scenario |
| US-44 AC11 not run (needs the app) | Environment (out of reach in run 1) | - | Suite |
| Outside edit or done history can be lost in the folder backend, which users can select (D2) | Build bug | blocker | 70c, reading |
| Unreadable `settings.json` or `day.json` is replaced | Build bug (exit code is also a spec gap) | major | 70c, reading |
| Unknown fields and invalid entries dropped on write (NAT-16) | Build bug | major | 70c, reading |
| Raw outside text in the terminal; unchecked `boards.json` paths (NAT-18) | Build bug | major | 70c, reading |
| Board writes set mode 0644 | Build bug | major | 70c, reading |
| `done`, `move`, `hide` can write the board, then fail on `day.json` | Build bug | major | 70c, reading |
| Crash on a huge number in `boards.json`; possible hang on a child that never reads | Build bug | minor | 70c, reading |
| Domain logic in the CLI (NAT-04) | Build bug | minor | 70c, reading |
| Stale figures in build documents | Build bug | minor | 70c |
| Test variables live in release | Spec gap (conflict in the brief) | - | D1 |
| US-54 story text still differs from the contract text | Spec gap (story to correct) | - | `COVERAGE.md` |

### Regressions

- **Passed 0, failed 0, not run 0, of 0.** The register does not exist yet.
- No REG id failed. No REG id lacks a scenario.

**Candidate regressions from this run.** None is in the register.

| Failing scenario (before the fix) | Right behaviour | Severity |
|---|---|---|
| a done file that is not valid UTF-8 is never listed as empty | Exit 5, class `unreadable` | major |
| a retried stop never stops a timer that is not Quadrant's own | The retry stops only the timer it failed to stop | major |
| done on a task that is already done still stops its timer and marks its entry | The task's timer stops and its entry is done | major |
| an entry left in requested is resolved when Stint runs the timer of that task | The entry becomes `running` | major |

The ten candidates listed in run 1's report are also still not registered. The open 70c bugs have no failing scenario yet, so they are not candidates here.

## 7. New spec gaps

These were not in run 1's list. Step 45's second round, the patch scenarios and 70c raised them.

1. **Unreadable files.** A state or done file exists but cannot be read (permissions, I/O error). May it be replaced? Which exit code does `focus done` give?
2. **Hide twice.** Does `boards hide` on a hidden board finish earlier effects? FOC-R98 allows a task of a hidden board on the day.
3. **Stuck `requested` entry.** Stint does not show its timer. Does it become missed or armed again? Does it block other due entries?
4. **Repeated `done`.** Does `done` on a completed task stop its timer? The build and the suite both read FOC-R85 that way.
5. **Edit between two writes.** AD-06 keeps the target copy, FOC-R30 lets the outside change win, FOC-R75 forbids overwriting. What is the exact outcome and exit code of `move` and `done`?

**Still open from run 1** (not new; listed so they are not lost): the I5 new-id operation (F1); which build the tests use; the meaning of I5 `fields`; the formats of `settings.json`, `day.json` and `boards.json`; outside formats (Stint version, calendar fixture); the missing CLI outcomes and texts (D5, D6, D14 to D16); the version 1 form of `via`; the retime notice; the removed board (US-42 AC8); the path rule for `boards.json`; which E4 products apply now.

**For the owner of the acceptance settings:** should US-44 AC11, which only the app can show, also be left out of run 1?

## 8. Compared with run 1 (quadrant-quadrant-run1)

| Measure | Run 1 | Run 1b |
|---|---|---|
| Verdict | NOT GOOD ENOUGH | GOOD ENOUGH |
| Scenarios passed / failed / not run / total | 366 / 6 / 389 / 761 | 379 / 1 / 389 / 769 |
| Criteria counted by the check | 674 | 285 |
| Criteria passed / failed / not run | 279 / 6 / 389 | 284 / 0 / 1 |
| Own tests passed | 83 | 89 |
| Core line coverage | 88.76 % | 88.73 % |
| Slowest p95 | 250 ms | 243 ms |
| Security check | met (0 new) | NOT MET (8 new, build cache) |
| Semgrep / secrets | 4 / 10 | 4 / 10 |

- **Run 1's six failures:**
  - US-40 AC2, US-45 AC13 and US-50 AC7 were test bugs. They are fixed in the suite and pass.
  - US-54 AC2 and AC3 pass. The suite now asserts the contract text, on the owner's decision. The specified Gherkin is unchanged.
  - US-38 AC7 still fails and is now left out of the count.
- **New in this run:** 8 integrity scenarios. All pass after the fix round.
- **Run 1's main code findings:** the retry that stopped another timer, the false new-id notice, and two half-done states are fixed. The data loss paths, NAT-16, NAT-18, NAT-04 and the release test variables remain.
- **Agent cost of this patch round:** 26.44 USD at API prices, excluding this report. Of this, the fix round was 24.87 USD.
- All agents used one model family. The run recorded this as an independence warning.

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
- Machine, this run: 1.2 h of step time, agent cost 54.90 USD
- Baseline without the factory: none in build.yaml (effort_baseline), so no ratio
- Note: nobody logged hours for this component; the people lines read 0 for that reason, not because nobody worked
