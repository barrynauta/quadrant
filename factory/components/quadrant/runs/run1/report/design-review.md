# Design review

**Mon 21 Dec 2026, 23:40:08 CET.** I reviewed by reading only. I built and ran nothing, so the failure paths below come from the code, not from a reproduction. Paths are relative to `build/work/`. `Core/` means `Sources/QuadrantCore/`.

Assumptions:
- Run 1 has no macOS app, so UI-only rules are "not applicable".
- The folder backend was built (D2), so it is reviewed too.

## 1. In short

29 rules reviewed.

| Level | Met | Partly | Not met | N/A | Total |
|---|---|---|---|---|---|
| MUST | 4 | 7 | 5 | 4 | 20 |
| SHOULD | 3 | 6 | 0 | 0 | 9 |

| Prefix | Met | Partly | Not met | N/A |
|---|---|---|---|---|
| DDD | 0 | 2 | 0 | 0 |
| OWT | 2 | 1 | 2 | 0 |
| REUSE | 4 | 4 | 0 | 0 |
| NFR | 0 | 2 | 1 | 0 |
| NAT | 1 | 4 | 2 | 4 |

**Five most important findings**

1. **`focus status` can stop someone else's timer.** After one failed stop, `retryPendingStop` stops whatever is active. It does not compare the task or `ref`, and has no age limit (`Core/ArmEngine.swift`, `retryPendingStop`, ending in `_ = pending`; called from `FocusCLIKit/Runner.swift:1121`). The pending stop stays until the next `status`, which may be hours later.
2. **Data can be lost.**
   - In `complete` and `move`, the target is written first. If the source then changed outside, the retry finds the task in the target and removes the source block. The outside edit is lost (`Core/BoardEngine.swift`, `complete` and `move`).
   - A done file that exists but cannot be read counts as empty, with no hash check. The next completion overwrites the done history (`BoardEngine.load` and `save`).
   - `day.json` and `settings.json` behave the same way (`Core/StateStore.swift`, `readJSON` returns `.missing`).
3. **Half-done states do not heal.**
   - `done` on an already done task returns before `takeOff`, so a retry never stops the timer or updates the day (`Runner.done`).
   - `boards hide` has the same problem, through its `already` guard.
   - An entry left in `requested` (crash between intent and settle) is never resolved by `tick`. It also makes every other due entry wait.
4. **Test seams work in the release binary.** `QUADRANT_STATE_DIR` redirects `settings.json`, and with it the Stint and KB command paths. This contradicts ARCHITECTURE 6.10 and `build.yaml`. D1 records it.
5. **Domain rules sit in the CLI front end.** The app would have to copy them (NAT-04).

## 2. Verdicts

### DDD

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| DDD-03 | MUST | partly | A good glossary is in `input/decisions/glossary.md`, but the build's docs have none. `Effect`, `TimerLink`, the move journal and the log event have no entry. There is no CDM. |
| DDD-14 | MUST | partly | Stint requests are translated in `QuadrantSystem/Adapters.swift`. The status file is parsed in `Core/Timer.swift` (`StintStatus.parse`). That is two places. |

### OWT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| OWT-A02 | MUST | not met | Test variables are live in release (`Core/Clock.swift:58`, `StateStore.defaultRoot`, `Adapters.swift:22,200`). Board rewrites also force mode 0644 over the user's own mode (`Core/FileWriter.swift:40,47`). Error texts reveal no internals. |
| OWT-A04 | MUST | met | CryptoKit only, no network, no secrets. State files are 0600. |
| OWT-A08 | MUST | met | No deserialisation into code objects. The one package is pinned by revision. |
| OWT-A09 | MUST | partly | Events are logged without task text. A refused untrusted command path is not logged as such: it shows as `commandMissing`, and `backend set` logs nothing. Nothing can alert. |
| OWT-A10 | MUST | not met | Findings 1 to 3. |

### REUSE

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| REUSE-01 | MUST | met | CryptoKit for hashing. `Core/Trust.swift` is a local permission check, not own cryptography. |
| REUSE-02 | SHOULD | partly | Own ISO 8601 parser (`Core/Basics.swift`, `parseISO`), own calendar arithmetic (`dayNumber`), own DST handling, own JSON parser and writer. `OrderedJSON.number` does `Int(Double)`, so `1e300` in `boards.json` would trap. |
| REUSE-03 | SHOULD | met | Files and `flock` only. No own server, queue or token issuer. |
| REUSE-04 | MUST | met | The I5 JSON and the error line are fixed by the spec and decisions. No standard protocol applies. |
| REUSE-05 | SHOULD | partly | There is no catalogue, but E4 names products to reuse. SwiftLint is among them and was not used; D10 gives no reason. |
| REUSE-06 | SHOULD | partly | Ports and adapters and content hashes fit well. The arm state machine has no transition table: `arm` is assigned in many places. The write-ahead intent has no recovery. The "command pattern" is a type switch with `default: return 0`. |
| REUSE-07 | MUST | partly | `REUSE.md` has no row for the board format parser (the largest thing built), the state store, the event log, locking or trust checks. |
| REUSE-09 | SHOULD | met | Nothing vendored or patched. |

