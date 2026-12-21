# Focus app v2: journal

Started 2026-12-19. Operator: Claude Code. Approver of every step: Barry (business owner, architect, product owner, designer, operator at the factory gates, document owner).

## Prepared (2026-12-19)

- Process folder set up from the spec-lifecycle templates (engine ~/src/spec-factory). Local git only, no remote.
- Dictation: the 13 phone notes of 19 Dec 2026 copied into `inputs/dictation/` (originals stay in the KB inbox).
- DECISIONS.md: D1 to D14 from the dictation, taken by Barry before step 1.
- STANDARDS.md: a proposed baseline for a native macOS app; every row `proposed` until Barry approves it.
- Nothing written in steps 1 to 4 yet; no agent has run.
- 20 Dec 2026: carried the two calendar inclusion notes of 20 Dec (requirement change and its default) into `inputs/dictation/` and DECISIONS.md as D32.
- 21 Dec 2026: D33 (macOS 27.0, test quality 80 % coverage and 80 % mutation on the core logic, traced and reviewed tests); STD-14 and STD-15 approved; default backend and backup added to the open list.
- 21 Dec 2026: Barry approved STD-01 to STD-13 as proposed.
- 21 Dec 2026: D34, one storage backend at a time: KB boards for Barry, iCloud Drive folder as the alternative for other users.
- 21 Dec 2026: D35, KB writes only through the CLI or the KB's own write tools (kb-gate); first run proposes the iCloud Drive folder when no KB is found.
- 21 Dec 2026: D36, launch at login off by default, App Intents later, notifications without sound, rounded location, recovery per backend, idle targets left to the SAT defaults, App Group check at the start of step 2.
- 21 Dec 2026: D37, in-progress state and added-on/added-by shown; the spec complete definition fixed.
- 21 Dec 2026: D38, every story in As a / I want / So that; Gherkin feature files part of the specifications (step 3), fixed contract for the factory test step; engine gap E8.
- 21 Dec 2026: D39, new story US-28 (time horizon, default next month, undated and overdue always shown); D38 corrected: benefit proposals in step 3.
- 21 Dec 2026: STD-04 updated by Barry to KB boards first (D34, D35); found by the step 1 consistency review (CON-1).
- 21 Dec 2026: Barry: no stale decisions. D1, D2, D13, D17 and D29 rewritten to their current state (merged with the later decisions that changed them; history in git); STANDARDS.md footer brought up to date.
- 21 Dec 2026: step 1 questions all answered (Q1 to Q24, V1 to V21); plain corrections of round 1 approved as a group; D15 rewritten (no reliance on Barry's board names); dashes in the dictation copies replaced (mechanical, originals in the KB inbox unchanged).

## Step 1: answers carried (2026-12-21)

- Carried: Q1 to Q24 and V1 to V21 (Approver column), plus the plain corrections of round 1 approved as a group (VERIFIED.md, Approval). Barry's words kept for Q5 (no "added by"), Q23 and V18 (the app suggests the KB folder in the folder picker, Barry confirms), V13 (the step 2 architect sets the idle numbers). Rule from Barry: no stale decisions.
- Step 1, 01-requirements/REQUIREMENTS.md: rows changed FOC-R02 to R13, R15 to R18, R20, R21, R23 to R28, R30, R31, R34, R35, R37, R38, R40 to R45, R47, R49 to R51, R55, R57 to R59, R61 to R65, R66 to R83; new FOC-R85 to FOC-R92 (R85 tomato of a completed task, R86 failed write, R87 unreadable board, R88 conflict copy, R89 file not downloaded, R90 access refused, R91 tomato controls, R92 event log); new FLOW.12 (open and detach); all "see Qn" failure exits in FLOW.01 to FLOW.11 replaced by their outcome; sections 7 and 8 updated.
- 01-requirements/QUESTIONS.md: a doubled "|" before the Approver cell of every row removed (the cell text is unchanged); Affects of Q4, Q9 and Q12 completed; the "answer first" line replaced.
- DECISIONS.md rewritten to their current state, each ending "Updated 21 Dec 2026": D2 (Q5), D8 (V14), D9 (V3, Q13, Q23), D17 (V1, Q5), D19 (V11), D20 (Q3, V10), D26 (V21), D28 (V14, Q18), D35 (Q2, V18, Q23), D36 (V21, V13, V12), D37 (Q4, Q5), D39 (Q21, V19, V9). The Carried column stays empty: steps 2 to 4 are not started.
- Reading kept as is: V16 says writes carry a source; Q5 drops "added by" from the task. Both hold: the source goes into the event log (FOC-R92), not onto the task.
- Round 1 points that need no choice and are carried: K3, K12, K16, K19, K20, K22, K25, K26, K28, K31, K33 to K38 (as FOC-R16, R34, R75, R68 to R72, R78, R89, R83, R10, R18 to R21, R62, R51, R63, R65, R59, R05, R09, R47, R37, R80, R79 and FLOW.12). K32 (screen details) went to section 7 as points for step 4. K35 header and footer lines of STANDARDS.md are outside the write scope of this run.
- New questions raised: none.
- Not carried: nothing in steps 2 to 4 (they hold no files yet). VERIFIED.md V1 to V21 rows keep an empty Approver cell (that file is not written here); the answers sit in QUESTIONS.md.
- Checks: check_files 0 errors; check_ids only COV-REQ (92) and COV-BP (12 warnings), no story exists until step 3; check_criteria only AC-NONE (no stories yet).
- Counts after carrying: 92 requirements, 12 process steps, 0 decisions in the spec sense, 0 stories, 0 criteria; QUESTIONS.md 45 answered, 0 open. Step 1 awaits Barry's approval.

- 21 Dec 2026: D40, Definition of Done for v2 (13 items, a check right after delivery, not daily use), in lifecycle.yaml.
- 21 Dec 2026: Barry confirmed the carrier's reading of V16 and Q5 (the write source is kept in the event log only, FOC-R92, not on the task). Validation round 2 of step 1 started (all eight lenses).
- 21 Dec 2026: round 2 verified twice (a parallel session ran it too) and reconciled: V22 to V28, 33 plain corrections. SAIL gets a process lock (PR #43).
- 21 Dec 2026: D41, published as Quadrant on GitHub (public, neutral wording for Barry's own tools); D14 rewritten; V28 answered.
- 21 Dec 2026: D42, the timer becomes its own app, Stint, reused by Quadrant; timer requirements to rewrite and a short round 3 before step 1 is approved.

## Step 1: round 2 carried (2026-12-21)

- Carried: V22 to V27 ("all as proposed, carry them"), V28 (answered by D41), the plain corrections K7 to K32 and the reconciled K37 to K43 of validation round 2 (approved as a group, VERIFIED.md, Approval), and decision D42 (the timer is the separate app Stint). Rule from Barry: no stale decisions, so every column of a changed row and every place that repeated an old decision was rewritten.
- Step 1, 01-requirements/REQUIREMENTS.md: rows changed FOC-R02 to R05, R07, R09, R10, R12, R13, R15 to R18, R20, R21, R23, R25, R27, R30 to R35, R37, R40, R42, R44 to R51, R53, R55 to R59, R61 to R63, R67, R71, R73 to R75, R77, R79 to R83, R85, R86, R89, R91, R92; FLOW.01, FLOW.02, FLOW.04, FLOW.05, FLOW.09 to FLOW.12; intro, section 2 (scope), section 3 (new actor Stint), section 7 (known limits) and section 8. New ids at the end: FOC-R93 (shared app state), R94 (field types and lengths), R95 (notices that need Barry, unsaved edits), R96 (take a task off the day), R97 (Quadrant and Stint). Section 4.9 is now "Focus timer (Stint)".
- The timer (D42): Quadrant plans when a slot starts and how long focus and break are, and asks Stint to start, stop, pause or resume; it shows the running timer from Stint's status. Stint runs the timer, shows the tomato and the time left, sends the start, break and end notifications and refuses a second start. Rewritten in that sense: FOC-R13, R44 to R51, R55, R57, R59, R63, R71, R74, R79, R80, R85, R91, FLOW.05, FLOW.09, scope, actors, purpose. Stint is a dependency (FOC-R79, R97): if it is not installed Quadrant shows one line and the rest works. No URL or file format is named; that is Stint's contract, step 2.
- Reading kept: D42 lets Quadrant ask Stint to pause and resume; this supersedes "no pause in v2" of V6 (D42 is later). What a pause does to the slot end is left to step 2 in FOC-R91. The stories US-03, US-17 and US-18 in `inputs/dictation/` are not changed here (step 3 writes them for the Stint split).
- DECISIONS.md: D1, D2, D4, D7, D13, D19, D23, D28, D29, D36, D40 rewritten to their current state (each ends "Updated 21 Dec 2026"), D12 Carried cell set (K43), intro line brought up to date. D42 stays as Barry wrote it. The Carried column stays empty for the others: steps 2 to 4 are not started.
- STANDARDS.md: intro (approved, D1 to D42), STD-04 (day plan, Stint), STD-08 (system text size where macOS offers it). lifecycle.yaml: story and interface comments (K43). README.md: counts, status line. 01-requirements/QUESTIONS.md: top line, the doubled "|" before the Approver cell of V22 to V27 removed (cell text unchanged), Affects of Q10, Q12, Q14 to Q16, V6, V16 completed, O2 "duration" (K15).
- Left for step 2 and step 4 (not written into step 1; named in the rows as "step 2" or "step 4" and in section 7): the list under "For step 2" and "For step 4" of validation/01-r2/VERIFIED.md, K33 to K36 included, plus the Stint contract (how Quadrant asks, reads the status, passes a changed end, what a pause does to the slot).
- Not carried: the copy of the approver cells of V1 to V21 into validation/01-r1/VERIFIED.md (part of K14): a tool permission check blocked writing approver text into another file; the cells stay in QUESTIONS.md. New questions raised: none.
- Checks: check_files 0 errors; check_ids only COV-REQ (97) and COV-BP (12 warnings), no story exists until step 3.
- Counts after carrying (counts.py): 97 requirements, 12 process steps, 0 decisions in the spec sense, 0 stories, 0 criteria; QUESTIONS.md 52 answered, 0 open. Step 1 awaits the short round 3 on the timer requirements and Barry's approval.
- 21 Dec 2026: D43, board visibility setting (all ticked by default), FOC-R98; Barry: "Configuration over code!" Round 3 started on the timer requirements and FOC-R98.

- 21 Dec 2026 (correction to the round 2 entry above): the line "D42 lets Quadrant ask Stint to pause and resume; this supersedes no pause in v2 of V6" was wrong. D42 as decided says Stint can pause for other apps such as Focus Board, but Quadrant never asks it to; V6 holds. The Stint contract item "what a pause does to the slot end" is dropped; Quadrant only shows a paused timer (V32).

## Step 1: round 3 carried (2026-12-21)

- Carried: V29 to V33 ("all as proposed") and the plain corrections of validation round 3 (K1 to K5, K11 to K13 and the plain parts of K7 and K10), approved as a group (validation/01-r3/VERIFIED.md, Approval). Decision D43 (board setting, FOC-R98) was already in the rows. No stale decisions: README, STANDARDS.md, the DECISIONS.md intro and the intro lines of REQUIREMENTS.md were brought to D1 to D43.
- Step 1, 01-requirements/REQUIREMENTS.md: rows changed FOC-R08, R26, R31, R45, R47 to R51, R55, R56, R58, R59, R63, R71, R81, R85, R91, R95 to R98; FLOW.05, FLOW.11; scope, intro, section 7 and section 8. No new ids. FOC-R98 rewritten: the board choice only decides what the app shows; the CLI, Claude Code and nightly-pass see every board (V29); unticking takes the board's tasks off the day, stops their timer, and with all boards unticked the views show one line (V30); "menu bar count" dropped, the widget named. FOC-R49, R85, R91: a timer Quadrant starts carries its task, other timers are left alone, Barry's stop stops whatever runs (V31). FOC-R47, R49, R71: a paused timer counts as running, is never resumed, the 1 second rule covers timers never paused (V32). FOC-R97, R45, R48, R59, R95: one rule for every failed request to Stint (V33); FOC-R97 lists start, stop and change the end, and names the D42 means. Stint-side sentences in FOC-R47, R50, R51, R71, R97 are marked as Stint's own specification.
- Other files: README.md (98 requirements, D1 to D43, status row), STANDARDS.md and DECISIONS.md intro (D1 to D43), 01-requirements/QUESTIONS.md (the doubled "|" before the Approver cell of V29 to V33 removed, cell text unchanged), LOGBOOK.md.
- Left for step 2 (kept in validation/01-r3/VERIFIED.md, "For step 2"): the Stint contract fields, the time limit and stale status, how fast an ended timer is noticed, where the board choice is stored and whether per backend, the Stint stand-in outcomes.
- Not carried: nothing. New questions raised: none.
- Checks: check_files 0 errors; check_ids only COV-REQ (98) and COV-BP (12 warnings), no story exists until step 3.
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 0 decisions in the spec sense, 0 stories, 0 criteria; QUESTIONS.md 57 answered, 0 open. Step 1 awaits Barry's approval.

## Step 1: round 4 carried (2026-12-21)

- Carried: V34 to V36 ("All three as proposed") and the plain corrections of validation round 4 (K3 part 2, K4, K5, K6), approved as a group (validation/01-r4/VERIFIED.md, Approval). No stale decisions: the D40 row was rewritten to its current state.
- Step 1, 01-requirements/REQUIREMENTS.md: rows changed FOC-R31, R45, R47, R56, R59, R85, R95, R97, R98. No new ids. V34: the CLI may act on a task of any board; such a task on the day is shown in the day view with its board name and its timer works as for any other task; a change of the board choice through the CLI has the same outcome as in settings, applied at once (FOC-R98, R59, R31, R85). V35: a refusal because a timer already runs is a wait, not a failure (FOC-R47, R45, R97); "Stint not installed" counts as a failed request, so an armed start is missed with a notice and the CLI exits with an error, while the one line stays (FOC-R97, R59). V36: with every board unticked the capture box says so in one line with a link to the setting and saves nothing (FOC-R56, R98). Plain corrections: FOC-R31 stops a running timer; FOC-R95 a notice for a failed request to Stint stays until dismissed; FOC-R85 marks "a stop sends no end notification" as Stint's own specification.
- Other files: 01-requirements/QUESTIONS.md (status line up to V36; the doubled "|" before the Approver cell of V34 to V36 removed, cell text unchanged), LOGBOOK.md (heading, round 4, agent count), README.md (status row and the last Definition of Done item, as in `lifecycle.yaml`), DECISIONS.md (D40 rewritten to its current wording, Approver cell unchanged).
- Left for step 2: nothing new. New questions raised: none.
- Checks: check_files 0 errors; check_ids only COV-REQ (98) and COV-BP (12 warnings), no story exists until step 3.
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 0 decisions in the spec sense, 0 stories, 0 criteria; QUESTIONS.md 60 answered, 0 open. Step 1 awaits a short round 5 and Barry's approval.

## Step 1: round 5 (2026-12-21)

- One lens (REQ) on the round 4 carry: 0 high or medium findings, 2 minor wording points (FOC-R59 exit status, FOC-R85 wording), carried as plain corrections. The stop condition of D37 is met for step 1. No new questions.

## Step 1: after approval (2026-12-21)

- The dictation folder moved to `inputs/dictation/` (Barry), next to `inputs/LANDSCAPE.md`; paths updated.
- A blind second opinion on the requirements by DeepSeek V4 Pro (inputs/second-opinion-step1-deepseek.md). D44 (Barry): iCloud backend after the KB backend, 500 tasks per board (FOC-R69, R72, R73, R77), widget conditional. Step 1 approval re-recorded (Barry asked for it).

- 21 Dec 2026: a blind second opinion on the architecture draft by Kimi K2.7 Code (inputs/second-opinion-step2-kimi.md). Barry kept A1 (app outside the sandbox) after its challenge. Two findings fixed in ARCHITECTURE.md: the widget timeline reload after each widget.json write (AD-35), and conflict copies decided by NSFileVersion, a name match asked once (AD-14).

## Step 2: validation round 1 carried (2026-12-21)

- Carried: A1 to A5 (Barry: "all five as proposed"; A1 kept after the challenge of inputs/second-opinion-step2-kimi.md), V1 to V5 (Barry: "Yes, as proposed"), and the 31 plain corrections of validation/02-r1/VERIFIED.md, approved as a group. All 36 clusters K1 to K36 are in the files. New decisions: D45 (A1 to A5 and V1 to V5, pointing to the AD ids), D46 (V2: Focus Board stops writing the KB boards before the D4 migration). No stale decisions: D4, D9, D28, D33, D35, D36 rewritten to what holds now; STD-04, STD-14 and the `test_quality` DoD item follow A4 (mutation tool and App Group check in the phase 0 spike of the build).
- Step 2, 02-architecture/ARCHITECTURE.md: header, sections 1, 2 (new part QuadrantSystem; stand-ins as executables), 2.1, 3.4, 3.5, 4.1, 4.2, 4.4, 4.5, 4.7, 4.10, 4.11, 5.1 to 5.7, 5.9, 5.10, 6.1, 6.5, 6.9, 6.10, 6.12, 7 (FOC-R74, R75, R77, R80), 8 (AD-02, AD-05, AD-06, AD-07, AD-09, AD-16, AD-19, AD-24, AD-28, AD-30, AD-31, AD-35, AD-41, AD-45), 9, 10 (FOC-R06, R20, R64, R74, R86), 12; new sections 13 (for the build) and 14 (for step 4). No new AD or interface ids. ADR-001 moved to `adr/` (lifecycle `adr_folder`), status Accepted, reach claim reworded (6.3, 6.4), approval table with Barry's words. 02-architecture/QUESTIONS.md: O3, O4, summary (Approver column unchanged).
- Step 1, plain corrections made stale by the answers: FOC-R35, FOC-R79 (app outside the sandbox, ADR-001, widget sandboxed), section 7 (O1 in the spike), section 8, sources line (D1 to D46); 01-requirements/QUESTIONS.md O1 text. Step 1 was approved; its health signal now shows "changed since approval".
- Other files: DECISIONS.md, README.md (D1 to D46, architecture rows, status), STANDARDS.md, lifecycle.yaml, inputs/LANDSCAPE.md (Open-Meteo, App Group check in the spike), LOGBOOK.md.
- Not carried: nothing. New questions raised: none.
- Checks: check_files 0 errors; check_ids only COV-REQ (98) and COV-BP (12 warnings), no story exists until step 3; check_criteria AC-NONE (no stories yet).
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 45 architecture decisions, 13 interfaces, 0 stories, 0 criteria; 01-requirements/QUESTIONS.md 60 answered, 0 open; 02-architecture/QUESTIONS.md 10 answered, 0 open.

## Step 2: validation round 2 carried (2026-12-21)

- Round 2: 19 findings (ARC 5, SEC 4, CON 10), 0 blockers, 19 kept in 15 clusters (validation/02-r2/VERIFIED.md).
- Carried: W1 to W3 (Barry: "yes on all three", each proposed answer as written) and the 12 plain corrections K2, K3, K6 to K15, approved as a group. No stale decisions: D45 rewritten to what holds now (W1 to W3, step 2 V ids as 2-V1 to 2-V5), D1 and D22 point to the build order of 2.1, D36 and D46 use 2-V ids. No new D rows.
- Step 2, 02-architecture/ARCHITECTURE.md: header, 2.1 phase 0, 3.2 (notice kinds), 4.2, 4.7, 5.1 (W1 compare, contract cases), 5.2 (`--expect` without `add`, base without `--expect`, best effort ids on read, calendar not determined, exit 3), 5.4, 5.5 (process group, retry), 5.7 (marker path as an argument, tab title check, template without State, LF only cleaning), 6.5, 6.9, 6.10, 6.12, AD-05, AD-07, AD-30, section 9 (W2 and W3 limits), 10 (FOC-R86), 13. No new AD or interface ids. 02-architecture/QUESTIONS.md: id letters line, "Updated" notes in the Question or Finding cells of A1, A5, V1, V3, V4, summary (Approver column unchanged). ADR-001: W2 known limit in 6.3, approval row; status stays Accepted.
- Other files: DECISIONS.md (D1, D22, D36, D45, D46; Carried filled for D4, D15, D21, D25, D30 and D24 after checking the step text), STANDARDS.md (STD-11 app state), README.md, LOGBOOK.md. inputs/LANDSCAPE.md holds no step 2 V id, so it is unchanged.
- Step 1: no text changed; FOC-R86 already says a retry never creates a second task, and W1 does not contradict it. Its approval stands.
- Not carried: nothing. New questions raised: none.
- Checks: check_files 0 errors; check_ids only COV-REQ (98) and COV-BP (12 warnings), no story exists until step 3; check_criteria AC-NONE (no stories yet); health: step 2 form pass. All were there before.
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 45 architecture decisions, 13 interfaces, 0 stories, 0 criteria; 01-requirements/QUESTIONS.md 60 answered, 0 open; 02-architecture/QUESTIONS.md 10 answered, 0 open (counts.py does not count the W rows; W1 to W3 are answered).
- Stop condition (D37) not met: round 2 had 4 major findings; a further round is due.

- Final check (02-r3, one architecture reviewer): 2 major, both fixed by hand as plain corrections of answered questions: the ready marker path is shell single-quoted before YAML escaping, since Warp types the command into a shell (V1); the W1 retry rule is "applying the change changes nothing", covering move by id, additive edits counted as applied when their text is already the last entry, and complete or restore with a base. Engine gap noted: counts.py does not count W questions.
