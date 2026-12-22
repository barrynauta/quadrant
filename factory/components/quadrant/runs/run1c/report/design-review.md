# Design review

**Tue 22 Dec 2026 02:40:45 CET**

Scope and assumptions: I read the code and ran nothing, so crash and race findings come from reading. There is no reuse catalogue among the inputs. Run 1 has no app, so screen rules are not applicable. Paths are relative to `work/`, and `Core` means `Sources/QuadrantCore`.

## 1. In short

29 rules reviewed.

| Level | Met | Partly | Not met | Not applicable |
|---|---|---|---|---|
| MUST (20) | 4 | 8 | 4 | 4 |
| SHOULD (9) | 4 | 3 | 1 | 1 |

| Prefix | Met | Partly | Not met | N/A |
|---|---|---|---|---|
| DDD (2) | 0 | 2 | 0 | 0 |
| OWT (5) | 2 | 2 | 1 | 0 |
| REUSE (8) | 5 | 2 | 1 | 0 |
| NFR (3) | 0 | 2 | 1 | 0 |
| NAT (11) | 1 | 3 | 2 | 5 |

**Five most important findings**

1. **Domain logic sits in the CLI (NAT-04).** Completion, move, undo of outside edits, the move journal, backend switching, board hiding and planning live in `Sources/FocusCLIKit/Runner.swift`. The app in the next run would have to copy them.
2. **Changes can be left half done or overwritten (OWT-A10).**
   - `boards hide` saves the setting, then takes entries off the day (`Runner.swift:332-359`). If the second step fails, a rerun says "already hidden" and never repairs it.
   - `backend set` has the same shape (`Runner.swift:1282-1316`).
   - `ArmEngine.save` (`Core/ArmEngine.swift:521`) writes back a stale copy of an entry after calls to Stint. It can undo a concurrent disarm or bring back a removed entry.
3. **`day.json` loses what it does not understand (NAT-16).**
   - Only unknown top-level keys are kept (`Core/DayPlanModel.swift:163`).
   - Unknown fields inside entries and journal items vanish on the next write.
   - An entry that does not parse is deleted (`:147`).
   - An unknown arm state becomes `unarmed` (`:180`).
4. **Outside input can crash the CLI or reach the terminal raw (NAT-18).**
   - `--duration 200000000000000000h` overflows at `Core/Validation.swift:91`.
   - A number such as `1e300` in `boards.json` traps at `Core/OrderedJSON.swift:95`.
   - Descriptions, notes, subtasks and links are not checked for control characters, although AD-19 requires it.
   - Titles and these fields are printed unfiltered (`Runner.swift:498-523`), so another program can inject terminal escape codes.
5. **Recovery and NFR evidence is missing (NFR-06, NFR-13).** The build docs state no RPO or RTO and no restore procedure. The restore test from a git fixture (Q3) does not exist. Throughput, concurrent writers and complexity are neither measured nor listed as not measured.

## 2. Verdicts

### DDD

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| DDD-03 | MUST | partly | A good glossary is in `input/decisions/glossary.md`, but the build's docs neither hold nor link it. "Effect", an exposed JSON object, has no term. No CDM applies. |
| DDD-14 | MUST | partly | `StintCLI` and `KBCommandWriter` translate exit codes. Stint status parsing is in the core (`Core/Timer.swift`), and its state strings are compared in `ArmEngine` and `Runner.status`. |

### OWT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| OWT-A02 | MUST | partly | Errors reveal no internals. Test variables work in release (`Core/StateStore.swift:33`, `Core/Clock.swift:61`), against E1. `stack.sh` puts the stand-ins next to `focus`. |
| OWT-A04 | MUST | met | CryptoKit only, no secrets, no network in this code. State files are 0600. |
| OWT-A08 | MUST | met | No code objects are deserialised. Commands are checked for owner and mode before each run (`Core/Trust.swift`). |
| OWT-A09 | MUST | partly | Conflicts, quarantine and path changes are logged. A refused untrusted `--write-command` logs no event (`Runner.swift:1296`). |
| OWT-A10 | MUST | not met | Finding 2. Also, `done` can write the board and then exit 5 `busy` when the day plan update fails. |

### REUSE

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| REUSE-01 | MUST | met | SHA256 and the system random generator. The path trust check is small and specific to the spec. |
| REUSE-02 | SHOULD | not met | Own ISO 8601 parser and formatter, own calendar arithmetic (`Core/Basics.swift`), own JSON writer and ordered parser. The writer has a stated reason; the date code has none. The parser accepts second 99 and any offset. |
| REUSE-03 | SHOULD | met | Files, `flock`, KB write command, Stint, EventKit. The file engine is the specified folder backend. |
| REUSE-04 | MUST | met | JSON and exit codes as the contract and decisions fix them. No HTTP interface. |
| REUSE-05 | SHOULD | met | No catalogue, so only the build profile applies. It is followed. |
| REUSE-06 | SHOULD | partly | `docs/ARCHITECTURE.md` names patterns, mostly without the place. The arm states have no transition table; transitions are spread over `ArmEngine` and `Runner`. "Command pattern" is a type switch (`Runner.dispatch`). |
| REUSE-07 | MUST | partly | `REUSE.md` omits own date arithmetic, id making, event log rotation, the state store, the trust check, Stint and the KB write command. It lists own ISO parsing as reuse. |
| REUSE-09 | SHOULD | met | Nothing vendored or patched. |

