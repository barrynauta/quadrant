# User guide

There are two roles. The **user** types `focus` commands. An **agent** (a script or AI assistant) runs the same commands for the user, usually with `--json` and `--source <name>`. Both can do every task below. There is no login and there are no permissions inside the tool.

Texts in quotes or code blocks are what `focus` prints. `{…}` marks a value. Error and notice lines start with `focus: ` and go to stderr.

## Before you start

- Put options **after** the command: `focus boards --no-color`, not `focus --no-color boards`.
- Task ids have 10 characters. You may type a unique start of at least 4.
- A board can be named by id or by title (case does not matter).
- Dates are `YYYY-MM-DD`, `today` or `tomorrow`. Times are `HH:MM`. Durations are `45`, `25m`, `1h` or `1h30m`.

## Tasks for both roles

### 1. Choose the backend (US-25, US-35)

1. Run `focus backend set kb /Users/me/kb --write-command /Users/me/bin/kb-write`.
2. You see `The backend is now kb /Users/me/kb.`
3. Run `focus backend` to check. It prints `kb /Users/me/kb`. With nothing set it prints `No backend is set. Set one with: focus backend set kb <folder>`.

The KB folder must hold `boards.json`. The write command must be a file you own that others cannot change. Changing backend takes the old backend's tasks off the day plan and stops their timer. `focus backend set folder <folder>` also exists (see Known limits).

### 2. See your boards and choose which are shown (US-27, US-34, US-41)

1. `focus boards` lists them. A hidden board shows `hidden`. A problem shows as `unreadable` or `has unreadable lines` (the other words are for iCloud and capacity).
2. `focus boards hide Garden` prints `Garden is hidden. Its file is untouched.` Its tasks leave the day plan and you see `1 entry left the day plan: their board is hidden.`
3. `focus boards show Garden` prints `Garden is shown.` Entries do not come back.
4. Doing either again prints `{board} is already {state}; nothing changed.`

### 3. Look at tasks (US-05, US-27, US-28, US-52, US-53)

- `focus matrix [<board>]`: one board by quadrant, then `Unsorted`. An empty quadrant shows `(no tasks)`. Without a board you get the first shown board.
- `focus home`: the Urgent and Important tasks of every shown board (the home quadrants).
- `focus list`: every board, hidden ones too. Filters: `--board`, `--quadrant` (`none` for unsorted), `--state`, `--due-before`, `--within`, `--limit`. A cut list ends with `{count} more not shown`.
- `focus show <id>`: every field. Empty fields show `none`.

A task line reads:

```
7f3k9x2m4q  [ ]  Pay the invoice  Errands  Important  due 2026-12-20  overdue 2d  45m
```

`[ ]` is open, `[~]` in progress, `[x]` done. `--within week` (or `month`, `3months`, `10d`, `all`) hides later tasks and adds `1 later task hidden` or `{count} later tasks hidden`. Overdue and undated tasks always show.

### 4. Add a task (US-16, US-38, US-39)

1. `focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45`
2. Optional: `--note`, `--link` (http or https), `--subtask`, each repeatable; `--description -` reads from a pipe or file; `--id` sets the id, which makes a retry safe.
3. You see `Added {id} to {board}: {title}`. A retry with the same id prints `{id} already exists on {board}; nothing was added.`

Without `--board` the task goes to the first shown board. Put `--` before a title that starts with a hyphen. If the KB changes your text you see `The KB gate changed the text of {id} before it was saved. See focus show {id}.`

### 5. Change a task (US-16, US-40, US-43, US-45)

1. `focus edit <id> --title "New title"`. Other options: `--description -`, `--due`, `--clear-due`, `--duration`, `--clear-duration`, `--add-note`, `--clear-notes`, `--add-link`, `--clear-links`, `--add-subtask`, `--tick-subtask N`, `--untick-subtask N`, `--clear-subtasks`. Subtask numbers are those of `focus show`.
2. You see `Changed {id}: {title}`, or `{id} already holds this change; nothing was written.`
3. To avoid overwriting someone else's change, add `--expect <hash>` (the hash from `focus show`). If the task changed: `{id} was changed by {writer} since you read it; nothing was written. Its hash is now {hash}.` Read it again and retry. `--expect` also works on `move`, `state`, `done`, `restore` and `due`.

### 6. Move, set state or due date (US-40, US-41)

| Command | You see |
|---|---|
| `focus move <id> --quadrant urgent` | `Moved {id} to Urgent.` |
| `focus move <id> --quadrant none` | `Moved {id} to unsorted.` |
| `focus move <id> --board Garden` | `Moved {id} to Garden.` |
| `focus state <id> in-progress` | `{id} is now in_progress.` |
| `focus due <id> 2027-01-05` | `{id} is now due 2027-01-05.` |
| `focus due <id> --clear-due` | `{id} has no due date now.` |

