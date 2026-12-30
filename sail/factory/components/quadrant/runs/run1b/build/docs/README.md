# Quadrant, run 1: shared core and the `focus` command line

This package holds the shared core of Quadrant and its command line front end `focus`. The macOS app,
the widget and the folder backend as a product feature are outside run 1 (build.yaml); the folder
backend engine is built anyway because the KB stand-in and the contract suite share it.

## Layout

| Path | What it is |
|---|---|
| `Sources/QuadrantCore` | Domain model, board format reader and writer (I3), write engine (I5 semantics), views (matrix, home, list, done list, horizon), day plan and arm state machine, state folder (I4), event log (I13), settings, trust checks, workspace (backend, boards, ids, duplicates, writes). No front end code. |
| `Sources/QuadrantSystem` | Adapters to the outside: process runner, Stint (I6), KB write command (I5), calendar (EventKit, read only). |
| `Sources/FocusCLIKit` | The `focus` commands: argument parsing with swift-argument-parser, output in the wording of texts.json, error and notice lines. |
| `Sources/focus` | The executable; it only calls `FocusCLI.run`. |
| `Sources/stint-standin`, `Sources/kb-write-standin` | Stand-ins for Stint and the KB write command (E2). |
| `Tests/QuadrantCoreTests` | Core unit tests, the store contract suite per backend, atomic write and fault tests, fake clock tests. |
| `Tests/FocusCLITests` | Integration tests of every command, in-process, on the example fixture with the real stand-ins. |
| `tools/` | Fixture builder, example checker, timing script, coverage script, text table generator. |
| `stack.sh`, `smoke.sh` | Build and place the CLI; the smoke flow. |
| `reports/` | Coverage report, timings, Trivy output. |

## Build, run, test

```sh
./stack.sh up            # release build; places build/focus, build/kb-write-standin, build/stint-standin
./smoke.sh               # main flow on a fresh KB under checks/smoke
swift test               # all tests (75)
tools/coverage.sh        # tests with coverage; writes reports/coverage.txt
python3 tools/perf.py 20 # timings on the full fixture (10 boards x 500 tasks, 20,000 done)
python3 tools/check_examples.py ../input/specs/ux/cli/examples "$PWD/.build/debug" "$PWD/checks"
```

Requirements: macOS 27, Swift 6.x toolchain (Xcode 27). The only third party package is
swift-argument-parser (REUSE.md).

## Further reading

- [ARCHITECTURE.md](ARCHITECTURE.md): modules, flows and the patterns used.
- [CLI.md](CLI.md): command reference.
- [FILE-FORMAT.md](FILE-FORMAT.md): board files, state folder, event log, stand-in scripts.
- [TEST-SEAMS.md](TEST-SEAMS.md): data folder, clock, `--json`, exit codes, fakes.
