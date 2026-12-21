# Focus app v2: requirements (step 1)

Status: draft. Approver: business owner (Barry). "People write" means human-dictated: the business owner decides what each requirement says; AI may help to write it down, word it and check it. Nothing here is invented by AI. Where the sources leave a point open, it is a question in [QUESTIONS.md](QUESTIONS.md), not a requirement. The business owner's answers to the questions of the first check and of validation round 1 (21 Dec 2026) are carried into the rows below; a row names them as "answer Q1" or "K8" (a plain correction of the round).

Sources: the dictation notes in `dictation/` (19 and 20 Dec 2026) and DECISIONS.md rows D1 to D39 (the business owner's own decisions). Where they disagree, the most recent wins, and a decision row wins over the note it changes. Story numbers (US-01 to US-28) are the business owner's numbers from the 19 Dec draft, its addenda and D39; step 3 writes the stories and traces back to these requirements. Baseline applied: STD-01 to STD-15 (STANDARDS.md); rules: RULES.md.

## 1. Purpose

Barry wants one local Mac app that shows what matters across his to-do boards, lets him plan his day around his calendar and focus on one task with a tomato timer, and shares the same tasks with Claude Code, a terminal front end and his other tools. It replaces the current Focus Board in daily use. It is also an experiment: can SAIL build a local macOS app from specifications only (business owner, decision D27).

## 2. Scope

| In scope | Out of scope |
|---|---|
| Home view: urgent and important tasks from all boards, weather, photo of the day, classic Pomodoro (US-01 to US-03) | End-of-day review (D12) |
| Matrix view per board: quadrants, sorting, inline date, drag between quadrants, time horizon (US-04 to US-07, US-28) | App Intents for Shortcuts, Siri and Spotlight: later, not in v2 (D36) |
| Completing tasks, Done view and restore (US-08) | Full keyboard navigation of the app; mouse first, basic system shortcuts stay (D8) |
| Item view and "Send to Claude Code" (US-09, US-10) | The work calendar (D32) |
| Picking up outside changes, merging by task id (US-11, D16, D19) | The iOS widget: reads the tasks through Claude on Barry's phone, built outside the SAIL factory (D30); see section 7 |
| Day view: calendar events, scheduled tasks, quick items, move, resize, overlaps (US-12 to US-16) | Migrating the KB to-do boards and their tools to the new line format: a separate to-do (D4, D24) |
| Focus timer on day-view tasks, tomato character, notifications (US-17, US-18, D36) | CloudKit, WeatherKit, notarisation, Developer ID, App Store (D29) |
| Settings and themes (US-19, US-20) | Copying the look of the current Focus Board (D14) |
| Menu bar app, detachable window, launch at login (US-21, US-22, D36) | |
| macOS widget (US-23) | |
| Pluggable storage: KB boards backend and iCloud Drive markdown folder backend (US-25, D13, D34, D35) | |
| Global quick capture (US-26) | |
| Command line front end on the same core (US-27) | |

Phasing (D22, D30): CLI first, then the Mac app (menu bar and detachable window), then the macOS widget; the iOS widget through Claude, outside the factory.

## 3. Actors

| Actor | Who | Note |
|---|---|---|
| Barry | The one user: business owner, architect, product owner and designer | Uses the app, the CLI and the quick capture |
| Focus app | The macOS menu bar app with its detachable window | Front end on the shared core |
| Focus CLI | The terminal front end (`focus`) on the same core and data | Built first (D22); the path Claude Code and scripts use |
| macOS widget | The desktop and Notification Centre widget | Read only, opens the app at a task |
| Claude Code | Barry's coding agent, started in a Warp tab | Receives a task, completes it through the CLI after Barry confirms |
| Warp | The terminal app | Opens the tab and starts Claude Code (D9) |
| KB write tools | Barry's own tools that write the KB boards through kb-gate | Writes and completes tasks in the KB backend (D35) |
| nightly-pass | Barry's nightly script that writes to-do lines to the KB boards | An outside writer the app must pick up |
| iCloud Drive | The sync service for the markdown folder backend | Changes files from other devices; can make conflict copies |
| macOS Calendar | Calendar events through EventKit, with the calendar account added on the Mac (D21) | Source of day-view events |
| Apple Photos | Barry's photo library through PhotoKit (D26) | Default photo of the day |
| Open-Meteo | Free weather service, no key, no account (D25) | Receives a rounded location only (D36) |
| Wikimedia | Picture of the day, optional source (D26) | Used only when configured |

## 4. Requirements

One row per requirement. A requirement says what, never how. Source names the dictation date or the decision row and the story numbers it serves.

### 4.1 Tasks, boards and quadrants

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R01 | A task has a title, a description, an optional due date, an optional duration, a quadrant, and notes, links and subtasks kept inside the task itself. The task carries its quadrant. | business owner, decision D2, D3; dictated 19 Dec 2026 (US-09, US-16) | The tasks as Barry already has them. |
| FOC-R02 | Every task has a hidden stable id: random and unique. The first program that reads a task without an id gives it one; Barry's own tools (the app, the CLI, the KB's own write tools) give one when they add a task. The CLI shows the id of every task. When two tasks carry the same id, the later one gets a new id and a notice is shown. | business owner, decision D17 (US-10, US-25, US-27); answer V1 | The Claude Code handoff, the CLI and the merge need to find the same task. |
| FOC-R03 | A task is open, in progress or done. Barry sets the state in the item view and with the CLI; the matrix and home views show a marker on an in-progress task. For sorting, the home view and the time horizon, in progress counts as open. | business owner, decision D37 (changes D17) (US-08, US-27); answer Q4 | Matches the KB states `[ ]`, `[~]`, `[x]`. |
| FOC-R04 | The app shows when a task was added. It does not record who added it: it is always Barry, through the app, the quick capture, the CLI or the iOS widget. | business owner, decision D37 (US-09); answer Q5 | Barry sees which tool or agent put a task on his board. |
| FOC-R05 | Boards come from the storage backend; there is no fixed list. Boards, quadrants and tags are not hard-coded (a tag is the stored key of a quadrant, for example `#urgent`). In the markdown folder backend a board is one file. | business owner, decision D15, D18; dictated 19 Dec 2026 (US-25 AC4) | Other users have other boards; Barry's KB boards are example data only. |
| FOC-R06 | The default quadrants are urgent, important, follow-up and low, plus an "unsorted" strip for tasks without a quadrant. The Eisenhower names are an optional preset. | business owner, decision D5 (US-04 AC1) | This is how Barry uses his buckets; "waiting on someone" has no Eisenhower cell. |
| FOC-R07 | Quadrant names can be renamed in settings. A rename changes the label only; the stored key (for example `#urgent`) stays, and the CLI takes the key. From 1 to 6 quadrants can be configured, one set for all boards; the layout adapts. Tasks of a removed quadrant go to "unsorted". | business owner, dictated 19 Dec 2026 (US-04 AC2, AC3); answer V8 | Configuration over code (STD-03). |