There is no delete command.

### 7. Complete and restore (US-32, US-42)

1. `focus done <id>` prints `Done: {id} {title}`. A running timer of that task stops and an armed slot is disarmed.
2. Again: `{id} was already done at {time}; nothing changed.`
3. `focus completed` lists tasks done in the last 24 hours (setting). Empty: `No task was completed in the last 24 hours.`
4. `focus restore <id>` prints `Restored {id} to {board}: {title}`. `focus state <id> open` does the same.
5. After the window: `{id} was completed more than 24 hours ago, so it can no longer be restored.` If the board is gone: `{id} cannot be restored: its board {board} no longer exists.`

**Known problem (X1):** after you restore a task that was on today's plan, the day entry stays marked done. `focus plan` says `Planned …` but `focus start` still says it is not on the plan. Run `focus unplan <id>` first, then `focus plan <id>`.

### 8. Plan your day (US-46, US-50, US-54)

1. `focus plan <id> [--at 10:00] [--date D] [--length 45]` prints `Planned {id} on {date} from {start} to {end}.` Without `--at` it takes the next free quarter hour. Planning again moves the entry.
2. `focus day [--date D]` shows calendar events, tasks and quick items by time:

```
Tuesday 2026-12-22
09:00-09:30  task   8a3k9x2m4q  [ ]  Plant bulbs  Garden
09:30-10:00  event  Dentist
10:00-10:45  task   7f3k9x2m4q  [~]  Pay the rent invoice  Errands
```

An empty day shows `Nothing planned.` Words after a task: `armed`, `starting`, `running`, `waiting`, `missed`, `ended`, and `overlaps`. Without calendar access you see `Calendar events are not shown: calendar access is not granted to focus`.

3. `focus unplan <id> [--date D]` prints `Took {id} off {date}.` The task stays on its board. If it was not planned: `{id} is not on the day plan of {date}; nothing changed.`

### 9. Run the timer (US-29, US-30, US-31, US-32, US-51, US-54)

The task must be on today's plan. Otherwise: `{id} is not on today's day plan. Plan it first: focus plan {id}`.

1. `focus start <id>` while the slot runs prints `Started focus on {id} until {focusEnd}, break until {end}.` (short slots: `Started focus on {id} until {end}.`; late start: `Started the break of {id} until {end}; its focus time is over.`).
2. Before the slot you see `Armed {id} for {start} to {end}. Quadrant asks Stint at {start} while the app runs.` **This build has no app, so an armed slot never starts by itself.** Run `focus start <id>` again when the slot begins.
3. If another timer runs: `Another timer runs, so {id} waits. It starts when that timer ends, if its slot still runs.` and `Stint refused: a timer is already running`. Without the app, nothing starts it later. Run `focus start` again.
4. A slot that is over: `The slot of {id} today is over. Plan it again: focus plan {id}`
5. `focus stop` asks Stint to stop whatever runs: `Asked Stint to stop the timer.` Nothing running: `No timer is running; nothing changed.`
6. `focus disarm <id>` prints `Disarmed {id}.` and stops its running timer. Nothing to do: `{id} is not armed; nothing changed.`

### 10. Check status and history (US-47, US-51, US-54)

- `focus status` shows the timer, backend, app state, last 5 events and versions. In this build it shows `App: not running`.
- `focus log [--limit N]` shows the newest events first (20 by default): ids and error classes, never task text. Empty: `The event log is empty.`
- `focus --version` prints `focus 1.0.0`. Use `focus <command> --help` for help. `focus help <command>` only prints the general help (X3).

## Agent tasks (US-52)

1. Add `--json` to get one JSON document on stdout. Errors are one JSON line on stderr.
2. Add `--source nightly` (or set `FOCUS_SOURCE`) so the log shows who wrote.
3. Decide by exit code and `class`, not by message text (see the API guide).
4. Pass `--id` on `add` and `--expect` on changes, so retries are safe.

## Known limits that affect you

- No app and no widget: nothing fires armed or waiting slots. Stories of the macOS app are not available.
- No command adds a quick item, and none changes settings other than the backend and write command.
- The folder backend is selectable but outside this run's tests, and has known data loss paths.
- A duplicate id may not get a new id in your KB (US-38 AC7). `focus` then tells you and lists both.
- Text from your boards is printed as it is, including terminal control codes.
- Error messages mention "Quadrant Settings". There is no settings screen here: edit `settings.json` (see the operator guide).
