# Quadrant: macOS surfaces (step 4)

Status: approved by Barry on 21 Dec 2026 (validation/approvals.json); changed after approval by D47, the validation round full-r1 and, on 30 Dec 2026, D51 to D60 (see JOURNAL.md); health.py shows the change since approval. Approver: designer (Barry). Follows the Apple Human Interface Guidelines (NAT-01, STD-01) and the accessibility rule (NAT-13, STD-08). The look comes from `tokens.json` only (NAT-19). Every visible text has a key in [TEXTS.md](TEXTS.md) and [texts.json](texts.json); the questions of [QUESTIONS.md](QUESTIONS.md) (U1 to U13, V1 to V7) are answered (21 Dec 2026, accepted as proposed) and carried here; wireframes are in [wireframes/](wireframes/README.md).

Inputs: [STANDARDS.md](../../STANDARDS.md) (STD-01, STD-02, STD-03, STD-08, STD-11), the rules NAT-19 and NAT-20 of [RULES.md](../../RULES.md) ([ADR-002](../../adr/ADR-002-adopt-design-tokens-and-reference-screenshots.md)), [ADR-001](../../adr/ADR-001-run-the-app-outside-the-sandbox.md), [REQUIREMENTS.md](../../01-requirements/REQUIREMENTS.md), [ARCHITECTURE.md](../../02-architecture/ARCHITECTURE.md) (sections 3, 4.10 to 4.12, 5.4, 5.7 to 5.9, 6.9, 6.12, 14), [DECISIONS.md](../../DECISIONS.md) (D5 to D10, D14, D32, D36, D39, D42, D43, D45, D51 to D60), the [macOS] stories of [03-stories](../../03-stories/README.md) and the [Core] behaviour they show. Do not copy the look of the Focus Board (D14), except its quadrant colours (D53).

Design brief, in one line: calm and plain, the system look of macOS 27, one accent colour, every state said in words or an icon and never by colour alone, mouse first with the basic system shortcuts (D8).

UI language: English. Dates and times use the system locale formats (U9).

## 1. Surfaces

| Id | Surface | Kind | Reached from | Stories |
|---|---|---|---|---|
| MB1 | Menu bar icon | menu bar extra (status item) | always there while the app runs; macOS may hide it (notch, many extras), then opening Quadrant again reaches SF2 (V3) | US-18, US-21, US-49 |
| SF1 | Main view | menu bar popover (`MenuBarExtra`, window style) | a click on MB1 | US-01 to US-15, US-17, US-18, US-21, US-22, US-33, US-37, US-48, US-49, US-55 to US-58 |
| SF2 | Main view, detached | window (resizable) | Open in window in the more menu of SF1; opening Quadrant again while it runs (Spotlight, Finder, `open -a`), at the last view (V3) | US-22 and everything SF1 holds |
| V1 | Home | view inside SF1 and SF2 | view switcher, first view at open | US-01, US-02, US-03, US-48, US-55, US-57 |
| V2 | Matrix | view inside SF1 and SF2 | view switcher | US-04, US-06, US-07, US-08, US-11, US-48, US-55 |
| V3 | Item view | view inside SF1 and SF2, pushed over V1, V2 or V4 | a click on a task row, a task block or a widget link | US-06, US-09, US-10, US-13, US-55, US-56 |
| V4 | My day | view inside SF1 and SF2 | view switcher | US-12 to US-15, US-17, US-18, US-33, US-55, US-56 |
| V5 | Done tasks | view inside SF1 and SF2, pushed | Done tasks in the more menu | US-08 |
| V6 | First run | view inside SF2, replaces the switcher | only a first run of an older version that was left half way (D51) | US-37 |
| V7 | Storage states | view inside SF1 and SF2, replaces V1, V2, V4 content | no boards, folder gone, iCloud Drive off | US-37 |
| SF3 | Settings | settings window (`Settings` scene, tabs) | Settings… in the more menu, Command-comma while SF2 is in front, links in lines | US-19, US-21, US-26, US-37, US-57, US-58 |
| SF4 | Capture box | global panel (floating, non-activating until typed in) | the capture hotkey, from any app | US-26 |
| SF5 | Quit warning | alert | Quit Quadrant while a failed write waits | US-49 |
| SF6 | Board or copy question | alert | the boards are read and a file looks like a conflict copy | US-49 |
| SF7 | Day item editor | popover anchored to a day item, to the place on the timeline or to the add button | Add quick item, a click or a drag on an empty part of the timeline, a click on a quick item, Edit…, Move to…, Change length… | US-14, US-15 |
| W1 | Widget, small | widget (system small) | desktop, Notification Centre | US-23 |
| W2 | Widget, medium | widget (system medium) | desktop, Notification Centre | US-23 |
| W3 | Widget, large | widget (system large) | desktop, Notification Centre | US-23 |
| N1 | Missed slot | notification (quiet) | a missed armed slot | US-17, US-49 |
| N2 | Stint missing | notification (quiet) | a start request while Stint is not installed | US-03, US-17 |
| N3 | Stint request failed | notification (quiet) | a failed request to Stint | US-03, US-17, US-33 |
| N4 | Item starts | notification with sound | the bell of an item, at its start | US-56 |
| N5 | Item ends | notification with sound | the bell of an item, at its end | US-56 |

There is no extra large widget in v2 (U6). The widgets exist only if O1 passes (AD-35).

## 2. Per surface

Each element names its text keys and its accessibility label. "Label = text" means the label is the visible text (NAT-13); an icon-only control has a label that names its action and its state (US-20 AC4). Every surface works in light and dark (US-20 AC1, AC2, AC10) through the tokens of section 7; every state below is drawn in both.

### MB1 Menu bar icon

Purpose: Quadrant is always one click away (US-21), shows a running timer (US-18) and that a notice waits (US-49).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 icon (`icon.menubar`, template) | none | one key per state, below |
| E2 notice mark (`icon.menubar.notice`, a dot badge on E1) | none | part of E1's label |
| E3 timer text, right of `icon.menubar.timer` | `menubar.timer` (minutes left, rounded up), `menubar.timer.paused` | `menubar.timer.aria`, `menubar.timer.paused.aria` |

States, each with the one accessibility label of MB1: idle (E1 only, `menubar.icon.aria`); loading (E1 only, SF1 shows the loading state, `menubar.icon.aria`); timer running (timer icon and E3, updated once a minute, US-21 AC8, `menubar.timer.aria`); timer paused by another app (E3 says Paused, `menubar.timer.paused.aria`); notice waits (E2, label names the count, US-49 AC6, `menubar.notices.one.aria` or `menubar.notices.other.aria`); timer and notice together (E3 and E2, `menubar.timerNotices.aria`). Light and dark: template image, the system tints it. Action: a click opens or closes SF1; right-click opens the same menu as SF1 E3. No Dock icon while SF2 is closed (US-21 AC1, AD-37). When macOS hides the icon, opening Quadrant again while it runs (Spotlight, Finder, `open -a`) opens SF2 at the last view, so every view, Settings and Quit stay reachable (V3); the step 6 UI tests check it as a design rule.

Review criterion (US-20 AC9): the icon reads as Quadrant's at menu bar size in light and dark; the timer text does not jump in width as it counts (monospaced digits).

### SF1 Main view (popover) and SF2 Main view (window)

Purpose: hosts V1 to V7. The first launch is ready to use, without questions (D51). SF1 is `size.popover`; SF2 is resizable from `size.window.min`, at the last saved frame (US-22 AC3, AC6, C57).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 view switcher (segmented: Home, Matrix, My day) | `nav.home`, `nav.matrix`, `nav.day` | label = text |
| E2 refresh button (`icon.refresh`) | none | `nav.refresh.aria` |
| E3 more menu (`icon.more`): Refresh, Start Pomodoro, Done tasks, Open in window (SF1 only), Settings…, Quit Quadrant | `menu.refresh`, `menu.pomodoro`, `menu.done`, `menu.detach`, `menu.settings`, `menu.quit` | button `nav.more.aria`; items label = text |
| E4 notice stack (pattern P2), under the header | the `notice.*` keys, `common.retry`, `common.discard`, `common.showInFinder`, `common.openSettings`, `notice.more.one`, `notice.more.other` | text = label; dismiss button `common.dismiss.aria`; `notice.more.one.aria`, `notice.more.other.aria` |
| E5 loading state (spinner and line) | `common.loading` | label = text |
| E6 content area | the views | none |

States: loading (E5 while the boards load, US-21 AC6, US-37 AC16; the header is drawn and clickable at once, US-21 AC2, AC6); normal; first run left half way in an older version (in SF2 only: V6 replaces E1 to E6 content; Quit stays reachable in V6, E12); storage problem (V7 in E6); notices waiting (E4 shows up to 3 cards and `notice.more.one` or `notice.more.other`, which expands the stack in place, P2). In SF2 the switcher sits in the window toolbar and the matrix has as many columns as its setting (pattern P10). Detach (US-22 AC1): Open in window closes the popover, opens SF2 and switches to the Dock and Cmd-Tab; closing SF2 returns to menu bar only (US-22 AC2). An unsaved edit moves with the view (P8, US-22 AC4, AC5).

Shortcuts that stay: Command-comma (Settings, while SF2 is in front), Command-R (Refresh), Command-W (close SF2), Command-Q (Quit, through SF5 when needed). Escape, in this order: it first puts back an unsaved V3 field or closes SF7; only when nothing is being edited does it close SF1.

Review criterion: the header never wraps at the popover width; at most three notices push the content down, never cover it.

### V1 Home

Purpose: the tasks of the home quadrants (those marked On Home) of every shown board that are due today or overdue (US-01, D55), with weather and photo (US-02), the Pomodoro (US-03) and what waits outside the boards (US-57).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 photo band (`size.photo`), full width, cropped to fill | `home.photo.wikimedia`, `home.photo.nasa` (credit, Wikimedia and NASA only) | `home.photo.aria` |
| E2 weather card over E1, bottom left: a symbol (`icon.weatherCard.*`) and white text on the gradient of the kind of weather (`color.weather.*`, `radius.weather`) | `home.weather.now`, `home.weather.today`, `home.weather.asOf` | `home.weather.aria` (one element), `home.weather.asOf.aria` with the As-of line |
| E3 Pomodoro button over E1, bottom right, on `material.overPhoto` (`icon.pomodoro`) | `home.pomodoro` | `home.pomodoro.aria` |
| E4 task list, rows of pattern P1 | the `row.*` keys | per P1 |
| E5 hidden-count line (pattern P11) | `horizon.hidden.one`, `horizon.hidden.other`, `horizon.switched` | the `.aria` keys |
| E6 empty-home line | `home.nothingUrgent` | label = text |
| E7 no-boards-shown line with a Choose boards link to SF3 Boards | `home.noBoardsShown`, `common.chooseBoards` | label = text |
| E8 card Waiting on me (`icon.waiting`), between E1 and E4: title with the count, up to five items (title as a link, source and since when), per item Task and Done, a line for the rest, the undo line, the lines for a source or a file that cannot be used | `waiting.*` | label = text; Task `waiting.makeTask.aria`, Done `waiting.done.aria` |