### 4.2 Home view

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R08 | The home view shows the urgent and important tasks from every board, with the board name visible. Which quadrants count as "urgent and important" is a setting; by default the first two quadrants. Tasks beyond the time horizon are hidden (FOC-R18). | business owner, dictated 19 Dec 2026 (US-01 AC1); answer Q22 | Barry sees what matters first. |
| FOC-R09 | The home view sorts by date, earliest first, undated tasks last. Overdue tasks are highlighted by a colour accent plus a text or icon marker (for example "overdue" or the number of days late), also read by VoiceOver. A task is overdue when its date is before the current local calendar day of the Mac; the marks refresh at local midnight. | business owner, dictated 19 Dec 2026 (US-01 AC2); answers Q1, Q19; K8, K36 | What is late stands out. |
| FOC-R10 | The empty state of the home view shows the weather, the photo and one line saying there is nothing urgent, and passes the scripted walkthrough (FOC-R84). When the view is empty only because of the time horizon, the line with the count of hidden tasks (FOC-R20) shows instead. | business owner, dictated 19 Dec 2026 (US-01 AC3, US-02); answer Q24; K25 | An empty board should not feel empty. |
| FOC-R11 | The home view shows current weather conditions and today's forecast for the configured location (default Brussels), from Open-Meteo. Only a location rounded to one decimal (about 11 km) is sent. When Open-Meteo cannot be reached, the last known weather shows with its time; with none, the tile is hidden (FOC-R78). | business owner, dictated 19 Dec 2026; decision D25, D36 (US-02 AC1); answers V21, Q11 | Free, no key, no account; little personal data leaves the Mac. |
| FOC-R12 | The home view shows a photo of the day that changes at local midnight. The source is configurable: Barry's own Apple Photos library by default, from one album Barry picks and not the whole library; the Wikimedia picture of the day as an option. When the network is down, the last photo stays; with none, Apple Photos is used (FOC-R78). | business owner, dictated 19 Dec 2026; decision D26 (US-02 AC2, AC3); answers V21, Q11 | So the home view does not feel empty. |
| FOC-R13 | A button on the home view and a menu item start a classic Pomodoro, independent of any task: 25 minutes focus and 5 minutes break by default, durations configurable. It counts as the one running tomato (FOC-R49). | business owner, dictated 19 Dec 2026 (US-03); answer V6 | A focus timer one click away. |

### 4.3 Matrix view

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R14 | The matrix view shows the quadrants of one board, with board selection. | business owner, dictated 19 Dec 2026 and 20 Dec 2026 (US-04, US-27 AC2) | Barry prioritises per board. |
| FOC-R15 | Each quadrant sorts by date ascending, undated tasks last; overdue tasks are highlighted as in FOC-R09 (colour accent plus a text or icon marker). | business owner, dictated 19 Dec 2026 (US-05); answer Q1 | Late tasks stand out. |
| FOC-R16 | Clicking a task's date in a quadrant or in the item view opens a date picker in place; the change is saved to the storage backend and the quadrant re-sorts within 200 ms. A date can also be cleared. A failed save is handled as in FOC-R86. | business owner, dictated 19 Dec 2026 (US-06); K16 | Rescheduling without leaving the view. |
| FOC-R17 | Dragging a task to another quadrant moves it; its quadrant key is updated in the storage backend. The same move is also available from a menu item, so VoiceOver can do it. | business owner, dictated 19 Dec 2026 (US-07); answer V17 | Prioritising by hand. |

