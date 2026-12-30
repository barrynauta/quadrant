# Glossary

The terms of `input/decisions/glossary.md`, used in the code, the texts and the documents. This SAT has
no CDM, so the model column names the type in the architecture. The state tables map each stored value
to the word the CLI prints and the label the app shows.

## Terms

| Term | Definition | Model element (no CDM) | API names | Retired synonyms | Status |
|---|---|---|---|---|---|
| Task | One to-do item on a board, with a stable id | Task | JSON task object, `focus show <id>` | item (for a task), todo, card | decided |
| Day item | Anything the day view shows: a scheduled task, a quick item or a calendar event | DayEntry plus calendar events | `focus day` lines with kind `task`, `quick`, `event` | day-view item, day plan item (as a general word) | decided |
| Scheduled task | A day plan entry that points to a task by id | DayEntry, kind task | `entry`, kind `task` | planned task | decided |
| Quick item | A day plan entry that is not a task: title, start, length, one date | DayEntry, kind quick | kind `quick` | quick task | decided |
| Slot | The start and length of a day plan entry, local wall-clock time | Slot | `startMinute`, `lengthMinutes` | block (except "default block" setting) | decided |
| Plan, unplan | Put a task on a day; take it off the day (the task stays on its board) | DayPlan operations | `focus plan`, `focus unplan` | send to my day (app menu text stays), take off the day | decided |
| Arm, disarm | Mark a scheduled task so its timer is requested at its slot; undo that | ArmState transitions | `focus start` (later slot), `focus disarm`, arm words | plan on my day (for arming) | decided |
| Timer | The one focus and break timer, owned and run by Stint | TimerStatus (mirror) | `focus status`, `focus stop` | Pomodoro (for a task timer), focus timer | decided |
| Classic Pomodoro | A timer without a task, started from the home view | request kind | none in the CLI | Pomodoro button timer | decided |
| Focus, break | The two phases of a timer: focus until slot end minus break, then the break | phase | `--until`, `--break-until`, `phase` | work phase, rest | decided |
| Stint | The separate timer app Quadrant asks to start, retime and stop | TimerService (real) | `stint` CLI, status file | the timer app | decided |
| Stint stand-in | The test double of Stint | TimerService (double) | stand-in executable | fake Stint, Stint mock | decided |
| KB write stand-in | The test double of the KB write command | KBWriter (double) | stand-in executable | fake gate (as a name for the whole double) | decided |
| Test backend | Not used as a term: tests run the real backends on temporary folders (6.10) | TaskStore on a temporary folder | none | test backend | decided |
| Complete, done | Set a task to state done; it moves to the board's done file | state done | `focus done`, state `done`, `completedAt` | archive, archived, tick off (for a task) | decided |
| Done file | The file next to a board that holds its completed tasks | part of Board | `doneFile` | archive file | decided |
| Done view | The list of tasks completed within the restore window | view | `focus completed` | archive view, completed list | decided |
| Restore | Bring a done task back to its board as open, within the restore window | operation | `focus restore`, `focus state <id> open` | undo complete, unarchive | decided |
| Board | One board file of the backend; the board is the file | Board | `board` (board id), `focus boards`, `focus boards add` | list, project | decided |
| Delete a board | Take a board without open tasks off the list; its files move to `_archive`, nothing is erased (CR-N1) | BoardAdmin | `focus boards delete`, I5 `deleteBoard` | remove a board, hide (that keeps the board) | decided |
| Shown board, hidden board | A board the app shows, or one in the hidden set of the active backend (FD6) | derived from settings | `hidden` field and marker, `focus boards show`, `focus boards hide` | unticked board (app UI word only), ticked board (app UI word only) | decided |
| Quadrant | A configured bucket with a label and a stored key | Quadrant | `quadrant` (the key with `#`), `label` | bucket, column | decided |
| Quadrant key | The stored tag of a quadrant on a task line, for example `#urgent` | value on Task | `quadrant` in JSON | tag (for this purpose) | decided |
| Unsorted | The strip for a task whose key is missing or not configured | derived | `quadrant` null, `label.unsorted` | no quadrant, inbox | decided |
| Home view | The urgent and important tasks of every shown board | view | `focus home` | dashboard, matrix (for home) | decided |
| Waiting on me | What waits on the user, on a card on Home; read from a file another program writes; Quadrant keeps only what was ticked off (CR-18) | WaitingList, WaitingDone | setting `waitingFile`; none in the CLI | follow-up (that is what the user waits for from someone else) | decided |
| Matrix | The quadrants of one board | view | `focus matrix` | board view, home (for matrix) | decided |
| Item view | The screen that shows and edits one task | view | `focus show` (read) | task view, detail view | decided |
| Horizon | The rolling window (7, 30, 90 days or all) that hides tasks due later on the board views | Horizon (settings) | `--within`, `hiddenCount` | time horizon (allowed in prose), future filter | decided |
| Quick switch | The session-only widening of the horizon in matrix and home | view state | none | temporary horizon | decided |
| Hidden count | How many later tasks the horizon hides | derived | `hiddenCount`, `list.hiddenLine.*` | hidden tasks line | decided |
| Backend | The one storage the tasks live in: KB backend or folder backend | TaskStore | `focus backend`, `backend` | storage, storage backend (allowed in prose) | decided |
| KB backend | Barry's knowledge base boards, written only through the KB write command | KBStore | `kb` | knowledge base boards (as a backend name) | decided |
| Folder backend | Board files in an iCloud Drive folder | FolderStore | `folder` | plain folder, iCloud Drive folder (as a backend name), markdown folder | decided |
| Outside change | A change to a board file made by another program | FileEvents, merge by id | `writer` (null for another program) | outside version (except in a conflict), external edit | decided |
| Conflict | The same task changed on both sides since the last read | merge outcome | exit 3, class `conflict` | clash, collision | decided |
| Source | The label of the program that made a write: `app` or `cli:<name>` | value on event | `--source`, `FOCUS_SOURCE` | origin, author | decided |
| Notice | A message for the user, sticky or passing | Notice | `notices`, `notice.kind` | warning, alert, issue | decided |
| Widget snapshot | The file the app and the CLI write for the widget | `widget.json` | `widget.json` | widget cache | decided |
| User | The one person using Quadrant; written "Barry" in the macOS criteria and "I" in the CLI criteria | actor | none | Quadrant user, Barry, I (all mean the user) | decided |
| Agent | A program that uses the CLI on the user's behalf (Claude Code, a nightly script) | actor | `--source` | script, another program (when it uses the CLI) | decided |

