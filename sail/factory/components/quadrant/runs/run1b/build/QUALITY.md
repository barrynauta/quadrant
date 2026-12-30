# Quality report (run 1)

All numbers measured on 21 Dec 2026 on this Mac (Apple silicon, macOS 27.2), release build unless
said otherwise.

## Tests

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

## Coverage (FOC-R80, Q6)

From `tools/coverage.sh` (report kept in `reports/coverage.txt`):

| Scope | Lines | Functions | Regions |
|---|---|---|---|
| QuadrantCore | 88.5% | 78.8% | 76.6% |
| Whole package | 84.8% | 74.0% | 73.0% |

Target: core lines at least 80%. Met.

## Timings (Q1: under 500 ms p95 on the full fixture)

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

## Large data

The timing fixture is the large data test: 5,000 open tasks over 10 boards and 20,000 done tasks;
every command answers correctly and within the limit. A 501-task board gives the `capacity`
notice (CoreTests). Files over 20 MB are unreadable by design (AD-20), checked in code, not timed.

## Static checks

Swift 6 language mode with complete concurrency checking in every target: 0 warnings in debug,
test and release builds. No other linter ran. Mutation score: not measured (build.yaml).
