# Quadrant: shared core, `focus` command line and the macOS app

This package holds the shared core of Quadrant, its command line front end `focus` (run 1c) and the
macOS app Quadrant.app (run 2). The app starts with boards in a plain folder; a knowledge base with its
own write command is a setting. The widget is not built (build.yaml, phase 3).

## Layout

| Path | What it is |
|---|---|
| `Sources/QuadrantCore` | Domain model, board format (I3), write engine (I5), views (matrix, home, done list, horizon), day plan, arm state machine and the app's scheduler, settings, handoff text, weather and photo rules, state folder (I4), event log (I13). No front end code. |
| `Sources/QuadrantSystem` | Adapters to the outside: process runner, Stint (I6), KB write command (I5), the app's calls of `focus`, calendars (EventKit), file events (FSEvents), HTTP. |
| `Sources/FocusCLIKit`, `Sources/focus` | The `focus` commands and the executable. |
| `Sources/QuadrantAppKit`, `Sources/Quadrant` | The app: one model, its views (SwiftUI) and its windows (AppKit), and the executable. |
| `Sources/stint-standin`, `Sources/kb-write-standin` | Stand-ins for Stint and the KB write command (E2). |
| `packaging/` | Info.plist, entitlements and icon of the app bundle. |
| `Tests/QuadrantCoreTests` | Core unit tests, the store contract suite per backend, atomic write and fault tests, fake clock tests. |
| `Tests/FocusCLITests` | Every command, in-process, on the example fixture with the real stand-ins. |
| `Tests/QuadrantAppTests` | The app's model without windows, with the real `focus` and the stand-ins. |
| `tools/` | Fixture builder, accessibility driver (`ax.swift`), timing and idle scripts, coverage script, text table and icon generators. |
| `stack.sh`, `smoke.sh` | Build, sign and place the CLI and the app; the smoke flow. |

## Build, run, test

```sh
./stack.sh up            # release build; places build/focus, build/Quadrant.app and the stand-ins
open build/Quadrant.app  # the real app, on your own settings
./smoke.sh               # main flow of the CLI and the app on a fresh KB under checks/smoke
swift test               # all tests
tools/coverage.sh        # tests with coverage; writes reports/coverage.txt (not in the repository)
python3 tools/perf.py 20 && python3 tools/perf_app.py 20   # timings on the full fixture
tools/idle.sh 600        # CPU, memory and wake-ups at rest and with a timer
```

Requirements: macOS 27 and a Swift 6.x toolchain (Xcode 27). `stack.sh` signs with
`QUADRANT_SIGN_IDENTITY` when set, else with the maintainer's local certificate when the Mac has it,
else ad hoc; an ad hoc or self-made signature makes macOS warn at the first start. The only third
party package is swift-argument-parser (REUSE.md). `smoke.sh`, `perf_app.py` and `idle.sh` drive the
app through the accessibility interface, so the terminal needs that permission, and they take the
keyboard focus while they run.

## Using the app

Quadrant lives in the menu bar and has no Dock icon until a window is open. A click on the icon opens
the popover with Home, Matrix and My day; a right click opens a menu. The first start asks nothing: Quadrant makes a
folder `Boards` with the boards Work and Personal in its state folder. Other boards (a folder of
markdown files, or a knowledge base with its own write command) are a setting. Boards are added, deleted and
hidden in Settings, Boards; a board can go when it has no open to-dos, and its files move to `_archive`. Control Option Command Space opens the capture box from any app; the
combination is a setting. Data stay where they are: tasks in the board files, the day plan and
settings in `~/Library/Application Support/Quadrant/`.

## Further reading

- [ARCHITECTURE.md](ARCHITECTURE.md): modules, flows and the patterns used.
- [GLOSSARY.md](GLOSSARY.md): terms, stored values and the labels the app shows.
- [CLI.md](CLI.md): command reference.
- [FILE-FORMAT.md](FILE-FORMAT.md): board files, state folder, event log, stand-in scripts.
- [TEST-SEAMS.md](TEST-SEAMS.md): data folder, clock, `--json`, exit codes, fakes.