## States

### Task state

| State | Stored and JSON | CLI plain | App label | Notes |
|---|---|---|---|---|
| open | `open`, line `[ ]` | `[ ]` | Open | |
| in progress | `in_progress`, line `[~]` | `[~]` | In progress | counts as open for sorting and the horizon (D37); CLI input accepts `in-progress` and `in_progress` |
| done | `done`, line `[x]`, in the done file | `[x]` | Done | never deleted; restore within the window |

Overdue and hidden by the horizon are derived markers, not states.

### Arm state of a scheduled task

| State | Stored | CLI word | App label |
|---|---|---|---|
| unarmed | `unarmed` | nothing | Not armed |
| armed | `armed` | armed | Armed |
| requested | `requested` | starting | Starting |
| waiting | `waiting` | waiting | Waiting |
| running | `running` | running | Running |
| missed | `missed` | missed | Missed |
| ended | `ended` | ended | Ended |

Transitions: ARCHITECTURE 3.4 (and FD3 for a resize past the focus end). A running Stint status counts as ended only when more than 5 s past `ends` (FD4).

### Board visibility

| State | Stored | CLI | App |
|---|---|---|---|
| shown | not in the hidden set | no marker, `"hidden": false` | ticked |
| hidden | in the hidden set of the active backend | `hidden`, `"hidden": true` | unticked |

### Board health

`ok`, `warningUnreadableLines`, `unreadable`, `downloading`, `notAvailableOffline`, `overCapacity` (ARCHITECTURE 3.2); the CLI prints the health word when it is not ok.