States:
- Normal: E1, E2, E3, E4 sorted as US-05 (date, then no date; board order of `boards.json` breaks ties, US-01 AC11), E5 when something is hidden.
- Empty (US-01 AC5): E1 and E2 when they exist, E3, and E6 below them, centred.
- Empty only because tasks are later or have no date (US-01 AC6): E5 instead of E6.
- Waiting on me (US-57): E8 with items; with more than five (`waiting.more`, `waiting.less`); after Done the undo line for 8 seconds; a source not checked for an hour (`waiting.stale`, `waiting.never`); the file cannot be read (`waiting.unreadable`); not drawn without a list, or with nothing to show.
- No boards shown (US-01 AC13): E7, no rows.
- No photo (refused, none picked, none kept, or set to no photo; US-02 AC8, AC12, AC20, US-37 AC12): E1 is not drawn; E2 and E3 sit in a plain band of `color.surface`, `size.weather.band` high, or `size.photo.none` without weather.
- No weather ever fetched (US-02 AC4): E2 is not drawn.
- Old weather (US-02 AC3, AC15): E2 with the As-of line and paler colours (saturation 25 %).
- Loading weather or photo: the band keeps its last content or its empty form; it never delays E4 (P9, US-21 AC10).
- Outside change arriving: rows update in place (P6).
- Light and dark: the photo credit and E3 always sit on `material.overPhoto`, the weather card has its own gradient in both; under Reduce Transparency the material is solid.

Actions: a row click opens V3; P1 actions; E3 asks Stint for a Pomodoro (US-03 AC1) and the timer then shows in V4 E2 and MB1 E3; a refusal from Stint shows `notice.stintSays` with Stint's message cleaned as ARCHITECTURE 5.6 says, otherwise as Stint worded it; the request is always sent, also while the status shows a timer (US-03 AC4, 2-V6).

Review criterion: with three tasks and with none, the view looks finished (FOC-R10): the photo carries the empty state, the line is centred and short.

### V2 Matrix

Purpose: one board, or all shown boards together, in the quadrants (US-04), with moves (US-07), dates (US-06) and done (US-08).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 board choice (pop-up button): All boards with the number of tasks, the default at every launch, then the shown boards | `matrix.board`, `matrix.allBoards` | `matrix.board.aria` |
| E2 horizon chip, right of E1 | `horizon.chip.saved` with `horizon.week`, `horizon.month`, `horizon.quarter`; `horizon.chip.all` when the horizon is all dates; `horizon.chip.switched` | label = text |
| E3 quadrant sections, in the configured order; header in the colour of the quadrant (`color.quadrant.*`) with label, tag and count | `matrix.quadrant.count` | label = text |
| E4 unsorted strip, after the quadrants, on `color.surface.sunken` | `matrix.unsorted` | label = text |
| E5 board state line, under E1, with an icon | `board.unreadableLine`, `board.unreadable`, `board.downloading`, `board.offline` with `common.retry`, `board.capacity` | label = text |
| E6 hidden-count line (pattern P11), under the last section | `horizon.hidden.one`, `horizon.hidden.other`, `horizon.switched` | the `.aria` keys |
| E7 empty quadrant drop area | `matrix.quadrant.empty` | label = text |
| E8 no-boards-shown line | `home.noBoardsShown`, `common.chooseBoards` | label = text |

Layout: a grid that fills the page, in SF1 always two columns, in SF2 one, two or three columns, as the SF3 E30 setting says (default two, D47). Every quadrant has the same height and scrolls by itself. The unsorted strip runs across the bottom, at most 150 pt high, 90 pt when it is empty; in SF1 it can be folded (P10, D53).

States:
- Normal: rows of P1, sorted by date then file order (US-04 AC4).
- One to six quadrants (US-04 AC6, AC9).
- Empty board: `matrix.emptyBoard` in place of the sections, plus E4 when it holds tasks.
- Unreadable lines (US-04 AC10, US-11 AC10): E5 warning, rows shown.
- Unreadable board (US-04 AC11): E5 error; rows shown read only: R1, R4 picker, R9 write items and drags are disabled, as on every surface (P1).
- Downloading (US-04 AC13): E5 with `icon.downloading`, a spinner, no rows and no empty line; no write is offered.
- Not available offline after 30 seconds (US-04 AC14, AC15): E5 with `icon.offline` and Try again, which returns to downloading.
- Over capacity (US-04 AC12): E5 warning, all rows shown.
- Quick switch on (US-48 AC2): E2 says All dates, for now, with `icon.shown`; E6 shows `horizon.switched`.
- Outside change arriving: rows update in place within 2 seconds (P6).
- Light and dark.

Actions: drag a row to a section or to E4 (P4); R9 Move to does the same (US-07 AC2, AC9); a drop on its own section writes nothing and shows no saving (US-07 AC6). Reduce Motion: the row changes place without `motion.move` (US-20 AC3).

Review criterion: four quadrants and the unsorted strip read as one board at a glance; quadrant labels are never cut in SF1 at the default text size. The colour of a quadrant is never the only sign of it.

### V3 Item view

Purpose: see and edit everything about one task (US-09), send it to my day (US-13) or to Claude Code (US-10).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 back button (`icon.back`) | `item.back` | `item.back.aria` |
| E2 title field (`type.title`) | `item.title` (field label) | label = field label and value |
| E3 unsaved marker beside the field being edited (`icon.unsaved` and text) | `common.unsaved` | `common.unsaved.aria`; beside E4 `common.unsaved.description.aria` |
| E4 description (multi-line) | `item.description`, `item.saveHint.description` | label = field label |
| E5 due date picker with a No date button | `item.due`, `date.clear`, `date.today` | label = text |
| E6 state control (segmented) | `item.state`, `state.open`, `state.inProgress`, `state.done` | label = text |
| E7 board pop-up (shown boards only) | `item.board` | label = text and value |
| E8 quadrant pop-up (configured quadrants and Unsorted) | `item.quadrant`, `matrix.unsorted` | label = text and value |
| E9 duration pop-up (None, 15, 30, 45, 60, 90, 120 min, Other…); Other… opens a small popover like SF7 with a minutes field and Set | `item.duration`, `duration.none`, `duration.minutes`, `duration.other`, `duration.otherField`, `editor.set` | label = text and value |
| E10 subtasks, one check box each, its text edited in place (Return saves, Escape cancels), a remove button (`icon.remove`) and an add field | `item.subtasks`, `item.addSubtask`, `item.removeSubtask` | label = subtask text and its state; remove button `item.removeSubtask` |
| E11 links, one per line, each edited in place (Return saves, Escape cancels) with a remove button (`icon.remove`), and an add field | `item.links`, `item.addLink`, `item.removeLink` | label = text; remove button `item.removeLink` |
| E12 notes, one per line, each edited in place (Return saves, Escape cancels) with a remove button (`icon.remove`), and an add field | `item.notes`, `item.addNote`, `item.removeNote` | label = text; remove button `item.removeNote` |
| E13 added date, read only (`type.caption`) | `item.added` | label = text |
| E14 refusal line under the field (`color.notice.error` icon and text) | `refuse.*` | label = text, announced to VoiceOver (US-20 AC12) |
| E15 conflict choice, a card above the fields | `item.conflict`, `item.conflict.mine`, `item.conflict.theirs` | label = text |
| E19 done-or-gone line, a card above the fields | `item.doneOutside`, `item.goneOutside` | label = text |
| E16 Send to my day button (`icon.sendToDay`), not shown while E20 shows | `item.sendToDay` | label = text |
| E17 Send to Claude Code button (`icon.claude`) | `item.sendToClaude`, `item.sendToClaude.busy` | label = text |
| E18 handoff error line, under E17 | `handoff.error.*`, `handoff.clipboard` | label = text |
| E20 section On my day, only when the task has a slot today or later: start (date and time), length in steps of 5 minutes, bell (`icon.bell`), tomato, Take off my day | `item.myDay`, `editor.field.start`, `editor.field.length`, `duration.minutes`, `dayMenu.takeOff`, `arm.*`, `bell.help` | label = text; bell `bell.on.aria`, `bell.off.aria`; tomato `arm.*.aria` |
| E21 Start focus now button (`icon.pomodoro`), not on a done task | `item.focusNow` | label = text |

Save model (V6, US-09 AC19 to AC23): E5, E6, E7, E8, E9 and the E10 check boxes save at once and show the saving marker (P5) beside the control; E2, the E10 add field and the in-place edit of an E10, E11 or E12 entry, E11 and E12 save with Return, E4 with Command-Return; a remove button removes its entry at once with the saving marker (P5) (4-V6, US-09 AC24, AC25); each shows E3 until saved; Escape puts back the stored value. A field hint (`item.saveHint`) shows under the field being edited.

States:
- Normal: every field (US-09 AC1); E13 hidden when the task has no added date (AC8).
- Editing: E3 and the hint; the edit lives in the app model, so it survives closing SF1 and detaching (P8).
- Saving: per control (P5). Failed save: the notice of P5; the field keeps the typed value.
- Refused (AD-19): E14 names the field; nothing is written; the typed value stays (US-09 AC10, AC12 to AC14).
- Outside change to the same task while typing (US-09 AC15, AC17, AC18): E15 with the two choices; the typed value stays until Barry picks. An outside change to another task does not disturb the field (US-11 AC8).
- Task done or gone outside while V3 is open (US-10 AC9, US-11): E19 names who did it; every field is read only; an unsaved typed value stays visible and can be copied; Back closes the view.
- Board unreadable (US-04 AC11): every field and E16, E17 are read only, reason `board.unreadable` (P1).
- No id yet (US-09 AC16, US-10 AC14): E17 is not shown.
- Handoff busy (US-10 AC3): E17 shows `item.sendToClaude.busy` with a spinner and is disabled until the handoff ends.
- Handoff error (US-10 AC4 to AC7, AC18, AC19): E18 with the cause and `handoff.clipboard`; it stays until the view closes.
- On my day (US-09 AC26 to AC29): every change in E20 is saved at once; it changes the slot, never the stored duration.
- KB board in the KB's own form (US-35 AC16): a change of a subtask is refused, the old state comes back.
- Done (state set to done): the view closes back to where it came from; the task has left the matrix (US-09 AC4).
- Light and dark.

There is no delete action for the task (US-09 AC7); a subtask, link or note can be removed (US-09 AC25).

Review criterion: every field fits without a horizontal scroll at the popover width; the order reads top to bottom as title, when, where, how long, details.

### V4 My day

