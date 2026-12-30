# Design review

## 1. In short

I reviewed 34 rules by reading the code. I built and ran nothing, so test, coverage and timing figures are as the build reports them. I did not read the black box tests. "Not found" means not found in `work/`. Paths below are relative to `work/Sources/` unless they say otherwise.

| Level | Met | Partly | Not met | Not applicable |
|---|---|---|---|---|
| MUST (24) | 9 | 13 | 1 | 1 |
| SHOULD (10) | 4 | 5 | 0 | 1 |

| Prefix | Met | Partly | Not met | Not applicable |
|---|---|---|---|---|
| DDD | 0 | 2 | 0 | 0 |
| OWT | 2 | 3 | 0 | 0 |
| REUSE | 4 | 3 | 0 | 1 |
| NFR | 0 | 2 | 1 | 0 |
| PRIN | 3 | 2 | 0 | 0 |
| NAT | 4 | 6 | 0 | 1 |

**Five most important findings**

1. **The release app lets an environment variable replace its writer.** `QUADRANT_FOCUS_COMMAND` is read without a test mode check or trust check (`QuadrantAppKit/Seams.swift:45`). The architecture says the app always runs its bundled `focus`. The app holds Calendar, Photos and Accessibility permissions.
2. **Both front ends hold domain logic.** Examples are move, complete, restore and compensating writes in `FocusCLIKit/Runner.swift`, and quadrant rules and the done list in the app. `docs/ARCHITECTURE.md` says the opposite.
3. **Data can disappear from view or from disk without a word.** A done file over 64 MB reads as empty (`QuadrantCore/Store.swift:209`). A `day.json` entry that does not parse is skipped, and the next write loses it (`QuadrantCore/DayPlanModel.swift:147`).
4. **Recovery is not shown.** The build documents state no recovery targets or backup method. I found no restore test, although the specification asks for one from a fixture git history.
5. **Input from outside can hang or crash the program.** Child output has no size limit, and writing to the child blocks before the time limit starts (`QuadrantSystem/ProcessRunner.swift:54-73`). A huge decimal number in `boards.json` would trap in `Int(Double)` (`QuadrantCore/OrderedJSON.swift:95`). I did not run this case.

## 2. Verdicts

### DDD

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| DDD-03 | MUST | partly | `docs/GLOSSARY.md` has terms, definitions and model elements. Effect, error and event schemas are missing. It still lists the widget snapshot. |
| DDD-14 | MUST | partly | Stint and KB calls sit in `QuadrantSystem/Adapters.swift`. Stint status parsing is in the core, and error mapping is repeated in `FocusRunner.swift`. |

### OWT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| OWT-A02 | MUST | partly | Test seams and fixtures work in release (`Seams.swift`, `Shell.swift:39`). Fault injection ships in `FileWriter.swift:4`. |
| OWT-A04 | MUST | met | HTTPS only (`HTTPFetcher.swift`), CryptoKit, no secrets found. State files are 0600. Task files are plain text by design. |
| OWT-A08 | MUST | partly | Stint and KB commands are trust checked (`Trust.swift`). The `focus` override is not. `boards.json` may point to any absolute path (`Store.swift:287`). |
| OWT-A09 | MUST | met | Untrusted command, refused permission and path changes are logged by class, without task text (`EventLog.swift`). Refusals are shown to the user. |
| OWT-A10 | MUST | partly | Unreadable boards and state files fail closed. See finding 3. SIGTERM also skips the quit warning (`Shell.swift:63`). |

### REUSE

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| REUSE-01 | MUST | met | Hashing uses CryptoKit. `CommandTrust` is a file permission check that the specification asks for. |
| REUSE-02 | SHOULD | partly | Own ISO 8601 parser and date arithmetic (`Basics.swift:166`), YAML built from strings (`Handoff.swift`). The own JSON writer has a reason (D8). |
| REUSE-03 | SHOULD | met | Built on `DispatchSourceTimer`, FSEvents, `flock` and rename. No store or scheduler product was rebuilt. |
| REUSE-04 | MUST | met | JSON over stdin and stdout. The error envelope follows the command contract. |
| REUSE-05 | SHOULD | not applicable | No reuse catalogue is among the inputs. Note that decision E4 names SwiftLint, which was not used. |
| REUSE-06 | SHOULD | partly | `docs/ARCHITECTURE.md:83` names patterns but often not where. The compensating write (`Runner.swift:720`) is not named. |
| REUSE-07 | MUST | partly | `REUSE.md` has false claims (section 3). It omits the board parser, command trust check, timer, event log rotation and notices. |
| REUSE-09 | SHOULD | met | No copied or patched framework code found. One dependency, used through its API. |

### NFR

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NFR-05 | SHOULD | partly | Logs and journals are capped. Child output, status file and `boards.json` are not. Done files are read whole (`Store.swift:209`). |
| NFR-06 | MUST | not met | No availability, RPO, RTO, backup or restore text in the build documents. No restore test found in `work/Tests`. |
| NFR-13 | MUST | partly | Most targets are measured or listed. Restore, and time correctness and offline targets (Q8, Q9), are in neither list. Board sort is not timed in the app. |

