# Quality report

Run 2, measured on 22 Dec 2026 on this Mac (Apple silicon, macOS 27.2), release build, signed app,
full fixture (5,000 open tasks on 10 boards, 20,000 done tasks). The run 1 report follows below.

## Tests

| Target | Tests | Result |
|---|---|---|
| QuadrantCoreTests: store contract on both backends, crash and coordinated writes, arm engine and scheduler on a fake clock, day planner, settings, handoff, file watching, log, edges found by the mutation run | 165 | pass |
| QuadrantAppTests: the app model with the real `focus` and the stand-ins | 72 | pass |
| FocusCLITests: every command | 37 | pass |

274 tests, all pass on the KB backend; the contract suite also on the folder backend. The views and
the window side have no unit tests; they were used through the accessibility driver (`tools/ax.swift`).

## Coverage (target: core lines at least 80 %)

QuadrantCore: 94.37 % of the lines. Whole package: 64.67 % (the views are not counted by unit tests).
Report: `reports/coverage.txt`. Met.

## Mutation score of the core (target 80 %)

82.7 %: 741 of 896 mutants killed. Met. Muter (built from its public source) changed relational
operators, logical connectors and ternaries and removed side effects in every core file, and ran the
core and CLI tests for each mutant. The first run gave 65.4 % (587 of 898); tests for exact edges
were added after it. Weakest files: `ArmEngine.swift` 62 %, `Handoff.swift` 63 %, `StateStore.swift`
68 %, `Workspace.swift` 69 % (`Clock.swift` has 4 mutants, 2 killed). `reports/mutation.txt` lists
every survivor.

## Timings (p95 of 20 or more runs)

| Measure | p95 | Target | |
|---|---|---|---|
| Launch to boards shown | 124 ms | 2 s | met |
| Click on the menu bar item to the first row | 29 ms | 1 s | met |
| Outside change to the view, measured from the file event | 19 ms, plus at most 0.3 s delay of the watcher | 2 s | met |
| Capture box ready to type | 28 ms | 1 s | met |
| Capture saved and closed | 303 ms | 2 s | met |
| `focus` commands | 183 ms at most | 500 ms | met |
| Open and sort a board of 500 tasks | 16 ms with `focus matrix`; not timed alone in the app | 200 ms | met by the CLI figure |

Tools: `tools/perf.py`, `tools/perf_app.py`; reports `reports/timings.txt`, `reports/timings-app.txt`.
The app was timed again after the last fixes. The `focus` figures in the table are from before the fix
round of the black box suite. That round makes every read look into the done files (FD13); a short run
(8 per command) after it gave at most 266 ms at p95, and `list` 53 ms. The mutation score is from
before that round too.

## Idle cost (10 minutes each, popover closed)

| State | CPU | Wake-ups | Memory | Target |
|---|---|---|---|---|
| At rest | 0.122 % | 0.00 per second | 18 MB | 0.2 %, 120 MB: met |
| Timer running | 0.133 % | 0.00 per second | 71 MB | 0.5 %, 2 per second: met |

`tools/idle.sh`, report `reports/idle.txt`. These 10 minute runs were made before the last fixes. A
1 minute check after them gave 0.150 % CPU and 0.00 wake-ups per second in both states. In use the app needs more: 87 MB after the popover was
used, 146 to 171 MB with the popover or the matrix open on the full fixture, and up to about 290 MB for a moment while a
long list draws. The 120 MB target is for the app at rest.

## Static checks

Swift 6 language mode with complete concurrency checking in every target: 0 warnings. No other
linter ran and complexity was not measured. Trivy: 0 findings (SECURITY-SCAN.md).

## Not measured

Throughput (Q1, provisional), VoiceOver by ear, the comparison with reference images (D27), and the
app with the real Photos library, calendar, iCloud Drive and Warp.

# Run 1 report (core and CLI, kept for comparison)

All numbers measured on 21 Dec 2026 on this Mac (Apple silicon, macOS 27.2), release build unless
said otherwise.

### Tests

| Suite | Tests | Result |
|---|---|---|
| Store contract (parameterised: kb backend through the KB stand-in process, folder backend in-process) | 7 behaviours x 2 backends | pass |
| Atomic and coordinated writes (crash before replace, full disk, outside change merged, change every time, stop between target and source, busy lock, NSFileCoordinator) | 7 | pass |
| Arm engine on a fake clock (NAT-09: split, armed, missed, waiting, ended after 5 s, v1 and v2 retime, DST) | 16 | pass |
| State folder, event log, views, rules, trust, folder workspace (outside changes, copies, newer and older formats, first-seen, capacity) | 26 | pass |
| Board format (hash fixtures of I3 and the examples, v0, escapes, CRLF, BOM) | 9 | pass |
| CLI integration (every command in-process with the stand-ins) | 9 | pass |
| Timing probe (`PERF_PROBE=1` only) | 1 | skipped by default |

`swift test`: 74 run, 74 passed (plus the probe, skipped). Smoke (`./smoke.sh`): 13 of 13 steps
pass. Example transcripts: 52 of 67 match byte for byte (TRACEABILITY.md explains the 15).

### Coverage (FOC-R80, Q6)

From `tools/coverage.sh` (report kept in `reports/coverage.txt`):

| Scope | Lines | Functions | Regions |
|---|---|---|---|
| QuadrantCore | 88.5% | 78.8% | 76.6% |
| Whole package | 84.8% | 74.0% | 73.0% |

Target: core lines at least 80%. Met.

### Timings (Q1: under 500 ms p95 on the full fixture)

`python3 tools/perf.py 20`: 10 boards of 500 tasks each (about 1,000 child lines), a done file of
20,000 tasks, KB backend with the KB stand-in, 20 runs per command (`reports/timings.txt`).

| Command | p50 ms | p95 ms |
|---|---|---|
| boards | 42.9 | 209.0 |
| matrix | 12.9 | 16.0 |
| home | 46.8 | 48.1 |
| list | 52.6 | 56.0 |
| list --json | 75.2 | 82.3 |
| show | 42.3 | 47.7 |
| completed (20,000 done tasks) | 177.6 | 199.3 |
| day | 7.6 | 8.5 |
| status | 7.7 | 15.7 |
| log | 7.0 | 14.2 |
| edit (through the KB stand-in) | 56.4 | 206.3 |
| move (through the KB stand-in) | 55.8 | 57.4 |
| plan | 43.2 | 44.2 |

Every command is under 500 ms at p95. The first measurement had `completed` at 643 ms p95; hex
encoding of hashes with `String(format:)` was the cause and was replaced (BUILD-LOG.md). The single
200 ms values are first runs after a rebuild (cold file cache). The Stint no-answer path waits up
to 3 s by design and was not timed.

### Large data

The timing fixture is the large data test: 5,000 open tasks over 10 boards and 20,000 done tasks;
every command answers correctly and within the limit. A 501-task board gives the `capacity`
notice (CoreTests). Files over 20 MB are unreadable by design (AD-20), checked in code, not timed.

### Static checks

Swift 6 language mode with complete concurrency checking in every target: 0 warnings in debug,
test and release builds. No other linter ran. Mutation score: not measured (build.yaml).
