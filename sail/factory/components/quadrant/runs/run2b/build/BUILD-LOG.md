# Build log

Run 1 (rounds 1 to 5) built the core and the CLI. Run 2 added the app; it starts at "Run 2" below.

Headless run on 21 Dec 2026, from about 22:25 to 23:10 CET. One writer, no questions asked;
assumptions are in DEVIATIONS.md.

## Steps

1. Read the inputs: build.yaml (run 1 scope), decisions (FD1 to FD8, E1 to E3, Q1, Q2, Q6), the
   CLI contract (COMMANDS.md, texts.json, every example), the architecture sections on the board
   format, state folder, KB write command, Stint, arm state machine and settings, and rules.json.
2. Package layout: QuadrantCore, QuadrantSystem, FocusCLIKit, three executables, two test targets,
   Swift 6 language mode everywhere, swift-argument-parser 1.8.2.
3. Core: board format reader and writer first, with the hash fixtures of I3 and the examples as
   tests; then the file writer and locks, settings, state folder, event log, write engine, views,
   day rules, timer model, arm engine, trust checks, workspace.
4. System adapters: process runner, Stint, KB write command, calendar.
5. CLI: texts generated from texts.json (tools/gen_texts.py), command tree, runner, output.
6. Stand-ins for Stint and the KB write command.
7. Checks against the example transcripts with tools/check_examples.py, then the "Given" cases by
   hand.
8. Tests: contract suite per backend, atomic write faults, arm engine on a fake clock, core units,
   CLI integration. Coverage, timings, smoke, Trivy, documents.

## Fix iterations

12 rounds where a build or a test failed and the code was changed:

1. CRLF test crashed: Swift treats CR LF as one Character; lines are now split on the LF byte.
2. ArmEngine did not compile: a parameter shadowed the `start` method; a `where` clause warned.
3. `String(cString:)` deprecation in the process name lookup; replaced by byte decoding.
4. `assignIds` rewrote whole lines (it would have converted version 0 lines); it now appends the id mark only.
5. `MoveJournalEntry` had no public initializer.
6. Stand-ins: a wrong argument label and an implicit `Any?` coercion.
7. The KB stand-in wrote pretty JSON lines into its jsonl log; now compact.
8. KB command answers lost the `unchanged` flag, so a repeated add printed "Added"; the flag is now read.
9. The "change every time" write fault wrote the same bytes each time, so the merge saw no change; each injection now differs.
10. A test used a wrong ParsedBoard initializer.
11. A test used a wrong board format marker (`quadrant-format` instead of `quadrant-board-format`).
12. `completed` took 643 ms p95 on 20,000 done tasks: hashes were hex encoded with `String(format:)`; a lookup table brought it to 199 ms.

## What did not go to plan

- The Gherkin feature files were not wired to a runner (DEVIATIONS D7).
- The first Trivy scan ran after the code was complete, not at the start; there was nothing to fix
  between the two scans.
- Example transcripts with an unstated starting state (for example "No backend set" without a
  Given line) do not match the shared fixture; they were checked separately.

## Round 2: fixes after the black-box suite

The suite reported 16 failed scenarios. Each was checked against the criteria and decisions it names.

1. The core now runs the W1 compare itself when the KB write command answers exit 3 (5.5): it reads the stored task, applies the change, and reports success when nothing would change (US-43 AC5, AC6).
2. An added note, link or subtask that already is the last entry of its list is not added again (5.1, W1).
3. Without `--expect`, edit, move, state and due send the task's current hash as the base (I2).
4. `add` with an id already stored on the board or in its done file writes nothing and calls no command (I5, NAT-15).
5. A board of a newer format version refuses every write before any writer runs (FD1 step 4, FOC-R02, US-44 AC8).
6. A task block over 16 KB is refused with exit 4 (AD-19).
7. A done task that only had a first-seen time gets its done token with the next write of that task; day.json then drops the time (AD-13, US-42 AC19).
8. `move` and `restore` write the move journal entry before the call and remove it after success; a duplicate repair also removes it (AD-06, 5.5).
9. `list`, `matrix`, `home`, `completed` and `day` settle copies of one id before they answer (AD-06, US-38 AC7, AC8).
10. `focus day` drops quick items of earlier days and entries older than 30 days from day.json (AD-22, US-50 AC11).
11. Completing a task stops a Stint timer whose v2 `ref` is that task, whatever the entry's arm says (AD-26, US-32 AC1).

