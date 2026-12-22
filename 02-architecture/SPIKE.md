# Phase 0 spike (ARCHITECTURE 2.1 phase 0, section 13)

Started 22 Dec 2026 on Barry's word ("do phase 0"). Each check ends passed, or with its fallback chosen. Checks that need Barry at the Mac (signing prompts, permission prompts, watching the screen) are listed at the end with the exact steps.

Machine: MacBook Pro M5 Max (Mac17,6), macOS 27.2, Xcode 27.3, Swift 6.4.4.

## Results

| # | Check | Ref | Result | Consequence |
|---|---|---|---|---|
| S1 | Stint v1 options | 2-V8, 5.6 | **Passed.** `stint start [<task>] [--focus m] [--break m] [--until <ISO or HH:mm>] [--from name]`, `stop`, `pause`, `resume`, `task`, `status [--json]`. Exit codes 0 done, 1 usage, 2 refused. A start while a timer is active is refused with exit 2 ("A timer is already running (...). Stop it first."), also for a Pomodoro cycle. `--until HH:mm` sets `until` to that minute, and `ends` is at least one minute after the start (start 07:18:25 with until 07:19 gave ends 07:19:25). The CLI starts the app in the background when it is not running. | The v1 fallback of 2-V8 (`stint start --until <now + focus> --from quadrant`) works as written. Quadrant reads `ends`, not `until`, for the end of a slot. |
| S2 | Stint status after a crash | AD-24, 2-V15 | **Fallback needed.** App killed (`kill -9`) during a focus-until timer: the status file keeps `"state": "running"` and the old `updated` after `ends` has passed. `stint status --json` shows `finished`, because the CLI derives it; the file itself is not changed. | Quadrant reads the file: a `running` status counts as ended once the clock is more than 5 s past `ends` (FD4). Already in the specs. |
| S3 | Stint status after a quit | AD-24, 2-V15 | **Fallback needed.** App quit during a Pomodoro: the file stays `running`. App quit while `paused`: the file stays `paused` (no `ends`, `remaining` 1498) until something sends `stop`; also `stint status` shows `paused`. | The V15 rule stands: `paused` or `waiting` with `updated` older than 10 minutes while no Stint process runs counts as no timer, with the notice "Stint status is stale". |
| S4 | Done-file name of the KB archive job | 5.3 | **Passed.** `~/src/todo-quadrant/archive_done.py` moves ticked items from each board's `TODO.md` to `TODO-done.md` next to it, so `<stem>-done.md` holds. | None. |
| S5 | Muter on Swift 6.4 | D33, Q6 | **Passed, with a note.** No Homebrew formula; built from source (github.com/muter-mutation-testing/muter, main at c212552, 21 Dec 2026) with `swift build -c release`; its own test target does not build, the `muter` binary does. On a copy of the run 1c build, `muter run --files-to-mutate Sources/QuadrantCore/Clock.swift`: 2 mutants, 2 killed, score 100 %, 32 s. It also mutated the two stand-in `main.swift` files although they were not asked. | Mutation score can be measured in run 2. The build step pins Muter by commit and builds it; the config excludes the stand-ins and the CLI target so only QuadrantCore counts (Q6). |
| S6 | Seeded fixture generator for the full fixture | 13 | **Partly.** Run 1 has one (`tests/work/load/perf.py`, seed 20261221): 10 boards of 500 tasks with keys, due dates (one in three), durations, descriptions, subtasks, notes and unknown lines, and 20,000 done tasks. All done tasks sit in the first board's done file. | Run 2 extends it: one done file per board, as section 13 asks. |
| S7 | Timing of the real KB write command | O3 | **Not possible yet.** No KB write command (I5) exists: `~/src/kb-write` and `~/src/todo-quadrant` offer no I5 operation. | Waits for the migration to-do (O3). Run 2 keeps the stand-in. |
| S8 | Folder bookmark outside the sandbox | 2.1 | **Passed, still useful.** In a plain (not sandboxed) program a bookmark of the backend folder, made before the folder was renamed, resolves to the renamed folder and reports `stale`, so the program can save a fresh one. A security-scoped bookmark can be made and resolved outside the sandbox too, but adds nothing there. | Keep the bookmark: it follows a moved or renamed backend folder. Use a plain bookmark while the app is not sandboxed; refresh it when it is stale. |
| S9 | App Group with local signing (app and CLI) | O1 | **Failed for the app.** A probe app (`be.nauta.quadrant.probe`) and a probe CLI, both signed with "Barry Local Code Signing" (self-signed, no team id) with the entitlement `com.apple.security.application-groups` = `group.be.nauta.quadrant`. Started from a terminal, both read and write `~/Library/Group Containers/group.be.nauta.quadrant/` (also an ad-hoc signed CLI without the entitlement). Started as an app through LaunchServices (`open -a`), the write is refused: NSCocoaErrorDomain 513, POSIX 1 "Operation not permitted". macOS protects a group container whose id is not backed by a team id or a provisioning profile; from a terminal the process runs under the terminal's rights, which is why it seemed to work there. | The fallback of D44 applies: a proposed ADR moves the widget out of v2, and the shared state of the app and the CLI lives in `~/Library/Application Support/Quadrant/` (the state folder that run 1 already uses). Barry decides on the ADR. A paid Apple Developer team id would lift this; out of scope for local signing (D36). |

## Pending

| # | Check | Ref | Who |
|---|---|---|---|
| P2 | Widget checks (App Group, Stint status read, timeline reload from the CLI) | O1, AD-35 | Not needed if the D44 ADR moves the widget out of v2 (S9) |
| P3 | `focus` inside the app bundle runs from `~/.local/bin/focus` | V3 | Run 2 (App Group part falls away with S9) |
| P4 | Warp: launch configuration with the ready marker (state folder path with a space), multi-line paste into a plain shell runs nothing, tab title through Accessibility | V1, W3 | Barry |
| P5 | How Claude Code shows a long paste | 13 | Barry |
| P6 | Calendar access of the CLI: attributed to the terminal or to Quadrant | K21, 5.9 | Barry (permission prompt) |
| P7 | Names of iCloud Drive conflict copies | AD-14 | Barry (two devices) |
| P9 | UI timing by signposts | FOC-R67, R68, R72 | run 2 (needs the app) |
