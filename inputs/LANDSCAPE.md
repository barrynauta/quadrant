# Landscape and reuse (input to step 2)

Written by the operator on 21 Dec 2026 for the step 2 writer. Facts about programs outside Quadrant that read or write the same data, and what is already chosen. Where this file and the approved requirements differ, the requirements win.

## Other programs that read or write the same data

| Program | What it does with the data | Source |
|---|---|---|
| Stint (separate app, public) | Runs the one focus and break timer. Quadrant drives it; Stint writes its own status file. Contract v1: links `stint://start`, `stop`, `pause`, `resume`, `task`; a `stint` CLI (`start`, `stop`, `pause`, `resume`, `task`, `status --json`, exit 2 on refusal); a status file `~/Library/Application Support/Stint/status.json` written atomically, with `state`, `task`, phase, start and end times, `from` (the caller's name) and `lastError`. A start while a timer is active is refused. Contract v1 has **no request to change the end time** of a running timer; FOC-R97 needs one (raise it as a question: a Stint contract change, or stop and start). | https://github.com/barrynauta/stint, `CONTRACT.md` |
| The KB's own write tools | Add, complete, reschedule and list tasks on the KB boards; every write passes kb-gate. | the approved requirements (FOC-R34, FOC-R79) |
| kb-gate | Checks every text written into the KB; replaces secrets, may quarantine a write. | FOC-R34, FOC-R86 |
| nightly-pass | A nightly script that adds tasks to the KB boards. | FOC-R79 |
| Claude Code and other agents | Use the `focus` CLI (and may edit board files directly). | FOC-R81, V4, V29 |
| Focus Board (v1, the current app) | Reads and writes the same KB board files today; drives Stint with `from=focus-board`. Runs next to Quadrant until Quadrant replaces it. | https://github.com/barrynauta/focus-board |
| iCloud Drive | Syncs the markdown folder of the iCloud backend between Macs; may leave conflict copies and files that are not downloaded. | FOC-R88, FOC-R89 |
| Claude on Barry's phone | The iOS widget reads the tasks; outside the factory. | D30 |

KB board format (today, before the migration of D4): the boards are listed in `boards.json`; one markdown file per board; a task is one checklist line, `- [ ] <date prefix>: <text> (added <date> via <source>) #tag (due YYYY-MM-DD)`; done tasks move to a done file. The migrated line format is the one the requirements define.

## Reuse: what is already chosen

- Apple frameworks first (STD-11, STD-13): SwiftUI and AppKit for the menu bar app, EventKit for the calendar, Open-Meteo for the weather (D25, D29), PhotoKit for the photo, WidgetKit for the macOS widget, UserNotifications only where Stint does not cover it.
- Swift 6 with complete concurrency checking, macOS 27 minimum (STD-15).
- Stint for the timer (D42). No third-party Swift packages are chosen yet; propose one only with a reason and an alternative.
- Open, checked in the phase 0 spike of the build (A4 of step 2, D36): check that the app, its macOS widget and the CLI can share one container (App Group) with Barry's local signing certificate. If not, say what the fallback is.