Tests: CoreChecksTests (8 tests) with a KB writer that does no W1 compare of its own. All 83 tests pass; core line coverage 88.76%.

## Round 3: fixes after the second suite run

1. `completed` refuses a done file that exists but is not valid UTF-8 with exit 5 `unreadable`, instead of listing it as empty (I3, FOC-R87).
2. A failed stop remembers its timer (task id, Stint `ref`, `started`). The retry at the next status read stops only that timer, never one of another app or task (FOC-R49, FOC-R85).
3. `done` on a task already done still stops its timer and marks its day entries done (FOC-R85, FOC-R40). Completing also stops a timer whose v2 `ref` is the task when no entry owns it (AD-26).
4. An entry left in `requested` becomes `running` when Stint's status shows that task's timer, at `focus day` and `focus status` (3.4, FOC-R93).
5. Duplicate repair no longer claims a new id that the KB write command did not store; I5 has no field for it (DEVIATIONS D17).

Tests: 6 more in CoreChecksTests. All 89 tests pass; core line coverage 88.73%.

## Round 4: the owner decisions FD9 to FD21

1. FD10: `focus status` checks the Stint program first; a missing program is "not installed" whatever status file remains.
2. FD11: `focus help <command>` prints exactly `focus <command> --help`; `focus help` alone prints the overview; an unknown command is a usage error.
3. FD16: day.json and settings.json that exist but cannot be read are never replaced; writes exit 5 naming the file. A done file that cannot be read stops `done` and `restore` with exit 5 naming the done file, and the engine no longer loads such a file as missing.
4. FD18: `done` sends the hash it read, so an outside edit before the write is a conflict. In the engine, an edit of the task between the target write and the source write takes the target copy out again and ends in a conflict (exit 3); an edit of another task is merged as before. New fault seam `changeFileBeforeAttempt`.
5. FD19: an entry left in `requested` whose timer Stint's status does not show is marked missed, with a notice and a `slotMissed` event, and is never requested again on its own.
6. FD14: on the KB backend no new id is sent for two different open copies; both are listed with a notice (DEVIATIONS D17).

Tests: 7 more (3 contract, 4 CLI). All 96 tests pass; core line coverage 88.69%.

## Round 5

1. US-32 AC11, AC12 (a regression of round 4): FD19 marked a start request missed while it still waited for Stint. The requesting process now holds an flock marker (state/request-<entry>.lock) during the call; FD19 marks only requests whose marker is free, so a request left by a process that died is still missed.
2. FD18 on a KB write command that does not compare `expect`: after a successful `done` or `move`, the core compares the stored task with the task it read. When another program changed it (and the KB gate did not), the write is undone (restore, or a move back), the edited task is kept, and the command exits 3.

Tests: 3 more (CoreChecksTests). All 99 tests pass; core line coverage 88.79%.

# Run 2: the app

## Steps

1. Read the specs and decisions, listed the frozen parts, moved the day planning rules from the CLI layer to the core (`DayPlanner`).
2. Built the scheduler, the model, the views, the window side, quick capture, the handoff, the first run and the settings.
3. Extended `stack.sh`, `smoke.sh`, the coverage and timing tools, and wrote an accessibility driver (`tools/ax.swift`) to use the app the way a test does.
4. Wrote core and app tests, measured timings and idle cost, scanned the dependencies.
5. Four reviewer agents compared the code with the criteria, each a quarter of the stories. They read only; they ran nothing.
6. Fixed their findings, added tests for them, ran everything again.

## Fix iterations

1. Own UI checks: the popover stayed light in the Dark theme; the writer of an outside change was sometimes unknown (the log is written after the board); the first outside completion of an open task was not noticed.
2. The reviews: about 60 criteria were only partly met. The main ones: typed text was lost while a save ran; a failed older change could be tried again over a newer one; a folder that stayed gone was asked for in a busy loop; a start could be marked ended when Stint wrote its status late; the photo was asked for every minute without an end; tasks that left the boards stayed on the day; a save that failed during quit was lost without a question. All were fixed except the four named in TRACEABILITY.md.
3. The first full mutation run gave 65.4 % (587 of 898 mutants killed). 39 tests on exact edges were added; the second full run gives 82.7 % (741 of 896). Writing them showed an old bug of the core: a description line that begins with a backslash grew at every rewrite. Fixed (EXTEND-NOTES.md).
4. The first run now stores the knowledge base when it is confirmed, not only after the write command is chosen.

