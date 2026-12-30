# Decisions: quadrant (step 30a)

Date: 21 Dec 2026. Input: `validation/ac-findings.json` (7 findings: 0 blocker, 3 major, 4 minor), `validation/spec-feedback.json`, `inventory/inventory-review.md`, the approved specs in `specs/`. Personal App SAT: no HTTP API, no business process, no CDM, so steps 21b, 22b and 23b have no findings and no `domain-findings.json` exists.

Ids: these decisions use `FD` (factory decision), `E` (environment) and `Q` (quality target), so they never clash with the approved project decisions `D1` to `D47` of `specs/DECISIONS.md`, which stand and are not re-decided here.

## Source hierarchy

When sources disagree, the first one wins:

1. The approved project decisions `specs/DECISIONS.md` (D1 to D47) and the answered QUESTIONS files: they are the owner's own words, and every step was written from them.
2. The acceptance criteria and their `.feature` files (`specs/stories/`) for behaviour: they are the test contract (D38), and step 40 may not change them.
3. The requirements (`specs/requirements/REQUIREMENTS.md`, FOC-R..) for scope and rules the criteria do not cover.
4. The CLI contract (`specs/ux/cli/COMMANDS.md`, `texts.json`) and ARCHITECTURE I2 to I5 for the wire format: output, JSON fields, exit codes, file formats.
5. ARCHITECTURE (AD-.., sections 3 to 7) for mechanics, states and limits.
6. The macOS design (`specs/ux/macos/SURFACES.md`, `TEXTS.md`, tokens) for screens and texts.
7. These decisions, for what all of the above leave open.

Why: the owner approved steps 1 to 4 in this order, each built on the one before; the criteria are the closest to what is tested, the contract is the closest to the bytes.

**Error output, one format for the whole component:** the CLI's plain line `focus: <message>` on stderr, or with `--json` one compact JSON error line with `schema` 1 and an `error` object (`class`, `message`, `taskId` and the extra fields of COMMANDS 0.2), exit codes of COMMANDS 0.1 and ARCHITECTURE I2. The app shows notices as SURFACES says. No other error format is used.

## Decisions by theme

### Command line

| Id | Topic | Decision | Status | Closes |
|---|---|---|---|---|
| FD1 | Order of the CLI checks | Help, then usage (1), backend not set (8), read failures (5), not found (2, task id before board), field and state rules (4), conflict (3), write failures (5, 6), Stint (7); first failure wins, nothing written | provisional | F-001 |
| FD8 | Contract changes | Only: the check order of FD1, the test-only environment variables of E1, the widget filter of FD2 | follows the specs | none |

### Day plan, timer and widget

| Id | Topic | Decision | Status | Closes |
|---|---|---|---|---|
| FD2 | Medium widget and hidden boards | The widget lists tasks of shown boards only in every size; a CLI-planned task of a hidden board is left out of the next day items; the day view still shows it | provisional | F-002 |
| FD3 | Resize past the focus end | Running timer: `retime` with focus until now and break to slot end (US-31/AC8); start with no timer running: break only (US-29/AC5, US-17/AC17) | follows the specs | F-003 |
| FD4 | Grace before ended | Ended only when more than 5 s past `ends`; at plus 5 s still running | follows the specs | F-004 |

### Testability, names and limits

| Id | Topic | Decision | Status | Closes |
|---|---|---|---|---|
| FD5 | Manual criterion | US-20/AC9 kept, tagged `@manual`, outside the automated count | follows the specs | F-005 |
| FD6 | Unticked and hidden | One state: shown or hidden; app says ticked and unticked, CLI says show, hide and `hidden` | follows the specs | F-006 |
| FD7 | Weather size limit | Over 262,144 bytes is unavailable; exactly that is read; Wikimedia 10 MB by the same rule | follows the specs | F-007 |

## Environment choices

