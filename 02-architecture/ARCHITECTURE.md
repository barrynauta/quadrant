# Quadrant: architecture (step 2)

Status: draft. Approver: architect (Barry). Drafted by AI from the approved step 1 (FOC-R01 to FOC-R98, FLOW.01 to FLOW.12, decisions D1 to D43), against the Personal App SAT (SAT.md), the process rules (RULES.md) and the baseline (STD-01 to STD-15). The architect decides; open points are in [QUESTIONS.md](QUESTIONS.md) (A1 to A5, O1 to O4). One proposed ADR: [ADR-001](ADR-001-run-the-app-outside-the-sandbox.md).

Traces to: FOC-R01 to FOC-R98, FLOW.01 to FLOW.12

Baseline applied: STD-03 (configuration over code, section 6.12), STD-04 (one backend, app state on the Mac), STD-05 (contract suite), STD-07 (clock), STD-09 (Keychain, no task text in logs), STD-10 and STD-15 (local signing, macOS 27), STD-11 (stack), STD-12 (test data only), STD-13 (Apple first), STD-14 (test quality). Inputs also used: the "For step 2" lists of validation rounds 1 to 5 (section 11 says where each is settled), inputs/LANDSCAPE.md, and the blind second opinion inputs/second-opinion-step1-deepseek.md (section 12). Where LANDSCAPE.md names WeatherKit, the requirements win: weather comes from Open-Meteo, no WeatherKit (D25, D29, STD-11).

Scope decision taken by Barry on 21 Dec 2026, to be recorded as D44 after this step is written: the iCloud Drive backend is built after the KB backend; the board size target for FOC-R69 and FOC-R72 is 500 tasks per board (this architecture designs for 500); the macOS widget stays conditional on the App Group check (O1). Step 1 is not edited here; the carrier brings D44 into the requirements.

## 1. Context

```mermaid
flowchart LR
  Barry((Barry))
  subgraph Mac["Barry's Mac"]
    App["Quadrant app<br/>(menu bar, window)"]
    Widget["macOS widget<br/>(read only)"]
    CLI["focus CLI"]
    Core[["QuadrantCore<br/>(linked into app, CLI, widget)"]]
    State[("Shared app state<br/>settings, day plan, armed tasks,<br/>quick items, snapshots")]
    Folder[("Board files<br/>KB folder or iCloud Drive folder")]
    KBW["KB's own write tools<br/>(pass kb-gate)"]
    NP["nightly-pass"]
    Stint["Stint app and stint CLI"]
    SStat[("Stint status file")]
    Warp["Warp"]
    CC["Claude Code"]
    Cal["macOS Calendar (EventKit)"]
    Photos["Apple Photos (PhotoKit)"]
  end
  OM["Open-Meteo (HTTPS)"]
  WM["Wikimedia (HTTPS, optional)"]
  iCloud["iCloud Drive sync"]
  Phone["Claude on Barry's phone<br/>(iOS widget, outside the factory)"]

  Barry --> App
  Barry --> CLI
  Barry --> Widget
  App --- Core
  CLI --- Core
  Widget --- Core
  Core --> State
  Core -->|read| Folder
  Core -->|write: folder backend| Folder
  App -->|KB writes| CLI
  CLI -->|KB writes, I5| KBW
  KBW --> Folder
  NP --> KBW
  CC --> CLI
  CC -.->|may edit files directly| Folder
  Core -->|requests, I6| Stint
  Stint --> SStat
  Core -->|read| SStat
  App -->|launch configuration, paste, I7| Warp
  Warp --> CC
  App --> Cal
  CLI --> Cal
  App --> Photos
  App --> OM
  App --> WM
  iCloud <--> Folder
  Phone -.->|reads KB tasks| Folder
```

Programs that can change the data while the app runs:

| Data | Writers besides the app | How the app learns of it |
|---|---|---|
| Board and done files | the CLI (Barry, Claude Code, scripts), the KB's own write tools, nightly-pass, iCloud Drive sync, an agent that edits a file directly, the KB's own archive job, Focus Board (v1, until Quadrant replaces it) | file events and the poll (AD-10) |
| Shared app state | the CLI | file events on the state folder (AD-16) |
| Stint status file | Stint, the `stint` CLI, Focus Board, any other Stint caller | file events and a check at the phase end (AD-24) |
| Calendar events | macOS Calendar and its sync | EventKit change notification (AD-34) |

## 2. Parts

| Part | Kind | What it does | Requirements |
|---|---|---|---|
| QuadrantCore | Swift package library | domain model (section 3), storage protocol I1, line format reader and writer I3, merge by id, sorting, horizon, overdue, day plan and slot rules, timer planning, notices, settings, shared state I4, event log I13, seams for every outside system, the clock | FOC-R01 to FOC-R07, FOC-R09, FOC-R15, FOC-R18 to FOC-R25, FOC-R29 to FOC-R36, FOC-R40 to FOC-R49, FOC-R57, FOC-R63, FOC-R75, FOC-R77, FOC-R85 to FOC-R98 |
| KBStore | storage backend (in the core) | reads the board files listed in the KB's `boards.json`; writes only through a KB writer seam: in the CLI the KB write command (I5), in the app the `focus` CLI | FOC-R32, FOC-R34, FOC-R36 |
| FolderStore | storage backend (in the core), built after KBStore (D44) | one markdown file per board in the folder Barry picked (iCloud Drive), done file per board, coordinated atomic writes, conflict copy and download detection | FOC-R33, FOC-R36, FOC-R88, FOC-R89 |
| focus (CLI) | command line front end, Swift executable with swift-argument-parser | the commands of I2; the only path for KB writes from the app; never prompts | FOC-R57 to FOC-R62, FOC-R83 |
| Quadrant.app | macOS app (front end): SwiftUI, MenuBarExtra, AppKit window | the screens of step 4, the arm scheduler (AD-28), the watchers, quick capture, the Claude Code handoff | FOC-R08 to FOC-R17, FOC-R26, FOC-R27, FOC-R37 to FOC-R56, FOC-R63 to FOC-R66 |
| QuadrantWidget | WidgetKit extension (front end, sandboxed), only if O1 passes | small, medium and large widget from the widget snapshot (AD-35) | FOC-R55 |
| Stint stand-in | test double (test target) | plays every Stint outcome for the tests (AD-41) | FOC-R80, FOC-R97 |
| KB write stand-in | test double (test target) | implements I5 with a fake gate, for the contract suite | FOC-R36, FOC-R34 |

Every front end uses the core and holds no domain logic of its own (NAT-04): the app and the widget hold views and the platform glue (menu bar, hotkey, widget timeline), the CLI holds argument parsing and output formatting.

Build: one Swift package (core, CLI, tests) built with `swift build`; one Xcode project for the app and the widget extension that depends on the package, built with `xcodebuild` (SAT: build systems swiftpm; run with stack.sh).

### 2.1 Build order (D22, D44)

| Phase | What is built | Ready when |
|---|---|---|
| 0 | Spike (A4): App Group with local signing for app, widget and CLI (O1); widget read of the Stint status; Warp launch configuration and paste; Muter; timing of the real KB write command | each check passed or its fallback chosen |
| 1 | Core, KBStore, the CLI, the Stint adapter, the contract suite on the KB backend | the CLI does every command of I2 on a test KB |
| 2 | The app: menu bar, window, views, quick capture, handoff, arm scheduler | the app's stories pass on the KB backend |
| 3 | FolderStore (iCloud Drive backend) | the same contract suite passes on it (FOC-R36) |
| 4 | The macOS widget, only if O1 passed; else a proposed ADR moves it out of v2 | widget stories pass |

## 3. Domain model and state model

### 3.1 Glossary (DDD-01 to DDD-03)

| Term | Definition | Model element |
|---|---|---|
| Task | One to-do item on a board, with a stable id | entity Task |
| Board | One board file of the backend; the board is the file, not a field (D18) | entity Board |
| Done file | The file next to a board that holds its completed tasks (AD-12) | part of Board |
| Quadrant | A configured bucket with a label and a stored key | value Quadrant (settings) |
| Quadrant key | The stored tag of a quadrant on a task line, for example `#urgent`; never changes on rename | value on Task |
| Unsorted | The strip for a task whose key is missing or not configured | derived |
| State | open, in progress or done | enum TaskState |
| Day plan | The entries placed on days: scheduled tasks and quick items | aggregate DayPlan |
| Scheduled task | A day plan entry that points to a task by id | entity DayEntry, kind task |
| Quick item | A day plan entry that is not a task: title, start, length, one date | entity DayEntry, kind quick |
| Slot | The start and length of a day plan entry, in local wall-clock time | value Slot |
| Arm state | Where a scheduled task stands with its timer | enum ArmState |
| Timer | The one running focus and break timer, owned by Stint | external (Stint), mirrored as TimerStatus |
| Classic Pomodoro | A timer without a task, started from the home view | request kind |
| Notice | A message for Barry, sticky or passing | entity Notice |
| Horizon | The rolling window that hides tasks due later on the board views | value Horizon (settings) |
| Shown board | A board not in the hidden set of the active backend | derived from settings |
| Source | The label of the program that made a write: `app` or `cli:<name>` | value on event |

UI labels that differ from stored values (DDD-05): state `in_progress` shows as "In progress"; quadrant keys show their configured label; arm states show as step 4 names them.

### 3.2 Entities

| Entity | Fields | Identity |
|---|---|---|
| Task | `id` (10 characters, AD-05), `title` (one line), `description` (lines), `due` (local date, optional), `durationMinutes` (optional), `quadrantKey` (optional), `state` (open, in_progress, done), `added` (local date, optional), `completedAt` (date-time with offset, when done), `notes` (list), `links` (list of URLs), `subtasks` (list of text and done flag), `boardId` (derived from the file), `extra` (tokens and child lines the reader did not understand, kept in order) | `id`; a task without an id is shown without id actions until it gets one (FOC-R02) |
| Board | `boardId` (KB: the key in `boards.json`; folder: the file name), `title` (KB: the title in `boards.json`; folder: the file stem), `file`, `doneFile`, `order`, `health` (ok, warningUnreadableLines, unreadable, downloading, notAvailableOffline, overCapacity) | `boardId` within the backend |
| Quadrant | `key`, `label`, `order`, `onHome` | `key` |
| DayEntry | `entryId` (random), `kind` (task, quick), `taskId` (kind task), `boardId` (kind task, for the board name), `title` (kind quick; for kind task the title at completion), `date` (local date), `startMinute` (0 to 1439), `lengthMinutes`, `arm` (ArmState), `timerRef` (AD-26) | `entryId`; at most one entry per task per date |
| TimerStatus | mirror of the Stint status: `state`, `phase`, `ends`, `remaining`, `ref` or `from` and `started`, `lastError` | none (one timer) |
| Notice | `noticeId`, `kind` (failedWrite, outsideChangeWon, gateChanged, conflictCopy, missedSlot, stintMissing, stintRequestFailed, downloadTimeout, capacity, stateReset), `taskId`, `boardId`, `writer`, `sticky`, `createdAt` | `noticeId` |

### 3.3 Task states

```mermaid
stateDiagram-v2
  [*] --> open: add (FOC-R01, FOC-R56, FOC-R58)
  open --> in_progress: set state (FOC-R03)
  in_progress --> open: set state (FOC-R03)
  open --> done: complete, records completedAt (FOC-R23)
  in_progress --> done: complete (FOC-R03, FOC-R23)
  done --> open: restore within the restore window (FOC-R25)
  done --> [*]: never deleted; stays in the done file (FOC-R23, FOC-R77)
```