### NFR

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NFR-05 | SHOULD | partly | Board size, event log, journal and `.bad-` files are capped. Child process output, stdin and the done file are read whole before any check. A done file over 64 MB reads as empty with no notice (`Core/Store.swift:191`), although AD-20 wants it readable. `firstSeen` is never pruned for tasks that vanish. |
| NFR-06 | MUST | not met | Finding 5. The targets exist only in the input specs. |
| NFR-13 | MUST | partly | Timings and coverage are measured, mutation is listed. `perf.py` skips `add`, `done`, `restore`, `start` and `stop`. Q1 throughput and Q6 complexity and lint are not measured. |

### NAT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NAT-01 | MUST | not applicable | No screens. |
| NAT-02 | SHOULD | partly | Core names read well. The CLI has `T()`, `ws`, `p`, `c` and `from(any:)`. |
| NAT-04 | MUST | not met | Finding 1. There is also no single storage interface: I1 `TaskStore` is absent, writes use `BoardWriting`, and reads are concrete calls. |
| NAT-10 | MUST | not applicable | No app. ADR-001 leaves the CLI unsandboxed. |
| NAT-11 | MUST | partly | No secrets, no task text in logs. Board ids are board names chosen by the user and are logged as public (`Core/EventLog.swift:82`). |
| NAT-12 | SHOULD | not applicable | One-shot CLI, no timers. Lock and child waits poll at 20 ms and 5 ms, bounded by timeouts. The app run must state idle targets. |
| NAT-14 | SHOULD | met | One Apple package, listed with version, licence and tag date (date not checked). |
| NAT-16 | MUST | not met | Finding 3. The board grammar in `docs/FILE-FORMAT.md` is only "in short". `boards.json` is not described, and event lines carry no version. |
| NAT-18 | MUST | partly | Argument arrays, no shell, and `--` before the title are good. Finding 4 is the gap. |
| NAT-19 | MUST | not applicable | No UI. |
| NAT-20 | MUST | not applicable | No UI. |

### Other observations (not step 70 review rules)

- **Writes:** `Core/FileWriter.swift` renames without `fsync`, and sets every written board file to 0644 (`:44`). The spec names `replaceItemAt`, and this change is not recorded as a deviation.
- **Board locks:** they live under `$TMPDIR`. Two processes with different `TMPDIR` values do not share a lock.
- **Coordination:** `NSFileCoordinator` covers only the source board file, not the done file or the target board.
- **Concurrency:** Swift 6 mode is on, but eight types are `@unchecked Sendable`. Some, such as `StateStore`, hold unguarded mutable state.
- **Time:** the injected clock is used consistently. The `Date()` calls I saw outside the clocks are timeouts and durations.
- **Scope:** the folder backend and `QuadrantRules` go beyond run 1. `backend set folder` exposes that backend to users. The contract suite explains the engine, not the folder listing or copy handling.

## 3. Disagreements with the build's own documents

`DEVIATIONS.md`, `REUSE.md` and `QUALITY.md` give no verdict per rule, so I compare their claims.

| Claim | What the code shows |
|---|---|
| `docs/ARCHITECTURE.md`: FocusCLIKit "holds no domain logic" | Not so (finding 1). |
| `docs/ARCHITECTURE.md`: ports and adapters | True for Stint, KB writes and the clock. The core does its own file access for state, boards and the log. |
| `SECURITY-SCAN.md`: all input is checked against the Q2 limits before any write | Control characters are checked for titles only. Large duration input crashes. |
| `TRACEABILITY.md`: US-45 keep what is not understood, built | True for board files, not for `day.json`. |
| `TRACEABILITY.md`: US-46 share the day plan safely, built | The stale write-back in `ArmEngine.save` breaks this. |
| `REUSE.md`: ISO 8601 parsing under "reused" | It is own code. |
| `REUSE.md`: REUSE-05 could not be checked | It can be checked against the build profile, and it is met. |
| `QUALITY.md`: 74 tests | The sources hold 99 `@Test` entries, and `BUILD-LOG.md` rounds 4 and 5 say 99. The file is stale. |
| `QUALITY.md`: core 88.5%, package 84.8% | `reports/coverage.txt` says 88.79% and 85.91%. The target is still met. |
| `QUALITY.md`: 52 of 67 transcripts, 15 differ | `TRACEABILITY.md` says 53 and 14. |
| `DEVIATIONS.md` D13: the store API is only synchronous | The bigger gap is that I1 `TaskStore` does not exist. |

I found no rule that the build reports as not met and I find met. D1 (test variables in release) and D7 (feature files not run) are reported honestly.

## 4. Findings for the next run

**Briefs**
- Name the use cases that must be in the core: complete, move, restore, plan, hide board, switch backend. Ask for a check that the CLI never calls `updateDay` or builds a `WriteRequest`.
- Make the writer refresh `QUALITY.md`, `REUSE.md` and `TRACEABILITY.md` after the last fix round, with numbers generated from reports.
- Add the app work only after the core holds these use cases.

**Decisions**
- Settle the conflict between E1 ("a release build ignores them") and `build.yaml` (the finish line tests the release binary). A separate test build flag would solve it.
- Say how multi-file changes recover: an intent record that is replayed, or an order that a rerun repairs.
- Say whether board names count as user content in logs.
- Say whether I1 `TaskStore` is binding.

**Rules and checks**
- Make NAT-16 explicit: unknown fields are kept at every depth, and unreadable records are never dropped. Test it with a round trip.
- Add to NAT-18: no trap on any input (checked arithmetic), and control characters are filtered both on input and on display.
- Add black-box tests for a failure between two writes, for two concurrent writers, and for a restore from git.
- Run a complexity and lint tool, since Q6 sets a limit that nothing checks.