### PRIN

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| PRIN-01 | MUST | partly | `ArmEngine.tick` (line 575) is a second scheduler used only by tests. Field limits exist twice (`Validation.swift`, `FieldRefusal.swift`). Two near equal home list functions (`Views.swift:69`, `163`). |
| PRIN-02 | MUST | partly | Settings and day plan readers accept key aliases that no specification asks for. Some are listed in D3. |
| PRIN-03 | SHOULD | met | Protocols have test doubles or two uses. `BoardChangeStream` is unused by the app but a criterion asks for it. |
| PRIN-05 | MUST | met | Varying values are settings with defaults. Fixed numbers come from the specification. |
| PRIN-06 | MUST | met | All settings have defaults. Only the backend must be chosen first, as specified. |

### NAT

| Rule | Level | Verdict | Evidence |
|---|---|---|---|
| NAT-01 | MUST | met | Status item with popover (D19), standard shortcuts, settings window, template icon, accessibility labels. By reading only. |
| NAT-02 | SHOULD | partly | Mostly clear names. `struct Double` shadows `Swift.Double` (`Workspace.swift:260`). |
| NAT-04 | MUST | partly | `Runner.swift:667-830`, `ModelSettings.swift:102-127`, `ModelDay.swift:410`, `AppModel.swift:328-353`. |
| NAT-10 | MUST | met | ADR-001 approves no sandbox. Hardened runtime, and each entitlement has a reason (`SECURITY-SCAN.md`). The test ADR-001 promises for file writes was not found. |
| NAT-11 | MUST | partly | No secrets. Board ids are logged as public (`EventLog.swift:82`), and a board id is a name the user chose. |
| NAT-12 | SHOULD | partly | `Pulse` sets leeway. At rest it still polls Stint every 30 s (`ModelDay.swift:124`) and re-reads all boards every 60 s (`ModelLoading.swift:214`). Child waits poll every 5 ms. |
| NAT-14 | SHOULD | met | Only swift-argument-parser, listed with reason, licence and release date. |
| NAT-16 | MUST | partly | `docs/FILE-FORMAT.md` has versions and examples, and points to the specification for the board grammar. `day.json` drops unknown entry keys. |
| NAT-18 | MUST | partly | Links are validated and the handoff never sends Return. `boards.json`, status file and command output have weak bounds (findings 1 and 5). |
| NAT-19 | MUST | met | Views use `Token` names. My search found literals only in `Tokens.swift`, plus one black fill for the template icon (`StatusItem.swift:78`). |
| NAT-20 | MUST | not applicable | The first images are made after a look is approved. None is approved yet (D27). |

**Concurrency (NAT-03, outside the 34):** all targets use Swift 6 mode. There are 14 `@unchecked Sendable` types, so the compiler does not check those.

## 3. Disagreements with the build's own documents

The three documents give almost no verdict per rule, so I compare their claims.

| Claim | What the code shows |
|---|---|
| `ARCHITECTURE.md`: the core holds every rule (NAT-04). | Not so. See NAT-04 above. |
| `REUSE.md`: EventKit never requests access. | The app requests full access (`CalendarSource.swift:46`). |
| `REUSE.md`: ISO 8601 parsing and DST handling are reused from Foundation. | The parser is own code, and so is part of the date logic. |
| `REUSE.md`: drag and drop uses its own transfer types. | It drags plain text with a prefix (`CommonViews.swift`). |
| `SECURITY-SCAN.md`: external commands run only after trust checks. | The `focus` override is not checked. |
| `SECURITY-SCAN.md`: only ids are public in logs. | The board id is the board's name. |
| D20: test mode touches nothing outside its fixtures. | This depends on `QUADRANT_STATE_DIR`. The `focus` override works without it. |
| D11: the scan lists no CLI entitlements. | The scan lists the calendar entitlement for `focus`. |
| D9 and D10: scheduler is for a later app; mutation not measured. | Both are out of date. The app exists and a score is reported. |
| D29 presents no sandbox as a deviation from NAT-10. | I count NAT-10 as met, because ADR-001 approves it. |
| D27 presents missing screenshots as a deviation. | I count NAT-20 as not yet applicable. |

I agree that REUSE-05 could not be checked. `QUALITY.md` is open about having no linter. It has nothing on recovery, and it says some figures predate the last fixes.

## 4. Findings for the next run

1. **Test seams.** `build.yaml` says a release build ignores them, while the finish line tests the release program (D1, D20). Ask for a separate signed test build, and a check that the release build ignores every seam.
2. **Core boundary.** Require one core operation each for complete, restore, move, edit and quadrant changes. Front ends only call them and show the result.
3. **Limits.** For every limit, require a visible outcome and a test just past it. Include the done file and child output. The time limit must cover writing to the child.
4. **State files.** Say clearly that NAT-16 applies to `day.json` and `settings.json`.
5. **Recovery and static checks.** Make the restore test, the linter and the complexity limit named finish line commands.
6. **Decision conditions.** Turn each promise in an ADR, such as the file write test, into a listed check.
7. **Unbuilt phases.** `build.yaml` says the folder backend is not built, yet it exists and the app offers it (D2, D21). Decide whether to hide it or to bring it into scope with its criteria.
8. **Build documents.** Ask for a verdict per rule, and a file reference for each claim in `REUSE.md`. Remove or update old run entries.
9. **Screenshots.** Name the run that captures the first images and the step where the designer approves them.