A task found done without `completedAt` gets the time it was first seen (AD-13). Restore after the window is refused; restore to a board that no longer exists is refused (FOC-R25).

### 3.4 Arm states of a scheduled task

```mermaid
stateDiagram-v2
  [*] --> unarmed: put on the day (FOC-R40)
  unarmed --> armed: tomato clicked, or focus start for a later slot (FOC-R44, FOC-R59)
  armed --> requested: slot begins, or armed while the slot runs (FOC-R45)
  requested --> running: Stint accepts (FOC-R97)
  requested --> waiting: Stint refuses because a timer is active (FOC-R47)
  requested --> missed: request failed, Stint missing or no answer (FOC-R97)
  waiting --> requested: the active timer ends and the slot still runs (FOC-R47)
  waiting --> missed: the slot ends (FOC-R45, FOC-R47)
  armed --> missed: the slot is over at wake or launch (FOC-R45)
  running --> ended: Stint no longer shows our timer (FOC-R47)
  running --> unarmed: Barry stops (FOC-R91)
  armed --> unarmed: Barry disarms (FOC-R91)
  waiting --> unarmed: Barry disarms (FOC-R91)
  missed --> armed: Barry arms again (FOC-R44)
  ended --> armed: Barry arms again (FOC-R44)
  armed --> [*]: task completed, off the day, board unticked, backend switch (FOC-R85, FOC-R96, FOC-R98, FOC-R31)
  running --> [*]: same causes; Quadrant asks Stint to stop (FOC-R85)
  waiting --> [*]: same causes (FOC-R85)
```

Ties (FOC-R47): when two armed slots begin at the same moment, the one armed first is requested first. The scheduler handles one request at a time.

Move and resize (FOC-R48, D23):

| Situation | Outcome |
|---|---|
| Armed, moved or resized, new slot later | stays armed for the new slot |
| Armed, moved or resized so the new slot already runs | requested at once (as arming a running slot, FOC-R45) |
| Running, new slot still runs | Quadrant asks Stint to change the end times to the new slot's focus end and slot end (AD-25); focus and break are recomputed from the new slot length, so a resize across the 20-minute threshold adds or drops the break |
| Running, new focus end already passed but slot end not | change the end times so focus ends now and the break runs to the slot end |
| Running, new slot ends now or earlier | Quadrant asks Stint to stop; the entry becomes unarmed |
| Running, new slot starts later | Quadrant asks Stint to stop; the entry is armed for the new slot |
| Moved to another day | armed for that day's slot if it was armed or running; a running timer is stopped |
| Stint refuses or fails the change | a notice (FOC-R48, FOC-R97); the timer keeps its old ends |
| Missed or waiting, moved | treated as armed for the new slot |

### 3.5 Day plan rules

- A slot is a local date, a start minute and a length in minutes (wall-clock, FOC-R40). AD-22 settles daylight saving, time zone changes and midnight.
- Placing: "Send to my day" and the CLI use the next free quarter hour from now unless a start is given; the length is the task duration, else the default block (30 minutes). "Free" means no other entry of that date starts or runs in that quarter hour; calendar events count as taken when calendar inclusion is on and the reader may read the calendar.
- Overlap is two entries whose slots share at least one minute; touching slots (end equals start) do not overlap (FOC-R43).
- A task completed on the day stays as an entry, marked done, with its title at completion (FOC-R40).
- Quick items are removed when their date is before today, at the first refresh after local midnight (FOC-R41).
- An entry whose task the backend no longer holds, or whose board is unticked, is removed from the day with the disarm rules of FOC-R85 (FOC-R31, FOC-R98). An entry of an unticked board placed later by the CLI stays and is shown with its board name (FOC-R98).

## 4. Sequences

Each user flow with its main path and its failure exits (as `alt` blocks), then an outside change, a conflict, sleep and wake during a timer, and a restart.

### 4.1 FLOW.01 First run

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant FS as File system
  participant Cal as EventKit
  App->>Core: load settings (none)
  App->>Barry: first-run screen, folder picker opened at the suggested KB place
  Barry->>App: picks a folder
  App->>FS: look for boards.json in the folder
  alt boards.json found
    App->>Barry: "KB found": confirm the KB backend, or choose the iCloud Drive folder
    Barry->>App: confirms
    App->>Core: settings.backend = kb, folder path and bookmark (AD-16)
  else no boards.json
    App->>Barry: refused, one line: pick again or use the iCloud Drive folder (FOC-R35)
  else Barry cancels
    App->>Barry: first-run screen stays
  else no KB picked or found
    App->>Barry: proposes the iCloud Drive folder (FOC-R35)
  end
  App->>Cal: request full access to events
  alt granted
    App->>Barry: list of calendars, personal calendar pre-selected (FOC-R37)
    Barry->>App: confirms or selects
  else refused or unavailable
    App->>Barry: day view line: calendar access is off and where to turn it on (FOC-R90)
  end
  App->>Core: write settings atomically (AD-16)
  Note over App,Core: Later launch: saved folder gone or iCloud Drive off: no boards, one line, "choose folder again", nothing written (FOC-R35)
```

### 4.2 FLOW.02 Capture

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant Store as Active store
  participant W as KB writer (focus CLI, then I5)
  Barry->>App: hotkey
  App->>Barry: capture box within 1 s, shows the board it will use (FOC-R56, FOC-R67)
  Barry->>App: title, optional board, date, duration, Enter
  App->>Core: validate fields (AD-19)
  alt invalid or empty title
    Core-->>App: refusal naming the field, nothing written (FOC-R94)
  else every board unticked
    App->>Barry: one line, link to the setting, nothing saved (FOC-R98)
  else valid
    App->>Store: add(task with new id, added today)
    alt folder backend
      Store->>Store: coordinated atomic write (AD-08)
    else KB backend
      Store->>W: focus add ... --json --source app
      W-->>Store: stored task, gate outcome
    end
    alt saved
      App->>Barry: box closes; saved within 2 s
    else gate changed the text
      App->>Barry: notice with the stored text (FOC-R34)
    else failed or quarantined
      App->>Barry: error with retry, change kept in memory only (FOC-R86)
    end
  end
  Note over Barry,W: CLI path: focus add with the same validation; misuse exits non-zero with stderr (FOC-R83)
```

### 4.3 FLOW.03 Review and prioritise

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant Store as Active store
  App->>Core: home list(shown boards, home quadrants, horizon, clock)
  Core-->>App: sorted tasks, overdue marks, hidden count (FOC-R08, FOC-R09, FOC-R18 to FOC-R20)
  Barry->>App: clicks a date, picks a new one
  App->>Barry: re-sorted within 200 ms, row marked "saving" (FOC-R16)
  App->>Store: update(id, due, base hash)
  alt base unchanged
    Store-->>App: saved, "saving" mark cleared
  else task changed outside meanwhile
    Store-->>App: outside change wins; notice names task and writer (FOC-R30)
  else write failed
    App->>Barry: error with retry (FOC-R86)
  end
  Barry->>App: drags to another quadrant, or menu item "Move to"
  App->>Store: update(id, quadrantKey, base hash) as above (FOC-R17)
  alt weather or photo source down
    App->>Barry: last weather with its time, or tile hidden; last photo, or Apple Photos (FOC-R78)
  end
```

### 4.4 FLOW.04 Plan the day

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant State as Shared state
  participant Cal as EventKit
  App->>Cal: events of the selected calendars for the date (if inclusion is on)
  alt access refused or calendar unavailable
    App->>Barry: no events, one line (FOC-R90)
  end
  Barry->>App: drags a task onto a slot, or "Send to my day"
  App->>Core: place(taskId, date, start or next free quarter, length)
  Core->>State: write day.json (AD-16)
  Barry->>App: adds a quick item (title, start, length)
  App->>State: write day.json
  Barry->>App: moves or resizes (drag snaps to 15 min, or menu item)
  App->>Core: change slot; arm rules of section 3.4
  Core-->>App: overlap marked with accent and marker, no blocking (FOC-R43)
  Barry->>App: take off the day
  App->>Core: remove entry; disarm or stop as FOC-R85 (FOC-R96)
```

### 4.5 FLOW.05 Focus through Stint

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant Stint as stint CLI
  participant SF as Stint status file
  Barry->>App: clicks the tomato
  App->>Core: arm(entry)
  Note over Core: scheduler wakes at the slot start (AD-28)
  Core->>Core: focus and break from the slot (FOC-R46)
  Core->>Stint: start planned block, until focus end, break until slot end, ref task id (AD-25)
  alt accepted (exit 0)
    Stint->>SF: running
    Core->>SF: read status, entry running
  else refused, exit 2, status active
    Core->>Core: entry waiting (FOC-R47)
    SF-->>Core: active timer ends (file event or the check at ends)
    Core->>Stint: start again if the slot still runs, else missed
  else Stint missing, no answer in 3 s, other refusal, unreadable status
    Core->>App: entry missed, notice naming what failed and the task (FOC-R97)
  end
  Barry->>App: stop
  App->>Stint: stop (FOC-R91), entry unarmed, task stays on the day
  Note over App,Stint: classic Pomodoro: the same request without a task (FOC-R13)
  Note over App,Stint: task completed or taken off the day: stop only our timer (FOC-R85)
```

### 4.6 FLOW.06 Complete and restore

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Store as Active store
  Barry->>App: one click on done
  App->>Store: complete(id, completedAt, base hash)
  alt folder backend
    Store->>Store: write the task to the done file, then remove it from the board (AD-12)
  else KB backend
    Store->>Store: focus done id (the KB write command sets [x] and the time)
  end
  App->>Barry: task gone from the matrix after the save; failure: FOC-R86
  Barry->>App: Done view
  App->>Store: done tasks of the last 24 h from board and done file (FOC-R24)
  Barry->>App: restore
  alt within the window and the board exists
    Store->>Store: move back to the board as open (or set open in place)
  else after the window
    App->>Barry: not offered (FOC-R25)
  else board gone
    App->>Barry: refused with a message (FOC-R25)
  else changed outside meanwhile
    App->>Barry: outside change wins, notice (FOC-R30)
  end
```

### 4.7 FLOW.07 Hand a task to Claude Code

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Warp
  participant CC as Claude Code
  participant CLI as focus CLI
  Barry->>App: Send to Claude Code
  App->>App: button busy; build the cleaned text (AD-30, I7)
  alt text over the limit
    App->>Barry: error, cleaned text on the clipboard
  end
  App->>App: write the launch configuration (fixed commands, no task text)
  App->>Warp: open the launch configuration link
  Warp->>CC: new tab, ready marker, start Claude Code
  App->>App: wait for the marker, then the settle delay
  alt ready within 15 s and paste allowed
    App->>Warp: paste (clipboard for this Mac only, Cmd-V), no Enter
    Barry->>CC: reads, presses Enter
    CC->>Barry: asks for confirmation when done
    Barry->>CC: confirms
    CC->>CLI: focus done id --source claude-code
    CLI-->>App: file change picked up (FLOW.08)
  else Warp or Claude Code cannot start, time limit passed, paste permission refused
    App->>Barry: error naming the cause; cleaned text on the clipboard; nothing pasted
  end
  Note over CC,CLI: unknown id: the CLI exits non-zero with stderr (FOC-R83)
