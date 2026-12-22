# Design review

I read the code and did not build, run or change anything. I did not read every view file or the tests in full.

## 1. In short

**34 rules reviewed: 13 met, 15 partly, 5 not met, 1 not applicable.**

| Level | Met | Partly | Not met | N/A |
|---|---|---|---|---|
| MUST (24) | 8 | 10 | 5 | 1 |
| SHOULD (10) | 5 | 5 | 0 | 0 |

| Prefix | Met | Partly | Not met | N/A |
|---|---|---|---|---|
| DDD | 0 | 2 | 0 | 0 |
| OWT | 2 | 2 | 1 | 0 |
| REUSE | 4 | 4 | 0 | 0 |
| NFR | 0 | 2 | 1 | 0 |
| PRIN | 3 | 1 | 1 | 0 |
| NAT | 4 | 4 | 2 | 1 |

**Five most important findings**

1. **Test hooks are live in the release app.** `QUADRANT_FOCUS_COMMAND` makes the app run any program, with no trust check (`Seams.swift:52-53`). `QUADRANT_PANEL_FIXTURE` answers file panels for the user (`Shell.swift:39`). `QUADRANT_HANDOFF_RECORD` writes task text to any path (`HandoffRunner.swift:57`). None needs test mode. Decision E1 and `build.yaml` say a release build ignores these variables. A local process that starts the app this way could likely also use its Calendar, Photos and Accessibility grants.
2. **`day.json` loses data it does not understand (NAT-16).** An entry that does not parse is skipped and gone at the next write (`DayPlanModel.swift:147`). An unknown `arm` or `kind` is rewritten (`:179-180`). Unknown keys inside entries and quadrants are dropped.
3. **Unrequested scope ships to the user (PRIN-02).** The folder backend is listed as `not_built`, yet first run and settings offer it (`ModelFirstRun.swift:55`, `ModelSettings.swift:168`). The build's own notes say the app side was only checked by own tests.
4. **Domain logic sits in both front ends (NAT-04).** Completion, move, restore and the compensating undo live in the CLI layer (`Runner.swift:667-830`). The app repeats quadrant rules (`ModelSettings.swift:105,124`).
5. **The build's records are wrong in places.** `REUSE.md:12` says calendar access is never requested; the app requests it (`CalendarSource.swift:46`). `QUALITY.md:41` gives 16 ms for `focus matrix`; this run's report says 43.7 ms p95.

## 2. Verdicts

### DDD

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| DDD-03 | MUST | partly | `docs/GLOSSARY.md` has terms, definitions and model elements. No CDM applies. App terms such as handoff and capture box are missing. It lists a widget snapshot that is not built. |
| DDD-14 | MUST | partly | Stint translation is in two places: status parsing in the core (`Timer.swift:34`) and command answers in the adapter (`Adapters.swift:37-71`). KB translation is in one place. |

### OWT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| OWT-A02 | MUST | **not met** | Finding 1. |
| OWT-A04 | MUST | met | HTTPS is enforced (`HTTPFetcher.swift`), hashing is CryptoKit, no secrets or keys seen. |
| OWT-A08 | MUST | met | Outside data is read with `JSONSerialization`, not into code objects. The one package is pinned by revision. |
| OWT-A09 | MUST | partly | The app logs `commandUntrusted`. The CLI refuses an untrusted command without logging it (`Runner.swift` `backendSet`). At run time "not trusted" is logged as "commandMissing". |
| OWT-A10 | MUST | partly | The app kills the `focus` process group at its limit, but the KB writer runs in its own group (`ProcessRunner.swift:33,84`) and survives. A failed `day.json` write after a board write reports an error for a done change. The stdin write is outside the time limit (`:54`). |

### REUSE

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| REUSE-01 | MUST | met | No own authentication or cryptography. The path trust check is file permission checking. |
| REUSE-02 | SHOULD | partly | Own ISO 8601 parser and calendar arithmetic (`Basics.swift:45,166`), own JSON writer and order-keeping parser, own YAML quoting (`Handoff.swift:69`). Only the JSON ones are justified. |
| REUSE-03 | SHOULD | met | File storage, the event log and the timer are asked for by the specs. |
| REUSE-04 | MUST | met | JSON, a URL scheme and the project's own contracted CLI envelope. No HTTP API. |
| REUSE-05 | SHOULD | partly | No catalogue exists. Decision E4 names SwiftLint; it was not used and no reason is given. |
| REUSE-06 | SHOULD | partly | Patterns are named in `ARCHITECTURE.md`. The arm state machine has no transition table; `arm` is assigned across `ArmEngine` and `AppScheduler`. Retry of failed actions is unnamed. |
| REUSE-07 | MUST | partly | Wrong calendar row. Own date parser is listed as reuse. YAML, event log rotation and the process runner's time limit are missing or thin. |
| REUSE-09 | SHOULD | met | No vendored or patched library code seen. |

### NFR

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NFR-05 | SHOULD | partly | The done file is read whole before the 64 MB check (`Store.swift:209`), and with no check at `:184`. `settings.json`, `day.json`, `boards.json`, the Stint status and child output have no size cap. `HashLedger` only grows (`Seams.swift:125`). |
| NFR-06 | MUST | **not met** | The build docs state no availability, RPO, RTO, backup or restore. I found no restore test, although Q3 asks for one. |
| NFR-13 | MUST | partly | Timings and idle cost have targets and measures. Restore, throughput (no real reason), time correctness, offline and complexity have no full row. |