Purpose: today's day with calendar events, scheduled tasks and quick items (US-12 to US-15), arming (US-17) and the running timer (US-18, US-33).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 date header: previous (`icon.back`), date, next (`icon.forward`), Today | `day.today` | `day.previous.aria`, `day.next.aria`; Today label = text |
| E2 timer strip: phase text, time left (`type.timer`), task title or timer without a task, Stop (`icon.stop`) | `timer.focus`, `timer.break`, `timer.left`, `timer.paused`, `timer.noTask`, `timer.task`, `timer.stop` | strip `timer.aria`; Stop `timer.stop.aria` |
| E3 Stint-missing line in the place of E2 | `day.stintMissing` | label = text |
| E4 calendar-off line | `day.calendarOff` | label = text |
| E5 calendar-gone line, with Open Settings | `day.calendarGone`, `common.openSettings` | label = text |
| E6 all-day band (U5) | `day.allDay` | label = text |
| E7 time grid, 00:00 to 24:00, `size.hour`, scrolled to now; now line on today; a click or a drag on an empty part opens SF7 with that start and length | hour labels in the locale format | none (container); VoiceOver order: E2 or E3, E4 or E5, E6, then the blocks by start time, then E13 |
| E8 event block, read only (`color.event`) | title, `day.event.calendar`, `day.entry.time` | `day.event.aria` |
| E9 task block (`color.task.block`): title, board name, time, done marker | `day.entry.board`, `day.entry.time`, `day.entry.done` | title, board, time and state |
| E10 tomato control in E9 and E12 with its state text beside it; on a block under 30 minutes the compact form: the tomato icon only, the state word in the label and the tooltip (V1) | `arm.unarmed`, `arm.armed`, `arm.requested`, `arm.waiting`, `arm.running`, `arm.missed`, `arm.ended` | the `arm.*.aria` keys (US-20 AC11) |
| E11 overlap marker on E8, E9 or E12 (`icon.overlap`, `color.overlap` edge, text) | `day.overlap` | `day.overlap.aria`, part of the block label (US-15 AC9) |
| E12 quick item block (`color.quick.block`): title and time, with E10; a click opens SF7 | `day.entry.time` | `day.quick.aria`, then the arm state |
| E13 Add quick item button (`icon.addQuick`) | `day.addQuick` | label = text |
| E14 block context menu: Open task, Start focus now, Arm focus, Disarm or Arm again (as the arm state allows, V1), Move to…, Change length…, Take off my day (tasks); Arm focus, Disarm or Arm again, Move to…, Change length…, Edit…, Remove (quick items) | `dayMenu.*`, `rowMenu.focusNow` | label = text |
| E15 drag to move (whole block) and drag the bottom edge to resize | none | the menu equivalents of E14 (US-20 AC7) |
| E16 bell in E9 and E12, next to E10 (`icon.bell`, `icon.bell.on`) | `bell.help` (tooltip) | `bell.on.aria`, `bell.off.aria` |

States:
- Normal: events (when calendar inclusion is on), tasks and quick items in the grid; blocks shorter than 30 minutes show the title and the compact E10 (tomato icon only), the time and the arm state go into the label and the tooltip (V1).
- Empty day: the grid with the now line; E13 stays.
- Calendar off or refused (US-12 AC5, US-37 AC7): E4, no events. Calendar gone (US-12 AC6): E5 naming it.
- Calendar inclusion off (US-12 AC3): no E8 and no E4 line.
- Timer: running for a planned task, for a task started from the terminal, or without a task (US-18 AC1, AC5, AC6), in focus or break, paused by another app (E2 says Paused by another app, no resume, US-18 AC4); no timer (no E2); Stint missing (E3, US-18 AC7).
- Arm states of E10, each an icon and a word (US-20 AC6): not armed, armed, starting (`requested`, U58), waiting, running, missed, ended; the compact form shows the icon alone, `icon.arm.requested` for starting (US-20 AC6). A click, or the E14 items Arm focus, Disarm and Arm again, arms, disarms, or arms again (US-17 AC1, US-33 AC2, AC6, AC7, V1). Task blocks and quick items have E10 and E16, calendar events have neither (US-17 AC3, US-14 AC3, US-56 AC1).
- Short block (4-V7): `size.hour` gives a 15 minute block 12 pt and a 5 minute block 4 pt, but E10 and the bottom-edge drag need `size.block.min` (22 pt). A block shorter than that on screen is drawn 22 pt high and may cover the next quarter; the overlap marker follows the minutes of the slots (US-15 AC7), not the drawing. The shortest item is 15 minutes (SF3 E24).
- Bell on or off (US-56): E16 filled or outlined, with its state in the label. Notifications off in macOS: `notice.notificationsOff` in SF1 E4.
- Moved to another day (US-15 AC15): the block leaves the grid and the passing `notice.movedToDay` names the day.
- Overlap (US-15 AC7, AC14, C54): E11 on every item that shares a minute, events included; touching blocks have none.
- Cut at midnight (US-13 AC13, US-15 AC12): the block ends at the grid bottom with a torn edge drawn as a dashed line.
- Done task (US-08 AC10): E9 with `icon.done` and Done, title kept; E10 not armed.
- Task of an unreadable board (US-04 AC11): the block, E10 and the E14 write items are disabled, reason `board.unreadable` (P1).
- Saving a move or resize: the block shows the saving marker (P5); on failure it goes back to its old place and P5's notice shows (US-15 AC13).
- Outside change arriving: blocks update (P6).
- Other day: E1 date; past and future days work the same, the now line only on today.
- Light and dark.

Actions: drag with snap and minimum length from settings (US-15 AC1 to AC3, AC10); E14 items open SF7; Take off my day removes the block (US-13 AC11, AC12); a task dragged from V2 onto E7 is placed at the drop slot (US-13 AC3; in SF1 by holding the drag over the My day segment, P4); Stop asks Stint to stop whatever runs (US-33 AC1, AC3). There is no pause control (US-33 AC4).

Review criterion: a full day with three events, four tasks, two quick items and one overlap reads at a glance; the timer strip is the first thing seen when a timer runs.

### V5 Done tasks

Purpose: the tasks completed within the restore window, and restore (US-08).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 title with back (`icon.back`) | `done.title.one`, `done.title.other`, `item.back` | label = text; back `item.back.aria` |
| E2 done row: title, board, completed time | `row.board`, `done.completedAt` | label = text |
| E3 Restore button (`icon.restore`), only within the window | `done.restore` | `done.restore.aria` |
| E4 empty line | `done.empty` | label = text |

States: normal; empty (E4); restore saving (P5 on the row); restore refused because the board is gone (`notice.boardGone`, US-08 AC6) or because of an outside change (P6, US-08 AC8); window passed (E3 removed at the exact end, US-08 AC4); light and dark. Not filtered by the horizon (US-08 AC7); shown boards only (US-08 AC11); one row per id (US-08 AC9).

Review criterion: the completed time is easy to scan down the right edge.

### V6 First run

Since D51 (22 Dec 2026) a new start does not show this view: the app opens ready at V1 with the boards Work and Personal, and the choices below are made in SF3. The view stays only to finish a first run that an older version left half way.

Purpose: choose the backend and folder, the KB write command, the calendars and the photo album. Steps in order; one step at a time in E6 of SF2; each file panel and macOS prompt returns to the same step in that window; after Start the window closes and the app is menu bar only (V2).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 welcome, with Choose folder… and Use iCloud Drive folder | `first.welcome.title`, `first.welcome.body`, `first.chooseFolder`, `first.useICloud` | label = text |
| E2 KB found: confirm, or use iCloud Drive instead | `first.kbFound.one`, `first.kbFound.other`, `first.confirmKB`, `first.useICloud` | label = text |
| E3 not a KB folder: refusal and two choices | `first.notKB`, `first.chooseAgain`, `first.useICloud` | label = text |
| E4 no KB chosen: iCloud Drive proposal | `first.noKB`, `first.useICloud`, `first.chooseFolder` | label = text |
| E5 KB write command, a file panel with no default path | `first.kbCommand`, `first.chooseFile`, `first.useICloud` | label = text |
| E6 untrusted command refusal line | `first.untrusted` | label = text |
| E7 calendar line before the macOS prompt | `first.calendar.intro`, `common.continue`, `common.notNow` | label = text |
| E8 calendar list (check boxes), the macOS default calendar ticked | `first.calendar.choose` | label = calendar name and its state |
| E9 photo line before the macOS prompt, then the album pop-up | `first.photo.intro`, `first.photo.choose`, `common.continue`, `common.notNow` | label = text |
| E10 Start | `first.start` | label = text |
| E11 Back, on every step after E1 | `first.back` | label = text |
| E12 Quit Quadrant, on every step | `menu.quit` | label = text |

States: each step above; the folder panel cancelled (E1 unchanged, nothing written); the E5 file panel cancelled (the step stays, with `first.useICloud` as a second button, nothing written); Back returns to the step before, nothing written; calendar refused (the step is skipped, V4 shows E4 later); photos refused or skipped (no album, V1 without E1, US-37 AC12); light and dark. The app never searches the disk: the folder panel opens at the suggested place only (D35).

Review criterion: each step has one sentence and at most two buttons, the safe one on the right as the default.

### V7 Storage states

Purpose: the states without boards (US-37).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 no boards yet: title and how to add one | `storage.noBoards.title`, `storage.noBoards.body` | label = text |
| E2 folder gone, with Choose folder again | `storage.folderGone`, `storage.chooseAgain` | label = text |
| E3 iCloud Drive off, with Choose folder again | `storage.iCloudOff`, `storage.chooseAgain` | label = text |

States: E1 (US-37 AC15); loading while the saved folder may still appear (SF1 E5 up to 60 seconds, US-37 AC10, AC16); E2 after 60 seconds (US-37 AC8); E3 (US-37 AC9); light and dark. Nothing is written in any of them.

Review criterion: the line says what is wrong and the one action fixes it.

### SF3 Settings

Purpose: every setting of FOC-R63 and ARCHITECTURE 6.12 (US-19). A settings window with tabs; changes apply at once, there is no Save button.

| Tab | Element | Text keys | Control and range |
|---|---|---|---|
| General | E2 Appearance | `settings.theme`, `settings.theme.system`, `settings.theme.light`, `settings.theme.dark` | segmented |
| General | E3 Open Quadrant at login | `settings.loginItem` | check box, off |
| General | E4 horizon | `settings.horizon`, `horizon.*` | pop-up: next week, next month, next 3 months, all dates |
| General | E5 restore window | `settings.restoreWindow`, `settings.restoreWindow.unit.one`, `settings.restoreWindow.unit.other`, `settings.range` | stepper with field, 1 to 168 (the range shown with `settings.range`) |
| General | E6 poll interval | `settings.poll`, `settings.poll.unit` | stepper with field, 15 to 3600 |
| Boards | E7 storage | `settings.backend`, `settings.backend.kb`, `settings.backend.folder` | radio group |
| Boards | E8 folder | `settings.folder`, `settings.folder.choose` | path text and button |
| Boards | E9 KB write command | `settings.kbCommand`, `settings.folder.choose` | path text and button (KB only) |
| Boards | E10 Stint command | `settings.stintCommand`, `settings.folder.choose` | path text and button |
| Boards | E33 folder for Claude Code | `settings.handoffFolder`, `settings.folder.choose` | path text and button |
| Boards | E11 shown boards | `settings.boards.shown` | check box per board, all ticked |
| Boards | E32 delete a board, at the end of its E11 line (`icon.remove`) | `settings.boards.delete`, `settings.boards.open.one`, `settings.boards.open.other`, `settings.boards.last`, `settings.boards.failed` | button; not usable with open to-dos or for the only board, and the line says why; then an alert with `boards.delete.title`, `boards.delete.body`, `boards.delete.confirm` (destructive) and Cancel |
| Boards | E31 new board | `settings.boards.new`, `settings.boards.add` | text field (1 to 40 characters) and button |
| Quadrants | E12 quadrant table | `settings.quadrants.label`, `settings.quadrants.key`, `settings.quadrants.onHome` | label field (1 to 30), key read only, on-Home check box; defaults Do first (`#urgent`), Schedule (`#important`), Delegate (`#followup`), Eliminate (`#low`), the first two on Home (U55, D50); the Eisenhower preset, set by editing `settings.json`, is Do first (`#do`), Schedule (`#schedule`), Delegate (`#delegate`), Eliminate (`#eliminate`), all on Home |
| Quadrants | E13 add and remove | `settings.quadrants.add`, `settings.quadrants.remove` | buttons, 1 to 6 quadrants |
| Quadrants | E30 matrix columns in the window (D47) | `settings.quadrants.columns` | pop-up: 1, 2, 3; default 2 |
| Home | E14 weather place | `settings.weatherPlace` | text field, checked on Return |
| Home | E15 photo source | `settings.photoSource`, `settings.photoSource.photos`, `settings.photoSource.wikimedia`, `settings.photoSource.nasa`, `settings.photoSource.off` | radio group |
| Home | E16 album | `settings.album` | pop-up of albums, only with the source Photos |
| Home | E34 waiting-on-me list | `settings.waitingFile`, `settings.folder.choose`, `settings.waitingFile.remove` | path text and buttons |
| Day and focus | E17 calendar inclusion | `settings.calendar` | check box, on |
| Day and focus | E18 calendars | `settings.calendars` | check box per calendar |
| Day and focus | E19 default block | `settings.defaultBlock`, `settings.minutes`, `settings.range` | stepper, 5 to 480 |
| Day and focus | E20 Pomodoro focus and break | `settings.pomodoroFocus`, `settings.pomodoroBreak`, `settings.minutes` | steppers, 5 to 120 and 1 to 60 |
| Day and focus | E21 short-task threshold | `settings.threshold`, `settings.minutes` | stepper, 5 to 120 |
| Day and focus | E22 break length | `settings.breakLength`, `settings.minutes` | stepper, 1 to 30, less than E21 |
| Day and focus | E23 snap | `settings.snap`, `settings.minutes` | pop-up: 5, 10, 15, 30 |
| Day and focus | E24 shortest item | `settings.minLength`, `settings.minutes`, `settings.range` | stepper, 15 to 60 (4-V7) |
| Capture | E25 hotkey | `settings.hotkey`, `settings.hotkey.notActive` | shortcut recorder; the line when not registered |
| Capture | E26 capture board | `settings.captureBoard` | pop-up, shown boards |
| Capture | E27 capture quadrant | `settings.captureQuadrant` | pop-up, quadrants and Unsorted |
| any | E28 refusal line under the row | `settings.refuse.*` | text, announced to VoiceOver |
| any | E29 failed-save line with Try again | `notice.failedSettings`, `common.retry` | text and button |

