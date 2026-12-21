# Architecture overview

## Modules

```
focus (executable) ──> FocusCLIKit ──> QuadrantSystem ──> QuadrantCore
                                   └──────────────────> QuadrantCore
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

## Main types

| Type | Role |
|---|---|
| `BoardText`, `TaskLine`, `ChildLine`, `ParsedBoard`, `BlockWriter` | The board format I3: lines kept byte for byte, task lines read from the right, unknown tokens kept, version 0 read. |
| `BoardEngine` | I5 semantics on files: lock per board, re-read, "apply, then compare" (W1), atomic write with a hash check of the file, target before source for move and complete, board before done file for restore. Used by the folder backend and by the KB stand-in. |
| `FileWriter`, `FileLock` | Temporary file plus rename; named fault points for tests; `flock` locks with a wait. |
| `Workspace` | One command's view of settings, backend, boards and the state folder: board list, ids given as a best effort (AD-05), duplicate ids settled (AD-06), first-seen times (AD-13), id prefixes, writes with log events. |
| `StateStore` | `settings.json` and `day.json` under `state.lock`, bad files set aside, newer schema read only. |
| `ArmEngine` | The arm state machine (3.4): start, waiting, missed, ended, disarm, take off, move and resize with retime (v2) or stop and start (v1), the scheduler `tick`. |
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

## Patterns

- Ports and adapters (hexagonal): core protocols, system adapters.
- Anti-corruption layer for Stint and the KB write command.
- Optimistic concurrency with content hashes (`--expect`), "apply, then compare".
- Write-ahead intent for timer requests (`requested` before the call), compare-and-set on settle.
- Atomic file replace (temporary file and rename) with advisory locks.
- Command pattern for the CLI (one parsed command type per subcommand, one dispatcher).