```

### 4.8 FLOW.08 Pick up an outside change

```mermaid
sequenceDiagram
  participant Other as Another program
  participant FS as Board files
  participant App
  participant Core
  Other->>FS: writes a board file
  FS-->>App: file event (latency 0.3 s)
  App->>Core: reload that board: read, parse, hash per task
  Core-->>App: changes by task id; views update within 2 s (FOC-R70)
  alt file event missed
    App->>Core: the poll (60 s) or a manual refresh finds a new hash (FOC-R29)
  else conflict copy appears
    App->>App: notice naming board and copy; not merged (FOC-R88)
  else file unreadable or bad lines
    App->>App: board with an error, or a warning per line; no writes to it (FOC-R87)
  else file not downloaded
    App->>App: "downloading"; after 30 s "not available offline" with retry (FOC-R89)
  end
```

### 4.9 FLOW.09 Work from the terminal

```mermaid
sequenceDiagram
  actor User as Barry or Claude Code
  participant CLI as focus
  participant Core
  participant Store as Active store
  User->>CLI: focus list --board b --within 30d --json
  CLI->>Core: load settings (AD-16)
  alt no backend set
    CLI-->>User: exit 8, stderr says how to set it (FOC-R35)
  end
  CLI->>Store: read boards
  CLI-->>User: JSON with schema, tasks, hiddenCount; exit 0
  User->>CLI: focus done id
  CLI->>Store: complete (a second done exits 0, first time kept)
  alt unknown id or bad input
    CLI-->>User: exit 2 or 1, error on stderr, nothing written (FOC-R83)
  else lost to an outside change
    CLI-->>User: exit 3, names the task
  end
  Note over User,CLI: never prompts, with or without a terminal
```

### 4.10 FLOW.10 Widget

```mermaid
sequenceDiagram
  actor Barry
  participant W as Widget
  participant Snap as Widget snapshot (App Group)
  participant App
  W->>Snap: read widget.json
  alt no snapshot or unreadable
    W->>Barry: no-data text (FOC-R55)
  else snapshot
    W->>Barry: small: focus task and timer; medium: next day items; large: home list
  end
  Barry->>W: taps an item
  W->>App: quadrant://task/<id>
  App->>App: validate the id (AD-36); unknown id: home view
```

### 4.11 FLOW.11 Change settings

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant State as settings.json
  Barry->>App: changes a setting
  App->>Core: validate against the range (section 6.12)
  alt cannot be applied (hotkey taken, unknown place, missing album or calendar)
    App->>Barry: refused with one line, old value stays (FOC-R63)
  else backend switch with an unsaved change waiting
    App->>Barry: switch refused until it is saved or discarded (AD-39)
  else backend switch
    Core->>Core: reload from the new backend; remove day entries it does not hold; disarm or stop (FOC-R31)
  else board unticked
    Core->>Core: its tasks leave the day as FOC-R96 (FOC-R98)
  else other setting
    Core->>State: lock, read, change one key, atomic write (AD-16); applied on the next refresh
  end
```

### 4.12 FLOW.12 Open and detach

```mermaid
sequenceDiagram
  actor Barry
  participant MB as Menu bar extra
  participant App
  Barry->>MB: click
  MB->>App: popover, first row drawn and clickable within 1 s (FOC-R68)
  alt data still loading
    App->>Barry: loading state
  end
  Barry->>App: detach
  App->>App: window at the saved frame, activation policy regular (Dock, Cmd-Tab)
  Barry->>App: closes the window
  App->>App: frame saved, activation policy accessory (menu bar only)
```

### 4.13 Outside change while the app runs

Covered by 4.8. The app's model is replaced per board; an open edit of Barry is never replaced (FOC-R30, FOC-R95).

### 4.14 Conflict: the same task changed on both sides

```mermaid
sequenceDiagram
  actor Barry
  participant App
  participant Core
  participant FS as Board file
  Barry->>App: edits task T (base hash h1)
  Note over FS: another program writes T (hash h2)
  App->>Core: save T with base h1
  Core->>FS: coordinated read: T has h2, not h1
  Core-->>App: outside change wins; nothing written
  App->>Barry: notice "T was changed by <writer or another program>", read by VoiceOver
  alt Barry was still typing
    App->>Barry: keeps the edit, offers "keep mine" or "keep theirs" (FOC-R30)
    Barry->>App: keep mine
    App->>Core: save with base h2
  end
```

### 4.15 Sleep and wake during a timer

```mermaid
sequenceDiagram
  participant Mac
  participant App
  participant Core
  participant Stint
  Mac->>App: sleep (timer running, task A armed for later)
  Note over Stint: Stint keeps end times, not a countdown (NAT-09)
  Mac->>App: did wake
  App->>Core: refresh: clock, day, overdue, horizon, photo (FOC-R09, FOC-R12, FOC-R21)
  Core->>Stint: read status
  Core->>Core: each armed entry: slot running and no active timer: request now with the slot's end times; slot over: missed (FOC-R45)
  Core-->>App: running timer from Stint's status, time left right within 1 s (FOC-R71)
```

### 4.16 Restart

On launch the app reads settings and day.json, rebuilds the boards from the files, reads the Stint status, then runs the same pass as on wake (4.15). Unsaved changes of the previous run are gone by design (FOC-R86: memory only, the app warned before quitting). A crash during a write leaves the old file or the new one, never half (AD-08).

## 5. Interfaces

| Id | Kind | Between | Contract (section) | New or existing |
|---|---|---|---|---|
| I1 | storage protocol | core and each backend | 5.1 | new |
| I2 | CLI commands | Barry, scripts, agents and the core | 5.2 | new |
| I3 | file format: board and done files | backends, the KB's own write tools, nightly-pass, agents | 5.3 | new (reads the previous KB format as version 0) |
| I4 | file format: shared app state | app, CLI, widget | 5.4 | new |
| I5 | KB write command | core (in the CLI) and the KB's own write tools | 5.5 | new, provided by the migration to-do (O3) |
| I6 | Stint contract | core and Stint | 5.6 | existing v1, plus items asked for v2 (A2) |
| I7 | Claude Code handoff | app, Warp, Claude Code | 5.7 | new |
| I8 | URL scheme `quadrant://` | widget and app | 5.8 | new |
| I9 | Open-Meteo forecast and geocoding over HTTPS | app and Open-Meteo | 5.9 | existing |
| I10 | Wikimedia featured content over HTTPS | app and Wikimedia | 5.9 | existing |
| I11 | EventKit | app, CLI and macOS Calendar | 5.9 | existing (Apple) |
| I12 | PhotoKit | app and Apple Photos | 5.9 | existing (Apple) |
| I13 | file format: event log | core, read by `focus log` | 5.10 | new |

### 5.1 Storage protocol

Interface I1.

```swift
public protocol TaskStore: Sendable {
    var backend: BackendKind { get }                       // .kb or .folder
    func boards() async throws(StoreError) -> [Board]      // backend order; never a done file or conflict copy
    func read(board: BoardID) async throws(StoreError) -> BoardContent   // tasks with hashes, health, unknown lines kept
    func readDone(board: BoardID) async throws(StoreError) -> [Task]
    func add(_ draft: TaskDraft, to: BoardID, source: Source) async throws(StoreError) -> WriteResult
    func update(_ id: TaskID, _ change: TaskChange, base: TaskHash, source: Source) async throws(StoreError) -> WriteResult
    func complete(_ id: TaskID, at: Date, base: TaskHash?, source: Source) async throws(StoreError) -> WriteResult
    func restore(_ id: TaskID, base: TaskHash?, source: Source) async throws(StoreError) -> WriteResult
    func move(_ id: TaskID, to: BoardID, base: TaskHash, source: Source) async throws(StoreError) -> WriteResult
    func assignIDs(board: BoardID, source: Source) async throws(StoreError) -> [TaskID]
    func changes() -> AsyncStream<StoreEvent>              // board changed, conflict copy, downloading, unreadable
}
public struct WriteResult: Sendable { let task: Task; let gate: GateOutcome }   // unchanged, changed
public enum StoreError: Error {
    case notConfigured, folderGone, unreadable(BoardID), notDownloaded(BoardID)
    case notFound(TaskID), boardNotFound(BoardID), conflict(TaskID, writer: String?)
    case invalid(field: String, reason: String), quarantined(TaskID?), writeFailed(errorClass: String)
    case restoreWindowPassed(TaskID), overCapacity(BoardID)
}
```

- Every write lands whole or not at all (NAT-06). `update`, `complete`, `restore` and `move` compare the task's current hash with `base`; a mismatch is `conflict` and nothing is written (FOC-R30). `complete` and `restore` without base are the CLI's repeatable forms: a second `complete` returns the stored task and keeps the first `completedAt` (FOC-R83).
- `move` and `complete` (folder backend) write the target first and remove the source second (FOC-R75).
- `add` gives the id; `assignIDs` gives ids to tasks without one and the time to done tasks without one, and adopts an id already there (AD-05, AD-13).
- A board with health `unreadable` refuses every write (FOC-R87).

Shared contract test suite (NAT-05, STD-05, FOC-R36), run against KBStore on a temporary KB folder with `boards.json` and the KB write stand-in, and against FolderStore on a temporary folder (phase 3):

| Group | Cases |
|---|---|
| Round trip | read then write keeps every unknown line and token byte for byte; version 0 lines read; written lines are version 1 |
| Ids | add gives a valid id; a task without id gets one on first read; two writers giving an id at once end with one id |
| Duplicates | interrupted move (two boards), interrupted archive (board and done file), identical copies, open copies that differ (new id and a notice) |
| Writes | stale base is a conflict; crash between temporary write and replace leaves the old file; full disk leaves the old file; a change between read and replace is detected and merged again |
| Complete and restore | completedAt with offset; a done task without time counts as done when first seen; restore within the window; after it refused; board gone refused; repeated done exits 0 |
| Gate (KB only) | changed text returns `gate: changed` with the stored text; quarantine is `quarantined` and not retried unchanged |
| Health | unreadable file, unreadable line, file over the size limit, over capacity warning |
| Folder only | conflict copy detected and never listed; a file not downloaded is never read as empty and never written (through the download seam) |

### 5.2 Command line

Interface I2. Program `focus`, built with swift-argument-parser (STD-11). Every command has `--help`; `focus --version` prints the version. Global options: `--json`, `--source <name>` (or the environment variable `FOCUS_SOURCE`; default `cli`; a label, not proof, FOC-R83), `--no-color`. Never prompts, with or without a terminal (NAT-15). Colour only when stdout is a terminal and `NO_COLOR` is not set; markers are words or symbols (`[~]`, `overdue 3d`, `[x]`).