### 4.4 Time horizon

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R18 | The board views (matrix and home) hide tasks due beyond a time horizon Barry chooses: all, next week, next month or next 3 months. These are rolling windows from today: 7, 30 and 90 days. A task due on the last day of the window is shown. The default is next month. | business owner, decision D39 (US-28); answer Q21; K28 | The board shows only what is relevant now; a task due in August 2027 is noise today. |
| FOC-R19 | Overdue tasks and tasks without a date are always shown, whatever the horizon. | business owner, decision D39 (US-28) | Nothing urgent or unplanned is hidden. |
| FOC-R20 | Nothing disappears silently: a line shows how many later tasks are hidden, and one click shows them. A quick switch in the matrix and home views widens the horizon without opening settings; it lasts until Barry switches back or the app quits and is never saved to settings. | business owner, decision D39 (US-28); answer V19 | Barry always knows hidden tasks exist and can see them at once. |
| FOC-R21 | A hidden task comes back by itself when its date falls inside the horizon; this is checked at each refresh and at local midnight. | business owner, decision D39 (US-28); K28 | No manual step to bring tasks back. |
| FOC-R22 | The day view and the Done view are not filtered by the horizon. | business owner, decision D39 (US-28, US-08, US-12) | The horizon is about the boards only. |

### 4.5 Completing and restoring

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R23 | One click marks a task done; it disappears from the matrix and is completed in the storage backend. The date and time of completion are recorded. A task is never deleted in v2: it is completed, and can be restored (FOC-R25). | business owner, dictated 19 Dec 2026 (US-08 AC1); answers V10, V5 | Ticking off must be easy. |
| FOC-R24 | A Done view, reached through the menu, lists the tasks completed in the last 24 hours, from the board and from the done file (the KB archive may move them to the done file sooner). Older done tasks stay in the done file and are not shown. There is one done file per board, in both backends. | business owner, dictated 19 Dec 2026; decision D20 (US-08 AC2); answers Q3, V10 | Barry finds what he ticked off, also after it was archived. |
| FOC-R25 | A task can be restored from the Done view, or with the CLI, for exactly 24 hours after completion; restoring moves it back from the done file to its board, as an open task. After 24 hours it is not offered. In the iCloud Drive backend the app itself moves done tasks to the done file. | business owner, dictated 19 Dec 2026; decision D20 (US-08 AC3); answer V10; K11 | A mistaken tick can be undone. |

### 4.6 Item view and Claude Code

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R26 | An item view shows and edits a task's title, description, date, state, board, quadrant, optional duration, notes, links and subtasks; subtasks can be ticked one by one. Moving a task to another board keeps its id. There is no delete in v2. | business owner, dictated 19 Dec 2026; decision D2 (US-09); answers Q4, V5 | All information about a task in one place. |
| FOC-R27 | A "Send to Claude Code" button on a task opens a new Warp tab and starts Claude Code. Once Claude Code runs, the app pastes the task text (title, description, date, board, quadrant, notes, links, subtasks, stable id) without pressing Enter; control characters are removed, the text is marked as data and has a length limit. Barry's Enter is the confirmation. When Warp or Claude Code cannot start, Barry sees an error message, nothing is pasted into a shell, and the task text is on the clipboard so he can paste it himself. How the app starts Warp inside the sandbox is a choice of step 2 (FOC-R79). | business owner, dictated 19 Dec 2026; decision D9 (US-10 AC1); answers V3, Q13, Q23 | Barry reads what is sent; Warp launches, not the app. |
| FOC-R28 | The handed-over text contains the instruction to ask Barry for confirmation when the work is done, and only then to complete the task through the CLI (for example `focus done <id>`), the same path for every backend. Whether Claude Code follows it is outside the app. | business owner, dictated 19 Dec 2026; decision D22 (US-10 AC2); answer V3 | A task is only done when Barry says so. |

