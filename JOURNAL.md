# Focus app v2: journal

Started 2026-12-19. Operator: Claude Code. Approver of every step: Barry (business owner, architect, product owner, designer, operator at the factory gates, document owner).

## Prepared (2026-12-19)

- Process folder set up from the spec-lifecycle templates (engine ~/src/spec-factory). Local git only, no remote.
- Dictation: the 13 phone notes of 19 Dec 2026 copied into `dictation/` (originals stay in the KB inbox).
- DECISIONS.md: D1 to D14 from the dictation, taken by Barry before step 1.
- STANDARDS.md: a proposed baseline for a native macOS app; every row `proposed` until Barry approves it.
- Nothing written in steps 1 to 4 yet; no agent has run.
- 20 Dec 2026: carried the two calendar inclusion notes of 20 Dec (requirement change and its default) into `dictation/` and DECISIONS.md as D32.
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