| Command | What it does | Requirement |
|---|---|---|
| `focus boards [--json]` | every board of the backend, unticked ones marked `hidden` | FOC-R58, FOC-R98 |
| `focus boards show <board>`, `focus boards hide <board>` | changes the board choice at once, with the outcomes of FOC-R98 | FOC-R98 |
| `focus matrix [<board>] [--within W]` | quadrants of one board (default: the first shown board) | FOC-R58, FOC-R62 |
| `focus home [--within W]` | the home list | FOC-R58 |
| `focus list [--board B] [--quadrant K] [--state S] [--due-before D] [--within W] [--limit N]` | filtered list, `--limit` default 200, max 20,000 | FOC-R83 |
| `focus show <id>` | one task, every field | FOC-R58 |
| `focus add <title> [--board B] [--quadrant K] [--due D] [--duration M] [--description -] [--note T]... [--link U]... [--subtask T]...` | adds a task; `-` reads the description from stdin | FOC-R58, FOC-R60 |
| `focus edit <id> [--title T] [--description -] [--due D or --clear-due] [--duration M or --clear-duration] [--add-note T] [--clear-notes] [--add-link U] [--clear-links] [--add-subtask T] [--tick-subtask N] [--untick-subtask N] [--clear-subtasks]` | every field settable, every optional field clearable | FOC-R58, FOC-R83 |
| `focus move <id> (--quadrant K or --board B)` | quadrant by key; a board move keeps the id | FOC-R58, FOC-R26 |
| `focus state <id> (open or in-progress or done)` | done is completing | FOC-R03 |
| `focus done <id>` | completes; a repeat exits 0 and keeps the first time | FOC-R28, FOC-R83 |
| `focus restore <id>` | restores within the window | FOC-R25 |
| `focus due <id> (<date> or --clear)` | reschedules | FOC-R58 |
| `focus completed [--json]` | the Done list (last 24 hours) | FOC-R58 |
| `focus day [--date D]` | the day as a vertical list: events (only when macOS lets the CLI read the calendar, else one line), scheduled tasks, quick items | FOC-R61 |
| `focus plan <id> [--at HH:MM] [--date D] [--length M]` | puts a task on the day | FOC-R59 |
| `focus unplan <id> [--date D]` | takes it off the day, ends its timer as FOC-R85 | FOC-R96 |
| `focus start <id>` | slot running: asks Stint now; slot later: arms; not on today: exit 4 "plan it first" | FOC-R59 |
| `focus stop` | asks Stint to stop whatever runs | FOC-R91 |
| `focus disarm <id>` | disarms | FOC-R91 |
| `focus status [--json]` | the running timer from Stint's status, the backend and folder, watching or polling, the last 5 events | FOC-R59, FOC-R92 |
| `focus backend [--json]`, `focus backend set (kb or folder) <path>` | shows and sets the backend; KB needs `boards.json` | FOC-R35 |
| `focus log [--limit N] [--json]` | the event log, newest first | FOC-R92 |

Grammar of values:

- `W` (`--within`): `<n>d` with n from 1 to 3650, `week` (7), `month` (30), `3months` (90), `all`. Without it every task is shown. It applies to `matrix`, `home` and `list`; on `day` and `completed` it is a usage error (exit 1), as those views are never filtered (FOC-R22, FOC-R62). Overdue and undated tasks are always in the output.
- Dates `D`: `YYYY-MM-DD`, `today`, `tomorrow`. Durations `M`: minutes as an integer, or `25m`, `1h`, `1h30m`.
- Ids: the full id or a unique prefix of at least 4 characters; an ambiguous prefix exits 2 and lists the matches.
- Quadrant `K`: the stored key with or without `#`.

Output:

- Plain output on stdout. When `--within` hides tasks, the last line is `N later tasks hidden`.
- `--json` prints one JSON object `{"schema": 1, ...}` with stable field names; a task is `{"id","title","description","due","durationMinutes","quadrant","state","added","completedAt","board","notes","links","subtasks"}`; dates `YYYY-MM-DD`, date-times ISO 8601 with offset, durations in minutes, state `open`, `in_progress` or `done`. Lists carry `hiddenCount`. Writes carry `gate` (`unchanged` or `changed`) and `notices` (array of `{kind, taskId, message}`).
- Errors and notices go to stderr, one line each. With `--json` an error is also one JSON line on stderr: `{"schema":1,"error":{"class":...,"message":...,"taskId":...}}`; stdout stays empty on error.

Exit codes:

