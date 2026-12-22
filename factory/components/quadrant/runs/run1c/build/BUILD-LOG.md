# Build log (run 1)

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