Accessibility: every control's label is its row label (NAT-13). States: defaults at first run (US-19 AC6); refused (E28, old value back, US-19 AC2 to AC4, AC10 to AC14, AC17, AC20, AC26, US-37 AC2, AC14, US-58 AC5); failed save (E29, the control shows the old value, US-19 AC18); hotkey not active (E25 line, US-26 AC15); light and dark. Unticking a board or switching the backend asks nothing; afterwards one notice in SF1 E4 says how many day entries left the day (V7, US-19 AC8, AC9). The time limits and handoff limits are settings file only and have no row.

Review criterion: each tab fits without scrolling at the default text size; every range is visible in the control, written with `settings.range`.

### SF4 Capture box

Purpose: capture a task from any app (US-26, D8).

| Element | Text keys | Accessibility label |
|---|---|---|
| E1 title field, large (`type.title`) | `capture.placeholder` | `capture.title.aria` |
| E2 board pop-up (shown boards) | `capture.board` | label = text and value |
| E3 date picker (optional) | `capture.date`, `date.clear` | label = text |
| E4 duration pop-up (optional) | `capture.duration`, `duration.*` | label = text and value |
| E5 target line | `capture.target` | label = text |
| E6 default-board-not-available line | `capture.defaultGone` | label = text |
| E7 no-boards line with a Choose boards link | `capture.noBoards`, `common.chooseBoards` | label = text |
| E8 refusal line | `refuse.title.length`, `refuse.title.lineBreak`, `refuse.control` | label = text, announced |
| E9 saving state (spinner in E1, fields disabled) | `common.saving` | label = text |
| E10 failed-save line with Try again; the quarantine reason | `notice.failedWrite`, `reason.*`, `common.retry` | label = text |
| E11 hint | `capture.hint` | label = text |
| E12 close button (`icon.dismiss`), top right | none | `common.cancel` |

States: ready (within 1 second, E1 focused, E5 names the board, US-26 AC1); typing; empty title (Return does nothing, US-26 AC4); refused (E8, typed text stays, AC10, AC11); saving (E9, the box stays open until the result, ARCHITECTURE 14); saved (the box closes; the previous app has the focus again); failed (E10 with Try again, text kept, AC7, AC9); quarantined (E10 with `reason.quarantined`, Try again disabled until E1 changes, AC14); default board gone (E5 and E6, AC5); no boards shown (E7, saves nothing, AC6); no storage yet (before the first run ends, and in the V7 states): one line `capture.noStorage`, no Choose boards link, Return saves nothing; light and dark. Escape and E12 close the box, save nothing and give the focus back (AC17, AC18). A quadrant tag typed in the title stays text (AC12).

Review criterion: the box looks like a system panel (a floating panel of system materials); the target line is readable without moving the eyes from E1.

### SF5 Quit warning

Alert, `quit.title`, `quit.body` (one change), `quit.body.other` (more than one), `quit.body.day` or `quit.body.settings` (a day or settings change), buttons Quit (`quit.confirm`, destructive) and Cancel (`common.cancel`, default). Shown only when a failed write waits (US-49 AC9); quitting with armed entries does not ask (6.9). Labels = text. Light and dark. Review criterion: the body names the change that will be lost.

### SF6 Board or copy question

Alert, `copy.title`, `copy.body`, buttons It is a copy (`copy.isCopy`, default) and It is a board (`copy.isBoard`). The alert shows over SF1 or SF2 when Barry next opens it. Asked once per file; the answer is kept as a setting (US-49 AC11 to AC14, AD-14). Labels = text. Light and dark. Review criterion: the question names the board and the file.

### SF7 Day item editor

Popover with a title (`editor.quick.title`, `editor.rename.title`, `editor.move.title`, `editor.resize.title`), fields (`editor.field.title`, `editor.field.start`, `editor.field.length`, `editor.field.notes`) and one button (`editor.add`, `editor.save`, `editor.move`, `editor.set`). E1 title field, E2 start time field, E3 length stepper, E4 the button, E5 refusal line (`refuse.title.length`, `refuse.quick.limit`, `refuse.control`). E6 notes field (several lines), for a quick item. A quick item shows title, start, length and notes, for a new one and for an existing one (D54); Move to and Change length show only their own field. Labels = text. States: normal, refused (E5, value kept), saving (P5); light and dark. Review criterion: the popover points at the block it changes.

## 3. Widgets

Read from the widget snapshot `widget.json` (I4, AD-35); the widget never reads board files, the calendar or the photos. The look follows the system widget container (`containerBackground`), with `color.text.primary` and `color.text.secondary`; in tinted and clear desktop modes the text uses the system's widget accent rendering and markers keep their icons (`icon.overdue`), so nothing depends on colour.

| Family | Shows | Timeline | A tap opens | Empty and stale |
|---|---|---|---|---|
| W1 small | E1 focus task title (2 lines), E2 phase text (Focus or Break), E3 time left as a system timer text (`type.timer`); paused: `timer.paused` and the frozen time as static text; E4 updated text | a reload after each snapshot write; its own next entry at the next slot or timer boundary | `quadrant://task/<id>` of the focus task; `quadrant://home` without one | no focus task: `widget.small.noTask`; E5 `widget.noData` |
| W2 medium | E1 title `widget.medium.title`; E2 up to 3 next day items (time and title, board name for tasks), E3 updated text | same | a task: `quadrant://task/<id>`; a quick item or event: `quadrant://home` (U7) | none left: `widget.medium.empty`; E4 `widget.noData` |
| W3 large | E1 title `widget.large.title`; E2 up to 8 home tasks (title, board, date, overdue marker), E3 `widget.large.more`, E4 updated text | same | `quadrant://task/<id>`; a task without an id has no link (US-23 AC12) | none: `widget.large.empty`; E5 `widget.noData` |

Rules (US-23): the saved horizon applies, never the quick switch (AC7); shown boards only (AC8); a snapshot older than 1 hour shows `widget.updated` (AC9); one from before local midnight shows `widget.noData` (AC10); no snapshot shows `widget.noData` (AC6). An unknown or malformed id opens V1 Home and writes nothing (AC5, AC11). Accessibility: W1 reads `widget.timer.aria` (AC13); rows read their visible text. The time left is a system timer text, so its accessible name `widget.timer.aria` carries the minutes in words and need not contain the visible digits: this is the one exception to "the name contains the visible text" (full-r1 K37). Wireframes use the family sizes of section 7 (`size.widget.*`).

Review criterion: each family is readable at arm's length on the desktop in light, dark and tinted modes.

## 4. Notifications

Quadrant sends N1 to N3 with the sound off, once per cause (D36, 6.9, US-17 AC19, US-49 AC10), and N4 and N5 with sound, only for an item whose bell is on (D57). Stint sends every timer notification.

| Id | Trigger | Title key | Body key | Actions | Sound |
|---|---|---|---|---|---|
| N1 | an armed slot is missed (US-17 AC7, AC13) | `notif.missed.title` | `notif.missed.body` | a click opens SF1 at V4 | off |
| N2 | a start request while Stint is not installed (US-03 AC5, US-17 AC13) | `notif.stintMissing.title` | `notif.stintMissing.body` | a click opens SF1 at V4 | off |
| N3 | a request to Stint failed (US-03 AC5, US-33 AC5) | `notif.stintFailed.title` | `notif.stintFailed.body` | a click opens SF1 at V4 | off |
| N4 | an item with its bell on starts (US-56 AC2) | `notif.bell.start.title` | `notif.bell.start.body` | a click opens SF1 at V4 | on |
| N5 | an item with its bell on ends (US-56 AC3) | `notif.bell.end.title` | `notif.bell.end.body` | a click opens SF1 at V4 | on |

For N1 to N3 the sticky notice in SF1 E4 is the lasting record; the notification is only the nudge. The body holds the task title (U8).

## 5. Navigation

MB1 opens and closes SF1. In SF1 or SF2, the view switcher moves between V1, V2 and V4; a row or block opens V3, and Back returns; Done tasks opens V5. Open in window moves the whole view to SF2; closing SF2 returns to MB1 only. Settings… opens SF3; links in lines (`common.chooseBoards`, `common.openSettings`) open SF3 at the right tab. The hotkey opens SF4 from anywhere; Escape closes it, and Return closes it after a successful save. A widget tap opens SF1 (or SF2 when it is open) at V3 or V1. A notification click opens V4. Opening Quadrant again while it runs opens SF2 at the last view (V3). The first launch opens nothing by itself: a click on MB1 shows V1, ready to use (D51); V6 only finishes a first run that an older version left half way; V7 replaces the view content while there are no boards.

```mermaid
flowchart LR
  MB1[MB1 menu bar icon] -->|click| SF1[SF1 popover]
  SF1 -->|Open in window| SF2[SF2 window]
  SF2 -->|close| MB1
  SF1 --> V1[V1 Home]
  SF1 --> V2[V2 Matrix]
  SF1 --> V4[V4 My day]
  V1 -->|row| V3[V3 Item view]
  V2 -->|row| V3
  V4 -->|task block| V3
  V3 -->|Back| V2
  SF1 -->|Done tasks| V5[V5 Done tasks]
  V1 -->|Waiting on me: Task| SF4
  SF1 -->|Settings...| SF3[SF3 Settings]
  V4 -->|add, click or drag on the timeline, open, move, resize| SF7[SF7 Day item editor]
  HK((hotkey)) --> SF4[SF4 Capture box]
  W[W1 W2 W3 widgets] -->|quadrant://task/id| V3
  W -->|quadrant://home or unknown id| V1
  N[N1 to N5] --> V4
  FR((first run of an older version, half way)) -->|opens SF2| V6[V6 First run in SF2]
  V6 -->|Start, SF2 closes| MB1
  OA((open Quadrant again)) -->|last view| SF2
  SF1 -->|Quit with a failed write| SF5[SF5 Quit warning]
  SF1 -->|copy-like file found| SF6[SF6 Board or copy]
```