### NFR

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NFR-05 | SHOULD | partly | Board size, event log and move journal are bounded. These are not: child process output (`ProcessRunner`), state, status and `boards.json` reads, done files in the engine, `firstSeen`, stdin. The done file is size-checked only after it is fully read. |
| NFR-06 | MUST | not met | The build's docs have no RTO, RPO, backup or restore text. No restore test exists, though Q3 and ARCHITECTURE ask for one from a git fixture. |
| NFR-13 | MUST | partly | Timings and coverage are measured. Idle cost, throughput (5 concurrent writers), restore and complexity (at most 10) are neither measured nor listed as not measured. |

### NAT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NAT-01 | MUST | N/A | No screens. |
| NAT-02 | SHOULD | partly | Mostly clear. Weak spots: `T()`, `p`, `ws`, `String??` in `ListFilter.quadrant`. |
| NAT-04 | MUST | not met | `Runner.swift` holds rules: the additive merge in `edit`, the restore window in `restore`, the move journal in `move`, take-off after `done`, default length in `plan`, day-plan clearing in `backendSet`. |
| NAT-10 | MUST | N/A | No app. The CLI is unsandboxed by ADR-001 (D11). |
| NAT-11 | MUST | partly | No task text is logged. Board ids, which are user-chosen names, are logged `.public` (`Core/EventLog.swift`, `append`). |
| NAT-12 | SHOULD | partly | No timers. `ProcessRunner` polls every 5 ms and `FileLock` every 20 ms. The build states no idle targets. |
| NAT-14 | SHOULD | met | One Apple package, listed with reason, licence and date. I did not check the date. |
| NAT-16 | MUST | not met | `docs/FILE-FORMAT.md` gives examples and points elsewhere for the grammar. `boards.json` is not described. On write, `DayPlan.serialized` drops unknown keys inside entries. `parse` silently skips entries it cannot read, so the next write deletes them. |
| NAT-18 | MUST | partly | CLI input is validated and no shell is used. Titles from board files and Stint's `from` print raw to the terminal, escape codes included (`Render.taskLine`). A `boards.json` file path may be absolute or contain `..` (`Core/Store.swift`, `kbBoards`). |
| NAT-19 | MUST | N/A | No UI. |
| NAT-20 | MUST | N/A | No surfaces. |

**Other quality points**
- **Concurrency (NAT-03).** "0 warnings" rests partly on `@unchecked Sendable`. `StateStore` has an unguarded `lockDepth` and arrays. This matters once the app uses it.
- **Data integrity (NAT-06).** `FileWriter` uses `rename` without `fsync`. AD-08 names `replaceItemAt`.
- **Clock (NAT-09).** Domain time goes through `TimeSource`. Lock waits and process limits use real time, which E3 allows.
- **Process runner.** The write to the child's stdin happens before the time limit starts, so it is not covered by it.
- **Over-engineering.** `Settings` and `DayPlan.parse` accept many invented key aliases for a format this build defines itself. Fault injection (`WriteFault`) and `FakeClock` ship in the production library.

## 3. Disagreements with the build's own documents

The build's documents give no verdict per rule, so I compare their claims.

| Claim | What the code or files show |
|---|---|
| `docs/ARCHITECTURE.md`: FocusCLIKit "holds no domain logic" | It does (NAT-04). |
| Same: System adapters turn Stint words into core values | The Stint status file is parsed in the core. |
| Same, and `REUSE.md`: write-ahead intent and command pattern | The intent has no recovery. The command pattern is nominal. |
| `REUSE.md`: DST gaps and repeats "handled by Calendar" | `TimeMath.instant` has its own gap and repeat logic. |
| `REUSE.md`: REUSE-05 "could not be checked" | E4 says there is no catalogue and lists what to reuse. That list can be checked. |
| `QUALITY.md`: 74 tests, 84.8% lines, 52 of 67 examples | Out of date after round 2. There are 83 `@Test` functions, `coverage.txt` shows 85.42%, and `TRACEABILITY.md` says 53. `docs/README.md` says 75. |
| `QUALITY.md`: all commands under 500 ms | Measured at 23:03. `Workspace.swift` changed later (23:31), so the timings are not for the final code. |
| `SECURITY-SCAN.md`: no parent folder writable by others unless sticky | `Trust.swift` also allows a group-writable folder that the user owns. |
| `DEVIATIONS.md` as the full list | Not listed: `rename` instead of `replaceItemAt`, missing restore test, unchecked retry stop. |

I agree with D1, D7 and D10 as honest records. D1 still leaves OWT-A02 not met.

## 4. Findings for the next run

**Briefs**
- Ask for a failure table per multi-step command: what remains after each step fails, and what a retry does. Require a test for each row.
- Require that "cannot read" is never treated as "does not exist".
- Require that any deferred or retried side effect checks ownership again before it acts.
- Regenerate `QUALITY.md`, timings and test counts after the last fix round, by script.
- Give the writer the glossary and tell it to ship it in `docs/`.

**Decisions**
- Resolve the clash on test variables: ARCHITECTURE 6.10 and `build.yaml` say release ignores them, but the finish line tests the release binary. Name a separate test build.
- Fix the JSON keys of `settings.json`, `day.json` and `boards.json` in the architecture, so readers need no aliases.
- State whether file modes are preserved, and whether `boards.json` paths must stay inside the KB folder.
- Say which of E4's products apply to run 1.

**Rules**
- NAT-04: add a check hint, for example "a front end never calls a state update or writes a journal".
- NAT-16: say that unknown keys are kept at every nesting level, and unreadable records too.
- NAT-18: name terminal output as a place where outside text must be cleaned.
- Add a rule that test seams and fault injection are absent from release builds.
- NFR-06: for a Personal App, say whether the build or a later step owns the restore test.