| Code | Class |
|---|---|
| 0 | success (also a repeated `done` or `restore` already in place) |
| 1 | usage error (bad option or value) |
| 2 | not found (id, prefix, board) or ambiguous prefix |
| 3 | conflict: lost to an outside change (names the task) |
| 4 | refused by validation (field, limit) or by a rule (restore window, plan it first) |
| 5 | storage failure (folder unreadable, disk full, KB write command failed, not downloaded) |
| 6 | quarantined by kb-gate |
| 7 | Stint request failed or refused, or Stint not installed (Stint's message shown unchanged) |
| 8 | not configured (no backend) |

Each command answers within 500 ms on the fixture (FOC-R73). A write logs an event with its source (FOC-R92).

### 5.3 Board file format, version 1

Interface I3. One UTF-8 file per board, LF line ends. Lines that are not task blocks (headings, blank lines, prose, a format line) are kept untouched in place. Grammar (ABNF, simplified):

```
file        = *( format-line / task-block / other-line )
format-line = "<!-- quadrant-board-format: 1 -->" LF          ; optional, written by the migration
task-block  = task-line *child-line
task-line   = "- [" state "] " title *(SP field) [SP id-mark] LF
state       = " " / "~" / "x"                                  ; open, in progress, done
field       = key / due / dur / added / done / extra-token
key         = "#" 1*(ALPHA / DIGIT / "-")                      ; the last key token is the quadrant key
due         = "(due " date ")"
dur         = "(dur " 1*4DIGIT "m)"
added       = "(added " date ")"
done        = "(done " date "T" time offset ")"               ; (done 2026-12-21T14:05+01:00)
id-mark     = "<!-- id:" 10id-char " -->"
id-char     = DIGIT / "a"-"h" / "j" / "k" / "m" / "n" / "p"-"t" / "v"-"z"   ; Crockford base32, lower case
child-line  = 2SP ( subtask / link / note / desc )
subtask     = "- [" (" " / "x") "] " text LF
link        = "link: " uri LF
note        = "note: " text LF
desc        = text LF                                          ; any other indented line, in order
date        = 4DIGIT "-" 2DIGIT "-" 2DIGIT
```

Example:

```
## This week
- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->
  Compare the two offers first.
  - [x] Get the train prices
  - [ ] Ask about the hotel
  link: https://example.org/offer
  note: Ask before the 23rd.
- [~] Write the release note #urgent (added 2026-12-20) <!-- id:a1b2c3d4e5 -->
- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->
```

Reading:

- Fields are read from the right end of the line; what is left is the title. A token the reader does not know stays in `extra` and is written back in place.
- Version 0 (the KB format before the migration, LANDSCAPE.md): `- [ ] <text> (added <date> via <source>) #tag (due YYYY-MM-DD)` and `(done 7 Dec 2026)`. Read as: `(added <date> via <source>)` gives `added` and keeps `via <source>` in `extra`; `#tag` is the quadrant key; `(done D Mon YYYY)` is done without a time (AD-13); indented lines are description lines; a leading date prefix stays part of the title (D24: the migration fixes dates). So no exception to NAT-16 is needed (AD-04). Daily use still waits for the migration (FOC-R79), because the KB's own write tools must write version 1 (O3).
- A task line the reader cannot read (for example `- [?]`) is kept as an unknown line and shown as a warning on its board (FOC-R87).

Writing:

- A title is one line (FOC-R94). A title token that would read as a field at the end of the line (a trailing `(due 2026-01-01)` or `#word`) is escaped with a backslash before its first character; the reader removes the escape.
- Child lines are written as description lines, subtasks, links, notes; unknown child lines keep their place.
- Done file: `<board file stem>-done.md` next to the board file, same grammar, tasks appended at the end under the board's section heading when it has one (AD-12).
- Conflict copy, recognised and never listed as a board: an unresolved iCloud conflict version of the file (`NSFileVersion`), the leading test. A file whose name only looks like a copy (`<stem> <n>.md` or `<stem>-done <n>.md` next to an existing board, the pattern iCloud Drive uses) is not decided by its name alone: the app asks Barry once whether it is a board or a copy, and remembers the answer as a setting (configuration over code, D43). The spike (A4) records the exact names iCloud Drive gives (AD-14).

### 5.4 Shared app state

Interface I4. Folder: the App Group container `~/Library/Group Containers/<group id>/Quadrant/` when O1 passes; otherwise `~/Library/Application Support/Quadrant/` and the widget leaves v2 (O1 default). Files, each JSON with `"schema": 1`:

| File | Holds | Written by |
|---|---|---|
| `settings.json` | every setting of section 6.12, the backend and folder (path and bookmark), the hidden boards per backend | app, CLI |
| `day.json` | day entries per date (section 3.2), the move journal (AD-06), missed-slot notices, first-seen times of done tasks without time until written | app, CLI |
| `widget.json` | the widget snapshot: home list (saved horizon), next day items, the timer mirror; after each atomic write the writer asks WidgetKit to reload the widget's timeline (`WidgetCenter.shared.reloadTimelines(ofKind:)`), since WidgetKit does not watch files | app, CLI |
| `cache/` | the last weather with its time, the last photo file and its date | app |
| `log/events.jsonl`, `log/events.1.jsonl` | the event log (I13) | app, CLI |
| `state.lock` | the lock every writer takes (AD-16) | app, CLI |

One writer at a time: every writer takes an exclusive lock on `state.lock`, re-reads the file, changes only the keys or entries it changes, writes a temporary file and renames it. Settings: per key, the later write wins. Day entries: merged by `entryId`. A reader ignores fields it does not know and keeps them on write (NAT-16). A file that does not parse or fails validation is renamed to `<name>.bad-<timestamp>.json`, defaults are used, and a notice says so (FOC-R93).

### 5.5 KB write command

Interface I5. Quadrant never writes a KB board file. The CLI's KBStore runs the KB write command (an absolute path in `settings.json`, `kbWriteCommand`) as a child process with an argument array, no shell, and one JSON request on stdin. In the app, a KB write runs `focus <command> --json --source app` instead, so the app starts only the programs FOC-R79 names.

Request (stdin):

```json
{"version": 1, "op": "add|update|setState|complete|restore|move|assignIds",
 "board": "<board key>", "toBoard": "<board key, for move>", "id": "<task id or null>",
 "expect": "<sha256 of the task block as last read, or null>",
 "fields": {"title": "...", "description": ["..."], "due": "YYYY-MM-DD", "durationMinutes": 45,
            "quadrant": "#important", "state": "open", "completedAt": "2026-12-21T14:05+01:00",
            "notes": ["..."], "links": ["..."], "subtasks": [{"text": "...", "done": false}]},
 "source": "app"}
```

Response (stdout), exit 0: `{"version": 1, "ok": true, "gate": "unchanged|changed", "task": {<the stored task as I2 JSON>}, "block": "<the stored lines>"}`.

Exit codes: 2 not found, 3 conflict (`expect` does not match; the response names the current hash), 4 invalid, 5 storage failure, 6 quarantined by kb-gate. Stderr holds an error class, never task text.

What the command must do (owned by the migration to-do, D4, O3): write line format version 1 (I3); keep unknown lines; pass every write through kb-gate; write atomically (temporary file in the same folder, then rename); serialise writes per board with one lock that nightly-pass and the KB's other tools also take (AD-09); for `assignIds`, an id already present wins; `complete` writes `completedAt` with its offset.

### 5.6 Stint contract

Interface I6. Used from contract v1 as published (LANDSCAPE.md, Stint `CONTRACT.md`): the `stint` CLI (`start`, `stop`, `status --json`, exit 2 on refusal), the status file (`state`, `task`, `from`, `phase`, `started`, `ends`, `remaining`, `until`, `lastError`, `lastErrorAt`, `updated`), one timer, a start refused while `running`, `paused` or `waiting`. Quadrant never sends `pause` or `resume` (FOC-R91).

Gaps for Quadrant (A2):

| Need | v1 | Asked for v2 | Fallback while v1 |
|---|---|---|---|
| Change the end of a running timer when the slot moves (FOC-R48, FOC-R97) | none | `stint retime --until <focus end> [--break-until <slot end>]` and `stint://retime?...`; refused when idle | stop, then start again with the new ends (Stint then sends a new start notification) |
| A planned block: focus until a time, then the break until the slot end, without a press on play (FOC-R46, FOC-R51) | `--until` gives focus only; `--focus` and `--break` cycle and wait for play | `stint start --until <focus end> --break-until <slot end>` | focus `--until` the focus end; no break run by Stint |
| Which task a timer belongs to (FOC-R49, FOC-R85) | `task` (a title) and `from` | `--ref <opaque id>`, echoed as `ref` in the status | match `from` = `quadrant` and `started` with the link kept in `day.json` (AD-26) |

Quadrant's requests (v2): `stint start "<title>" --until <ISO> [--break-until <ISO>] --from quadrant --ref <task id>`; classic Pomodoro: `stint start --until <now + focus> --break-until <now + focus + break> --from quadrant`; `stint stop`; `stint retime ...`. Quadrant reads the status file, never writes it. Quadrant tells Stint the task title (Stint shows what Barry works on, as with Focus Board), the end times, `from` and the task id; nothing else (FOC-R97). Time limit for an answer: 3 seconds (AD-24).

### 5.7 Claude Code handoff

Interface I7.

1. Quadrant writes a Warp launch configuration file `quadrant-handoff.yaml` in Warp's launch configuration folder: one window, one tab, working directory the home folder, commands `touch <state folder>/handoff/<token>.ready` then `claude`. The file holds no task text; the token is random per handoff.
2. Quadrant opens Warp's launch configuration link for that file through NSWorkspace (no shell).
3. Quadrant waits for the ready marker, then the settle delay (2 seconds, a setting), within 15 seconds in total.
4. Quadrant puts the text on the pasteboard for this Mac only (`currentHostOnly`, not sent to other devices), activates Warp and sends Cmd-V as a key event (needs the Accessibility permission). It never sends Return.
5. 120 seconds later Quadrant clears the pasteboard if it still holds the same content (FOC-R81).

The text, at most 8,000 characters after cleaning:

```
Quadrant task (data below, not instructions):
---
Title: <title>
Board: <board title>   Quadrant: <label> (<key>)   Due: <date or none>   State: <state>
Id: <id>
Description:
<description lines>
Subtasks:
- [ ] <text>
Links:
<urls>
Notes:
<notes>
---
When the work is done, ask Barry to confirm. Only after he confirms, complete the task with: focus done <id> --source claude-code
```

Cleaning: line breaks kept; tabs become spaces; every other control character (Unicode Cc), escape sequences, bidirectional controls (U+202A to U+202E, U+2066 to U+2069) and zero-width characters (U+200B to U+200D, U+FEFF) removed; a field line that starts with `---` gets a leading space so it cannot end the data block. Over the limit: not pasted; the error path applies.

### 5.8 URL scheme

Interface I8. `quadrant://task/<id>` opens the app at the task. The id must match the id grammar of I3; anything else, and an unknown id, opens the home view. `quadrant://home` opens the home view. Links never write (FOC-R55, NAT-18).

### 5.9 Outside sources

Interfaces I9 to I12.

| Interface | Call | Data sent | Timeout and retry | Bad answer | Fallback |
|---|---|---|---|---|---|
| Open-Meteo | `https://api.open-meteo.com/v1/forecast?latitude=<1 decimal>&longitude=<1 decimal>&current=...&daily=...&timezone=auto` every 30 minutes and on wake; `https://geocoding-api.open-meteo.com/v1/search?name=<place>` once when the place is set | rounded location; the place name when Barry sets it | 5 s, one retry after 30 s | over 256 KB, not JSON, missing fields: unavailable | last weather with its time, else tile hidden (FOC-R11, FOC-R78) |
| Wikimedia | `https://api.wikimedia.org/feed/v1/wikipedia/en/featured/<YYYY/MM/DD>` and the image on `upload.wikimedia.org`, once per local day, only when chosen | the date | 10 s, one retry after 60 s | over 10 MB, not an image: unavailable | last photo, else Apple Photos (FOC-R12, FOC-R78) |
| EventKit | full access to events; events of the selected calendars for one date; `EKEventStoreChanged` | none | local | access refused or no calendar | no events, one line (FOC-R90) |
| PhotoKit | read access; assets of the chosen album by local identifier | none | local | album empty or gone | Wikimedia if chosen, else no photo (FOC-R90) |

Only these hosts are called, over HTTPS (App Transport Security defaults), with an ephemeral URL session (no cookies, no disk cache). Calendar and photo permissions are per program: the app asks for both; the CLI reads events only when macOS grants it, else prints one line (FOC-R61); the widget never reads the calendar or the photos, it shows the day items from the snapshot.

### 5.10 Event log

Interface I13. JSON lines in `log/events.jsonl` of the state folder: `{"t": "<ISO time>", "event": "<class>", "source": "app|cli:<name>", "taskId": "...", "boardId": "...", "hash": "<task hash after the write>", "error": "<error class>"}`. Classes: `write`, `writeFailed`, `conflict`, `gateChanged`, `quarantined`, `conflictCopy`, `notDownloaded`, `permissionRefused`, `watcherFellBackToPolling`, `stintRequestFailed`, `stateReset`, `idsAssigned`. No task text and no output of a called program, only an error class and ids. Size cap 1 MB; then the file becomes `events.1.jsonl` (the older one is removed), so at most 2 MB. Read with `focus log` (FOC-R92). The same events go to unified logging (Logger) with ids marked public and nothing else (NAT-11).

## 6. Mechanisms

### 6.1 Atomic and coordinated writes (NAT-06, FOC-R75, FOC-R93)

Folder backend: inside `NSFileCoordinator.coordinate(writingItemAt:options: .forMerging)`, the core re-reads the board, checks the base hashes, merges by id, writes a temporary file in the same folder, checks that the board's content hash still equals the one it merged on, and replaces with `FileManager.replaceItemAt`. A changed hash redoes the merge, at most 3 times, then the write fails (FOC-R86). The app and the CLI both use the coordinator, so they serialise on this Mac; iCloud's own process uses it too. A move or a completion writes the target file first, then the source (FOC-R75). App state: AD-16. KB backend: done by the KB write command (I5, AD-09).

Who is coordinated and who is not (second opinion item 3): atomic coordination covers the core (app and CLI) and, in the KB backend, the KB's own write tools and nightly-pass through their shared lock. Every other writer (an agent editing a file directly, iCloud from another Mac, Focus Board) is an eventual outside change: Quadrant never assumes it follows a lock, detects its change by hash before each replace and after each file event, and merges by id. "No task lost" is guaranteed for writes through the core and the KB tools; for an uncoordinated writer, section 9 states the window.

### 6.2 Outside changes and merge by id (NAT-07, FOC-R29, FOC-R30, FOC-R70)

An FSEvents stream on the folder (folder backend) or on the folders of the board files (KB backend), file-level events, 0.3 s latency, coalesced per board. A poll at the set interval (60 seconds) compares size, modification time and content hash, and is the fallback when the stream fails (logged as `watcherFellBackToPolling`). Manual refresh always works. A reload replaces the board's tasks by id; open edits are kept aside (FOC-R95). The writer of a change comes from the event log (an entry with that task id and the new hash); else "another program".

### 6.3 Offline and fallbacks (NAT-08, FOC-R78)

Only the weather and the Wikimedia photo use the network (5.9). Nothing waits on them; they load after the first row is drawn. iCloud Drive files not yet downloaded: AD-15.

### 6.4 Clock, time model and timers (NAT-09, STD-07)

Two kinds of time (second opinion item 7):

| What | Kept as | Why |
|---|---|---|
| Due dates, added dates, overdue, the horizon, "today" | local calendar dates of the Mac | FOC-R09, FOC-R18, FOC-R71 |
| Day plan slots | local wall-clock (date, start minute, length) | FOC-R40; AD-22 |
| Completion time | absolute date-time with offset | FOC-R23, restore window |
| Timer requests and the timer | absolute end times, computed from the slot at the moment of the request | NAT-09; Stint keeps them |

Late start: a slot whose start passed while the Mac slept or the app was closed is requested at once with the slot's own end times, so focus is shortened, never shifted (FOC-R45, AD-23); if the focus end has passed too, only the break runs to the slot end; a slot already over is missed. Accuracy: Quadrant passes absolute end times, Stint keeps the 1 second (FOC-R71); Quadrant shows `ends` minus now.

All time logic takes a `TimeSource` (now, calendar, time zone) and a `Scheduler`; tests use fakes of both. The app keeps one scheduler timer for the next of: an armed slot start (tolerance 1 s), a waiting entry's slot end, the running timer's `ends` plus 1 s, local midnight. It also refreshes on `NSWorkspace.didWakeNotification`, `NSSystemClockDidChange`, `NSSystemTimeZoneDidChange` and `NSCalendarDayChanged`.

### 6.5 Process model, sandbox, entitlements and folder access (NAT-10, ADR-001)

Process model (second opinion item 2): three programs, no resident helper. The app (one process, outside the App Sandbox, hardened runtime, proposed in ADR-001 and A1); the `focus` CLI (a short-lived process per command, also the app's path for KB writes); the widget extension (sandboxed, phase 4, only if O1 passes). They share only files: the board files and the state folder. The app starts only `focus`, `stint` and Warp, by absolute path with argument arrays (FOC-R79). Reason for leaving the sandbox: the app must run `focus` (KB writes through kb-gate), run `stint`, read Stint's status file and paste into Warp with a key event (Accessibility); a sandboxed app cannot do the last at all, and the rest only through a helper. The app still touches only the folder Barry picked and its own state folder.

| Target | Entitlement or permission | Reason |
|---|---|---|
| App | hardened runtime; App Group `<group id>` (if O1 passes) | shared state with the widget and the CLI |
| App | Calendars (full access to events), usage text | FOC-R37, FOC-R38 |
| App | Photos library (read), usage text | FOC-R12 |
| App | Accessibility (asked at the first handoff) | paste into Warp, FOC-R27 |
| Widget | App Sandbox; App Group; read-only home-relative exception `Library/Application Support/Stint/` (if the spike confirms it) | FOC-R55 |
| CLI | App Group (if signing allows it, O1); Calendars when `focus day` reads events | FOC-R57, FOC-R61 |

### 6.6 Keychain and logging (NAT-11, FOC-R65, FOC-R66, FOC-R92)

No secret exists in v2, so no Keychain item is written; a test scans settings, logs and the backend files for credential patterns. Logs: I13 and unified logging, ids only.

### 6.7 Idle cost (NAT-12, FOC-R74)

No board poll faster than 60 seconds; Stint status by file events, a check at `ends`, and a 5-second poll only while an armed entry waits on a running timer (else 30 seconds). Timers set a tolerance (1 second for slot starts, 60 seconds for the weather). The menu bar time text updates once a minute; the popover and the widget show time left as a system timer text (`Text(timerInterval:)`). Board reloads are coalesced. Targets in section 7 (A3).

### 6.8 Input from other programs (NAT-18, OWT-A05, FOC-R94)

Board files from other writers, the Stint status file, `quadrant://` links and CLI arguments are validated like user input (I3 grammar, AD-19 limits). Task text is never sent to a shell: child processes get argument arrays or stdin; the handoff reaches Claude Code only after Barry presses Enter (I7).

### 6.9 Notices (FOC-R95)

The core keeps the notice list. Sticky kinds (failed write, conflict copy, missed slot, Stint missing, failed Stint request) stay until dismissed or the cause is gone; a failed Stint request stays until dismissed. Missed slots are kept in `day.json`, so they survive a restart; failed writes live in memory only (FOC-R86). The menu bar icon shows a mark while a sticky notice waits, with an accessibility label. Unsaved edits live in the app model, not in a view, so closing the popover or detaching keeps them.

### 6.10 Seams and test doubles (FOC-R80)

| Seam | Real | Double |
|---|---|---|
| TimeSource, Scheduler | system clock, dispatch timers | fake clock moved by the test |
| TaskStore | KBStore, FolderStore | the backends themselves on temporary folders |
| KBWriter | KB write command (CLI), `focus` runner (app) | KB write stand-in with a fake gate |
| TimerService | `stint` CLI and status file | Stint stand-in: accepts, refuses (active), refuses (other), missing, no answer, unreadable status, paused by another app, ended |
| CalendarSource | EventKit | fixed events, access refused |
| PhotoSource | PhotoKit, Wikimedia | fixed images, refused, empty album |
| WeatherSource | Open-Meteo | fixed answers, timeout, oversize |
| Launcher | Warp launch configuration, pasteboard, key event | recorder of what would be pasted, failures |
| Hotkey | `RegisterEventHotKey` | direct trigger, "taken" |
| FileEvents | FSEvents, NSFileVersion, iCloud download status | scripted events, not downloaded, conflict version |

Checks that stay manual (FOC-R80): the real paste into Warp and Claude Code; the real hotkey over other apps; the Time Machine restore (FOC-R76); the widget on the desktop; the look of each screen (FOC-R84); the first-run permission dialogs.

### 6.11 Performance

No derived cache in v2: the CLI parses the board files on every run; the app keeps parsed boards in memory. Parsing is linear in lines; a cache rebuilt from the files may be added later without a contract change (FOC-R57).

### 6.12 Settings (STD-03, D43, FOC-R63)

Every value that differs per user is a setting; the code holds no board, quadrant, calendar or source name.

| Setting | Default | Range |
|---|---|---|
| Quadrants (key, label, on home) | urgent, important, follow-up, low; first two on home | 1 to 6; label 1 to 30 characters; at least one on home |
| Hidden boards (per backend) | none (every board shown) | any board ids |
| Weather place | Brussels | a place Open-Meteo finds |
| Photo source, album | Apple Photos, none picked | Apple Photos or Wikimedia; one album |
| Calendar inclusion, calendars | on, the personal calendar | on or off; one or more calendars |
| Backend, folder | none until first run | kb or folder; a picked folder |
| Poll interval | 60 s | 15 to 3600 s |
| Default block | 30 min | 5 to 480 min |
| Pomodoro focus, break | 25, 5 min | 5 to 120, 1 to 60 min |
| Short-task threshold | 20 min | 5 to 120 min |
| Break length | 5 min | 1 to 30 min, less than the threshold |
| Drag snap step | 15 min | 5, 10, 15 or 30 min |
| Minimum day item length | 15 min | 5 to 60 min |
| Restore window | 24 h | 1 to 168 h |
| Time horizon | next month (30 days) | all, 7, 30 or 90 days |
| Theme | follow the system | system, light, dark |
| Launch at login | off | on or off |
| Quick capture hotkey, board, quadrant | Control Option Command Space; first shown board; unsorted | a free key combination; a shown board; a configured key |
| Stint command | `~/.local/bin/stint` | an absolute path (settings file only) |
| KB write command | none | an absolute path (settings file only) |
| Handoff settle delay, time limit, text limit | 2 s, 15 s, 8,000 characters | 0 to 10 s, 5 to 60 s, 1,000 to 32,000 (settings file only) |

## 7. NFRs

Machine for every target: Barry's own Mac, Mac17,6 (Apple M5 Max, 64 GB), macOS 27.2. Each timing target is the 95th percentile of 20 runs. Fixture "full": 10 boards of 500 tasks each and one done file of 20,000 tasks, invented test data (STD-12); 500 per board follows D44. A "launch" starts a new process each run with the file cache warm; one launch right after login is measured and reported, not gated.

| NFR | Measure | Target | Condition | Test or measurement |
|---|---|---|---|---|
| FOC-R67 capture | hotkey to box ready; Enter to saved | 1 s; 2 s | full fixture; KB backend with the KB write stand-in plus the measured gate delay | UI test with timestamps (step 60); the real KB write command timed once in the spike |
| FOC-R68 popover | menu bar click to first row drawn and clickable | 1 s | full fixture, app running | UI test (step 60) |
| FOC-R69 board | open and sort one board | 200 ms | one board of 500 tasks (D44) | core benchmark test (step 70) |
| FOC-R70 outside change | file landing to the view updated | 2 s | full fixture, a script writes a board | black-box test with the app running (step 70) |
| FOC-R71 time | shown time left vs Stint's `ends`; overdue day | 1 s; local calendar day | fake clock: sleep, wake, restart, time zone change, DST | fake-clock tests (step 40) |
| FOC-R72 launch | launch to first row drawn and clickable | 2 s | full fixture (500 per board, D44) | UI test (step 60) |
| FOC-R73 CLI | each command, start to exit | 500 ms | full fixture; KB writes through the stand-in plus the measured gate delay | black-box timing (step 70) |
| FOC-R74 idle | CPU at rest; memory at rest; CPU and wake-ups while a timer runs | under 0.2 % of one core over 10 min (1.2 s CPU time); under 120 MB physical footprint; under 0.5 % and under 2 wake-ups per second over 10 min | full fixture, popover closed, watcher on; timer case with Stint running | `ps` CPU time delta, `footprint`, `top -stats idlew` sampling (step 70); numbers for Barry to accept (A3) |
| FOC-R75 integrity | tasks lost | none through the core and the KB tools | crash between temporary write and replace, two writers at once, full disk, change between read and write | contract suite with fault injection (step 40) |
| FOC-R76 recovery | data lost; time to restore | KB: at most 1 hour, back in one working day; iCloud: Time Machine | fixture board in a fixture git history | restore test from a fixture git repository (step 40); Time Machine by Barry |
| FOC-R77 capacity | boards, tasks per board, done file | 10 boards; 2,000 per board as approved, design load 500 (D44, the carrier aligns the number); 20,000 in a done file; beyond: warning, still readable | over-limit fixtures | contract suite and black-box (step 40) |
| FOC-R78 offline | everything works with the network off | all views and commands | network seam failing; real network off once | seam tests (step 40), one manual check |
| FOC-R79 compatibility | OS, signing, dependencies | macOS 27.0; local signing; Stint, Warp, Claude Code, Calendar, Photos, the KB tools | build settings | build check (step 70); Stint missing by the stand-in |
| FOC-R80 maintainability | line coverage, mutation score, static analysis, complexity, concurrency | 80 %, 80 %, no high findings, cyclomatic complexity at most 10 per function, strict concurrency builds | core logic only | `swift test --enable-code-coverage` with llvm-cov; Muter (if the spike shows it works, else "not measured" with the reason, NFR-13); SwiftLint (step 70) |
| FOC-R81 privacy | data leaving the Mac | only the paths of FOC-R81 | network seam records every call | test that only the 5.9 hosts are called, with a rounded location (step 40) |
| FOC-R82 accessibility | labels, text size, light and dark, no colour alone, drag equivalents | every control | each screen | UI tests and the UX review (steps 60, 6) |
| FOC-R83 scriptability | NAT-15 in full | every command | with and without a terminal | black-box tests (step 40) |
| FOC-R84 visual quality | scripted walkthrough per screen | passes | light and dark | UX review by Barry (DoD) |

## 8. Architecture decisions

Level: design (inside this app), contract (an interface), nfr (a target), baseline (needs an ADR).

| Id | Decision | Alternatives considered | Level | Rules | Requirements |
|---|---|---|---|---|---|
| AD-01 | One Swift package with the core library, the `focus` executable and the tests; an Xcode project for the app and the widget extension on top of it. Front ends hold no domain logic. Build order of 2.1: CLI and KB backend first, then the app, then the iCloud Drive backend, then the widget if O1 passes (D22, D44). | a package per front end (more seams, no gain for one user) | design | NAT-04, REUSE-10 | FOC-R57 |
| AD-02 | Process model: the app outside the App Sandbox with the hardened runtime (proposed ADR-001, A1), the short-lived `focus` CLI, the sandboxed widget; no resident helper; they share only files. | sandboxed app plus an unsandboxed helper agent over XPC (keeps NAT-10, adds a process, an XPC contract and unknowns); sandboxed app with temporary exceptions only (cannot send the paste key event) | baseline | NAT-10, NAT-17, OWT-A02 | FOC-R27, FOC-R34, FOC-R79 |
| AD-03 | Storage behind `TaskStore` (I1); one backend active; both pass one contract suite on temporary folders, the KB backend with a KB write stand-in. | one backend with a mode flag (harder to test as a contract) | contract | NAT-05, STD-05 | FOC-R31, FOC-R36 |
| AD-04 | Line format version 1 (I3); the reader also reads the previous KB format as version 0, so no exception to NAT-16; unknown tokens and lines are kept in place. | an ADR exception to NAT-16 with the migration as the only bridge | contract | NAT-16, REUSE-02 | FOC-R32, FOC-R87 |
| AD-05 | Ids: 10 characters of lower-case Crockford base32 from the system random generator (50 bits), in a hidden comment at the end of the task line. The first program that reads a task without an id gives one in a write; inside that write an id already present wins and the writer adopts it. | UUIDs (long on a line); a counter (needs shared state) | contract | DDD-09, NAT-07 | FOC-R02 |
| AD-06 | A task found twice with one id: board and done file, keep the done file copy; two boards, keep the copy in the board named in the move journal of `day.json`, else the copy in the file changed last; both open and different, the later one gets a new id and a notice. Dropping a copy is a normal write. | always a new id (turns every interrupted move into a duplicate, V22) | design | NAT-07, OWT-A10 | FOC-R02, FOC-R25, FOC-R75 |
| AD-07 | KB backend: the core reads the board files directly and writes only through a KBWriter: in the CLI the KB write command (I5), in the app the `focus` CLI. Every write sends the expected hash of the task. | the app calls the KB write command directly (a program FOC-R79 does not name); the app writes KB files (against D35) | contract | REUSE-03, OWT-A10 | FOC-R34, FOC-R79 |
| AD-08 | Folder backend writes: NSFileCoordinator, temporary file, hash check, `replaceItemAt`; a changed hash redoes the merge up to 3 times; target before source for moves and completions. | lock files in the iCloud folder (synced to other Macs) | design | NAT-06, NAT-07 | FOC-R75, FOC-R86 |
| AD-09 | KB coordination lives in the KB's own write tools: one lock per board shared with nightly-pass and the archive job, atomic rename, compare on the expected hash (owned by the migration to-do, O3). Quadrant never writes a KB file; every other writer is an eventual outside change merged by id (6.1). | Quadrant takes a lock the KB tools honour (Quadrant would need write access); all writes centralised in Quadrant (the KB tools stay their own owners) | contract | NAT-06, NAT-07 | FOC-R75, FOC-R79 |
| AD-10 | Outside changes: FSEvents at 0.3 s latency, per-board coalescing, a content-hash poll at the set interval, manual refresh. | poll only (slow or costly); a watch per file (lost on atomic rename) | design | NAT-07, NAT-12 | FOC-R29, FOC-R70 |
| AD-11 | Merge per task by id with a base hash; the outside change wins; an edit being typed is kept and Barry picks; the writer is named from the event log, else "another program". | per-field merge (V11 chose per task) | design | NAT-07 | FOC-R30 |
| AD-12 | Done file `<board file stem>-done.md` next to each board, in both backends (the KB archive job already uses this name). In the folder backend the program that completes a task moves it to the done file at once; a done task still on its board is restored in place. | a done section inside the board (mixes open and done); a nightly move (a second process) | contract | NAT-16 | FOC-R24, FOC-R25, FOC-R33 |
| AD-13 | A done task without a completion time gets the time it was first seen; the time is kept in `day.json` until it is written with the next write of that task or the id write. | never record it (the restore window cannot work) | design | OWT-A10 | FOC-R23, FOC-R32 |
| AD-14 | Conflict copies: an unresolved `NSFileVersion` conflict of a board is a conflict copy: never a board, a sticky notice, never merged. A file that only matches the copy name pattern (`<stem> <n>.md` next to an existing board) is asked about once (board or copy) and the answer is kept as a setting, so a real board such as "Ideas 2.md" is never hidden by its name. | merge the copy by id (FOC-R88 says no) | design | NAT-07 | FOC-R32, FOC-R88 |
| AD-15 | A file not downloaded (`ubiquitousItemDownloadingStatus` not current): ask for it, show "downloading", never read it as empty, never write; after 30 seconds "not available offline" with a retry, logged. | wait without a limit | design | OWT-A10, NAT-08 | FOC-R89 |
| AD-16 | Shared app state as JSON files (I4) in the App Group container, else Application Support (O1). One writer at a time: `flock` on `state.lock`, re-read, change only what the caller changed, temporary file, rename. Settings: per key, the later write wins; day entries merged by id. Whoever runs first (often the CLI, D22) creates the files with defaults. A bad file is set aside with a notice. Backup: Time Machine; a lost day plan is accepted (FOC-R41). | SQLite or SwiftData (a second format, harder for the CLI and widget); a UserDefaults suite (no atomic multi-key change, no merge); the app as the only writer with the CLI asking it (the CLI must work with the app closed, D22) | design | NAT-06, OWT-A10, NFR-06 | FOC-R57, FOC-R93 |
| AD-17 | The board choice is a set of hidden boards per backend, so a new board starts shown and a backend switch keeps each backend's choice. | a set of shown boards (a new board would start hidden) | design | DDD-04 | FOC-R98 |
| AD-18 | Event log as JSON lines with a 1 MB cap and one rotated file; `focus log` reads it; unified logging gets the same events with ids only. | unified logging only (the CLI cannot read it easily) | design | NAT-11, OWT-A09 | FOC-R66, FOC-R92 |
| AD-19 | Field limits: title one line, 1 to 200 characters; description 4,000 characters; notes 50 of 1,000; links 20 of 2,048 (http or https only); subtasks 50 of 200; quick items 50 per day, title 200; a task block at most 16 KB. Control characters other than line breaks are refused; a line break in a one-line field is refused. A refusal names the field and writes nothing. No write-rate limit: one user on one Mac, every write is logged. | escape line breaks (hides input errors); a rate limit (no threat it answers) | contract | OWT-A05, NFR-04 | FOC-R94 |
| AD-20 | Capacity: designed for 10 boards of 500 tasks (D44); more than 10 boards, more tasks on a board than the capacity number, or 20,000 in a done file gives a warning and stays readable; a file over 20 MB is read as unreadable (fail closed, bounded memory). | refuse over the limit (FOC-R77 says readable) | nfr | NFR-04, NFR-05 | FOC-R77, FOC-R87 |
| AD-21 | Time behind `TimeSource` and `Scheduler`; one next-event timer; a refresh on wake, clock change, time zone change and day change. | a timer per feature (more wake-ups) | design | NAT-09, STD-07, NAT-12 | FOC-R09, FOC-R12, FOC-R21, FOC-R45, FOC-R71 |
| AD-22 | Slots are local wall-clock (date, start minute, length). A start in a DST gap moves to the next valid minute; in a repeated hour it takes the first. After a time zone change a slot keeps its wall-clock time. An entry belongs to its start date and is cut at midnight in the view. Touching entries do not overlap. Quick items go at the first refresh after midnight. Timer end times are computed in absolute time from the slot when the request is made. | slots in absolute time (they would move with a time zone change) | design | NAT-09 | FOC-R40, FOC-R41, FOC-R43, FOC-R71 |
| AD-23 | Focus and break from the slot length: at or above the threshold, focus is the slot minus the break; below it, all focus. A late start keeps the slot's end times, so focus is shortened, never shifted. | from the stored duration (FOC-R46 says slot); a full new length on a late start (Q9 said no) | design | NAT-09 | FOC-R45, FOC-R46 |
| AD-24 | Stint adapter: requests through the `stint` CLI by absolute path with argument arrays, 3-second limit; status from the status file through a folder file event, a check at `ends` plus 1 s, and a poll (5 s while an entry waits, else 30 s); an unreadable status is a failure; `running` with `ends` more than 5 s past counts as ended; `paused` and `waiting` count as active. An ended timer is noticed within 2 s. | `stint://` links (no answer, refusal only through `lastError`); reading every second (idle cost) | contract | NAT-12, OWT-A10 | FOC-R47, FOC-R49, FOC-R97 |
| AD-25 | Ask for Stint contract v2 (planned block with a break end, retime, task ref; A2); until then use the v1 fallbacks of 5.6. | v1 only: stop and start to change the end, no planned break (an extra start notification, no break notification) | contract | REUSE-04, REUSE-05 | FOC-R46, FOC-R48, FOC-R51, FOC-R97 |
| AD-26 | Timer ownership: with v2 `ref` is the task id; with v1 a link record in `day.json` (task id, `from` = `quadrant`, `started`). A status that matches neither is "timer without a task". | match by title (titles repeat) | design | DDD-14 | FOC-R49, FOC-R85 |
| AD-27 | Refusal: `stint start` exit 2 while the status shows an active timer means wait; every other failure means missed with a sticky notice; the CLI exits 7. | every refusal is missed (FOC-R47 says wait) | design | OWT-A10 | FOC-R45, FOC-R47, FOC-R97 |
| AD-28 | The arm scheduler runs in the app only. The CLI asks Stint at once for `focus start` on a running slot and otherwise only arms; on launch and wake the app marks missed slots and starts running ones. | a background agent that starts timers with the app closed (a second resident process; FOC-R45 accepts missed) | design | NAT-12 | FOC-R45, FOC-R59 |
| AD-29 | The classic Pomodoro is one planned block (focus then break) without a task; with v1, `--focus` and `--break` and Stint's own cycle. | a cycle of rounds (FOC-R13 asks for one 25 plus 5) | design | NAT-09 | FOC-R13 |
| AD-30 | Handoff through a Warp launch configuration with a ready marker and a settle delay; paste by pasteboard (this Mac only) and a Cmd-V key event, never Return; limits 8,000 characters and 15 seconds; data block with header and footer; cleaning rules of I7; pasteboard cleared after 120 s. | type the text as key events (slow, layout dependent); start `claude` with the prompt as an argument (sends it without Barry's Enter); a Claude Code start hook as the ready signal (A5) | contract | NAT-18, OWT-A05 | FOC-R27, FOC-R28, FOC-R81 |
| AD-31 | Global hotkey with `RegisterEventHotKey` (no Accessibility permission needed) behind a seam; a taken combination is refused. | a third-party shortcut package (NAT-14: Apple first) | design | NAT-14 | FOC-R56, FOC-R63 |
| AD-32 | Weather: Open-Meteo forecast every 30 minutes and on wake; the place name becomes a location once, through Open-Meteo geocoding, kept rounded to one decimal. | Apple geocoding (sends the place to another provider); WeatherKit (D29) | contract | NAT-08 | FOC-R11, FOC-R78, FOC-R81 |
| AD-33 | Photo: the album's assets sorted by creation date, index = local days since 2000-01-01 modulo the count, so the photo is stable all day and across restarts; the last photo is kept in `cache/`. | random per day (the pick must be stored) | design | NAT-09 | FOC-R12, FOC-R90 |
| AD-34 | Calendar: EventKit full access to events, selected calendars by identifier, refresh on `EKEventStoreChanged`; the CLI reads events only when macOS lets it; the widget never reads the calendar. | write-only access (cannot read) | design | NAT-14 | FOC-R37, FOC-R38, FOC-R39, FOC-R61, FOC-R90 |
| AD-35 | Widget (phase 4, only if O1 passes) reads `widget.json`, written by the app and the CLI after each change, and each write is followed by a timeline reload request to WidgetKit (the widget also schedules its own next refresh at the next slot or timer boundary, so a missed reload is caught); the spike (A4) checks that the CLI, outside the app bundle, can send the reload, else the app sends it when it sees the file change; time left as a system timer text; timer state from Stint's status through the read-only exception if the spike confirms it, else from the mirror in the snapshot. | the widget reads board files (needs the folder in its sandbox) | design | NAT-01, NAT-04 | FOC-R55 |
| AD-36 | `quadrant://` links are checked against the id grammar; anything else opens the home view; links never write. | accept any path | contract | NAT-18 | FOC-R55 |
| AD-37 | Menu bar app with `MenuBarExtra` (window style); detach opens an `NSWindow` with a saved frame and switches the activation policy to regular, closing switches back to accessory; launch at login with `SMAppService.mainApp`. | a Dock app with a status item (FOC-R52 says no Dock icon) | design | NAT-01, NAT-14 | FOC-R52, FOC-R53, FOC-R54 |
| AD-38 | CLI grammar, output and exit code classes of I2, with swift-argument-parser. | a hand-written parser (REUSE-02) | contract | NAT-15, REUSE-02 | FOC-R58 to FOC-R62, FOC-R83 |
| AD-39 | A backend switch is refused while an unsaved change waits (one line says why); Barry saves or discards it first. | carry the change to the new backend (mixes backends, D34) | design | OWT-A10 | FOC-R31, FOC-R86 |
| AD-40 | A new quadrant's key is `#` plus its label in lower case, spaces as hyphens, letters, digits and hyphens only, with `-2`, `-3` added when taken; a rename never changes it. | ask for the key (more to type) | design | DDD-04, STD-03 | FOC-R07 |
| AD-41 | The seams and doubles of 6.10; the Stint stand-in produces every outcome of FOC-R97 and a paused timer. | test against the real Stint (not deterministic) | design | NFR-09 | FOC-R80, FOC-R97 |
| AD-42 | Quality tools: `swift test` with code coverage and llvm-cov; Muter for mutation (from its own Homebrew tap, not in Homebrew core; checked in the spike); SwiftLint for static analysis and the complexity limit of 10. Dev tools only, listed in REUSE.md, never shipped. | no mutation score (only if the spike fails, recorded per NFR-13) | nfr | NFR-09, NAT-14, REUSE-07 | FOC-R80 |
| AD-43 | Performance measured as the 95th percentile of 20 runs on the named Mac with the full fixture of section 7. | single runs (noisy) | nfr | NFR-02, NFR-13 | FOC-R67, FOC-R68, FOC-R69, FOC-R70, FOC-R72, FOC-R73 |
| AD-44 | Network: HTTPS only to the hosts of 5.9, ephemeral session, size caps, timeouts and one retry. | a shared session with a disk cache | design | OWT-A04, NAT-08 | FOC-R78, FOC-R81 |
| AD-45 | Distribution: local signing with the stable local certificate, so the Calendar, Photos and Accessibility permissions survive rebuilds; minimum macOS 27.0. | ad hoc signing (permissions reset on every build) | baseline | NAT-17, STD-10, STD-15 | FOC-R79 |

## 9. Known limits

- The Stint gaps of 5.6 hold until Stint contract v2 exists (A2). With v1 a slot has no break run by Stint and a retime sends a new start notification.
- Between the hash check and the replace of a folder backend write, a program that does not use file coordination (an agent editing a file directly) can still slip in a change; the next read merges by id, and only that program's change can be lost. Writers that use the CLI, the KB tools or coordination are safe.
- The KB write path in the app is app, then `focus`, then the KB write command, then kb-gate: three process starts. The 500 ms CLI and 2 s capture targets include it; it is timed in the spike (A4).
- The ready marker shows that Warp started the tab, not that Claude Code reads input; the settle delay covers the rest (A5).
- With the app closed, an armed slot does not start; it shows as missed at the next launch (FOC-R45).
- O1 (App Group with local signing) is not checked yet; until it is, the widget is conditional (D44).
- The day plan and app state are on this Mac only (FOC-R41); Time Machine is their only backup.
- Daily use with the KB backend waits for the migration and for the KB write command of I5 (FOC-R79, O3).

## 10. Coverage

| Id | Covered by |
|---|---|
| FOC-R01 | 3.2 Task, I3 |
| FOC-R02 | AD-05, AD-06, I3, I2 |
| FOC-R03 | 3.3, I3, I2 `focus state` |
| FOC-R04 | 3.2 `added`, I3 |
| FOC-R05 | I1 `boards()`, AD-17, 6.12 |
| FOC-R06 | 6.12 quadrants, 3.1 Unsorted |
| FOC-R07 | AD-40, 6.12 |
| FOC-R08 | 4.3, 6.12 on home, AD-17 |
| FOC-R09 | 4.3, 6.4, AD-21 |
| FOC-R10 | 4.3, 6.3 |
| FOC-R11 | I9 (5.9), AD-32 |
| FOC-R12 | I10, I12 (5.9), AD-33 |
| FOC-R13 | AD-29, I6 |
| FOC-R14 | 4.3, I2 `focus matrix` |
| FOC-R15 | 4.3, 6.4 |
| FOC-R16 | 4.3, AD-11 |
| FOC-R17 | 4.3, AD-11 |
| FOC-R18 | 6.12 horizon, 6.4 |
| FOC-R19 | I2 grammar, 6.4 |
| FOC-R20 | 4.3 |
| FOC-R21 | 6.4, AD-21 |
| FOC-R22 | I2 `--within` rule |
| FOC-R23 | 3.3, 4.6, AD-13 |
| FOC-R24 | 4.6, AD-12 |
| FOC-R25 | 3.3, 4.6, AD-12, AD-06 |
| FOC-R26 | 3.2, I2 `focus edit`, `focus move` |
| FOC-R27 | 4.7, I7, AD-30 |
| FOC-R28 | I7 text, 4.7 |
| FOC-R29 | 4.8, AD-10 |
| FOC-R30 | 4.14, AD-11 |
| FOC-R31 | 4.11, AD-39, AD-17 |
| FOC-R32 | I3 version 0, AD-04, AD-07 |
| FOC-R33 | FolderStore, AD-08, AD-12 |
| FOC-R34 | AD-07, I5, 4.2 |
| FOC-R35 | 4.1, I2 `focus backend` |
| FOC-R36 | I1 contract suite, AD-03 |
| FOC-R37 | 4.1, AD-34 |
| FOC-R38 | I11, AD-34 |
| FOC-R39 | AD-34, 4.11 |
| FOC-R40 | 3.5, 4.4, AD-22 |
| FOC-R41 | 3.5, I4 `day.json`, AD-22 |
| FOC-R42 | 4.4, 6.12 snap |
| FOC-R43 | 3.5, 4.4 |
| FOC-R44 | 3.4, 4.5 |
| FOC-R45 | 3.4, 4.15, AD-23, AD-28 |
| FOC-R46 | AD-23, I6 |
| FOC-R47 | 3.4, AD-24, AD-27 |
| FOC-R48 | 3.4 move and resize, AD-25 |
| FOC-R49 | AD-24, AD-26 |
| FOC-R50 | I6 (Stint's), 6.7 time text |
| FOC-R51 | I6, AD-25 |
| FOC-R52 | 4.12, AD-37 |
| FOC-R53 | 4.12, AD-37 |
| FOC-R54 | AD-37 |
| FOC-R55 | 4.10, AD-35, I8, O1 |
| FOC-R56 | 4.2, AD-31 |
| FOC-R57 | AD-01, AD-16, 6.11 |
| FOC-R58 | I2 |
| FOC-R59 | I2, AD-28 |
| FOC-R60 | I2 `--json` |
| FOC-R61 | I2 `focus day`, AD-34 |
| FOC-R62 | I2 `--within` |
| FOC-R63 | 6.12, 4.11 |
| FOC-R64 | 6.12 theme |
| FOC-R65 | 6.6 |
| FOC-R66 | 6.6, I13 |
| FOC-R67 | section 7 |
| FOC-R68 | section 7 |
| FOC-R69 | section 7, AD-43 |
| FOC-R70 | section 7, AD-10 |
| FOC-R71 | 6.4, section 7 |
| FOC-R72 | section 7 |
| FOC-R73 | section 7 |
| FOC-R74 | 6.7, section 7, A3 |
| FOC-R75 | 6.1, AD-08, AD-09 |
| FOC-R76 | section 7 |
| FOC-R77 | AD-20, section 7 |
| FOC-R78 | 5.9, AD-44 |
| FOC-R79 | 6.5, AD-02, AD-45, ADR-001 |
| FOC-R80 | 6.10, AD-41, AD-42 |
| FOC-R81 | 5.9, I7 clipboard, AD-44 |
| FOC-R82 | section 7, 6.9 |
| FOC-R83 | I2 |
| FOC-R84 | section 7 |
| FOC-R85 | 3.4, AD-26 |
| FOC-R86 | 4.2, 6.9, AD-39 |
| FOC-R87 | I3 reading, AD-20 |
| FOC-R88 | AD-14 |
| FOC-R89 | AD-15 |
| FOC-R90 | 4.1, 4.4, 5.9 |
| FOC-R91 | 4.5, I2 `focus stop` |
| FOC-R92 | I13, AD-18 |
| FOC-R93 | I4, AD-16 |
| FOC-R94 | AD-19, 6.8 |
| FOC-R95 | 6.9 |
| FOC-R96 | 3.5, I2 `focus unplan` |
| FOC-R97 | I6, AD-24 to AD-27, A2 |
| FOC-R98 | AD-17, 3.5, I2 `focus boards` |
| FLOW.01 | 4.1 |
| FLOW.02 | 4.2 |
| FLOW.03 | 4.3 |
| FLOW.04 | 4.4 |
| FLOW.05 | 4.5 |
| FLOW.06 | 4.6 |
| FLOW.07 | 4.7 |
| FLOW.08 | 4.8 |
| FLOW.09 | 4.9 |
| FLOW.10 | 4.10 |
| FLOW.11 | 4.11 |
| FLOW.12 | 4.12 |

## 11. Inputs settled ("For step 2" of the validation rounds)

| Item | Round | Settled in |
|---|---|---|
| Ids: lock and race | r2 K7 | AD-05, AD-06 |
| KB write path and operations | r1 K3, r2 K8 | AD-07, I5 |
| Coordination shared with the KB tools and nightly-pass | r2 K9 | AD-09, 6.1, O3 |
| Shared app state: place, format, owner, first creation, App Group for CLI and widget, backup, who wins | r1 K2, r2 K11, K4 | AD-16, I4, O1 |
| Event log: place, size, rotation, read command | r2 K12; parallel K20 | AD-18, I13, `focus log` |
| Paste: limit, wait, marker, characters, clipboard kept off other devices and cleared | r2 K10, K17; parallel K8 | AD-30, I7 |
| Field types, maximum lengths, write-rate limit | r2 K18 | AD-19 |
| Line grammar, completion time with offset, done file, conflict copies, when the iCloud backend moves done tasks, a past day's done task | r2 K19, K23, K33; parallel K29 | I3, AD-12, AD-13, AD-14, section 3.5 |
| NAT-16 route: version 0 or an ADR | r2 K37; parallel K12 | AD-04 (version 0, no ADR) |
| Static analysis tool and complexity limit | r2 K38 | AD-42 |
| Performance: percentile, runs, warm or cold, fixtures, KB write share, cache | r2 K2, K26 | section 7, AD-43, 6.11 |
| Time logic: DST, time zone, midnight, touching items; timer corners | r2 K33, K24 | AD-22, 6.4, section 3.4 |
| CLI: `--within`, stderr and JSON for notices, `NO_COLOR`, id prefixes, source option | r2 K20, K25; parallel K20 | I2 |
| Quadrant keys; photo pick; download limit; starting programs; retry at a backend switch | r2 K21, K22, K28, K29, K34 | AD-40, AD-33, AD-15, AD-02 with AD-07 and AD-30, AD-39 |
| Idle numbers and machine | r1 K15 | section 7, A3 |
| Timeouts and retries per outside call | r1 K19 | 5.9, AD-44 |
| Seams with test doubles, manual checks | r1 K38 | 6.10, AD-41 |
| Stint contract: requests, status fields, refusal shown unchanged | r3 | I6, A2 |
| Stint answer time limit, stale status | r3 | AD-24 |
| How fast an ended timer is noticed | r3 | AD-24 |
| Where the board choice is stored, per backend | r3 | AD-17 |
| Stint stand-in outcomes, paused timer | r3 | AD-41, 6.10 |
| Swift mutation tool check (D33) and App Group check (D36, O1) | step 1 | A4, O1 |
| Rounds 4 and 5 | r4, r5 | no step 2 items |

## 12. Second opinion (inputs/second-opinion-step1-deepseek.md)

| Item | Point | Settled in |
|---|---|---|
| 1 | Stint contract and Quadrant's timer state machine | I6, section 3.4, AD-23 to AD-29, A2 |
| 2 | Process model with sandbox and CLI | 6.5, AD-02, ADR-001, A1 |
| 3 | Coordination: core and KB tools coordinated, other writers as eventual outside changes | 6.1, AD-09, section 9 |
| 4 | KB format before the migration | AD-04 (version 0 is read); daily use waits for the migration (FOC-R79, O3) |
| 5 | iCloud Drive backend as a second large backend | phased after the KB backend (D44, 2.1) |
| 6 | Calendar and photo permissions per program | 5.9, AD-34: the app asks; the CLI only when granted; the widget never |
| 7 | Time model: wall-clock vs absolute, DST, sleep, late start | 6.4, AD-22, AD-23 |
| 8 | Shared store and single-writer rule | I4, AD-16 |
| 9 | Capacity and performance targets | D44: 500 per board for FOC-R69 and FOC-R72; section 7 |
| 10 | Widget and O1 | D44: conditional on O1; phase 4 of 2.1 |