### 4.7 Outside changes and storage

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R29 | The app watches the storage backend and shows changes made by other programs (Claude Code, the CLI, Barry's KB tools, nightly-pass, iCloud Drive) without any action from Barry. A periodic poll is the fallback, default every 1 minute, configurable. A manual refresh is always available. | business owner, decision D16 (US-11, US-10 AC3) | The app always shows what the other tools wrote. |
| FOC-R30 | Before writing, the writing program re-reads the board and merges per task. When the same task changed on both sides, the outside change wins and the app shows a notice that names the task and the writer, also read by VoiceOver. An edit Barry is typing at that moment is kept, and he picks which version stays. | business owner, decision D19 (US-25, US-11); answer V11; K13 | No change is lost silently. |
| FOC-R31 | Storage sits behind one interface. One backend is used at a time, chosen in settings; the backends are never mixed and nothing is copied between them. When Barry switches the backend, the views reload from the new backend; scheduled tasks and armed tomatoes of tasks the new backend does not hold are removed from the day; quick items stay. | business owner, dictated 19 Dec 2026; decision D13, D34 (US-25 AC1, AC3); answer Q17 | Anyone can use the app, with or without Barry's KB. |
| FOC-R32 | The KB boards backend uses the board files listed in the KB's `boards.json` and reads the new line format only. | business owner, decision D4, D34 (US-25) | For Barry, the KB boards are the backend; the app's data model is leading. |
| FOC-R33 | The iCloud Drive markdown folder backend keeps one file per board, for users who have no KB. It is a full replacement of the KB backend, not a copy or a backup of it. | business owner, decision D18, D29, D34 (US-25 AC2) | Plain files anyone can use, synced without CloudKit. |
| FOC-R34 | In the KB backend, the app writes to the KB boards only through the CLI or the KB's own write tools, which pass kb-gate; the app never writes a KB board file itself. When kb-gate changes a write, the app shows the stored text with a notice; a write that kb-gate quarantines counts as a failed write (FOC-R86). | business owner, decision D35 (US-25); K3 | Every KB inlet passes the gate. |
| FOC-R35 | On first run the app asks Barry to pick the KB folder: it suggests the KB folder in the folder picker (it looks for `boards.json`) and Barry confirms the KB boards as the backend. When no KB is found or picked, the app proposes the iCloud Drive folder as the backend. Barry can always choose the iCloud Drive folder instead. The app cannot search the disk by itself (NAT-10). | business owner, decision D35 (US-25); answers Q2, V18, Q23 | A new user gets a working backend without setup knowledge. |
| FOC-R36 | Every storage backend passes one shared contract test suite. | business owner, decision D13, D34; STD-05 (US-25) | Both backends behave the same. |
| FOC-R86 | A write that fails (the folder is unreadable, the disk is full, or the CLI or the KB's own write tools return an error) is not shown as saved. The app keeps the change, shows an error with a retry, and nothing is half written. | business owner, answer Q14 (OWT-A10, NAT-06) | Data integrity needs a defined outcome for every failed write. |
| FOC-R87 | A board file that cannot be read, or holds lines the app does not understand: unknown lines are kept untouched; a task line that cannot be read is shown as a warning on its board; an unreadable file is shown as a board with an error, and the app does not write to it. | business owner, answer Q15 (NAT-16, OWT-A10) | Fail closed; never drop what is not understood. |
| FOC-R88 | When iCloud Drive makes a conflict copy of a board file, the app shows a notice that names the board and the copy. It does not merge the copy by itself; Barry opens it and decides. | business owner, answer Q16 (NAT-07) | A conflict the merge cannot settle is shown, not guessed. |
| FOC-R89 | The iCloud Drive backend detects a board file that is not yet downloaded, asks for it, shows "downloading", and never treats it as empty or writes over it. | validation round 1 K20 | A file that is not there yet must not be taken for an empty board. |

### 4.8 Day view

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R37 | Showing calendar events in the day view is a setting, on or off, default on at first run with the personal calendar: at first run the app lists the calendars and pre-selects the one Barry confirms. When off, the day view shows only scheduled tasks and quick items. | business owner, dictated 20 Dec 2026; decision D32 (US-12 AC1); K37 | Barry chooses whether meetings appear next to his tasks. |
| FOC-R38 | When on, events come from the calendars Barry selects (one or more), read through macOS Calendar with the calendar account added on the Mac; no sign-in in the app and no API keys. Each event shows the name of its calendar. | business owner, dictated 20 Dec 2026; decision D21, D32 (US-12 AC2); K8 | Simple, no keys to manage. |
| FOC-R39 | A change to the calendar setting takes effect on the next refresh without a restart; tasks already placed on the day stay. | business owner, dictated 20 Dec 2026; decision D32 (US-12 AC3) | No restart, no lost planning. |
| FOC-R40 | Barry puts a task on his day by dragging it from the matrix onto a time slot, or with "Send to my day" in the matrix or item view. A task with a duration gets that length; without one it gets a default block of 30 minutes, configurable. The day view shows today by default, with back and forward to other days. A slot is wall-clock time. A task completed on the day stays there, marked done. | business owner, dictated 19 Dec 2026 (US-13, US-16); answer V7; K8 | Planning the day from the boards. |
| FOC-R41 | Barry can add quick items that are not tasks (for example work meetings) with a title, a start time and a duration. A quick item belongs to one date and is removed when that day is over. It is kept only in the day view, on the Mac, never in the storage backend, and has no tomato. | business owner, dictated 19 Dec 2026; decision D29 (US-14); answers Q6, Q7 | The work calendar is not on the Mac; meetings still block time. |
| FOC-R42 | Items on the day view can be moved to another time by dragging, and resized by dragging their edge. A drag snaps to 15 minutes; the minimum length is 15 minutes. Every move and resize is also available from a menu item, so VoiceOver can do it. | business owner, dictated 19 Dec 2026 (US-15); answers V7, V17 | The day changes. |
| FOC-R43 | Overlapping day-view items are allowed and get a visual warning only (a colour accent plus a text or icon marker): no blocking, no prompt, no automatic rescheduling. | business owner, decision D6 (US-15); answer Q1 | Overlaps are part of reality. |
| FOC-R90 | When Barry refuses calendar access, or the calendar is not available, the day view shows no events and one line that says calendar access is off and where to turn it on. When Barry refuses photo access, the photo comes from Wikimedia if chosen, else there is no photo; the empty state still looks good. | business owner, answer Q12 | A refusal is a normal case and has a defined outcome. |

### 4.9 Focus timer

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R44 | Each task on the day view (not calendar events and not quick items) shows a small tomato icon; one click arms it. | business owner, dictated 19 Dec 2026 (US-17 AC1); answer Q7 | Focus starts without a separate step. |
| FOC-R45 | When an armed task's slot begins, its tomato starts by itself. When the Mac was asleep or the app closed at that moment: if the slot is still running, the tomato starts at once on wake or launch, with its end times taken from the slot (focus ends 5 minutes before the slot end); if the slot is over, it does not start and the missed armed slot is shown to Barry. | business owner, dictated 19 Dec 2026 (US-17 AC2); answers Q9, V2 | Focus starts on time. |
| FOC-R46 | For a task of 20 minutes or more, focus lasts the slot length minus 5 minutes, then a 5-minute break ends the slot (1 hour: 55 plus 5; 20 minutes: 15 plus 5). A shorter task gets no break: the whole slot is focus (15 minutes: 15 plus 0). The 20-minute threshold is configurable. | business owner, dictated 19 Dec 2026; decision D10 (US-17 AC3) | Short tasks need no break. |
| FOC-R47 | When two overlapping tasks both have an armed tomato, the one that started first keeps running; the second waits and starts when the first ends, if its slot is still running. When both start at the same moment, the one armed first wins. The same holds when a classic Pomodoro is running: it keeps running, and the armed tomato waits. | business owner, decision D7 (US-17); answers Q8; K36 | One focus at a time. |
| FOC-R48 | An armed tomato follows its task when the task is moved or resized: it is re-armed for the new slot, and a running tomato's end time moves with the slot. | business owner, decision D23 (US-17) | Replanning does not break the timer. |
| FOC-R49 | There is one running tomato, wherever it was started (the app, the CLI or the classic Pomodoro); the timer state is shared between the app and the CLI. A tomato started from the CLI while the app is closed starts when the app next runs. | business owner, dictated 20 Dec 2026 (US-27 AC5); answers V6, V2 | The same focus in every front end. |
| FOC-R50 | The timer is a tomato character that looks more tired in three steps as the focus time runs down, and rests during the break. Each state has a spoken label for VoiceOver. | business owner, dictated 19 Dec 2026 (US-18); answer V20 | It is on screen for a long time; it should be cute. |
| FOC-R51 | The app sends notifications for the start, the break and the end of a tomato; sound is off by default. When notifications are refused, the app shows that. | business owner, decision D36 (US-17); K31 | Barry knows where he is without watching the screen. |
| FOC-R85 | When the task of an armed or running tomato is completed or taken off the day, an armed tomato is disarmed, and a running tomato stops without the end notification. | business owner, answer Q10 | A timer must not run for a task that is gone. |
| FOC-R91 | Barry can stop a running tomato and disarm an armed one, in the app and in the CLI. There is no pause in v2. The menu bar icon shows a running tomato and its time left. A CLI status command shows the running tomato. | business owner, answer V6 | Pause has no meaning when the end is tied to the slot. |

### 4.10 App form, widget and quick capture

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R52 | A menu bar icon opens the app as a popover. When the menu bar is the only mode, the app has no Dock icon. | business owner, dictated 19 Dec 2026 (US-21) | Always one click away. |
| FOC-R53 | A detach action turns the popover into a normal resizable window; while detached, the app is in the Dock and in Cmd-Tab. Closing the window returns the app to menu-bar-only mode; the choice and the window position are remembered. | business owner, dictated 19 Dec 2026 (US-22) | A larger view when Barry plans. |
| FOC-R54 | Launch at login is offered and off by default. | business owner, decision D36 (US-19, US-21) | Barry's choice, not the app's. |
| FOC-R55 | A macOS widget shows, in the small size, the current focus task and the tomato state; in the medium size, the next day-view items; in the large size, the urgent and important tasks, the same list as the home view (the time horizon applies). Time left shows as a system timer text. When there is no data, the widget says so. Tapping an item opens the app at that item; the link carries only the task id, writes nothing, and an unknown id opens the home view. | business owner, dictated 19 Dec 2026 (US-23); answers V9, Q22; K10 | Glance without opening the app. |
| FOC-R56 | A configurable global hotkey opens a small capture box over any app. Barry types a title and presses Enter; the task lands in a configurable default board and quadrant. Board, date and duration are optional fields in the same box. | business owner, dictated 19 Dec 2026; decision D8 (US-26 AC1 to AC3) | Capturing takes seconds. |

### 4.11 Command line front end

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R57 | The CLI runs on the same core and the same data as the app, with no second store; a change in the CLI shows in the app, and the reverse. The day plan, the timer state and the settings have one shared copy on the Mac, read by the app, the CLI and the widget. | business owner, dictated 20 Dec 2026 (US-27 AC1); answer V2 | One truth; Barry works in the terminal next to Claude Code. |
| FOC-R58 | From the CLI Barry can list the boards, show the matrix per board (with board selection), show one task, show the home list and the Done list, and add, move between quadrants, edit, set the state of, complete, restore and reschedule a task. There is no delete command. | business owner, dictated 20 Dec 2026 (US-27 AC2, AC3); answer V5 | The board without switching to the app. |
| FOC-R59 | From the CLI Barry can add a duration to a task and put it in today's day view, and start and stop a tomato for a task and disarm an armed one (FOC-R91). | business owner, dictated 20 Dec 2026 (US-27 AC4, AC5); answer V6; K34 | The same planning and focus flow as the app. |
| FOC-R60 | The CLI has non-interactive commands with plain or JSON output (for example `focus add`, `focus list --json`), so Claude Code, scripts and the nightly pass can use it. | business owner, dictated 20 Dec 2026 (US-27 AC6) | Programs use the same path as Barry. |
| FOC-R61 | The CLI shows the day view as a vertical list of time blocks; it does not copy the app's visual timeline. It shows calendar events only when it may read the calendar; otherwise one line says so. | business owner, dictated 20 Dec 2026 (US-27 AC7); answer V2 | Fit for a terminal. |
| FOC-R62 | The CLI has the same time horizon option as the board views: `--within` takes a number of days (for example `30d`), `week`, `month`, `3months` or `all`. Without the option the CLI shows all tasks, so Claude Code and scripts see everything. The JSON output carries the count of hidden tasks. | business owner, decision D39 (US-27, US-28); answer Q21; K28 | The same filter in every front end. |

### 4.12 Settings, look and security

| Id | Requirement | Source | Rationale |
|---|---|---|---|
| FOC-R63 | A settings screen configures: quadrant names and count, which quadrants the home view shows, weather location, photo source and album, calendar inclusion and calendar selection, storage backend, fallback refresh interval, default block length, Pomodoro durations, short-task threshold, notification sound, time horizon, theme, launch at login, and the quick capture hotkey with its default board and quadrant. | business owner, dictated 19 Dec 2026; decision D32, D36, D39, D8 (US-19, US-26); answers Q22, V21; K31 | Configuration over code (STD-03). |
| FOC-R64 | The app has at least a light and a dark theme; the theme is selectable in settings and follows the system by default. The app respects Reduce Motion. | business owner, dictated 19 Dec 2026 (US-20 AC1); answer V17 | An attractive, themeable UI. |
| FOC-R65 | API keys and tokens live in the macOS Keychain, never in settings or in the storage backend. In v2 no secret exists; this is tested as "no credential in settings, logs or backend". | business owner, decision D11; STD-09; K33 | Secrets are kept safe. |
| FOC-R66 | The app never logs task contents (titles, descriptions, notes); logs hold technical events and ids only (FOC-R92). | business owner, decision D11; STD-09; answer V16 | Task contents stay private. |
| FOC-R92 | A short event log keeps technical events and ids only: write failed, conflict copy found, permission refused, watcher fell back to polling, and the source of each write (the app or the CLI caller). FileVault protects the data at rest. | business owner, answer V16; validation round 1 K21 | One user on one Mac; a record shows who wrote what without task text. |

## 5. Process steps

User flows in the terms of this SAT: Barry and the other programs as actors. Happy path first; failure exits in words. Failure exits name the requirement that holds the outcome.

| Id | Step | Actor | Requirements | Failure exits |
|---|---|---|---|---|
| FLOW.01 | First run: the app suggests the KB folder in the folder picker, Barry confirms the backend, calendar inclusion starts on with the calendar Barry confirms | Barry, Focus app | FOC-R31, FOC-R32, FOC-R33, FOC-R35, FOC-R37 | no KB found or picked: the app proposes the iCloud Drive folder (FOC-R35); Barry can choose the iCloud Drive folder instead; calendar or photo access refused: FOC-R90 |
| FLOW.02 | Capture a task with the global hotkey, in the app or with `focus add` | Barry, Focus app, Focus CLI | FOC-R01, FOC-R02, FOC-R04, FOC-R56, FOC-R58, FOC-R60, FOC-R67 | the write fails (folder offline, CLI or the KB's own write tools fail): not shown as saved, kept with an error and a retry (FOC-R86); CLI misuse: non-zero exit code and an error on stderr (FOC-R83) |
| FLOW.03 | Review and prioritise: home view, matrix per board, time horizon, inline date, drag between quadrants, item view | Barry, Focus app | FOC-R05 to FOC-R12, FOC-R14 to FOC-R22, FOC-R26 | the same task changed outside meanwhile: the outside change wins and a notice shows (FOC-R30); weather or photo source unavailable: the fallbacks of FOC-R78 |
| FLOW.04 | Plan the day: calendar events, tasks sent or dragged to the day, quick items, move and resize | Barry, Focus app, Focus CLI, macOS Calendar | FOC-R37 to FOC-R43, FOC-R59, FOC-R61 | items overlap: visual warning only (FOC-R43); calendar unavailable or access refused: FOC-R90 |
| FLOW.05 | Focus: arm a tomato, it starts at the slot, focus then break, notifications; or a classic Pomodoro from the home view | Barry, Focus app, Focus CLI | FOC-R13, FOC-R44 to FOC-R51, FOC-R59, FOC-R71 | two armed tomatoes overlap: the first keeps running, the second waits (FOC-R47); task moved or resized: the tomato follows (FOC-R48); Mac asleep or app closed at slot start: FOC-R45; armed task completed or taken off the day: FOC-R85; classic Pomodoro running when an armed slot starts: FOC-R47 |
| FLOW.06 | Complete a task and, if it was a mistake, restore it from the Done view | Barry, Focus app, Focus CLI | FOC-R03, FOC-R23, FOC-R24, FOC-R25, FOC-R58 | restore asked after the restore window: not offered (FOC-R25); the task changed outside meanwhile: FOC-R30 |
| FLOW.07 | Hand a task to Claude Code: Warp tab, pasted text, Barry presses Enter, Claude Code works, asks Barry, completes with `focus done <id>`, the app shows it | Barry, Focus app, Warp, Claude Code, Focus CLI | FOC-R02, FOC-R27, FOC-R28, FOC-R29, FOC-R60 | Barry does not press Enter: nothing is sent; Barry does not confirm: the task stays open; unknown id: the CLI exits non-zero with an error on stderr (FOC-R83); Warp or Claude Code cannot start: error message, task text on the clipboard (FOC-R27) |
| FLOW.08 | Pick up an outside change: Claude Code, the CLI, Barry's KB tools, nightly-pass or iCloud Drive changes a board; the app shows it | Claude Code, Focus CLI, Barry's KB tools, nightly-pass, iCloud Drive, Focus app | FOC-R29, FOC-R30, FOC-R34, FOC-R70, FOC-R75 | the file watch misses a change: the poll or a manual refresh picks it up (FOC-R29); same task changed on both sides: outside wins, notice (FOC-R30); a sync conflict copy appears: detected and shown, not merged (FOC-R88); a board file cannot be read: FOC-R87; a file is not yet downloaded: FOC-R89 |
| FLOW.09 | Work from the terminal: matrix, add, move, edit, complete, reschedule, day view, tomato, JSON output for programs | Barry, Claude Code, nightly-pass, Focus CLI | FOC-R57 to FOC-R62, FOC-R73, FOC-R83 | bad input or unknown id: non-zero exit code, error on stderr, no change written (FOC-R83); no terminal attached: never prompts (FOC-R83) |
| FLOW.10 | Glance at the macOS widget and open the app at a task | Barry, macOS widget, Focus app | FOC-R55 | the widget cannot reach the app's data: see O1; no data: the widget says so (FOC-R55) |
| FLOW.11 | Change settings: quadrants, sources, calendar, backend, timers, horizon, theme, launch at login, hotkey | Barry, Focus app | FOC-R07, FOC-R18, FOC-R31, FOC-R37, FOC-R39, FOC-R54, FOC-R63, FOC-R64 | backend switched while tasks are open in a view: the views reload (FOC-R31) |
| FLOW.12 | Open the app from the menu bar and detach it into a window | Barry, Focus app | FOC-R52, FOC-R53, FOC-R68 | the popover is slow: the target of FOC-R68 is a test; the window position is remembered (FOC-R53) |

## 6. Quality targets

The NFRs of the Personal App SAT, each with the business owner's target (D28, D33, D36) or his answer to a question of this step (Q18 to Q20, V12 to V15); the numbers left to step 2 are the idle limits (FOC-R74) and the network timeouts (FOC-R78).

| Id | Target | Source |
|---|---|---|
| FOC-R67 | Quick capture: from the hotkey to the capture box ready in under 1 second; from Enter to the task saved in under 2 seconds, with the KB backend included. Typing time is not counted. | business owner, dictated 19 Dec 2026; decision D8, D28 (US-26 AC4); answer V14 |
| FOC-R68 | Menu bar click to a usable popover in under 1 second. "Usable" means the first row is drawn and clickable. | business owner, decision D28 (US-21); SAT, channel macos; K16 |
| FOC-R69 | A board of 2,000 tasks opens and sorts in under 200 ms, measured on Barry's own Mac (the model is named in step 2). | business owner, decision D28 (US-04, US-05); answer Q18 |
| FOC-R70 | A change made by another program to a board file shows in the app within 2 seconds, counted from the file landing on the Mac; when the file watch misses it, the poll or a manual refresh picks it up (FOC-R29). | business owner, decision D28 (US-11); K16 |
| FOC-R71 | A tomato's end time is right to within 1 second after sleep, wake, an app restart, a time zone change or a daylight saving time change. Due dates and "overdue" use the current local calendar day of the Mac. | business owner, decision D28 (US-17); SAT; STD-07; answer Q19 |
| FOC-R72 | Launch to usable in under 2 seconds, with boards of 2,000 tasks, measured on Barry's own Mac (the model is named in step 2). "Usable" means the first row is drawn and clickable. | SAT, responsiveness; answer Q18; K16 |
| FOC-R73 | Each CLI command answers in under 500 ms, with boards of 2,000 tasks, measured on Barry's own Mac. | SAT, channel cli (US-27); answer Q18 |
| FOC-R74 | Idle cost: CPU and memory at rest and energy use while a timer runs stay below limits. The step 2 architect sets the numbers and the machine; Barry accepts them at the step 2 gate. | business owner, decision D36; SAT; answer V13 |
| FOC-R75 | No task is ever lost: writes are atomic and coordinated, outside changes are merged by task id, and sync conflict copies are detected and shown. This holds after a crash in the middle of a write, two writers at the same moment and a full disk. A move between two files writes the target first and removes the source second; if a task then exists in both, the next read keeps one. | SAT, data integrity; business owner, decision D19 (US-25, US-11); K12 |
| FOC-R76 | Recovery: with the KB backend, at most 1 hour of data may be lost (the KB's hourly commit) and the data is back in one working day, from the KB's git history and backups; with the iCloud Drive backend, from Time Machine with the folder kept downloaded. There is one user and no availability target. The restore of a fixture board from a fixture git history is tested; the Time Machine restore is a manual check by Barry. | business owner, decision D36; SAT, recovery; answer V12; K14 |
| FOC-R77 | Capacity: up to 10 boards of 2,000 tasks each, and a done file of 20,000 tasks. Beyond these limits the app shows a warning and the board stays readable. The done file is kept whole, never trimmed. | business owner, decision D28; SAT, capacity; answers Q20, V15 |
| FOC-R78 | Everything works without a network. Open-Meteo weather and the Wikimedia photo each have a fallback and never block Barry: weather shows the last known weather with its time, or the tile is hidden when there is none; the photo keeps the last photo, or uses Apple Photos when there is none. Each outside call has a timeout and a retry (step 2 sets the numbers), goes by HTTPS only to the named hosts, and an answer that is bad or too large counts as unavailable. | SAT, offline; answer Q11; K19 |
| FOC-R79 | Compatibility: macOS 27.0 or later; local signing for personal use, no Developer ID, no notarisation, no App Store. The app depends on Warp and Claude Code (handoff), macOS Calendar and Apple Photos, and, for the KB backend, the KB's `boards.json`, the CLI and the KB's own write tools. The app runs sandboxed (NAT-10); step 2 chooses how it starts Warp and the CLI (for example a URL scheme and a helper). If no mechanism fits the sandbox, a proposed ADR records an exception to NAT-10 with its reason, for Barry to approve. For daily use the migrated KB boards in the new line format, and the KB's own write tools and nightly-pass writing that format, must exist first; a restore point in the KB git history is made before the migration runs. Tests use test data. | business owner, decision D29, D33, D9, D21, D26, D35; STD-10, STD-15; SAT; answer Q23; K26 |
| FOC-R80 | Maintainability: line coverage at least 80 % and mutation score at least 80 %, both on the core logic (data model, markdown reader and writer, storage, time logic), not on SwiftUI views; the compiler's strict concurrency checks pass. Each outside system (calendar, photos, notifications, Warp, hotkey) sits behind a seam with a test double; step 2 names the checks that stay manual. | business owner, decision D33; STD-14, STD-11; SAT; K38 |
| FOC-R81 | Privacy: task data leaves the Mac only in these ways. Agents and scripts that Barry starts read the tasks through the CLI. With the iCloud Drive backend, the folder is synced by iCloud. A location rounded to one decimal goes to Open-Meteo; a request goes to Wikimedia only when Barry chose it; task text goes to Claude Code only through FOC-R27, after Barry's Enter. There is no per-board "hidden from agents" setting in v2. | business owner, decision D36, D9, D26; SAT, privacy; answers V4, V21 |
| FOC-R82 | Accessibility: every control has an accessibility label that contains its visible text (NAT-13); text follows the system text size; light and dark mode both work; nothing is shown by colour alone (overdue and overlap carry a marker as well); every drag has a menu equivalent; VoiceOver reads notices. | STD-08; SAT, channel macos; answers Q1, V17; K23 |
| FOC-R83 | Scriptability: the CLI follows NAT-15 in full: `--help` on every command and `--version`; exit code 0 on success and non-zero on failure, with exit code classes; errors on stderr; `--json` with stable field names, a schema version and fixed value formats; no prompt, with or without a terminal; no colour when the output is piped. Every field of a task can be set, long text can come from stdin, lists take filters and a limit, and `done` and the other id commands are safe to repeat. Every program on Barry's macOS account may use the CLI; each write names its source in the event log (FOC-R92). Details in step 2. | business owner, dictated 20 Dec 2026 (US-27 AC6); SAT, channel cli; answer V16; K22 |
| FOC-R84 | Visual quality is a review criterion for every screen, checked with a scripted walkthrough per screen. | business owner, dictated 19 Dec 2026 (US-20 AC2); STD-02 |

## 7. Known limits

- The iOS widget (US-24) is built outside the SAIL factory as a Claude artifact turned into a Home Screen widget in the Claude iPhone app. It reads the tasks through Claude on Barry's phone, so it works with the KB backend only, and shows no quick items or armed timers, which stay on the Mac (D29, D30). The widget may need a manual refresh, and the phone side must return the new fields (id, due, duration) after the migration (open item O2 of QUESTIONS.md, outside the factory). Whether the macOS widget can read the app's data with a free personal team is checked at the start of step 2 (O1).
- The KB to-do migration to the new line format is a separate to-do (D4); dates it cannot parse ("January 2027", ranges, "daily") are left undated and listed for Barry (D24). Until it is done, the KB backend has no boards in the format it reads (FOC-R32).
- Quick items and the day plan stay on this Mac; they are not in the storage backend and not on other devices (FOC-R41, D29).
- The work calendar is not shown: there is no access to it from the Mac (D32).
- The CLI has no widgets, notifications, weather or photo of the day (dictated 20 Dec 2026). Being keyboard-driven, it does not reopen D8, which applies to the app only.
- The app is for one user on one Mac, signed locally (D29, D33).
- The experiment's success measures (D27) are for the step 7 report, not requirements of the app.
- Points of validation round 1 that belong to step 4 and are carried there as proposals, not requirements here: the kind of each view and how Settings opens; the states of the capture box; a short undo after done; clearing a date; the UI language and locale formats; settings grouped with ranges; the notification texts.
- Stories in "As a, I want, so that" form and Gherkin feature files are written in step 3 (D38); missing benefits in the dictated stories are proposed there, not here.

## 8. Open questions

In [QUESTIONS.md](QUESTIONS.md): Q1 to Q24 and V1 to V21 are answered by the business owner (21 Dec 2026) and carried into this file. Open with other owners: O1 and O2.