### PRIN

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| PRIN-01 | MUST | partly | Two file clocks (`Clock.swift:88,111`). Two fake handoff worlds. `BoardChangeStream` is used only by tests. `AppModel.swift:90` creates a detector that nothing uses, and `BoardCache` does that job again. |
| PRIN-02 | MUST | **not met** | Folder backend (finding 3). Also `FileClock`, `FakeClock` and fault injection in shipped code, and fixture variables no decision names. |
| PRIN-03 | SHOULD | met | Each protocol has a test double or a second implementation. |
| PRIN-05 | MUST | met | Varying values are settings with defaults (`Settings.swift`, `AppSettings.swift`). |
| PRIN-06 | MUST | met | Every setting has a fallback. The first run asks for the backend, as specified. |

### NAT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NAT-01 | MUST | partly | Standard status item, popover, windows and notifications. The app menu has no About (`Shell.swift:419`). The Window menu has only Close (`:426`). "1 notices wait" is spoken (D32). |
| NAT-02 | SHOULD | partly | A nested `struct Double` shadows `Swift.Double` (`Workspace.swift:260`). Types `Token.color` and `Token.type` are lower case. Global `T()` and `TX()`. |
| NAT-04 | MUST | partly | Finding 4. Most rules are in the core. |
| NAT-10 | MUST | **not met** | Not sandboxed, accepted by the owner (ADR-001, D29). Hardened runtime is on. Entitlements are listed with reasons. |
| NAT-11 | MUST | partly | No secrets. Board ids are logged as `.public` (`EventLog.swift:82`). An id can be the board's title or file name (`Store.swift:283`), which is user content. |
| NAT-12 | SHOULD | met | One timer with leeway (`Pulse.swift`), 30 s and 60 s polls, targets stated. Fast file-clock polls run only when a test variable is set. |
| NAT-14 | SHOULD | met | Apple frameworks plus `swift-argument-parser`, listed with licence, date and reason. |
| NAT-16 | MUST | **not met** | Finding 2. The board format does keep unknown content. The build's doc only summarises the grammar. |
| NAT-18 | MUST | met | A link only opens a task or Home. Handoff text is cleaned, marked as data, pasted and never sent. Task links are shown, not opened. |
| NAT-19 | MUST | met | Views use token names. I saw no literal colour, font size or spacing. |
| NAT-20 | MUST | n/a | The first reference set follows the designer's approval of a build's look. No tool to render and compare was seen. |

**Residual risk under NAT-18:** the paste checks that Warp is in front, not which tab. A user who switches tabs during the wait gets the task text in another shell. It is not submitted by the app.

**Also seen, outside the 34 rules**
- **NAT-06:** temp file plus rename, but no `fsync`, and the temp name is fixed per target (`FileWriter.swift`). Safety rests on the locks.
- **NAT-07:** the folder backend coordinates only the board file, not the done file or a move's target (`Store.swift`, `FolderWriter`).
- **NAT-03:** Swift 6 mode with several `@unchecked Sendable` types. Calendar queries and some file listing run on the main actor.
- **NAT-09:** I saw no domain time logic that bypasses the clock.
- **Process arguments:** task titles, descriptions and notes go to `focus` as arguments, so other local processes can see them.

## 3. Disagreements with the build's own documents

The build gives few verdicts per rule, so these compare claims.

| Document says | I find |
|---|---|
| D1, D20: live test variables are harmless, and `QUADRANT_STATE_DIR` isolates the app. | Several variables act without `QUADRANT_STATE_DIR`. This is a security finding, not a small deviation. |
| `SECURITY-SCAN.md` lists the app's measures. | It does not mention the live test hooks. |
| `ARCHITECTURE.md`: `FocusCLIKit` holds no domain logic, and no rule lives in `AppModel`. | Both do (NAT-04). |
| `REUSE.md`: calendar access is never requested. | It is requested. |
| `REUSE.md`: ISO 8601 parsing is reused. | It is hand-written. |
| `QUALITY.md`: 16 ms matrix sort. | The figure is from run 1. Run 2 shows 43.7 ms, still within 200 ms. |
| D35: the placed build is signed ad hoc. | `codesign` now shows a real signature, so D35 looks out of date. |
| `FILE-FORMAT.md` and code comments: unknown keys are kept. | True for top-level keys, not for day entries or quadrants. |

The other way round, I found no rule the build calls unmet that I find met. I agree with D29 (NAT-10).

The test counts (274 by `@Test` annotations), the mutation score (741 of 896) and the app timings match the reports. I did not rerun them.

## 4. Findings for the next run

1. **Test seams:** require a compile flag so release builds contain no seam. Let the finish line test a separate test build. As written, E1 ("release ignores them") conflicts with testing the release binary, and the writer chose the tests.
2. **Data formats:** make NAT-16 a tested criterion. Write unknown keys and unknown values into `day.json` and `settings.json`, run a change, and compare.
3. **Out of scope:** say that `not_built` also means not reachable in the UI or CLI. Note that the run 1 CLI is frozen and already offers the folder backend, so the owner must decide.
4. **NAT-04:** name the CLI layer as a front end in the rule. Ask for use cases (complete, move, restore) in the core. The D49 freeze should allow this move.
5. **NAT-10:** record the ADR-001 waiver in `rules.json`, so reviews do not report it each run.
6. **NFR-06 and NFR-13:** give the build brief a required NFR table with every Q id, and a restore test from a git fixture.
7. **Limits:** ask for one bounded file reader used for every outside file.
8. **Child processes:** state that a time limit covers grandchildren and the stdin write.
9. **Records:** generate timing tables in `QUALITY.md` from the report files. Check `REUSE.md` claims against the code.
10. **Tooling:** run SwiftLint with a complexity limit of 10 (Q6), or drop it from E4.