## 6. Patterns

- **P1 Task row.** R1 done control (`icon.open`, `icon.inProgress`, label `row.done.aria`); R2 title (`type.body`, two lines at most); R3 board name (`type.caption`, secondary); R4 due date (`row.due` or `row.noDate`, a click opens P3; label `row.date.aria`, or `row.date.none.aria` when there is no date); R5 overdue marker (`icon.overdue` in `color.overdue`; the date text stays `color.text.secondary`; label `row.overdue.aria`); R6 in-progress chip (`row.inProgress`); R7 saving marker (P5); R8 on-day chip (`icon.onDay`, `row.onDay`, label `row.onDay.aria`); R9 context menu: Open, Start focus now (`rowMenu.focusNow`, not on a done task), Mark as done, Move to (each quadrant and Unsorted), Send to my day or Take off my day, Send to Claude Code (only with an id), Change date…. A click on the row opens V3. The row's label reads title, board, date, markers, in that order (VoiceOver order). R1 is labelled `row.done.aria` with its state. A task of an unreadable board is read only on every surface (V1, V2, V3, V4 E14, SF4 as a target): its write controls are disabled, with the reason `board.unreadable`.
- **P2 Notice.** A card in SF1 E4: icon by kind (`icon.notice.error`, `.warning`, `.info`), the text, its actions, a dismiss button. Sticky kinds stay until dismissed or the cause is gone, as 6.9 says; outside change won and gate changed stay until seen, which means until the card was on screen in an open SF1 or SF2 for 2 seconds, not on a refresh (US-49 AC15, U10). A passing notice (`notice.entriesLeft.*`, `notice.stintSays`, `notice.duplicateId`, `notice.timerStopped`, `notice.boardGone`, `notice.movedToDay`, `notice.boardDeleted`, `waiting.notKept`) goes after 8 seconds counted only while its card is on screen in an open SF1 or SF2, or on the next view change; a passing notice raised while SF1 is closed (an untick in Settings, a background poll) waits for the next time a card can be seen. Every refusal, error or status line that appears after an action is announced to VoiceOver, and a disabled write control carries its reason in its help text and its accessible name (full-r1 K36). Each new notice is announced to VoiceOver (US-11 AC5, US-20 AC8). MB1 E2 shows while a sticky notice waits. The newest card is on top; more than three collapse into `notice.more.one` or `notice.more.other`; a click on it expands the stack in place (scrolling), each card with its actions. A sticky notice with actions is never collapsed while a passing notice shows.

  Notice kinds (ARCHITECTURE 3.2) and their texts:

  | Kind | Text key | Shown as |
  |---|---|---|
  | failedWrite | `notice.failedWrite`, `notice.failedDay`, `notice.failedSettings` | sticky card |
  | outsideChangeWon | `notice.outsideChange` | card, until seen |
  | gateChanged | `notice.gateChanged` | card, until seen |
  | conflictCopy | `notice.conflictCopy` | sticky card |
  | missedSlot | `notice.missedSlot` | sticky card |
  | stintMissing | `notice.stintMissing` | card, goes when Stint is back |
  | stintRequestFailed | `notice.stintFailed` | sticky card |
  | downloadTimeout | `board.offline` | V2 E5 board line, no card |
  | capacity | `board.capacity` | V2 E5 board line, no card |
  | stateReset | `notice.stateReset` | sticky card |
  | hotkeyNotRegistered | `notice.hotkey` | sticky card |
  | commandMissing | `notice.commandMissing`, `notice.commandNotTrusted` | sticky card |
  | newerVersion | `notice.newerVersion` | sticky card |
  | entriesLeftDay | `notice.entriesLeft.*` | passing card |
  | duplicateId | `notice.duplicateId` | passing card |
  | boardsListUnreadable | `notice.boardsListUnreadable` | sticky card |
  | stintStatusStale | `notice.stintStatusStale` | sticky card, goes when the status is fresh |
  | boardGone | `notice.boardGone` | passing card |
  | notificationsOff | `notice.notificationsOff` | sticky card |
  | movedToDay | `notice.movedToDay` | passing card |
  | boardDeleted | `notice.boardDeleted` | passing card |

  `notice.stintSays`, `notice.timerStopped` and `waiting.notKept` are passing cards outside the 3.2 kinds.
- **P3 Date in place.** A click on R4 opens a graphical date picker in a popover with `date.today` and `date.clear`; picking saves at once; the row moves to its new place within 200 ms and shows P5 until the save is confirmed (US-06).
- **P4 Drag and drop.** Rows drag between quadrant sections and the unsorted strip, and onto the day grid; day blocks drag to move and their bottom edge drags to resize, with snap. Every drag has a menu item (P1 R9, V4 E14) for VoiceOver (US-20 AC7); arming has the E14 items Arm focus, Disarm and Arm again (V1). In SF1, holding a dragged row over the My day segment for 0.5 seconds switches to V4 (U12). A drop where nothing changes writes nothing.
- **P5 Saving and failed save.** Every write shows `icon.saving` with `common.saving` beside the item until the backend confirms; nothing shows as saved before. A failure removes the saving marker, puts the item back where it was and adds a sticky `notice.failedWrite` (or `notice.failedDay`, `notice.failedSettings`) with Try again and Discard change (US-44, US-49 AC1). A retry whose change is already stored counts as saved (US-06 AC10, US-26 AC9). Undo instead of confirm: there is no confirmation before done; a mistaken done is restored in V5 (U2).
- **P6 Outside change.** Views update in place within 2 seconds, without stealing focus or scrolling. When the outside change won over Barry's change, `notice.outsideChange` names the task and the writer, or `notice.writer.unknown` (US-11 AC5, AC6).
- **P7 Time passing.** The views redraw at local midnight, on wake, on a time zone change and on a clock change (overdue markers, photo, horizon, quick items), without any action (US-01 AC8 to AC10, US-02 AC7, AC17, US-48 AC6).
- **P8 Unsaved edits.** An edit lives in the app model, not in the view, so closing SF1, detaching to SF2 and closing SF2 keep it (US-09 AC9, US-22 AC4, AC5). Only Escape or Discard drops it.
- **P9 Slow sources never block.** Weather and photo load after the first row is drawn; their places keep their last content or are left out (US-21 AC10).
- **P10 Popover and window.** The same views in both; both place the quadrants in a grid, SF1 with two columns; SF2 shows V3 beside the matrix when wide enough (`size.window.split`).
- **P11 Hidden-count line.** `icon.hidden` with the count, as a link in `color.accent`; a click is the quick switch: E2 of V2 changes to `horizon.chip.switched` with `icon.shown`, and the line changes to `horizon.switched`, whose click switches back. No line when nothing is hidden (C55). On Home it counts every task of the home quadrants that is not due today or overdue (US-48 AC5).
- **P12 A running timer.** One strip at the top of V4 (E2) and the time next to MB1; time left in minutes, rounded up, from Stint's status; the phase is a word, never only a colour. Quadrant draws no tomato for the timer (US-18 AC1).
- **P13 Destructive actions.** There is none on tasks (no delete). Deleting a board asks first (SF3 E32) and keeps its files in an archive folder. Take off my day, Remove quick item and Stop act at once, without a prompt, and can be redone by placing, adding or arming again. A move or resize that stops a running timer (ARCHITECTURE 3.4) does not ask either; a passing `notice.timerStopped` names the task (U13).

## 7. Design tokens

The look of the app is in [tokens.json](tokens.json) (NAT-19): 124 tokens. The code uses these names only. System values are used wherever macOS has one, so the look follows the system (accent colour, appearance, Increase Contrast, Reduce Transparency, Dynamic Type) and still stays the same from build to build. A summary:

| Token | Kind | Light | Dark | Used for |
|---|---|---|---|---|
| color.accent | colour | system accent | system accent | selection, primary action, links |
| color.background | colour | windowBackgroundColor | windowBackgroundColor | window and popover |
| color.surface | colour | controlBackgroundColor | controlBackgroundColor | quadrant sections, cards |
| color.text.primary | colour | labelColor | labelColor | titles, body |
| color.text.secondary | colour | secondaryLabelColor | secondaryLabelColor | board names, dates |
| color.overdue | colour | systemRed | systemRed | the overdue icon (icon.overdue) only |
| color.overlap | colour | systemOrange | systemOrange | overlap edge, with icon.overlap |
| color.arm.* | colour | systemRed, systemYellow, systemGreen, systemGray | same | tomato states, with their words |
| color.event | colour | systemPurple tint | systemPurple tint | calendar events |
| material.overPhoto | material | .regularMaterial | .regularMaterial | photo credit and Pomodoro button |
| type.body | type style | .body | .body | task titles |
| type.title | type style | .title3 | .title3 | headers, item title |
| type.caption | type style | .caption | .caption | board name, markers |
| type.timer | type style | .title2, monospaced digits | same | time left |
| space.m | spacing | 8 pt | 8 pt | gap between rows |
| space.xl | spacing | 16 pt | 16 pt | view margins |
| radius.card | corner radius | 8 pt | 8 pt | cards, quadrants |
| size.popover | size | 680 pt wide, 640 to 1000 pt high, as the screen allows | same | popover |
| color.quadrant.* | colour | red, purple, rose, blue, teal, green; grey for unsorted | same | header and border of a quadrant, with its name |
| color.weather.* | colour | a gradient per kind of weather | same | weather card |
| icon.bell, icon.bell.on | icon | bell, bell.fill | same | bell of a day item |
| size.hour | size | 48 pt | 48 pt | day grid hour |
| size.block.min | size | 22 pt | 22 pt | the least drawn height of a day block (4-V7) |
| motion.move | motion | 0.2 s | 0.2 s | a task changing place; none with Reduce Motion |
| icon.menubar | icon | square.grid.2x2 | square.grid.2x2 | menu bar |
| icon.done | icon | checkmark.circle.fill | checkmark.circle.fill | done control |
| icon.overdue | icon | exclamationmark.circle.fill | same | overdue marker |
| icon.overlap | icon | square.on.square | same | overlap marker |
| icon.arm | icon | quadrant.tomato (custom, U1) | same | tomato control |
| icon.arm.requested | icon | quadrant.tomato.fill with an ellipsis badge | same | tomato control, starting (U58) |
| icon.remove | icon | minus.circle | minus.circle | remove a subtask, link or note (4-V6) |

Two kinds beyond the template (size, motion) and one material are added; they are values the code would otherwise hold as literals (NAT-19). Contrast: text always uses the label colours (`color.text.*`); a system colour such as systemRed (about 3.6:1 on white) marks an icon only and never carries text, and markers are never colour alone. Reduce Transparency turns `material.overPhoto` solid. Reduce Motion turns `motion.*` off (US-20 AC3).

Reference screenshots (NAT-20) are made in step 6, one per surface and state of section 2, in light and dark, after the first build whose look the designer approves.

## 8. UI criteria mapping

Every criterion of the [macOS] stories (415), with the surface and element that satisfies it. "No visible element" marks a criterion on timing, files, requests or build settings: it is met by behaviour behind the named surface, not by an element.