| Id | Topic | Choice | Status |
|---|---|---|---|
| E1 | Test seams | Test builds only: `QUADRANT_STATE_DIR`, `QUADRANT_NOW` with `QUADRANT_CLOCK` (`fixed` or `running`), `TZ`, `QUADRANT_STINT_STATUS`, calendar, photo and weather fixtures; stand-in paths in `settings.json`; `APP_CLI`, `APP_BUNDLE`; no ports | provisional |
| E2 | Stand-ins keep state | Stint stand-in rewrites the status file on accepted requests and logs every request; KB write stand-in writes the real board files with a fake gate and logs requests; both scripted from `STANDIN_DIR` | provisional |
| E3 | Short times | Clock-measured expiries by the injected clock; real waits at the lowest allowed settings (lock waits 0.5 s, KB command 1 s, app call to `focus` 2 s, handoff 5 s); Stint no answer tested with a 4 s stand-in delay | provisional |
| E4 | Reuse | No reuse catalogue; reuse the chosen products (file system, KB write command, iCloud Drive, Stint, EventKit, PhotoKit, Open-Meteo, Wikimedia, Warp, Claude Code, swift-argument-parser, WidgetKit, SwiftLint, Muter); no identity provider, broker, gateway or database | follows the specs |
| E5 | Fixtures and machine | Invented data; full fixture 10 x 500 tasks plus 20,000 done; timing on the named Mac, p95 of 20 runs | follows the specs |

## Quality targets

| Id | Characteristic | Target (measure, unit, condition) | Source |
|---|---|---|---|
| Q1 | Response time and throughput | CLI under 500 ms; capture 1 s and 2 s; popover 1 s; launch 2 s; board sort 200 ms; outside change 2 s (p95 of 20, full fixture, named Mac). Throughput, provisional: 2 sequential CLI commands per second; 5 concurrent writers end in 0 or `busy` within 3 s, none lost | D28, section 7; throughput decided here |
| Q2 | Limits | AD-19 field limits, 10 boards, 500 tasks per board, 20,000 done, 256 KB weather, 10 MB photo, 200-character Stint message, 8,000-character handoff, 2 MB event log; a defined outcome beyond each | AD-19, 5.x, FOC-R77 |
| Q3 | Availability and recovery | No availability target; KB: RPO 1 h, RTO one working day, git and Time Machine; folder: Time Machine; restore tested from a fixture git repository | D36, FOC-R76 |
| Q4 | Data integrity | No task lost under crash, two writers, full disk, change between read and write | FOC-R75 |
| Q5 | Design load and scaling | One user, one Mac, 10 x 500 tasks; no scaling out; state in files only | D44, FOC-R77 |
| Q6 | Maintainability | Core: 80 % lines, 80 % mutation, no HIGH lint findings, complexity at most 10, strict concurrency | D33, FOC-R80 |
| Q7 | Idle cost | At rest under 0.2 % CPU and 120 MB; timer running under 0.5 % and 2 wake-ups per second | FOC-R74 |
| Q8 | Time correctness | Time left within 1 s; correct after sleep, wake, restart, time zone change, DST | FOC-R71 |
| Q9 | Offline, compatibility, privacy | Works offline; macOS 27.0; only the 5.9 hosts, rounded location | FOC-R78, FOC-R79, FOC-R81 |

## Back to the process: needs Barry

None. No decision here changes the meaning of an approved step: F-003 was not a contradiction (the two criteria cover a running timer and a start), F-002 follows the literal text of FOC-R55, FOC-R98 and SURFACES W, and F-001 fills a gap the contract left open. Every decision is `follows the specs` or `provisional`; none is `proposed`.

## Questions for the owner, by impact

1. **FD1** (affects every CLI error test): confirm the check order help, usage, backend, read failures, not found, field rules, conflict, write failures, Stint.
2. **FD2** (widget): confirm that the medium widget leaves out a CLI-planned task of a hidden board, and say whether the small widget shows the title of such a task while its timer runs.
3. **E1 and E2** (test harness): confirm the environment variable and stand-in file names, or name others in the build profile.
4. **Q1**: confirm the provisional throughput target.
5. Optional wording, no change of meaning: say "running" in US-31/AC8 (FD3), add the 5 s boundary to US-18 (FD4), name 256 KB in US-02/AC15 (FD7).

## After run 1b (22 Dec 2026): owner decisions

The owner answered the run 1b questions (REPORT.md, the step 80 DOC-CHECK.md differences X1 to X5, the patch round gaps of tests/work COVERAGE.md) on 22 Dec 2026. They are in `validation/run-findings.json` as R-001 to R-013 and closed below. These are the owner's own words, so they rank with level 1 of the source hierarchy, above the criteria and the contract where they differ. Earlier decisions are not rewritten: FD1, FD8 and Q4 carry `refined_by` and `later_change`.

