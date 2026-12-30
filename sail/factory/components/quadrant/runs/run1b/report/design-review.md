# Design review

Tue 22 Dec 2026, 00:13:51 CET. All verdicts come from reading the code. I built and ran nothing, and changed nothing. Paths are under `build/work/Sources/` unless said otherwise.

## 1. In short

**29 rules reviewed** (`check: review`, step 70).

| Level | Met | Partly | Not met | Not applicable | Total |
|---|---|---|---|---|---|
| MUST | 4 | 7 | 5 | 4 | 20 |
| SHOULD | 3 | 4 | 0 | 2 | 9 |
| All | 7 | 11 | 5 | 6 | 29 |

| Prefix | Met | Partly | Not met | n/a |
|---|---|---|---|---|
| DDD | 0 | 2 | 0 | 0 |
| OWT | 2 | 1 | 2 | 0 |
| REUSE | 4 | 3 | 0 | 1 |
| NFR | 0 | 1 | 2 | 0 |
| NAT | 1 | 4 | 1 | 5 |

**Five most important findings**

1. **A failed read can wipe data.** `BoardEngine.load` (`QuadrantCore/BoardEngine.swift:47`) treats any read error on the done file as "file is empty", with no hash. `complete` then appends one task to that empty text. `FileWriter` skips its change check when the hash is nil (`FileWriter.swift:62`) and renames over the real done file. `StateStore.swift:71` does the same for `settings.json` and `day.json`: unreadable counts as missing, and the next update overwrites it.
2. **An outside edit can be lost during `done` or `move`.** The target file is saved first. If the source file then changed, the whole step is redone. The redo sees the task in the target and removes the source copy without comparing it (`BoardEngine.swift:191`, `:275`). An edit made to that task in between disappears, and the command exits 0.
3. **File input is not treated as untrusted.** A path in `boards.json` may be absolute or contain `..` (`Store.swift:269`). Titles, descriptions and Stint fields are printed with any terminal escape codes they hold (`FocusCLIKit/Output.swift:164`, `Runner.swift:1171`).
4. **The CLI front end holds domain logic** (`Runner.swift`: done, restore, move, plan, hide board, switch backend, timer state). The app in run 2 would have to copy it.
5. **Test seams work in the release build** (`Clock.swift:58`, `Adapters.swift:22` and `:200`, `StateStore.defaultRoot`). No `#if` exists in the sources. The build records this (D1). The cause is a conflict in the brief.

Findings 1 and 2 concern `BoardEngine`, which is used by the folder backend and the KB stand-in. The real KB write command is not part of this build. The `StateStore` part of finding 1 affects every user of the CLI.

## 2. Verdicts

### DDD

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| DDD-03 | MUST | partly | A good glossary is in `input/decisions/glossary.md`, but none is in `work/docs`. No terms for `gate`, `effect`, `health`, event or move journal, which all appear in the JSON or state files. |
| DDD-14 | MUST | partly | KB answers are translated in one place (`KBCommandWriter`). Stint is split: the status file is parsed in the core (`Timer.swift:34`), commands are built in `Adapters.swift`, and core types carry Stint's name. |

### OWT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| OWT-A02 | MUST | not met | Test variables are honoured in release, against decision E1 and ARCHITECTURE 6.10. The calendar one reads any named file and bypasses the permission state. Error texts themselves reveal no internals. |
| OWT-A04 | MUST | met | No network and no secrets. SHA-256 from CryptoKit. State files are 0600 in a 0700 folder (folder mode is set only on creation). |
| OWT-A08 | MUST | met | Outside data becomes dictionaries, never code objects. Commands are checked for owner and write bits (`Trust.swift`). |
| OWT-A09 | MUST | partly | Events carry no task text. `commandUntrusted` and `slotMissed` (ARCHITECTURE 5.10) are never emitted. A refused `--write-command` is not logged. |
| OWT-A10 | MUST | not met | Findings 1 and 2. An unreadable Stint status file reads as "idle" (`Adapters.swift:27`). `done`, `move` and `hide` can write the board, then fail on `day.json` and report an error. |

