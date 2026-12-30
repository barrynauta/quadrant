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

## Step 2: approved (2026-12-21)

- Barry approved step 2 after reading and merging PR #3: "Done" (validation/approvals.json, recorded with the hashes of steps 1 and 2). Rounds 02-r3 and 02-r4 were the closing checks.
- This entry was written later, by the carrier of validation round 03-r1 (K31), as the journal had no entry for the approval.

## Step 3: drafted (2026-12-21)

- Pass 1 wrote 53 stories (US-01 to US-23 and US-25 to US-54; US-24 is outside the factory, D30) and EPIC.md; pass 2 wrote the criteria and `gherkin.py` wrote one `.feature` file per story (D38). Questions raised: S1 to S9 and C1 to C15, C50 to C57 (32), with proposed answers that the draft followed.
- Counts after the draft (counts.py): 98 requirements, 12 process steps, 45 architecture decisions, 13 interfaces, 53 stories (P1 21, P2 30, P3 2), 601 criteria (352 main, 249 corner).
- This entry was written later, by the carrier of validation round 03-r1 (K31).

## Step 3: validation round 1 carried (2026-12-21)

- Round 03-r1: four lenses (REQ, TST, CON, UX), 59 findings, 57 kept in 51 clusters (1 blocker, 10 major, 40 minor), 2 refuted (validation/03-r1/VERIFIED.md).
- Carried: S1 to S9, C1 to C15, C50 to C57 (accepted as proposed), V1, V2, V3, V5, V6, V7, V8 (accepted as proposed; V5 with board creation kept as a later change request), V4 (changed by Barry: follow FOC-R47, no start request while Stint's status shows a timer, running or paused), and the 43 plain corrections, approved as a group ("Fix them now please"; validation/03-r1/VERIFIED.md, Approval).
- Step 3, stories: US-01, US-03 to US-10, US-12 to US-15, US-17, US-19 to US-23, US-25, US-26, US-28, US-30 to US-33, US-35 to US-37, US-40 to US-44, US-46 to US-50. New criteria: US-04 AC15, US-07 AC8 and AC9 (C52), US-08 AC12, US-09 AC17 to AC23 (K39, V6), US-13 AC11 to AC14 (K3, C53), US-14 AC10 to AC12 (V8), US-15 AC13 and AC14 (K47, C54), US-17 AC22 (K19), US-19 AC19 to AC21 (V1, K4), US-20 AC11 and AC12 (K12, K41), US-22 AC6 (C57), US-23 AC13, US-26 AC16 and AC17, US-31 AC12, US-37 AC13 to AC16 (V1, V5, K48), US-40 AC16, US-41 AC12, US-42 AC15 and AC16 (K15, K20), US-44 AC11 (K4), US-47 AC8 (K16), US-49 AC11 to AC15 (K8, K29), US-50 AC16 and AC17 (K29, C53). Changed criteria (main points): US-30 AC1, AC6, AC7 (V4: no start request while the status shows a timer; AC7 now the case of a timer the status did not show yet), AC2 (K7); US-35 AC4 (V2: not listed, `completedAt` 2026-12-07T00:00+01:00), AC1 (K26), AC10; US-15 AC1, AC2, AC10 (K22); US-37 AC6 (C50), AC11 (K17); `Needs:` lines on the P1 criteria of K5 (V3): US-01 AC5, AC6, US-04 AC7, AC13 to AC15, US-08 AC7, AC10, US-21 AC8, AC10, US-25 AC5, AC6, US-37 AC4, AC5, AC6, AC7, AC9, AC12, AC15. US-17 AC15 stays (V4). US-32 title. README.md: status, story numbers line (K14), index counts, totals, P1 line (V3), requirement coverage (regenerated from the Traces lines), FLOW.01, FLOW.05, I2 rows. QUESTIONS.md: Affects of S7 and C4 (K34), Approver column unchanged. Feature files regenerated.
- Step 2 (approved; the approval stands, health.py shows the change since approval): ARCHITECTURE.md header (K31), 3.1 (C13), 3.2 notice kind `entriesLeftDay` (V7), 3.3 (V2, C12), 3.4 (V4: armed to waiting without a request; S7), 3.5 (C53, C54, V8), 4.1 (V1, C50, V5), 4.4 (K22), 4.5 (V4), 5.1 contract group "Complete and restore" (V2), 5.2 (C2, C3, C5, C6, C7, C10, C11, C12, C13, C14, C51, S7, K23), 5.3 (V2, C8, C9, C15), 5.5 (K15), 5.6 gaps table (C4), 5.10 (K24, C13), 6.4 (C4), 6.5 (V1, C7), 6.7 (K37), 6.9 (V7), 6.12 (C50, V1, C57), AD-06 (K15), AD-12 (C15), AD-13 (V2), AD-14 (C8), AD-19 (C1), AD-27 and AD-28 (V4). No new AD or interface ids.
- Step 1 (approved; the approval stands, health.py shows the change since approval): REQUIREMENTS.md intro line; rows FOC-R17 (C52), FOC-R20 (C55), FOC-R24 (C51), FOC-R37 (C50), FOC-R41 (V8), FOC-R43 (C54), FOC-R53 (C57). FOC-R47 text unchanged (V4 follows it). No new ids.
- Other files: DECISIONS.md (D10, D16, D19, D26 criterion numbers, K14; D20 rewritten for C51 and 3-V2; D32 rewritten for C50; Carried filled for D20 and D32), STANDARDS.md (STD-02 cite, K14; STD-13 licence, K36; intro line), README.md (status rows, where things are, K31), validation/03-r1/VERIFIED.md (Approval section).
- Not carried here: K32 (gherkin.py keeps the story id as written) is a factory script change; it is already in the factory, and the regenerated feature files are `US-01.feature` with `@US-01`. The tag from a `Needs:` line (V3) also needs a change to gherkin.py in the factory; until then the `Needs:` lines are in the stories only. New questions raised: none.
- Checks: gherkin 0 errors (649 scenarios); check_ids 0 errors, 0 warnings; check_criteria 0 errors, 0 warnings; check_files 0 errors, 0 warnings; health: form pass for steps 1 to 3, steps 1 and 2 "changed since approval".
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 45 architecture decisions, 13 interfaces, 53 stories (P1 21, P2 30, P3 2), 649 criteria (366 main, 283 corner); 01-requirements/QUESTIONS.md 60 answered, 0 open; 02-architecture/QUESTIONS.md 10 answered, 0 open; 03-stories/QUESTIONS.md 40 answered, 0 open.
- Steps 5 to 7 have not started, so no factory component needs a refresh.

## Step 3: Kimi second opinion and closing round 2 (2026-12-21)

- Second opinion: Kimi K2.7 Code, blind, on requirements and stories only (inputs/second-opinion-step3-kimi.md, about 0.17 USD). Its findings mostly ask to leave values to step 2, which step 2 already decides; nothing new carried.
- Round 03-r2 (closing check, CON and TST lenses on the carry): 0 blocker, 0 major, 5 minor, all kept (validation/03-r2/VERIFIED.md).
- Carried by hand after Barry's approval ("Approve the minor fixes, then open the PR"): K1 ARCHITECTURE sequence diagram to the restore window; K2 FOC-R25 to the restore window (step 1); K3 closing bold on the 48 new criterion headings; V9 Eisenhower preset keys and labels in 6.12 and US-41 AC12; V10 `focus day` logs `permissionRefused` (I2).
- Checks: gherkin, check_ids, check_criteria, check_files 0 errors; health step 3: form pass, 2 rounds, last 03-r2 verified, 0 open questions.

## Step 3: approved (2026-12-21)

- Barry approved step 3 after reading and merging PR #5: "Merged, step 3 approved, re-record steps 1 and 2" (validation/approvals.json, with the hashes of steps 1 to 3). Re-recorded the same day with the same words after SAIL #51 left the generated feature files out of the approval hash.
- This entry was written later, by the carrier of validation round 04-r1 (K46), as the journal had no entry for the approval.

## Step 4: drafted (2026-12-21)

- The macOS design (04-ux-ui/macos: SURFACES.md, TEXTS.md and texts.json with 341 keys, tokens.json with 91 tokens, 18 wireframes) and the CLI design (04-ux-ui/cli: COMMANDS.md, TEXTS.md and texts.json, 25 example transcripts). Questions raised: U1 to U13 (macOS) and U50 to U63 (CLI), with proposed answers that the draft followed.
- Validation round 04-r1: three lenses (UXM, UXC, CON), 51 findings, all kept in 46 clusters (0 blocker, 13 major, 33 minor), 0 refuted; 4 need a choice (V1 to V4), 42 plain corrections (validation/04-r1/VERIFIED.md).
- This entry was written later, by the carrier of validation round 04-r1 (K46).

## Step 4: validation round 1 carried (2026-12-21)

- Carried: U1 to U13, U50 to U63 and V1 to V4 (Barry: "yes", all as proposed), and the 42 plain corrections of validation/04-r1/VERIFIED.md, approved as a group: K34 by "Fix it" (CON-1 is a defect, not a deviation from STD-03, so no ADR), the other 41, K23 included, by "yes" (VERIFIED.md, Approval). V4 is recorded as adr/ADR-002 (approved): the engine rules NAT-19 (design tokens) and NAT-20 (approved reference screenshots, made after the first build whose look Barry approves) are added to RULES.md and RULES.json; STANDARDS numbering unchanged.
- Step 4, macOS (04-ux-ui/macos): SURFACES.md header and Inputs (V4: NAT-19, NAT-20, ADR-002; no STD-14 or STD-15 cites left; U1 to U13 answered), section 1 (V2, V3), MB1 (K8, V3), SF1 (K2, K7, K45, V2), V1 Home (K11, K13, K34), V2 (K4), V3 (K3, K4, K9, K18; new E19), V4 (K4, K15, K35, V1), V6 (V2, K17), SF3 E12 (U55 defaults and the Eisenhower preset), SF4 (K16), SF5 (K19), SF6 (K20), W1 (K21), section 5 and its diagram (V2, V3), P1 (K4, K10, K12), P2 (K2, K36, K37), P4 (V1), P10 (K13), section 7 (K12, K13, V4; 93 tokens), section 8 (K4, K44, V1). texts.json and TEXTS.md: 341 to 360 keys (new: `common.unsaved.description.aria`, `menubar.timerNotices.aria`, `home.weather.asOf.aria`, `item.doneOutside`, `item.goneOutside`, `duration.otherField`, `dayMenu.arm`, `dayMenu.disarm`, `dayMenu.armAgain`, `arm.requested`, `arm.requested.aria`, `notice.duplicateId`, `notice.commandNotTrusted`, `notice.more.aria`, `first.back`, `capture.noStorage`, `quit.body.other`, `quit.body.day`, `quit.body.settings`; changed: K10, K11, K34, K38, K39, K40, K41). tokens.json: `size.photo.none`, `size.window.split` (K13), `color.overdue` on the icon only (K12). Wireframes redrawn by hand, low fidelity: 08-day.svg (V1, K1), 03-home-empty.svg and 17-widgets.svg (K34), 09-done.svg (K41), 10-first-run.svg (V2, K17, K39); wireframes/README.md rows updated.
- Step 4, CLI (04-ux-ui/cli): COMMANDS.md Inputs (U50 to U63 answered), section 0 (K30, K31, K33), 0.1 and 0.2 (K28 `stintNoAnswer` at exit 7, `ambiguousBoard`, `error.folderNotFound`), 2.1 and 2.10 (K43, K29, K42), 2.7 (K33), 2.11 (U5), 2.13 (K22, K28), 2.14 (K25), 2.16 (K26), "Exit:" lines (K27), section 5 (K23, K24: rows rewritten from their criteria, the "Not CLI or Core" count 31, total 310 unchanged; U55 and V9 rows US-41 AC2 and AC12). texts.json and TEXTS.md: 274 keys (new `effect.timerStoppedOther`, `error.ambiguousBoard`; removed `day.calendar.off`; changed K26, K37, K38, K39). examples: README.md, day.md, plan.md, status.md (K32, K26, K31), start.md (K22, K28, K38), add.md (K38), completed.md, done.md (K31).
- U55 and step 3 V9 agree in both channels: default keys `#urgent`, `#important`, `#follow-up`, `#low` with the labels Urgent, Important, Follow-up, Low; the Eisenhower preset keys `#do`, `#schedule`, `#delegate`, `#eliminate` with the labels "Do first", "Schedule", "Delegate", "Eliminate", all on home (ARCHITECTURE 6.12, SURFACES SF3 E12, COMMANDS section 5, examples).
- Step 3 (approved; health.py shows it stale until re-recorded): US-31 AC12 (K23: the re-arm goes on to `running`, ARCHITECTURE 3.4); US-21 AC1 Given (U11: the main view is not detached); US-27 AC2 and US-41 AC2 (U55: default keys and labels); date-times with seconds (K31) in US-35 AC4, US-42 AC1, AC6, AC7, AC10, AC16 and US-52 AC12. Feature files regenerated (US-21, US-27, US-31, US-35, US-41, US-42, US-52). 03-stories/README.md status line. No new ids.
- Step 2 (approved; health.py shows it stale until re-recorded): ARCHITECTURE.md header, 3.1 (U58), 3.2 Notice kinds `duplicateId` (U54, K36), 3.5 Free and Overlap (U5: timed events only), 5.2 rows `focus list`, `focus add`, `focus completed` (U53, U57, U63), grammar of boards (U50, K30), Output (U51, U52, U54, U57, U59, U60, U61), exit codes 2, 7 and 8 (U50, U56, U62, K28), 5.4 (U62), 6.12 Quadrants, Stint command and KB write command rows (U55, U62, V9). Each changed place ends with "*Updated 21 Dec 2026: <ids>.*". No new AD or interface ids.
- Step 1: no change (FOC-R06 and FLOW.09 already hold; U56 is stated in I2).
- Other files: RULES.md and RULES.json (NAT-19, NAT-20; added by hand in the generated format, as regenerating from the engine would also add the BDD and DOD packs, which V4 did not decide), adr/ADR-002, DECISIONS.md D31 rewritten (NAT-01 to NAT-20, ADR-002), STANDARDS.md intro line, README.md (Where table: questions, ADR-002, UX and UI; status rows for steps 2, 3 and 4), validation/04-r1/VERIFIED.md (Approval), 04-ux-ui/macos/QUESTIONS.md V section intro (Approver column unchanged).
- New question raised: V5 in 04-ux-ui/cli/QUESTIONS.md. K38 asks that the setting key appear only in the JSON `setting` field, but the approved US-44 AC5 asks the message to name `kbWriteCommand`. Until Barry answers, the CLI texts follow the proposal: the app label with the key in brackets.
- Checks: gherkin 0 errors, 0 warnings (649 scenarios); check_ids 0 errors, 0 warnings; check_criteria 0 errors, 0 warnings; check_files 0 errors, 0 warnings; health: form pass for steps 1 to 4, steps 2 and 3 stale (changed since approval), step 4 not yet approved. health.py and counts.py do not count the step 4 U and V questions in the step's own row (the questions files sit in the channel folders).
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 45 architecture decisions, 13 interfaces, 53 stories (P1 21, P2 30, P3 2), 649 criteria (366 main, 283 corner), 634 texts; 01-requirements/QUESTIONS.md 60 answered, 0 open; 02-architecture/QUESTIONS.md 10 answered, 0 open; 03-stories/QUESTIONS.md 42 answered, 0 open; 04-ux-ui/macos/QUESTIONS.md 17 answered, 0 open; 04-ux-ui/cli/QUESTIONS.md 14 answered, 1 open (V5).
- Steps 5 to 7 have not started, so no factory component needs a refresh.

## Step 4: closing round 2 carried (2026-12-21)

- Round 04-r2: closing check of the 04-r1 carry, one lens (CON): 1 finding, kept as K1 (minor), 0 refuted, 0 questions (validation/04-r2/VERIFIED.md). Verified and carried by hand by the orchestrator (session 8be79675), which took over the lock after the process of session fb18103e had ended.
- K1: 04-ux-ui/macos/wireframes/10-first-run.svg now draws Back (`first.back`) at the bottom left of the five steps after the welcome and a last step with Back and Start (`first.start`), as SURFACES V6 E10 and E11 say. No text, token or surface change.
- V5 answered as proposed (Barry: "V5 i follow your proposal"): the plain CLI message names the app label with the key in brackets, the JSON `setting` field carries the key, US-44 AC5 unchanged. The CLI texts already followed the proposal, so nothing else changes.
- Step 4 waits for Barry's approval.

## D47: matrix columns, one or two (2026-12-21)

- Barry: "the quadrant should be configurable. It currently has three columns, i want max two". Recorded as D47: the matrix in the window shows its quadrants in one or two columns, a setting `matrixColumns`, default two, never three. The popover keeps its stacked sections (U4). Carried by hand by the orchestrator, no review round: the change is one setting with two values.
- Step 1: FOC-R63 names the setting (approved step; health shows it changed since approval).
- Step 2: ARCHITECTURE 6.12 new row: default 2, range 1 or 2, another value in `settings.json` counts as 2.
- Step 3: US-19 AC22 (main) and AC23 (corner); feature file regenerated; README index, totals (367 main, 284 corner, 651 criteria) and the FOC-R63 coverage row.
- Step 4: SURFACES V2 layout line, SF3 E30 (pop-up 1, 2), coverage rows US-19 AC22 and AC23; texts.json and TEXTS.md `settings.quadrants.columns` (361 keys); U4 answer marked as changed by D47. No wireframe showed three columns, so none changes. The CLI has no layout and is not affected.
- Changed the same day. Barry: "Configuration could also mean three columns. Default two". D47 now allows one, two or three columns, with two as the default. Changed: FOC-R63, the ARCHITECTURE 6.12 range (1, 2 or 3; another value counts as 2), US-19 AC23 (a 4 in `settings.json` gives two columns), SURFACES V2 layout and SF3 E30 (pop-up 1, 2, 3), and the U4 note.

## Step 4: approved (2026-12-21)

- Barry approved step 4 with D47 after reading PR #8: "Yes. Merge and push please". PR #8 merged (861b198). Steps 1 to 3 re-recorded with the same words, as D47 and the 04-r1 carry had changed them (validation/approvals.json). Lock released.

## Full validation round full-r1 carried (2026-12-21)

- Barry approved the 18 questions of validation/full-r1/VERIFIED.md as proposed (V37, V38, V39 and V6 to V16 and the rest of the list) and the 36 plain corrections as a group. The carrier wrote them into steps 1 to 4. No new decision rows were added, because the round did not ask for any. D5, D23, D36, D38, D39, D40 and D46 were rewritten to what holds now and carry an Updated line; the Carried column is filled for D23, D36, D38, D39 (steps 1 to 4 as far as they reach) and kept for D5, D46 and D47. D38 and D40 also name step 6 or later steps, which are not carried yet.
- Neutral wording (V38): "kb-gate" became "the KB's write gate" and "nightly-pass" became "a nightly script" in DECISIONS, ADR-001, STANDARDS, ARCHITECTURE, REQUIREMENTS, US-26, US-35, US-52 and the question files. The V38 row, this journal and validation/ stay as history.
- Questions files: the validation rows had a stray empty cell before the approval text, which made counts.py show them as open. The empty cell was removed; the approval text is unchanged. The capacity figure (500 tasks per board, D44) and the key `#followup` (1-V37) were added to the old approver cells of Q18, Q20 and U55 as a note, so they stay true.
- Step 1 (01-requirements/REQUIREMENTS.md): FOC-R06, R27, R35, R44, R55, R59, R76, R77, R79, R87, R92, R97 and FLOW.10. Header and the D1 to D47 range.
- Step 2 (02-architecture/ARCHITECTURE.md): header; glossary row Folder backend (K49); 3.2 notice kinds boardsListUnreadable and stintStatusStale; 3.3, 3.4 (new transitions, compare-and-set under state.lock, completed entry stays on the day marked done), 3.5, 4.8, 5.1, 5.2 (focus start, --write-command, exit 5 class), 5.4, 5.5 (15 s outer, 10 s inner), 5.6, 5.9, 5.10, 6.5, 6.9, 6.12, section 7 (FOC-R73, R76), AD-08, AD-20, AD-24, AD-27, AD-28, AD-29, AD-33, AD-35, section 9, 2.1 phase 0 and section 13 spikes. lifecycle.yaml, RULES.md and RULES.json carry the DoD header, NAT-10 note and the NAT-19, NAT-20 note.
- Step 3 (03-stories): new criteria US-09 AC24 and AC25, US-10 AC15, US-17 AC23, US-20 AC13 and AC14, US-25 AC11 and AC12, US-30 AC9 and AC10, US-31 AC13, US-32 AC10 to AC13, US-35 AC11 and AC12, US-37 AC17, US-42 AC17 to AC19, US-44 AC12. Reworded: US-03, US-30, US-31, US-32 (AC9), US-17 (contract v2 Given), US-21, US-23, US-27, US-35 AC10, US-41, US-44, US-46, US-47, US-52, US-53, US-28, US-01, US-15, US-10, US-20. Feature files regenerated with gherkin.py. README index, totals and the coverage rows regenerated.
- Step 4, CLI: COMMANDS.md, texts.json and TEXTS.md (281 keys; new keys error.stintFailed.stop, error.stintFailed.disarm, error.boardsListUnreadable, notice.stintStatusStale, help.backend.set.option.writeCommand; .one and .other keys for hiddenLine and entriesLeftDay), examples start, stop, disarm, backend, add, edit, day, boards-hide-show, matrix, and the README.
- Step 4, macOS: SURFACES.md (status line; V3 edit in place and remove buttons, 4-V6; short block rule and SF3 E24 15 to 60, 4-V7; icon.arm.requested; V6 E12 Quit and SF1 before Start; P2 passing-notice rule, new notice kinds and the VoiceOver rule; SF4 Escape and Return; widget accessibility exception; tokens 96; mapping 348 criteria with rows for the new criteria). texts.json and TEXTS.md (374 keys: .one and .other for notice.more, notice.more.aria, done.title, settings.restoreWindow.unit, first.kbFound; horizon.chip.all, settings.range, row.date.none.aria, item.removeSubtask, item.removeLink, item.removeNote, notice.boardsListUnreadable, notice.stintStatusStale). tokens.json: size.block.min, icon.arm.requested, icon.remove. Wireframes 07, 08, 13, 14.
- Not carried or only partly: (1) US-23 has Needs: O1 on every criterion, but gherkin.py reads only ids like FOC-R01 in Needs lines, so O1 gives no tag; the scenarios are unchanged. (2) US-36 is named in 2-V7 Affects but holds no write-command text, so it was left unchanged. (3) The widget timer lag (V11) is carried as a known limit, not removed. (4) The older journal lines that say "02-architecture/QUESTIONS.md 10 answered" and the D47 heading "one, two or three" are not rewritten (entries are never rewritten); the real counts are in the counts line above. (5) The wireframes show the new rules as text and one resized block, not as redrawn screens.
- New questions raised: none.
- Checks: check_ids, check_criteria (372 main, 302 corner), check_files and gherkin --check (53 features, 674 scenarios) all pass with 0 errors and 0 warnings. health.py: form pass for steps 1 to 4; all four steps show stale, changed since approval.
- Counts after carrying (counts.py): 98 requirements, 12 process steps, 45 decisions, 13 interfaces, 53 stories (P1 21, P2 30, P3 2), 674 criteria (372 main, 302 corner, 0 unmarked), 655 texts; 0 open questions in steps 1 to 4 (63, 24, 44, 15 and 19 answered).
- Factory: factory/components/quadrant/specs already exists, so the factory component must be refreshed from the changed steps 1 to 4 (a new input set and a new run). Nothing under factory/ or 05-code/ was touched. No approval was recorded; the orchestrator does that.

- Steps 1 to 4 re-recorded as approved after the carry (Barry: "yes, approve and merge it"); validation/approvals.json.

## D50: quadrant labels (first numbered D48) (2026-12-22)

- Barry renamed his own task cells on 22 Dec 2026 ("Urgent = urgent and important"; "important should be linked to important") and asked for the same in Quadrant. Recorded as D50: the default labels are "Urgent and important" (`#urgent`), "Important" (`#important`), "Follow-up" (`#followup`) and "Later" (`#low`). The stored keys do not change. Carried by hand by the orchestrator (session 8be79675), labels only.
- Step 1: FOC-R06. Step 2: ARCHITECTURE 6.12 quadrants row. Step 3: US-27 AC2, US-41 AC2, feature files regenerated. Step 4: SURFACES SF3 E12, COMMANDS section 5 (US-41 AC2 row), CLI examples (completed, home, list, matrix), wireframes 05, 07, 12, 14. No new ids, no criteria added or removed.
- Steps 1 to 4 show as changed since approval until Barry approves this change.
- The factory already took the steps (runs 1 to 1c; run 2 running on the earlier input): the component needs a new input set, and the built core carries the old default labels until a run picks D48 up.
- Checks: gherkin, check_ids, check_criteria 0 errors; check_files 9 errors, all em dashes inside tool output (semgrep.json) of the exported runs 1 and 1b, already on main and not from this change.
- Barry approved D50 (then D48) ("Yes", 22 Dec 2026); PR #25 merged; steps 1 to 4 re-recorded.
- Renumbered D48 to D50 on 22 Dec 2026: D48 was already ADR-003 (phase 0, PR #20) and D49 is the CLI freeze (PR #21, open). check_ids did not catch the duplicate decision id. Ids only, no content change.
- 22 Dec 2026, later: Barry changed D50 to the Eisenhower labels ("Make Eisenhower labels the default please, but this is really minimal, no need to rerun the tests for this"): Do first (`#urgent`), Schedule (`#important`), Delegate (`#followup`), Eliminate (`#low`). Keys unchanged. Carried to the same places as before; no review round and no factory test rerun, by Barry's instruction.
- Barry approved D50 ("yes", 22 Dec 2026); PR #27 merged (b454206); steps 1 to 4 re-recorded.

## Any item on the day planner can be armed (2026-12-23)

- The rule in Q7, FOC-R41 and FOC-R44: a task or a quick item can be armed; calendar events cannot. US-14 AC3, US-17 AC3, their feature files, ARCHITECTURE and SURFACES say the same.
- Barry approved it ("merge pull request 32 and record my approval", 23 Dec 2026); steps 1 to 4 re-recorded.
- The factory's copy of the specifications is refreshed at the next handover.

## Changes made by hand carried into steps 1 to 4 (2026-12-30)

- The app was changed by hand after run 2b, from 22 to 28 Dec 2026 (CR-01 to CR-19, CR-N1 and fixes of known issues). The specifications now describe the app as it is on main (c05af8a). Decisions D51 to D60 record what Barry asked for. No code was changed.
- Step 1: new FOC-R99 (start focus now), FOC-R100 (bell), FOC-R101 (waiting on me), FOC-R102 (add and delete a board); changed rows for the first start, Home, the matrix, the day, the photo, the Claude Code folder and the KB board form.
- Step 2: 4.1, 5.1 to 5.11, 6.9, 6.12, new AD-46 to AD-49 and I14.
- Step 3: new US-55 to US-59; new and changed criteria in US-01, US-02, US-04, US-09, US-10, US-14, US-15, US-17, US-19, US-26, US-35, US-37, US-38 and US-48. Feature files regenerated.
- Step 4, macOS: SURFACES.md (415 criteria mapped), 424 texts, 124 tokens. Step 4, CLI: `focus boards add` and `focus boards delete` (COMMANDS 2.3a, 294 texts, a new example made with the test build). The texts are equal to those in the app and in `focus`.
- Docs of the build: TEST-SEAMS (the variables work in the test build only) and FILE-FORMAT (photo sources, `handoffFolder`, `bell`, `notes`).
- Screenshots renewed with made-up tasks and the test build; `settings-boards.png` is new.
- Known gaps, not hidden: (1) the colours of the weather card are in HomePage.swift and not in Tokens.swift, which NAT-19 asks; tokens.json names them. (2) The wireframes were not drawn again; their README says where they differ. (3) tools/check_examples.py reports 22 differences on the CLI examples, the same 22 on main before this change; the new example passes.
- Checks: see the pull request. Steps 1 to 4 show as changed since approval until Barry approves this change.
- Barry approved the changed steps 1 to 4 ("yes", 30 Dec 2026); steps 2 to 4 re-recorded in validation/approvals.json. Step 1 is approved too, but health.py did not record it: it asks for a walkthrough of step 1 first (no 01-requirements/WALKTHROUGH.md).
- The walkthrough of step 1 is skipped: the requirements describe the app as built and in daily use (Barry: "yes", 30 Dec 2026; `walkthrough_skipped` in lifecycle.yaml). The approval of step 1 is recorded in validation/approvals.json.

## Checks before 1.0.0 (2026-12-30)

- Clean account: a macOS 27.3.1 virtual machine that never had Quadrant, with the zip as a download. The first start is blocked as the README says; Open Anyway asks for an administrator's password, which the README now says. Checked up to that password; past it with the README's xattr line. The app then starts at once without a question, with the boards Work and Personal.
- Found there and fixed: at the first bell Quadrant always warned that notifications were off, also after Allow. macOS reports "denied" while its question is open, and the app checked twice. All checks now wait for the one open question (`PermissionQuestion`, test `everyoneWaitsForTheOpenPermissionQuestion`). Allow gives no warning and the bell rings; Don't Allow still gives the warning.
- Regression on the release build, in the real app: CR-01, CR-02 (leading date, block id), CR-03, CR-05 to CR-19 and CR-N1. After the bell fix, the first start, the bell, Home, the matrix and the quick items were run again on the final build. CR-17: a quick item keeps its day when its time changes; `anEntryMovedToAnotherDaySaysWhere` covers the notice. CR-04 (colours) by the screenshots of today. Start focus and arming were run without Stint; with Stint they are covered by the tests with the stand-in.
- `theFirstRunStoresTheKnowledgeBase` is replaced by two tests: the first start is ready without questions, and a first run left half way still works. All tests pass (333).
- README, FILE-FORMAT and the build README match the app; the help of every `focus` command was compared with CLI.md.

## One folder for SAIL (2026-12-30)

- Everything about how the app was made moved into `sail/`, and the source code from `05-code/quadrant/` to `app/` (Barry's idea). Paths in older entries, reviews and run records are the old ones.
- The Definition of Done, the status and the list of documents moved from the main README to `sail/README.md`.

## The tests at the top (2026-12-30)

- The source code is in `app/` and the acceptance tests are in `tests/`, at the top of the repository, because that is what visitors look for (the owner's ask). `05-code/` and `06-testing/` point there. The run folders keep their own records. The acceptance tests are those of run 2b, unchanged.
