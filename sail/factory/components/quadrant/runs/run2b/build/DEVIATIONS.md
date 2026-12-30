# Deviations

Each entry: what differs from the inputs, why, and the effect.

| Id | Deviation | Reason | Effect |
|---|---|---|---|
| D1 | The E1 test variables (`QUADRANT_STATE_DIR`, `QUADRANT_NOW`, `QUADRANT_CLOCK`, `QUADRANT_STINT_STATUS`, `QUADRANT_CALENDAR_FIXTURE`) are honoured in the release build too, not only in debug and test builds. | build.yaml places the release CLI at APP_CLI and the finish line tests that binary with these variables. | A user who sets these variables changes where focus reads. They are named for tests and unlikely to be set by accident. |
| D2 | The folder backend (FolderStore, phase 3) is built and selectable with `focus backend set folder`. | The same engine serves the KB stand-in and the contract suite needs a second backend. | More than run 1 asked; it passes the same contract cases. |
| D3 | JSON key names of `settings.json` and `day.json` are chosen by this build (docs/FILE-FORMAT.md). | The specification names the settings and fields but gives no key names. | The app (later run) must use the same keys; readers accept common aliases. |
| D4 | The stand-in script formats (`stint-script.json`, `kb-script.json`) are this build's own; the KB stand-in finds its KB through `KB_DIR`, else the `folder` in settings.json. | E2 describes behaviour, not the file format. | Documented in docs/FILE-FORMAT.md. |
| D5 | `focus start` for a slot of today that already ended: exit 4, class `notPlanned`, own message. | COMMANDS 2.13 has no row for it and texts.json has no text. | Message: "The slot of <id> today is over. Plan it again: focus plan <id>". |
| D6 | Option pairs that exclude each other (`--due` and `--clear-due`, `<date>` and `--clear-due`, `--quadrant` and `--board`, `--write-command` with `folder`) give exit 1 with own detail texts. | texts.json has no detail text for these. | Exit code as specified; wording is new. |
| D7 | The 327 Gherkin scenarios of the in-scope stories are not executed as feature files (BDD-02 to BDD-04, DOD-03). | No feature runner was built within this run's budget; the behaviours are covered by hand-written tests. | The number of acceptance criteria without a one-to-one test is not known; by DOD-03 they count as not met. |
| D8 | JSON output is written by an own ordered writer; `boards.json` is read with an order-keeping parser on top of JSONSerialization (REUSE-02). | The output field order is part of the contract (U57, I2). | Inputs are still validated by JSONSerialization first. |
| D9 | `focus day` shows derived arm states (a running entry whose timer Stint no longer shows is `ended`; an armed or waiting entry past its slot is `missed`) without storing them; the scheduler (`ArmEngine.tick`) runs only in tests. | The scheduler belongs to the app, which is not in run 1. | Stored arm states change when a command touches the entry. |
| D10 | Mutation score not measured; static analysis is the Swift 6 compiler with complete concurrency checking (0 warnings), no other linter. | build.yaml: mutation score not measured in run 1. | NFR-09 partly measured. |
| D11 | The CLI is not sandboxed and carries no entitlements (NAT-10 targets the app; ADR-001). | The CLI runs from the terminal and reads the files the user names. | SECURITY-SCAN.md lists entitlements as none. |
| D12 | Board locks are files in `$TMPDIR/quadrant-locks/<sha of the board path>.lock`, shared by focus and the KB stand-in. | The specification asks for a per-board lock but does not place it. | Locks never touch the board folder (iCloud sync stays clean). |
| D13 | The store API is synchronous, not `async`. | The CLI is one-shot and every call is file or process bound; strict concurrency stays simple. | The app (later run) may wrap it in actors. |
| D14 | A KB write command answer of exit 4 that reaches focus gets the message "The KB write command refused the <field> as not valid." | focus checks every field before writing, so this only appears when the KB's own rules are stricter; no text exists for it. | Class `invalid` and the field are as specified. |
| D15 | `focus state`, `focus move` and `focus due` that change nothing print `done.unchanged`. | COMMANDS 2.8 lists repeat lines only for add, done and restore; `done.unchanged` is the general one. | Exit 0 as specified. |
| D16 | An extra word after a command that has no subcommands is reported as "There is no option <word>." | texts.json has no "unexpected argument" text. | Exit 1. |
| D17 | Two open copies of one id that differ, on the KB backend: no new id is written; both are listed with a notice that names both boards. | FD14: US-38 AC7 is left out on the KB backend and I5 stays unchanged, so focus sends no id field. | The folder backend (phase 3) gives the new id in its own engine. |
| D18 | A requested entry Stint never saw gets the notice "Stint never received the start request for <id>; the slot on <date> is marked missed. Start it again with: focus start <id>" (kind `requestNotSeen`) and the I13 event `slotMissed`. | FD19 asks for a notice; texts.json has no text for it. | Exit 0; the entry shows `arm` missed and is never requested again on its own. |

## Run 2: the app