### REUSE

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| REUSE-01 | MUST | met | CryptoKit and the system random generator. The command trust check is a file permission check, not own cryptography or login. |
| REUSE-02 | SHOULD | partly | Own ISO 8601 parser and formatter (`Basics.swift:166`), own gap and repeated hour handling (`:103`), own JSON writer and a second JSON parser (`OrderedJSON.swift`). The writer has a reason (field order). The date code has none, though Foundation covers it. |
| REUSE-03 | SHOULD | met | Files are the store by design. No queue, scheduler or database inside. Own process runner has a stated reason. |
| REUSE-04 | MUST | met | No HTTP API. JSON throughout. The CLI error shape follows the decisions. |
| REUSE-05 | SHOULD | not applicable | No catalogue (decision E4). |
| REUSE-06 | SHOULD | partly | Ports and adapters, anti-corruption layer and optimistic concurrency are real. The arm state machine has no transition table or named state pattern, and transitions are spread over `ArmEngine` (start, settle, replan, tick, shownArm). The "command pattern" is a type switch (`Runner.swift:233`). |
| REUSE-07 | MUST | partly | `REUSE.md` omits Stint, the KB write command, iCloud conflict and download APIs, the event log rotation and the trust check. The date row overstates reuse. |
| REUSE-09 | SHOULD | met | No vendored or patched library code. Usage errors are matched on the parser's message text, which is fragile but not a fork. |

**Over-engineering** (counts against "no pattern without a problem"):
- `KBWriting` wraps `KBWriter` only to fit `BoardWriting`.
- The folder backend and `QuadrantRules` are built beyond scope.
- Readers accept many invented key spellings (`Settings.swift`, `DayPlanModel.parse`, five `boards.json` shapes in `kbBoards`).

### NFR

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NFR-05 | SHOULD | partly | Event log and move journal are capped. `firstSeen` in `day.json` is never pruned. Child process output is unbounded (`ProcessRunner.swift:73`), as is stdin (`focus/main.swift:8`). Board and done files are read whole before the size check (`BoardEngine.swift:52`, `Store.swift:191`). |
| NFR-06 | MUST | not met | The inputs state RPO, RTO and a restore test (Q3, FOC-R76). The build documents state none, and I found no restore test. |
| NFR-13 | MUST | not met | Only some CLI commands are timed. Throughput (Q1: 2 per second, 5 writers) is neither measured nor listed. There is no table of NFRs with "not measured" and reasons. |

### NAT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NAT-01 | MUST | not applicable | No screens in run 1. |
| NAT-02 | SHOULD | partly | Core names are mostly clear. The CLI uses `T`, `p`, `ws`, `bad` and `state(_:)`. |
| NAT-04 | MUST | not met | `takeOff` (`Runner.swift:350`), `edit` with the retry rule (`:604`), `move` with journal and day plan update (`:644`), `done` (`:719`), restore window refusal (`:766`), `plan` (`:935`), timer status (`:1137`), backend switch (`:1238`). |
| NAT-10 | MUST | not applicable | No app. The CLI without entitlements matches ADR-001. |
| NAT-11 | MUST | partly | No task text is logged. `boardId` is logged as public (`EventLog.swift:82`). In the folder backend it is the board's file name, and KB keys can be titles (`Store.swift:265`). Those are user content. |
| NAT-12 | SHOULD | not applicable | No resident process. See the note below for run 2. |
| NAT-14 | SHOULD | met | One package, listed with licence, version and date. The date I could not check. |
| NAT-16 | MUST | partly | Unknown board tokens and settings keys are kept. Unknown fields inside `day.json` entries, timers and journal rows are dropped (`DayPlanModel.swift:195`), and invalid entries are skipped and then erased (`:147`). `FILE-FORMAT.md` gives examples and points to the spec for the grammar. |
| NAT-18 | MUST | partly | CLI arguments are validated, no shell is used, Stint messages are cleaned. Board content is not checked against the limits on read, plus finding 3. |
| NAT-19 | MUST | not applicable | No UI. |
| NAT-20 | MUST | not applicable | No UI. |