## Final check

Build output removed, then `./stack.sh up` (57 s), `codesign --verify --strict --deep`, `./smoke.sh`:
all pass. 245 own tests passed at that time, core line coverage 94.10 %. CLI examples: 53 of 67, as in run 1c.

## What did not go to plan

- The UI checks took the keyboard focus of this Mac for short moments. Once a stray typed fragment ("ud.") landed in a settings field of the test data. No user data was touched.
- The first mutation script passed the file list to Muter in the wrong form and measured nothing. It was fixed. Its first report also printed 0 % because it read the wrong word of Muter's answer; the numbers above come from Muter's own lines.
- One of my UI check scripts looked for the words "completed by claude-code" and failed; the app says "completed by cli:claude-code", as the wireframe does. The script was wrong, not the app.
- Drag and drop, hearing VoiceOver, a real iCloud file, the real Photos library, the real calendar and Warp were not tried.

## Fix round after the black box suite (22 Dec 2026)

35 scenarios failed. Causes and fixes:

1. The popover closed as soon as another app came to the front, also when no one had clicked. It now closes on a mouse click elsewhere, Escape or the menu bar item (`Shell.swift`). Reproduced before the fix with a second copy of the app.
2. A task open on its board and in its done file was still listed as open, a repeated `done` could end in a conflict, and other writes did not repair it (FD13). Reads now show the done copy and say so; the next write to the board or a repeated `done` removes the open copy.
3. `focus plan` moved a done entry (FD9). It now leaves it alone and says to take it off the day first.
4. The events `stintRequest` and `stintRequestFailed` did not name the task and board (US-31 AC5, AC10).
5. The matrix drew only the rows on screen, so accessibility tools could not read all 501 tasks (US-04 AC12). All rows of the matrix are drawn, the first ones at once.
6. After a failed save a setting still showed the new value (US-19 AC18). The tab is drawn again with the stored value.
7. The capture box did not say that the default board is unticked when no board had been chosen in the settings (US-26 AC5).
8. The context menu of a row and of a day block is also on the button inside it.

Checks: 255 own tests pass, core lines 94.31 %, CLI examples 53 of 67 as before, smoke test passes. The context menus opened 45 times out of 45 in the last three runs; one earlier run missed one menu, and the cause was not found. Real mouse clicks at this Mac closed the popover during some checks; that is how it should work, but it can fail a UI scenario.

## Second fix round after the black box suite (22 Dec 2026)

35 scenarios failed. Causes and fixes:

1. The new test seams of the owner (E6 to E10, E13) were not built. They are now: clock file, wake, network record and offline, photo sidecars, places, handoff record, calendar ids, notification record. The first change of a watched file after the launch is no longer missed.
2. A change of only the time zone did not redraw the views (US-01 AC9). The zone is now part of what the views follow.
3. The hour rows of the day view had no label and were hidden from accessibility (FD23). Each row now has its label and takes the drop.
4. No outside-change notice came when the other program's version already held Barry's change (US-11 AC5). The notice now names its writer. A writer is also found when the logged hash is no longer the stored one.
5. Found on the way: after a clock jump with the network gone the weather was asked for twice at once. Once now.
6. US-52 AC8 could not be reproduced: 400 parallel runs on a pseudo terminal, none waited. `/bin/echo` shows the same lost output under load as `focus`.

Checks: 274 own tests pass, core lines 94.37 %, whole package 64.67 %, CLI examples 53 of 67 as before.
The screen of this Mac was locked during the round. The release binary was run with the seams (clock
jump, weather and photo requests, Stint start), but no window could be seen or driven. The hour rows,
the busy state of the handoff button and the drop with a real mouse were therefore not seen on screen.

`./stack.sh up` with the local certificate waited on the locked keychain, so the placed build was made with
`QUADRANT_SIGN_IDENTITY=- ./stack.sh up`: signed ad hoc, verified. `./stack.sh up` on the unlocked Mac signs
it with the certificate again. `smoke.sh`: the CLI steps and the menu bar item pass; the four steps that need
a window fail, as they must while the screen is locked. They have to be run again.
