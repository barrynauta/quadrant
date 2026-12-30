# Architecture overview

## Modules

```
focus (executable) ──> FocusCLIKit ──> QuadrantSystem ──> QuadrantCore
                                   └──────────────────> QuadrantCore
Quadrant (app) ──> QuadrantAppKit ──> QuadrantSystem ──> QuadrantCore
Quadrant.app/Contents/Helpers/focus <── run by QuadrantAppKit for every task write
stint-standin ──> QuadrantCore
kb-write-standin ──> QuadrantSystem, QuadrantCore
```

- **QuadrantCore** holds every rule (NAT-04). It has no process spawning and no EventKit. Outside
  systems are protocols: `TimerService` (Stint), `KBWriter` (KB write command), `FileStatusSource`
  (iCloud download and conflict state), `TimeSource` (the clock).
- **QuadrantSystem** implements those protocols: `StintCLI`, `KBCommandWriter`, `CalendarReader`,
  `ProcessRunner` (posix_spawn in its own process group, kill of the group at the time limit).
  These are the anti-corruption layers: Stint words and KB error output are turned into core values
  here (Stint messages cleaned, KB output reduced to an error class).
- **FocusCLIKit** parses arguments and prints. It holds no domain logic: each command reads through
  `Workspace`, writes through `Workspace.write` or `ArmEngine`, and formats the result.

- **QuadrantAppKit** is the app. `AppModel` holds all state and is the only thing the views know.
  It reads boards itself and writes tasks by running the bundled `focus` (AD-07), so there is one
  writer. Day plan and settings go through the core's `StateStore`. No rule lives here: planning is
  `DayPlanner`, arming is `AppScheduler`, field limits are `FieldRefusal`.

## Main types

| Type | Role |
|---|---|
| `BoardText`, `TaskLine`, `ChildLine`, `ParsedBoard`, `BlockWriter` | The board format I3: lines kept byte for byte, task lines read from the right, unknown tokens kept, version 0 read. |
| `BoardEngine` | I5 semantics on files: lock per board, re-read, "apply, then compare" (W1), atomic write with a hash check of the file, target before source for move and complete, board before done file for restore. Used by the folder backend and by the KB stand-in. |
| `FileWriter`, `FileLock` | Temporary file plus rename; named fault points for tests; `flock` locks with a wait. |
| `Workspace` | One command's view of settings, backend, boards and the state folder: board list, ids given as a best effort (AD-05), duplicate ids settled (AD-06), first-seen times (AD-13), id prefixes, writes with log events. |
| `StateStore` | `settings.json` and `day.json` under `state.lock`, bad files set aside, newer schema read only. |
| `ArmEngine` | The arm state machine (3.4): start, waiting, missed, ended, disarm, take off, move and resize with retime (v2) or stop and start (v1), the scheduler `tick`. |
| `DayPlanner` | Changes to the day plan for CLI and app: place, move, quick items, hide a board, switch the backend. |
| `AppScheduler` | The app's side of the arm state machine: one `pass` at each boundary (slot start and end, timer end, midnight), at launch, wake, clock change and status file change. It returns the plan, the timer view, events for notices and the time of the next pass. |
| `BoardChangeDetector`, `BoardChangeStream` | One change per changed board, by content hash. |
| `BoardAdmin` | Adding and deleting a board (CR-N1): the rules for a title, and the files of the folder backend. With the KB backend the write command does it (`addBoard`, `deleteBoard`). |
| `Handoff`, `DeepLink` | The text and Warp launch configuration of a handoff; the `quadrant://` links. |
| `EventLog` | `log/events.jsonl`, rotated at 1 MB, ids and classes only. |
| `MatrixView`, `ListFilter`, `DoneList`, `Horizon`, `DayRules`, `SlotTimes` | Read models and day rules. |

## Flows

**A task write** (`focus edit`): parse and check the values (exit 1) → read settings (exit 8 when no
backend) → read boards, give missing ids → resolve the id (exit 2) → check field limits (exit 4) →
`Workspace.write` sends one I5 request to the KB write command (KB backend) or runs `BoardEngine`
inside `NSFileCoordinator` (folder backend) → conflict (3), storage failure (5), quarantine (6) →
log event with source, id and hash → print the main line, effects and notices.

**A timer start** (`focus start`): the entry of today must exist (exit 4) → `ArmEngine.start` writes
the intent (`requested`) to `day.json` before asking Stint → Stint's answer settles the entry
(`running`, `waiting`, `missed`) → exit 7 for any Stint failure, with `waiting` still printed.

**A task change in the app**: the view calls a method of `AppModel` → a `PendingChange` shows the task at
its new place with a saving mark → `focus` runs on the write queue with `--expect <hash>` → on success the
board is read again and the mark goes; on a conflict the outside version shows with a notice; on a failure
the stored version shows and the change waits in a notice with Try again and Discard. Nothing is ever
shown as saved before it is (US-06, US-44).

**An outside change**: FSEvents (0.3 s) or the poll → `BoardCache` reads only files whose date, size or
content changed → the model takes the new boards, then settles open edits: typed text is kept and the item
view asks which version stays (US-09 AC15), a task that is done or gone shows who did it.

**A focus slot**: `Pulse`, the one timer of the app, sleeps until `Pass.next` → `AppScheduler.pass` on the
state queue starts, waits, misses or ends entries → the menu bar item, the day view and the notices follow.

**The waiting-on-me card** (CR-18): the popover or window opens → `AppModel.refreshWaiting` reads `waitingFile` on the
read queue → `WaitingList.parse` in the core checks and cleans it → `WaitingCard` on Home. `Pulse` repeats this every
minute while a surface is open, never at rest. The file is untrusted: titles become one plain line, only `https`
addresses open, and a path is shown in Finder, never opened.

## The app's parts

| File | Role |
|---|---|
| `AppModel`, `ModelLoading`, `ModelWrites`, `ModelItem`, `ModelDay`, `ModelSettings`, `ModelCapture`, `ModelFirstRun`, `ModelExtras`, `ModelWaiting` | The model, one file per concern. |
| `HomePage`, `MatrixPage`, `ItemPage`, `DayPage`, `MainPage`, `SettingsPage`, `CapturePage`, `WaitingCard`, `CommonViews` | The views. |
| `Shell`, `StatusItem`, `Hotkeys` | Menu bar item, popover, windows, alerts, menus, global hotkey. |
| `Seams`, `Pulse`, `Notifier`, `Notices`, `HandoffRunner`, `PhotoLibrary` | The outside, chosen once at launch; the timer; notices; the handoff; photos. |
| `AppTextTable`, `Tokens`, `Formats` | Texts from texts.json (generated), design tokens, dates and times. |

Three serial queues do the work off the main thread: reads, writes (one `focus` at a time) and state.

## Patterns

- Ports and adapters (hexagonal): core protocols, system adapters.
- Anti-corruption layer for Stint and the KB write command.
- Optimistic concurrency with content hashes (`--expect`), "apply, then compare".
- Write-ahead intent for timer requests (`requested` before the call), compare-and-set on settle.
- Atomic file replace (temporary file and rename) with advisory locks.
- Command pattern for the CLI (one parsed command type per subcommand, one dispatcher).
- Model and view (one observable model, many views); optimistic display with a pending mark, never an
  optimistic "saved".
- Seam object (`Seams`): one place decides between the real outside and the fixtures.