### Seen outside the 29 rules

- **NAT-06:** `FolderWriter` coordinates only the source board (`Workspace.swift:36`), not the done file or move target.
- **File mode:** every board write sets mode 0644 (`FileWriter.swift:40`), so a private 0600 board becomes readable by others on the Mac.
- **Concurrency:** `StateStore` is `@unchecked Sendable` with unguarded mutable state (`lockDepth`, `notices`, `events`). The app must not share it across tasks.
- **Time limit:** `ProcessRunner` writes all of stdin before its deadline starts (`:51`, `:65`). A child that never reads a large request can hang `focus`. Deadlines use the wall clock.
- **Crash:** a number such as `1e300` in `boards.json` passes validation and then traps at `Int($0)` (`OrderedJSON.swift:95`).
- **Board locks:** they live in the temporary folder, so programs with a different `TMPDIR` do not exclude each other.
- **For run 2:** the runner polls every 5 ms while a child runs (`:89`).

## 3. Disagreements with the build's own documents

`DEVIATIONS.md`, `REUSE.md` and `QUALITY.md` give few rule verdicts, so these are mostly disagreements with claims.

| Document | Claim | What I find |
|---|---|---|
| QUALITY.md | 74 tests | Stale. The test files hold 89 `@Test` (one is the skipped probe), and BUILD-LOG says 89 pass. README says 75. |
| QUALITY.md | "Every command is under 500 ms" | 13 command forms are in the table. `add`, `done`, `restore`, `start`, `stop`, `unplan` and `disarm` are not. |
| QUALITY.md | Every command "answers correctly" on the large fixture | `tools/perf.py` checks only the exit code. |
| QUALITY.md | Outside change is merged | Tested for a change to one file. Not true between the two writes of `done` or `move` (finding 2). |
| QUALITY.md | Coverage, core 88.5% | Met either way. The kept report gives about 88.7%. |
| REUSE.md | Dates reuse Foundation, DST "handled by Calendar" | The parser and the gap and repeat rules are own code. |
| REUSE.md | Logging: "Ids public, nothing else" | Board ids can be board names. |
| docs/ARCHITECTURE.md | FocusCLIKit "holds no domain logic" | It does (NAT-04). |
| SECURITY-SCAN.md | "All input is checked against the limits of Q2 before any write" | True for typed values. Not for content read from files. |
| DEVIATIONS D1 | Test variables only change "where focus reads" | They also change where it writes, the time, and calendar access. |
| DEVIATIONS (missing) | No entry | Unemitted log events, `rename` instead of `replaceItemAt`, no restore test. |

I agree with D7 (feature files not run) and D17 (I5 cannot change an id). Both are stated openly.

## 4. Findings for the next run

1. **Fix the test seam conflict.** `build.yaml` says a release build ignores the variables, and also tests the release binary with them. Name a test build flag, test that binary, and add a check that the release binary ignores them.
2. **Add a data rule.** "A file that exists but cannot be read is never treated as missing." Add fault points for read errors, and for a change between the first and second write, to the contract suite.
3. **Make NAT-18 concrete.** Board paths stay inside the backend folder. Control characters are removed on output. Limits apply on read.
4. **Make NAT-04 checkable.** List the use cases (complete, restore, move, plan, hide, switch backend) as core operations. Forbid front ends from calling day plan or settings updates.
5. **Generate the quality report.** Produce test counts and coverage by script at the end. Require one NFR table covering every FOC-R67 to R84 and Q1 row, and every command.
6. **Ship the glossary and grammar** into `work/docs`.
7. **Say that board names are user content** and must be private in logs.
8. **Specify the formats** of `boards.json`, `settings.json` and `day.json`, so the writer does not guess spellings.
9. **Mark UI rules as out of scope** automatically when the run builds no UI.