| Criterion | Surface and element |
|---|---|
| US-01 AC1 | V1 Home: E4 task list, R2 title and R3 board name |
| US-01 AC2 | V1 Home: E4 task list order, R4 due date |
| US-01 AC3 | V1 Home: R5 overdue marker (icon.overdue, color.overdue, label row.overdue.aria) |
| US-01 AC4 | V1 Home: E4 task list (quadrants on Home from SF3 E12) |
| US-01 AC5 | V1 Home: E1 photo band, E2 weather tile, E6 nothing-urgent line |
| US-01 AC6 | V1 Home: E5 hidden-count line (E6 not shown) |
| US-01 AC7 | V1 Home: R6 in-progress chip, E4 order |
| US-01 AC8 | V1 Home: R5 overdue marker, redrawn at local midnight (P7) |
| US-01 AC9 | V1 Home: R5 overdue marker, redrawn on a time zone change (P7) |
| US-01 AC10 | V1 Home: R5 overdue marker, redrawn on wake (P7) |
| US-01 AC11 | V1 Home: E4 task list order (board order) |
| US-01 AC12 | V1 Home: E4 task list (shown boards only) |
| US-01 AC13 | V1 Home: E7 no-boards-shown line with the Choose boards link |
| US-01 AC14 | V1 Home: E4 rows, E5 hidden-count line |
| US-01 AC15 | V1 Home: E5 hidden-count line (quick switch), E4 rows |
| US-02 AC1 | V1 Home: E2 weather tile (now and today lines) |
| US-02 AC2 | V1 Home: E2 weather tile; no visible element for the request (network seam) |
| US-02 AC3 | V1 Home: E2 weather tile with the As-of line |
| US-02 AC4 | V1 Home: E2 weather tile hidden, E4 list as usual |
| US-02 AC5 | V1 Home: E1 photo band |
| US-02 AC6 | V1 Home: E1 photo band |
| US-02 AC7 | V1 Home: E1 photo band, redrawn at local midnight (P7) |
| US-02 AC8 | V1 Home: E1 photo band hidden, layout without photo |
| US-02 AC9 | V1 Home: E1 photo band with the Wikimedia credit |
| US-02 AC10 | V1 Home: E1 photo band (kept photo) |
| US-02 AC11 | V1 Home: E1 photo band |
| US-02 AC12 | V1 Home: E1 photo band hidden |
| US-02 AC13 | V1 Home: E2 weather tile; no visible element for the request |
| US-02 AC14 | V1 Home: E2 weather tile; no visible element for the request |
| US-02 AC15 | V1 Home: E2 weather tile with the As-of line |
| US-02 AC16 | V1 Home: E1 photo band; no visible element for the request |
| US-02 AC17 | V1 Home: E1 photo band, redrawn on a time zone change (P7) |
| US-02 AC18 | V1 Home: E1 photo with credit |
| US-02 AC19 | V1 Home: E1 photo |
| US-02 AC20 | V1 Home: E1 not drawn |
| US-02 AC21 | V1 Home: E1 keeps the last photo |
| US-02 AC22 | V1 Home: E2 weather card |
| US-03 AC1 | V1 Home: E3 Pomodoro button; V4 Day: E2 timer strip with timer.noTask; MB1 E3 timer text |
| US-03 AC2 | SF1 E3 more menu: menu.pomodoro |
| US-03 AC3 | V1 Home: E3 Pomodoro button (durations from SF3 E20) |
| US-03 AC4 | SF1 E4 notice stack: notice.stintSays (passing); the request is sent also while a timer runs |
| US-03 AC5 | SF1 E4 notice stack: notice.stintFailed and notice.stintMissing; N2 system notification |
| US-03 AC6 | V4 Day: E2 timer strip with timer.noTask; no notice |
| US-03 AC7 | SF1 E4 notice stack: notice.stintFailed |
| US-03 AC8 | V1 Home: E3 Pomodoro button; no visible element for the request form |
| US-04 AC1 | V2 Matrix: E3 quadrant sections, E4 unsorted strip |
| US-04 AC2 | V2 Matrix: E4 unsorted strip, R4 due date picker (P3) |
| US-04 AC3 | V2 Matrix: E1 board choice with All boards |
| US-04 AC4 | V2 Matrix: E3 quadrant section order, R4 due date |
| US-04 AC5 | V2 Matrix: R6 in-progress chip |
| US-04 AC6 | V2 Matrix: E3 quadrant sections (six) |
| US-04 AC7 | V2 Matrix: E3 rows, E6 hidden-count line |
| US-04 AC8 | V2 Matrix: E3 quadrant sections; timing, no extra element |
| US-04 AC9 | V2 Matrix: E3 one quadrant section, E4 unsorted strip |
| US-04 AC10 | V2 Matrix: E5 board state line board.unreadableLine |
| US-04 AC11 | V2 Matrix: E5 board state line board.unreadable; rows read only (P1 write controls disabled) |
| US-04 AC12 | V2 Matrix: E5 board state line board.capacity |
| US-04 AC13 | V2 Matrix: E5 board state line board.downloading |
| US-04 AC14 | V2 Matrix: E5 board state line board.offline with the Try again button |
| US-04 AC15 | V2 Matrix: E5 Try again, then board.downloading, then E3 rows |
| US-04 AC16 | V2 Matrix: E1 board choice, E3 quadrants |
| US-04 AC17 | V2 Matrix: layout grid (SF1) |
| US-04 AC18 | V2 Matrix: E3 quadrant with its own scroll |
| US-04 AC19 | V2 Matrix: E3 header |
| US-06 AC1 | V2 Matrix: R4 due date with the in-place date picker (P3), R7 saving marker |
| US-06 AC2 | V2 Matrix: R4 date picker No date button (date.clear) |
| US-06 AC3 | V3 Item: E5 due date picker |
| US-06 AC4 | V2 Matrix: R7 saving marker removed; SF1 E4 notice.failedWrite with Try again (P5) |
| US-06 AC5 | SF1 E4 notice.failedWrite: Try again (P5) |
| US-06 AC6 | SF1 E4 notice.outsideChange (P6); V2 Matrix R4 shows the stored date |
| US-06 AC7 | V2 Matrix: E6 hidden-count line |
| US-06 AC8 | V2 Matrix: R5 overdue marker |
| US-06 AC9 | SF1 E4 notice.failedWrite with reason.timeout and Try again (P5) |
| US-06 AC10 | V2 Matrix: R4 due date without R7; no notice |
| US-07 AC1 | V2 Matrix: drag of a row onto E3 quadrant section (P4), R7 saving marker |
| US-07 AC2 | V2 Matrix: R9 context menu Move to |
| US-07 AC3 | SF1 E4 notice.failedWrite with Try again (P5); row back in its quadrant |
| US-07 AC4 | SF1 E4 notice.outsideChange (P6) |
| US-07 AC5 | V2 Matrix: drag from E4 unsorted strip to E3 (P4) |
| US-07 AC6 | V2 Matrix: drop on its own quadrant, no R7 (P4) |
| US-07 AC7 | V2 Matrix: E3 section header shows the label from SF3 E12 |
| US-07 AC8 | V2 Matrix: drag onto E4 unsorted strip (P4), R7 saving marker |
| US-07 AC9 | V2 Matrix: R9 context menu Move to, Unsorted |
| US-08 AC1 | V2 Matrix: R1 done control, R7 saving marker |
| US-08 AC2 | V5 Done: E2 done rows |
| US-08 AC3 | V5 Done: E3 Restore button |
| US-08 AC4 | V5 Done: E3 Restore button hidden after the window |
| US-08 AC5 | V2 Matrix: R1 back to open; SF1 E4 notice.failedWrite with Try again |
| US-08 AC6 | SF1 E4 notice.boardGone |
| US-08 AC7 | V5 Done: E2 done rows (no horizon) |
| US-08 AC8 | SF1 E4 notice.outsideChange (P6) |
| US-08 AC9 | V5 Done: E2 done rows (once per id) |
| US-08 AC10 | V4 Day: E9 task block with E9 done marker, E10 tomato not armed |
| US-08 AC11 | V5 Done: E2 done rows (shown boards only) |
| US-08 AC12 | V2 Matrix: R1 done control; no visible element for the write path |
| US-09 AC1 | V3 Item: E2 to E13 (E13 added date as read-only text) |
| US-09 AC2 | V3 Item: E10 subtask check boxes |
| US-09 AC3 | V3 Item: E6 state control; V2 Matrix R6 in-progress chip |
| US-09 AC4 | V3 Item: E6 state control Done |
| US-09 AC5 | V3 Item: E7 board popup |
| US-09 AC6 | V3 Item: E7 board popup (shown boards only) |
| US-09 AC7 | V3 Item: no delete element anywhere (P1 R9 has none either) |
| US-09 AC8 | V3 Item: E13 added date hidden |
| US-09 AC9 | V3 Item: E4 description with E3 unsaved marker, kept in the app model (P8) |
| US-09 AC10 | V3 Item: E14 field refusal line refuse.title.length |
| US-09 AC11 | V3 Item: E4 description |
| US-09 AC12 | V3 Item: E14 refusal line refuse.description.length, typed value kept |
| US-09 AC13 | V3 Item: E14 refusal line refuse.title.lineBreak |
| US-09 AC14 | V3 Item: E14 refusal line refuse.links.scheme |
| US-09 AC15 | V3 Item: E15 conflict choice with item.conflict.mine and item.conflict.theirs |
| US-09 AC16 | V3 Item: E17 Send to Claude Code hidden for a task without an id |
| US-09 AC17 | V3 Item: E15 Keep my version |
| US-09 AC18 | V3 Item: E15 Use the other version |
| US-09 AC19 | V3 Item: E2 title field, Return saves, E3 unsaved marker gone |
| US-09 AC20 | V3 Item: E12 notes field, E3 unsaved marker (icon.unsaved and text Unsaved) |
| US-09 AC21 | V3 Item: E2 title field, Escape reverts, E3 gone |
| US-09 AC22 | V3 Item: E4 description, Command-Return saves |
| US-09 AC23 | V3 Item: E9 duration popup saves at once, no E3 |
| US-09 AC24 | V3 Item: E10, E11, E12 entry edited in place, Return saves, Escape cancels |
| US-09 AC25 | V3 Item: E10, E11, E12 remove buttons (item.removeSubtask, item.removeLink, item.removeNote) |
| US-09 AC26 | V3 Item: E20 On my day |
| US-09 AC27 | V3 Item: E20 On my day |
| US-09 AC28 | V3 Item: E20 On my day, E16 Send to my day |
| US-09 AC29 | V3 Item: E20 not shown |
| US-10 AC1 | V3 Item: E17 Send to Claude Code; no visible element for the paste |
| US-10 AC2 | V3 Item: E17 Send to Claude Code; pasted text (I7), no app element |
| US-10 AC3 | V3 Item: E17 busy state item.sendToClaude.busy, disabled while busy |
| US-10 AC4 | V3 Item: E18 handoff error line handoff.error.noStart and handoff.clipboard |
| US-10 AC5 | V3 Item: E18 handoff error line handoff.error.length and handoff.clipboard |
| US-10 AC6 | V3 Item: E18 handoff error line handoff.error.permission and handoff.clipboard |
| US-10 AC7 | V3 Item: E18 handoff error line handoff.error.notFront and handoff.clipboard |
| US-10 AC8 | V3 Item: E18 handoff.clipboard says 2 minutes; no visible element for the clear |
| US-10 AC9 | V2 Matrix: row leaves within 2 seconds (P6 outside change) |
| US-10 AC10 | no visible element (pasteboard rule); V3 E18 handoff.clipboard |
| US-10 AC11 | no visible element (cleaning of the pasted text, I7) |
| US-10 AC12 | no visible element (launch configuration, I7) |
| US-10 AC13 | no visible element (files of I7) |
| US-10 AC14 | V3 Item: E17 hidden; P1 R9 Send to Claude Code hidden |
| US-10 AC15 | no visible element (text of exactly 8,000 characters is pasted, no E18) |
| US-10 AC16 | V3 Item: E17 Send to Claude Code |
| US-10 AC17 | V3 Item: E17 Send to Claude Code |
| US-10 AC18 | V3 Item: E18 handoff error (handoff.error.folder) |
| US-10 AC19 | V3 Item: E18 handoff error (handoff.error.trust) |
| US-11 AC1 | V2 Matrix: E3 rows update (P6) |
| US-11 AC2 | V2 Matrix: E3 rows update at the poll (P6) |
| US-11 AC3 | SF1 E2 refresh button and SF1 E3 more menu Refresh |
| US-11 AC4 | V2 Matrix: E3 rows update; timing, no extra element |
| US-11 AC5 | SF1 E4 notice.outsideChange naming the writer, announced to VoiceOver (P2) |
| US-11 AC6 | SF1 E4 notice.outsideChange with notice.writer.unknown |
| US-11 AC7 | no visible element (event log) |
| US-11 AC8 | V2 Matrix: E3 rows; V3 Item: E2 typed text kept (P8) |
| US-11 AC9 | V2 Matrix: E3 rows |
| US-11 AC10 | V2 Matrix: E5 board state line board.unreadableLine |
| US-11 AC11 | V2 Matrix: E3 rows after wake |
| US-12 AC1 | V4 Day: E8 event block with its calendar name |
| US-12 AC2 | V4 Day: E8 event blocks with calendar names |
| US-12 AC3 | V4 Day: E7 grid without E8 (setting SF3 E17) |
| US-12 AC4 | V4 Day: E8 event blocks back, E9 task block stays |
| US-12 AC5 | V4 Day: E4 calendar-off line |
| US-12 AC6 | V4 Day: E5 calendar-gone line |
| US-12 AC7 | V4 Day: E8 event block appears |
| US-12 AC8 | V4 Day: E9 task block (no horizon) |
| US-13 AC1 | P1 R9 Send to my day; V4 Day E9 task block; V2 Matrix R8 on-day chip |
| US-13 AC2 | V3 Item: E16 Send to my day; V2 Matrix R8 on-day chip |
| US-13 AC3 | drag of a row from V2 onto V4 E7 grid (P4; in SF2 side by side, in SF1 by hovering the My day tab) |
| US-13 AC4 | V4 Day: E9 task block after E12 quick item |
| US-13 AC5 | V4 Day: E1 date header with previous, next and Today |
| US-13 AC6 | SF1 E4 notice.failedDay with Try again (P5) |
| US-13 AC7 | V4 Day: E9 task block after E8 event |
| US-13 AC8 | V4 Day: E9 task block (one entry) |
| US-13 AC9 | V4 Day: E9 task block at 03:00 (DST) |
| US-13 AC10 | V4 Day: E9 task block with its board name |
| US-13 AC11 | V4 Day: E14 context menu Take off my day |
| US-13 AC12 | V4 Day: E14 Take off my day; V4 E2 timer strip clears |
| US-13 AC13 | V4 Day: E9 task block cut at midnight |
| US-13 AC14 | V4 Day: E9 task block with E11 overlap marker |
| US-14 AC1 | V4 Day: E13 Add quick item, SF7 editor; E12 quick item block |
| US-14 AC2 | V4 Day: E12 gone after midnight |
| US-14 AC3 | V4 Day: E12 quick item block with E10 tomato, armed |
| US-14 AC4 | SF7 E5 refusal line refuse.quick.limit |
| US-14 AC5 | V4 Day: E12 quick item block on 22 Dec |
| US-14 AC6 | V4 Day: E12 quick item block |
| US-14 AC7 | V4 Day: E12 quick item block |
| US-14 AC8 | SF7 E5 refusal line refuse.title.length |
| US-14 AC9 | SF1 E4 notice.failedDay with Try again (P5) |
| US-14 AC10 | V4 Day: E14 context menu Remove |
| US-14 AC11 | V4 Day: E12 quick item, SF7 editor |
| US-14 AC12 | SF7 E5 refusal line refuse.title.length |
| US-14 AC13 | V4 Day: E7 time grid, SF7 editor |
| US-14 AC14 | V4 Day: E7 time grid, SF7 editor |
| US-14 AC15 | V4 Day: E12 quick item, SF7 editor |
| US-14 AC16 | SF7 editor: E6 notes |
| US-14 AC17 | V4 Day: E7 time grid, SF7 editor |
| US-15 AC1 | V4 Day: E15 move drag with snap |
| US-15 AC2 | V4 Day: E15 resize edge |
| US-15 AC3 | V4 Day: E15 resize edge at the minimum length |
| US-15 AC4 | V4 Day: E9 task block (placing rule) |
| US-15 AC5 | V4 Day: E14 Move to…, SF7 editor |
| US-15 AC6 | V4 Day: E14 Change length…, SF7 editor |
| US-15 AC7 | V4 Day: E11 overlap marker (icon.overlap, color.overlap, day.overlap text) |
| US-15 AC8 | V4 Day: no E11 for touching items |
| US-15 AC9 | V4 Day: E11 overlap marker in the block label (day.overlap.aria) |
| US-15 AC10 | V4 Day: E15 move drag with snap |
| US-15 AC11 | V4 Day: E10 tomato armed after the move |
| US-15 AC12 | V4 Day: E9 task block cut at midnight |
| US-15 AC13 | V4 Day: E9 back in place; SF1 E4 notice.failedDay with Try again |
| US-15 AC14 | V4 Day: E11 on E9 and on E8 event block |
| US-15 AC15 | V4 Day: E14 Move to…, SF7 editor; SF1 E4 notice stack: notice.movedToDay |
| US-15 AC16 | V4 Day: E9 task block; no notice |
| US-17 AC1 | V4 Day: E10 tomato control (compact on a block under 30 minutes) or E14 Arm focus, armed state |
| US-17 AC2 | V4 Day: E10 running state; no visible element for the request |
| US-17 AC3 | V4 Day: E10 on E9 task blocks and E12 quick item blocks, not on E8 events |
| US-17 AC4 | V4 Day: E10 running; request form not visible |
| US-17 AC5 | V4 Day: E10 running; request form not visible |
| US-17 AC6 | V4 Day: E10 running after wake |
| US-17 AC7 | V4 Day: E10 missed; SF1 E4 notice.missedSlot; N1 |
| US-17 AC8 | V4 Day: E10 tomato control, running at once |
| US-17 AC9 | V4 Day: E10 waiting state, no notice |
| US-17 AC10 | V4 Day: E10 running |
| US-17 AC11 | V4 Day: E10 missed |
| US-17 AC12 | V4 Day: E10 waiting; E2 timer strip shows the Pomodoro |
| US-17 AC13 | V4 Day: E10 missed; SF1 E4 notice.stintFailed and notice.stintMissing; N2 |
| US-17 AC14 | V4 Day: E10 missed |
| US-17 AC15 | V4 Day: E10 missed; E2 timer strip shows timer.paused |
| US-17 AC16 | V4 Day: E10 running for A, waiting for B |
| US-17 AC17 | V4 Day: E10 running; E2 timer strip shows Break |
| US-17 AC18 | V4 Day: E10 running, no notice |
| US-17 AC19 | no Quadrant notification (N1 to N3 only) |
| US-17 AC20 | V4 Day: E10 running; request form not visible |
| US-17 AC21 | V4 Day: E9 task block keeps its wall-clock time, E10 armed |
| US-17 AC22 | V4 Day: E10 running at launch |
| US-17 AC23 | V4 Day: E10 missed with Stint contract v1 |
| US-18 AC1 | V4 Day: E2 timer strip (time left, Focus text); MB1 E3 timer text; no tomato drawn |
| US-18 AC2 | V4 Day: E2 timer strip with Break text |
| US-18 AC3 | V4 Day: E2 timer strip label timer.aria |
| US-18 AC4 | V4 Day: E2 timer strip with timer.paused; MB1 shows Paused |
| US-18 AC5 | V4 Day: E2 timer strip with timer.noTask |
| US-18 AC6 | V4 Day: E2 timer strip with the task title |
| US-18 AC7 | V4 Day: E3 Stint-missing line in place of E2 |
| US-18 AC8 | SF1 E4 notice.stintFailed with request.status |
| US-18 AC9 | V4 Day: E2 time left; MB1 E3 |
| US-18 AC10 | V4 Day: E2 timer strip gone; MB1 back to E1 |
| US-18 AC11 | V4 Day: E2 timer strip not shown |
| US-19 AC1 | SF3 Quadrants: E12 label field; V2 E3 section header |
| US-19 AC2 | SF3 Capture: E25 hotkey recorder, E28 refusal line settings.refuse.hotkey |
| US-19 AC3 | SF3 Home: E14 weather place, E28 settings.refuse.place |
| US-19 AC4 | SF3 Home: E16 album, E28 settings.refuse.album |
| US-19 AC5 | SF3 all rows; no visible element for the board files |
| US-19 AC6 | SF3 all tabs show the defaults |
| US-19 AC7 | SF3 Quadrants: E13 Add quadrant, E12 Stored as column shows #waiting-on |
| US-19 AC8 | SF3 Boards: E11 board ticks; SF1 E4 notice.entriesLeft.untick.one |
| US-19 AC9 | SF3 Boards: E7 storage backend; SF1 E4 notice.entriesLeft.backend.one |
| US-19 AC10 | SF3 Boards: E7, E28 settings.refuse.switch |
| US-19 AC11 | SF3 Day and focus: E19, E28 settings.refuse.range |
| US-19 AC12 | SF3 Quadrants: E13, E28 settings.refuse.quadrantMax |
| US-19 AC13 | SF3 Day and focus: E22, E28 settings.refuse.break |
| US-19 AC14 | SF3 Quadrants: E12 On Home, E28 settings.refuse.home |
| US-19 AC15 | SF3 Quadrants: E13 Remove quadrant; V2 E4 unsorted strip |
| US-19 AC16 | SF3 Boards: E11 board ticks; V4 Day unchanged |
| US-19 AC17 | SF3 Boards: E10 Stint command, E28 settings.refuse.untrusted |
| US-19 AC18 | SF3 General: E2 Appearance; E29 failed-save line with Try again |
| US-19 AC19 | SF3 Boards: E9 KB write command |
| US-19 AC20 | SF3 Boards: E9, E28 settings.refuse.untrusted |
| US-19 AC21 | SF3 Boards: E7 storage backend (after SF1 E4 Discard change) |
| US-19 AC22 | SF3 Quadrants: E30; V2 layout (SF2 one column, SF1 two) |
| US-19 AC23 | V2 layout (SF2 grid of two columns, the default) |
| US-19 AC24 | SF3 Boards: E33 folder for Claude Code |
| US-19 AC25 | SF3 Home: E34 waiting-on-me list; V1 E8 |
| US-19 AC26 | SF3 Home: E34 waiting-on-me list, E28 refusal |
| US-20 AC1 | every surface: tokens in their dark values (section 7) |
| US-20 AC2 | SF3 General: E2 Appearance; every surface in light values |
| US-20 AC3 | V2 Matrix: E3 rows move without motion.move under Reduce Motion |
| US-20 AC4 | every element table of section 2 (label column) |
| US-20 AC5 | V2 Matrix: R2 title in type.body (Dynamic Type) |
| US-20 AC6 | R5, R6, R7, V4 E11, V4 E10 state texts (icon.arm.requested for starting), V2 E5 board.downloading: each has an icon and a text |
| US-20 AC7 | P1 R9 Move to, Send to my day, Take off my day; V4 E14 Move to…, Change length…, Arm focus, Disarm, Arm again |
| US-20 AC8 | SF1 E4 notice stack, announced to VoiceOver (P2) |
| US-20 AC9 | each surface's review criterion in section 2 |
| US-20 AC10 | every surface: follows the system appearance live |
| US-20 AC11 | V4 Day: E10 tomato labels arm.*.aria |
| US-20 AC12 | V3 Item: E14 refusal line announced to VoiceOver |
| US-20 AC13 | no visible element (code scan of the UI code against tokens.json, section 7) |
| US-20 AC14 | no visible element (reference screenshots, section 7) |
| US-21 AC1 | MB1 E1 menu bar icon; no Dock icon (activation policy accessory) |
| US-21 AC2 | MB1 E1 click opens SF1 with the first row clickable; timing |
| US-21 AC3 | SF1 first row; timing |
| US-21 AC4 | SF3 General: E3 Open Quadrant at login, off |
| US-21 AC5 | SF3 General: E3 Open Quadrant at login |
| US-21 AC6 | SF1 E5 loading state |
| US-21 AC7 | no visible element (idle cost) |
| US-21 AC8 | no visible element (idle cost); MB1 E3 timer text updates once a minute |
| US-21 AC9 | no visible element (build settings) |
| US-21 AC10 | SF1 first row; V1 E1 and E2 drawn later (P9) |
| US-22 AC1 | SF1 E3 more menu Open in window; SF2 window |
| US-22 AC2 | SF2 close button; MB1 only |
| US-22 AC3 | SF2 frame from the settings file |
| US-22 AC4 | SF2 hosts V3 with E2 typed title (P8) |
| US-22 AC5 | SF1 hosts V3 with E2 typed title (P8) |
| US-22 AC6 | SF2 frame from the settings file |
| US-23 AC1 | W3 large: E2 task rows |
| US-23 AC2 | W1 small: E1 task, E2 phase text, E3 timer text |
| US-23 AC3 | W2 medium: E2 day item rows |
| US-23 AC4 | W3 large: E2 row link quadrant://task/<id>; opens SF1 with V3 |
| US-23 AC5 | W3 large: E2 row link; app opens V1 Home |
| US-23 AC6 | W1, W2, W3: E5 or E4 no-data text widget.noData |
| US-23 AC7 | W3 large: E2 rows (saved horizon) |
| US-23 AC8 | W1 to W3: rows of shown boards only |
| US-23 AC9 | W1 to W3: updated-at text widget.updated |
| US-23 AC10 | W1 to W3: no-data text |
| US-23 AC11 | no visible element; app opens V1 Home |
| US-23 AC12 | W3 large: E2 row without a link |
| US-23 AC13 | W1 small: accessibility label widget.timer.aria |
| US-26 AC1 | SF4 capture box: E1 title field ready, E5 target line |
| US-26 AC2 | SF4 capture box: E1, Return saves, box closes |
| US-26 AC3 | SF4 capture box: E2 board, E3 date, E4 duration |
| US-26 AC4 | SF4 capture box: Return with an empty E1 does nothing |
| US-26 AC5 | SF4 capture box: E5 target line with board B and Unsorted, E6 default-gone line |
| US-26 AC6 | SF4 capture box: E7 no-boards line with the Choose boards link |
| US-26 AC7 | SF4 capture box: E10 failed-save line with Try again, E1 keeps the text |
| US-26 AC8 | SF4 capture box: E2 board popup (shown boards only) |
| US-26 AC9 | SF4 capture box: E10 Try again |
| US-26 AC10 | SF4 capture box: E8 refusal line refuse.title.length |
| US-26 AC11 | SF4 capture box: E8 refusal line refuse.title.lineBreak |
| US-26 AC12 | SF4 capture box: E5 target line keeps the default quadrant |
| US-26 AC13 | SF1 E4 notice.gateChanged with the stored text; MB1 E2 mark |
| US-26 AC14 | SF4 capture box: E10 line reason.quarantined, Try again disabled until E1 changes |
| US-26 AC15 | SF1 E4 notice.hotkey; SF3 Capture: E25 not-active line |
| US-26 AC16 | no visible element (privacy of files) |
| US-26 AC17 | SF4 capture box: Escape closes, focus returns |
| US-26 AC18 | SF4 capture box: E12 close button |
| US-33 AC1 | V4 Day: E2 timer strip Stop; E10 tomato not armed |
| US-33 AC2 | V4 Day: E10 tomato control, click while armed, or E14 Disarm |
| US-33 AC3 | V4 Day: E2 timer strip Stop (timer without a task) |
| US-33 AC4 | V4 Day: E2 timer strip has no pause control |
| US-33 AC5 | SF1 E4 notice.stintFailed with request.stop; V4 E10 running |
| US-33 AC6 | V4 Day: E10 tomato control, click while waiting |
| US-33 AC7 | V4 Day: E10 tomato control, click after a stop |
| US-33 AC8 | SF1 E4 notice.stintFailed and notice.stintMissing |
| US-37 AC1 | SF3 Boards: E7 storage, E8 folder; then V2 Matrix |
| US-37 AC2 | SF3 Boards: E7 storage, E28 refusal line first.notKB |
| US-37 AC3 | SF3 Boards: E7 storage unchanged after Cancel in the folder panel |
| US-37 AC4 | SF3 Boards: E7 storage, E8 folder |
| US-37 AC5 | SF1 opens at V1; V2 E1 board choice |
| US-37 AC6 | SF3 Day and focus: E17 calendar, E18 calendars |
| US-37 AC7 | V4 Day: E4 calendar-off line |
| US-37 AC8 | V7 Storage: E2 folder-gone line with Choose folder again |
| US-37 AC9 | V7 Storage: E3 iCloud-off line with Choose folder again |
| US-37 AC10 | SF1 E5 loading state, then V1 rows |
| US-37 AC11 | no visible element (file access) |
| US-37 AC12 | V1 Home: E1 photo band hidden |
| US-37 AC13 | SF3 Boards: E9 KB write command |
| US-37 AC14 | SF3 Boards: E7 storage, E28 refusal line settings.refuse.untrusted |
| US-37 AC15 | V7 Storage: E1 no-boards state |
| US-37 AC16 | SF1 E5 loading state |
| US-37 AC17 | SF1 E4 notice stack: notice.boardsListUnreadable |
| US-37 AC18 | SF1 opens at V1; V2 E1 board choice |
| US-37 AC19 | SF3 Boards: E7 storage |
| US-48 AC1 | V2 Matrix: E6 hidden-count line horizon.hidden.other |
| US-48 AC2 | V2 Matrix: E6 hidden-count line click (quick switch), E2 chip All dates |
| US-48 AC3 | V2 Matrix: E6 and E2 back to the saved horizon |
| US-48 AC4 | V2 Matrix: E6 horizon.switched click |
| US-48 AC5 | V1 Home: E5 hidden-count line horizon.hidden.other |
| US-48 AC6 | V2 Matrix: E3 rows and E6 count, redrawn at midnight (P7) |
| US-48 AC7 | V2 Matrix: E6 hidden-count line |
| US-48 AC8 | V2 Matrix: no E6 line |
| US-49 AC1 | SF1 E4 notice.failedWrite stays; MB1 E2 notice mark |
| US-49 AC2 | SF1 E4 notice.conflictCopy with Show in Finder |
| US-49 AC3 | SF1 E4 notice.missedSlot |
| US-49 AC4 | SF1 E4 notice.stintFailed stays until dismissed |
| US-49 AC5 | SF1 E4 notice.stintMissing goes |
| US-49 AC6 | MB1 E1 label menubar.notices.other.aria |
| US-49 AC7 | SF1 E4 dismiss button; MB1 E2 mark gone |
| US-49 AC8 | SF1 E4 notice.conflictCopy goes |
| US-49 AC9 | SF5 quit alert |
| US-49 AC10 | N1 missed-slot notification, sound off |
| US-49 AC11 | SF6 board-or-copy alert |
| US-49 AC12 | SF6 It is a copy; SF1 E4 notice.conflictCopy |
| US-49 AC13 | SF6 It is a board; V2 E1 board choice lists it |
| US-49 AC14 | no visible element (setting kept); SF6 not shown again |
| US-49 AC15 | SF1 E4 notice.outsideChange stays until seen |
| US-55 AC1 | V1 and V2: row menu (rowMenu.focusNow) |
| US-55 AC2 | V3 Item: E21 Start focus now |
| US-55 AC3 | V4 Day: E14 Start focus now |
| US-55 AC4 | SF1 E4 notice stack: notice.stintSays |
| US-55 AC5 | SF1 E4 notice stack: notice.stintFailed |
| US-55 AC6 | V3 Item: E21 not shown |
| US-56 AC1 | V4 Day: E16 bell |
| US-56 AC2 | N4 bell start |
| US-56 AC3 | N5 bell end |
| US-56 AC4 | V4 Day: E16 bell |
| US-56 AC5 | N4, N5 bell notifications |
| US-56 AC6 | V4 Day: E16 bell; N4 |
| US-56 AC7 | V4 Day: E16 bell |
| US-56 AC8 | SF1 E4 notice stack: notice.notificationsOff |
| US-56 AC9 | V4 Day: E16 bell (bell.on.aria) |
| US-57 AC1 | V1 Home: E8 Waiting on me |
| US-57 AC2 | V1 Home: E8 Waiting on me |
| US-57 AC3 | V1 Home: E8 Waiting on me |
| US-57 AC4 | V1 Home: E8 Waiting on me; SF4 Capture |
| US-57 AC5 | V1 Home: E8 Waiting on me |
| US-57 AC6 | V1 Home: E8 Waiting on me |
| US-57 AC7 | V1 Home: E8 Waiting on me |
| US-57 AC8 | V1 Home: E8 Waiting on me |
| US-57 AC9 | V1 Home: E8 Waiting on me |
| US-57 AC10 | V1 Home: E8 not shown |
| US-57 AC11 | V1 Home: E8 not shown |
| US-57 AC12 | V1 Home: E8 Waiting on me; waiting.notKept |
| US-58 AC1 | SF3 Boards: E31 new board |
| US-58 AC2 | SF3 Boards: E32 delete button, E32 alert; SF1 E4: notice.boardDeleted |
| US-58 AC3 | SF3 Boards: E32 settings.boards.open.other |
| US-58 AC4 | SF3 Boards: E32 alert |
| US-58 AC5 | SF3 Boards: E31, E28 refusal |
| US-58 AC6 | SF3 Boards: E32 settings.boards.last |
| US-58 AC7 | SF3 Boards: E32 alert, settings.boards.failed |
| US-58 AC8 | SF3 Boards: E31, settings.boards.failed |

Criteria of [Core] stories that the app shows:

| Criterion | Surface and element |
|---|---|
| US-41 AC9 | SF3 Quadrants: E12 label field, E28 refusal line settings.refuse.quadrantLabel |
| US-41 AC10 | SF3 Quadrants: E13, E28 refusal line settings.refuse.quadrantMax |
| US-44 AC11 | SF1 E4 notice.failedWrite with Discard change (P5) |