| Id | Deviation | Reason | Effect |
|---|---|---|---|
| D19 | The menu bar item is an `NSStatusItem` with an `NSPopover`, not SwiftUI's `MenuBarExtra`. | `MenuBarExtra` gives no control over the accessible name per state, a right click menu, or opening the popover from a link or a notice. | Looks and behaves like a menu bar extra (NAT-01). |
| D20 | The seam variables work in the release build of the app too. | As D1: the finish line tests the signed bundle. | With `QUADRANT_STATE_DIR` set the app touches nothing outside its fixtures. |
| D21 | The app writes tasks by running the bundled `focus`, on the folder backend too. | AD-07 asks this for the KB backend; one way for both keeps one writer. | The folder backend in the app is phase 3 and was only checked by own tests. |
| D22 | Three hidden options of `focus edit` (`--set-notes`, `--set-links`, `--set-subtasks`). | The item view changes, removes and reorders lines; the contract has no option for it, and no new visible option was allowed. | Not in the help; EXTEND-NOTES.md. |
| D23 | The tomato of the arm control is drawn in code, not an asset symbol. | SwiftPM builds no asset catalogue without Xcode, and SF Symbols has no tomato. | Same shapes and states; the colour is a token. |
| D24 | Matrix and My day are not shown side by side in the window. A task dragged over "My day" in the switcher opens the day view under the drag. "Send to my day" and the menus do the same without dragging. | SURFACES shows one main view at a time in both surfaces. | One extra moment in the drag. |
| D25 | The first run does not show the text `first.noKB` as a step of its own; the choice "Use iCloud Drive folder" stands next to "Choose folder" on every step. | The text assumes a refusal the panel does not report as such. | No choice is missing. |
| D26 | A card of a failed change has Try again and Discard change, but no close button. | Closing it would hide a change that is not stored. | The card goes when the change is stored or discarded. |
| D27 | No reference screenshots are compared (NAT-20, US-20 AC14, the manual look criterion US-20 AC9). | No approved reference images are among the inputs. | Light and dark were looked at by hand in the popover, the window, the settings window and the capture box. |
| D28 | The names of the standard menus (Edit, View, Window) and the window shortcuts are not in texts.json; the macOS names are used. | They show only while a window is open. | Standard wording. |
| D29 | Not sandboxed, although NAT-10 asks it. | ADR-001, accepted by the owner (D45): the app runs the KB write command, Stint and `focus`. | Hardened runtime on; entitlements in SECURITY-SCAN.md. |
| D30 | The Gherkin files are not run by a feature runner in this build either. | The black box suite does that; own tests call the model. | TRACEABILITY.md names the criteria without an own test. |
| D31 | A task changed by another program is named with the label of the event log, for example "cli:claude-code". | texts.json gives `{writer}` no other form. | The prefix shows. |
| D32 | "1 notices wait" is what VoiceOver says for one notice while a timer runs. A paused timer with notices shows the mark, but its name does not count the notices. | texts.json has a form for one notice without a timer, not with one, and no form for a paused timer with notices. | Wording only. |
| D33 | Muter runs on copies of the package without the app test target. | The score is about the core; the app tests start processes and would only slow it down. | QUALITY.md. |
| D34 | A file watcher that fails after it started is not reported (US-11 AC7). | FSEvents gives no signal for it. | The poll finds outside changes within the set interval. |
| D35 | The build placed after the second fix round is signed ad hoc, not with the local certificate. | The keychain was locked and nobody could answer its prompt. | `./stack.sh up` on the unlocked Mac signs it with the certificate. Until then macOS may ask again for permissions. |
| D36 | A drop in an hour row of the day view uses its height: the top is the full hour, the middle is the half hour. | FD23 labels the row; FOC-R42 asks the snap to 15 minutes, which one slot per row would break. | A drop at the top of the row `14:00` gives 14:00. |

## Spec gaps found in run 2

1. US-06 AC2 and FOC-R15 disagree on the order of undated tasks. FOC-R15 (file order) is built; a task whose date is cleared can stand first.
2. texts.json has no reason for controls that wait for the id of a new task. They are disabled without a reason.
3. texts.json has no text that names the task when Stint does not stop its timer (US-32 AC9).
4. texts.json has no app text for "more than 10 boards" and "more than 20,000 done tasks" (US-45 AC11, AC12). Only the CLI warns.
5. texts.json has no name for a paused timer with waiting notices, and no form for one notice next to a running timer (D32).
6. No approved reference images for US-20 AC14 were among the inputs (D27).
7. The CLI texts have no message for a task that is open and done at once (FD13) or for a plan on a done entry (FD9). The wording is mine. The app has no text for a done entry that stays; "Send to my day" then changes nothing without a word.
8. ARCHITECTURE 6.12 names the first shown board as the default capture board; US-26 AC5 asks for a line when the default board is unticked. Built: before a choice is made the default is the first board, and when it is unticked the box says so and uses the first shown board.
9. The specs do not say when the popover closes. Built: a mouse click elsewhere, Escape or the menu bar item. Switching apps with the keyboard leaves it open.