| Id | Topic | Decision | Closes | Refines |
|---|---|---|---|---|
| FD9 | Restored task on today's plan | Restore does not reopen a done day entry; plan does not change it; to start it again: unplan, then plan | R-001 (X1) | |
| FD10 | Status without Stint | Check the Stint program first; missing means not installed, whatever status file exists | R-002 (X2) | |
| FD11 | Help for one command | `focus help <command>` equals `focus <command> --help`, exit 0 | R-003 (X3) | |
| FD12 | Place of options | Options after the command name; before it is a usage error, exit 1; help and version anywhere | R-004 (X4) | FD8 |
| FD13 | Open and done at once | Done copy wins (AD-06); reads report, the next write or a repeated done repairs; never shown twice after | R-005 (X5) | Q4 |
| FD14 | New id on the KB backend | US-38 AC7 left out on the KB backend; I5 unchanged; kept for the folder backend | R-006 (F1) | |
| FD15 | US-54 text | Contract text of COMMANDS 2.10 wins; story text corrected in the next spec round | R-007 | FD8 |
| FD16 | File exists but unreadable | Never replaced; exit 5 naming the file; 5.4 stays for files that do not parse | R-008 | FD1 |
| FD17 | Hide a hidden board | done.boardAlready, exit 0, nothing changes | R-009 | |
| FD18 | Outside edit between two writes | Exit 3, nothing lost, user runs it again; fixes design review finding 2 | R-013 | Q4 |
| FD19 | Requested entry Stint never saw | Marked missed with a notice; never requested again on its own | R-010 | |
| FD20 | Requested entry blocking others | Tested in run 2 with the app's scheduler | R-011 | |
| FD21 | Repeated done | done.alreadyCompleted, exit 0, still stops the task's timer (FOC-R85) | R-012 | |

Gate (30b, 22 Dec 2026): passed, 0 blockers open, 0 majors without a default.

## After run 1c (22 Dec 2026)

| Id | Topic | Decision | Closes | Refines |
|---|---|---|---|---|
| FD22 | FD18 on the KB backend | A retry after a crash and an outside edit may exit 0 when the edit is kept (KB write command, FOC-R30); exit 3 stays for the folder backend; nothing lost on either | R-014 | FD18 |

## After run 2 (22 Dec 2026)

The UI writer of run 2 left 90 screen criteria `@manual`, 65 of them for want of a test seam or fixture format (tests/work COVERAGE.md, nine questions). Claude proposed an answer to each; Barry approved all nine (16:12: "Yes"). The questions are run findings R-015 to R-023. The seams are for test builds only, as E1; a release build ignores them.

| Id | Topic | Decision | Closes | Refines |
|---|---|---|---|---|
| E6 | Test seam: moving the running clock | `QUADRANT_CLOCK_FILE` (`now`, `tz`) moves the running clock; distributed notifications `...test.willSleep` and `...test.didWake` fake sleep and wake | R-015 | E1 |
| E7 | Test seam: weather, photo and network fixtures, request record | Weather fixture = the Open-Meteo answer body or `timeout`; photo folder with sidecar JSON; `QUADRANT_NETWORK` online/offline; `QUADRANT_NETWORK_LOG` records requests, none leave the Mac | R-016 | E1 |
| E8 | Test seam: handoff record instead of Warp | `QUADRANT_HANDOFF_RECORD` logs launchConfig, open, marker, pasteboard and paste instead of doing them; `QUADRANT_HANDOFF_MARKER` ready, never or a delay | R-017 |  |
| E9 | Test seam: calendar fixture format | Calendar fixture JSON with calendars and events; selection in `settings.json`; a rewrite of the file = a calendar store change | R-018 | E1 |
| E10 | Test seam: notification record | `QUADRANT_NOTIFICATION_LOG` records every posted notification as a JSON line | R-019 |  |
| E11 | Test seam: file watcher off or failing | `QUADRANT_WATCH` on, off (poll fallback only) or fail | R-020 |  |
| FD23 | Hour rows of the day view carry a label | Each hour row of the day view has the accessibility label `HH:00` on the element that takes a drop | R-021 |  |
| E12 | Timing targets stay manual in v2 | The percentile timing criteria stay manual in v2, measured by hand on the named Mac (E5) | R-022 | E5 |
| E13 | Test seam: places and albums; hotkey recorder manual | `QUADRANT_PLACES_FIXTURE` JSON list of places; subfolders of the photo fixture are albums; the hotkey recorder stays manual | R-023 | E1, E7 |
