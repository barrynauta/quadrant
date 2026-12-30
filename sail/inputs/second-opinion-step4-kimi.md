# Second opinion on the step 4 UX and UI design (Kimi K2.7 Code, 21 Dec 2026)

A blind review by a non-Claude model, after round 04-r1 was carried: it saw only the story titles and story sentences, both SURFACES.md and COMMANDS.md, both TEXTS.md and tokens.json; no architecture, answers or verdicts. Model `kimi-k2.7-code` with reasoning, through Ollama Cloud, 63,709 input and 16,356 output tokens, about 0.13 USD. The text below is the model's answer, unedited.

## Reading by Claude (orchestrator)

Already decided in approved steps, so not new: 1 (the CLI shows every task without `--within`, ARCHITECTURE I2), 2 (C3: the CLI reaches hidden boards), 7 and 8 (quick items and the classic Pomodoro are app features, FOC-R41 and FOC-R13), 9 (U10 defines "seen"), 10 (Barry's UX-2 answer in step 3). Real and new: 3 (the app has no way to add a task except the capture hotkey; a "New task" menu item that opens SF4 stays within FOC-R56) and 4 (a typed but unsaved text edit is dropped on quit without a word). 5 and 6 (keyboard paths) are partly covered by the row menu and NAT-13; left for the closing check. Put to Barry as questions with round 04-r2.

## The model's answer

Here are the top 10 findings, ranked by impact on users and on the build.

1. **Default time horizon: app vs CLI**
   - **Surface / command:** V1 Home E5, V2 Matrix E2/E6, and `focus matrix`, `focus home`, `focus list`.
   - **Problem:** The app filters Home and Matrix by the saved horizon by default and offers a quick switch to show all dates. The CLI shows every task by default unless `--within` is passed. A user sees a short urgent list in the app and a much longer list in the terminal for the same boards, with no explanation.
   - **Fix:** Make the CLI respect the saved horizon by default, matching the app, and add `--within all` to override it for scripts. Document the override in `help.option.within` and the UI criteria mapping.

2. **Hidden boards in `focus list`**
   - **Surface / command:** `focus list` default behavior, and SF3 Boards E11.
   - **Problem:** In the app, hidden boards are excluded from task views by default. In the CLI, `focus list` with no `--board` includes hidden boards, so a terminal user sees tasks the app intentionally hides.
   - **Fix:** Change `focus list` to show only shown boards by default. Add `--include-hidden` so scripts and power users can still list every board explicitly.

3. **No way to add a task from the main app UI**
   - **Surface / element:** V1 Home, V2 Matrix, SF1 E3 more menu.
   - **Problem:** Users can only add tasks through the global hotkey (SF4) or by sending an existing task to the day. There is no button or menu item in the main popover or window to create a new task if the user has not set a hotkey or has forgotten it.
   - **Fix:** Add a "New Task…" item to the SF1 E3 more menu and a plus button in the V2 Matrix header. Both open SF4 with the title field focused and the default board and quadrant preselected.

4. **Unsaved edits are not protected when quitting**
   - **Surface / element:** SF5 Quit warning, V3, SF4, SF7, SF3.
   - **Problem:** SF5 is shown only when a failed write waits. Edits that live in the app model but have not yet been sent to the backend are silently dropped on quit.
   - **Fix:** Track unsaved edits in V3, SF4, SF7, and pending settings changes. Include them in SF5 with three choices: Save, Discard, and Cancel. Update `quit.body`, `quit.body.other`, `quit.body.day`, and `quit.body.settings` accordingly.

5. **Accessibility is specified by labels only, not by interaction**
   - **Surface / element:** All surfaces, especially SF1, SF2, SF3, SF4, P3, P4.
   - **Problem:** The design says "mouse first with the basic system shortcuts" and lists VoiceOver labels, but it does not specify tab order, focus rings, how keyboard users open the date picker or drag targets, live-region announcements for outside changes, or how Reduce Motion disables the saving spinner and other animations.
   - **Fix:** Add an accessibility annex to SURFACES.md that documents the full keyboard tab order for every surface, focus indicators, live-region behavior for notices, timer changes and P6 updates, and Reduce Motion handling for every `motion.*` token plus the saving spinner.

6. **Date picker is not keyboard accessible**
   - **Surface / element:** P1 R4 due date, P3 date picker, V3 E5 due date.
   - **Problem:** The row label says the date can change, but the only documented trigger is a click on R4. A keyboard or VoiceOver user has no clear way to open the popover, even though the row context menu already has "Change date…".
   - **Fix:** Make R4 a real focusable button that opens P3 on Space or Enter. Wire the existing `rowMenu.changeDate` menu item to open the same picker. Ensure the picker itself can be navigated and confirmed by keyboard.

7. **No CLI commands for quick items**
   - **Surface / command:** None exists for quick items; gap in CLI.
   - **Problem:** US-14 lets users add quick items to the day, and the app has V4 E13 and SF7. The CLI can display quick items in `focus day` but cannot create, rename, move, or remove them.
   - **Fix:** Add `focus quick add <title>`, `focus quick edit <entry-id>`, and `focus quick remove <entry-id>`, with the same `--at`, `--date`, and `--length` options and the same exit codes as `focus plan`.

8. **No Pomodoro without a task in the CLI**
   - **Surface / command:** `focus start` requires a task id.
   - **Problem:** US-03 lets the user start a classic Pomodoro without picking a task from the home view or menu. The CLI has no equivalent, so a terminal user cannot start an independent focus timer.
   - **Fix:** Add `focus pomodoro` (or `focus start --no-task`) that starts a timer using the Pomodoro focus and break durations from SF3 E20, returning the same timer fields as `focus start`.

9. **Notice "seen" rule and collapse rule are vague and contradictory**
   - **Surface / element:** P2 notice stack, SF1 E4, MB1 E2.
   - **Problem:** "Seen" is defined as the card having been on screen for two seconds, which is fragile and hard to implement consistently. The rule that "a sticky notice with actions is never collapsed while a passing notice shows" also conflicts with the cap of three notices pushing content down.
   - **Fix:** Define a notice as handled only when the user dismisses it or its cause is resolved. Always show up to three cards plus a `notice.more` button. Never collapse a card that has an action button.

10. **SF6 board-or-copy alert timing and reversal are undefined**
    - **Surface / element:** SF6 Board or copy question, SF3 Boards.
    - **Problem:** The alert "shows over SF1 or SF2 when Barry next opens it", which is too vague for the build. There is also no surface to review or reverse the decision if the user misidentifies a file.
    - **Fix:** Show SF6 immediately when a copy-like file is detected during a scan. Add a "Conflict copies" list to SF3 Boards with a "Change answer" button for each saved answer.

Smaller points, one line each:

- V3 E16 "Send to my day" has no saving or failure state documented; add the P5 saving marker and a `notice.failedDay` path, like every other write.
- V4 E14 should explicitly omit "Arm focus" for done task blocks and quick items; otherwise the build must invent the disabled menu.
- MB1 right-click behavior when SF1 is already open is undefined; state that right-click always opens the menu and closes the popover.
- CLI `focus status` derives `watching` from event-log heuristics and can be wrong if the app crashes without logging `quit`; document the limitation or use a file lock to detect the process.
- The CLI has no equivalent to the widget deep link; add `focus open <id>` or document that scripts should output `quadrant://task/<id>` URLs for the app.