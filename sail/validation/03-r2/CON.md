# Validation 3-r2: lens CON

Reviewer: one fresh agent, this lens only. Read only the files named in the brief. The writer's reasoning was not available.

Scope: closing check after the carry of 03-r1 (git diff e712f84..HEAD). Only blockers and majors that would make a build fail or a test impossible; minors only where trivially fixable. Answered questions are not reported again.

Files read: STANDARDS.md, DECISIONS.md, README.md, JOURNAL.md, 01-requirements/REQUIREMENTS.md, 02-architecture/ARCHITECTURE.md, 03-stories/README.md, 03-stories/QUESTIONS.md, 03-stories/US-01 to US-50 (the changed ones, through the diff, and US-37, US-08, US-42 in full where needed), validation/03-r1/VERIFIED.md (K36, K48 rows), check output checks-03r2.txt (check_ids and check_criteria pass, 53 stories, 649 criteria, 366 main, 283 corner).

| Id | Severity | Step and id | Quote | Problem | Proposed fix |
|---|---|---|---|---|---|
| CON-1 | minor | 2, ARCHITECTURE 4.x sequence "Complete and restore" (line 407) | "App->>Store: done tasks of the last 24 h from board and done file (FOC-R24)" | Stale after C51: FOC-R24, D20, I2 `focus completed`, the `readDone` row of the step 3 README and US-08 all say "within the restore window". A builder reading the diagram would hard-code 24 hours. Trivial. | Change to "done tasks within the restore window (default 24 h) from board and done file (FOC-R24, C51)". Plain correction in step 2. |
| CON-2 | minor | 1, FOC-R25 | "up to and including 24 hours after completion (a setting, FOC-R63) ... After 24 hours it is not offered." | After C51 the window is a setting (1 to 168 hours) and FOC-R24 and D20 name it "the restore window"; FOC-R25 still fixes the second sentence at 24 hours. Not a build blocker (the "a setting" clause rules), but it reads as two numbers. Trivial. | Reword to "up to and including the end of the restore window (a setting, FOC-R63, default 24 hours) ... After the window it is not offered." Plain correction in step 1, Barry's OK. |
| CON-3 | minor | 3, the 48 new criteria (US-04 AC15, US-07 AC8, AC9, US-09 AC17 to AC23, US-13 AC11 to AC14, US-14 AC10 to AC12, US-15 AC13, AC14, US-19 AC19 to AC21, US-37 AC13 to AC16, US-49 AC11 to AC15, US-50 AC16, AC17, and the others listed in JOURNAL.md) | "**AC13 (main)  " (no closing `**`; older criteria read "**AC8 (main)**  ") | The heading bold is not closed, so the Markdown renders the criterion garbled (the bold pairs with the next `**Given**`). check_criteria and gherkin.py pass, so no build impact, but a reader trips over it. Trivial. | In step 3, close the bold on every heading that matches `^\*\*AC[0-9]+ \((main|corner)\)  $` (one sed pass), then rerun gherkin.py and the checks. |

No blockers, no majors.

Areas checked with no finding:
- C50 (default calendar for new events): FOC-R37, D32, ARCHITECTURE 4.1 and 6.12, US-12, US-37 AC6 agree.
- C51 (Done view within the restore window): FOC-R24, D20, I2 `focus completed`, US-08, US-42, step 3 README `readDone` agree (apart from CON-1, CON-2).
- C52 (unsorted strip clears the key): FOC-R17, I2 `focus move --quadrant none`, US-07 AC8, AC9 agree.
- C53 (after 23:45 or no free quarter hour: 23:45, cut at midnight, overlap marker): ARCHITECTURE 3.5 and I2 `focus plan`, US-13 AC13, AC14, US-50 AC17 agree.
- C54 (calendar events count for overlap): FOC-R43, ARCHITECTURE 3.5, US-15 AC14 agree.
- C55 (home hidden line counts home quadrants, no line at 0): FOC-R20, US-48 agree.
- C57 (detached frame kept across restarts): FOC-R53, ARCHITECTURE 6.12, US-22 AC6 agree.
- V1 (KB write command picked, trust check): ARCHITECTURE 4.1, 6.5, 6.12, US-19 AC19, AC20, US-37 AC13, AC14 agree.
- V2 (version 0 done date at 00:00 local): D20, AD-13, I3 version 0, US-35, US-42 agree.
- V4 (no start request while Stint's status shows a timer): FOC-R47, ARCHITECTURE 3.4, AD-27, AD-28, US-30 agree.
- V5 (no-boards state, no board creation): ARCHITECTURE 4.1, US-37 AC15 agree.
- V7 (`entriesLeftDay` notice): ARCHITECTURE 3.2 and notices, US-19, US-31 agree.
- V8 (quick item remove and rename): FOC-R41, ARCHITECTURE 3.5, US-14 AC10 to AC12 agree.
- K15 (restore journal entry, AD-06): US-42 AC15 matches.
- K48 (loading state during the 60-second wait): US-37 AC16 does not contradict AC8 (state without boards at 60 seconds).
- C13 (`cli:cli` source): ARCHITECTURE 3.1, I2, I13 agree.
- Error classes: `restoreWindowPassed`, `folderGone` and the rest of the step 3 README list exist in the `StoreError` enum of ARCHITECTURE 5.2.
- DECISIONS rows D10, D16, D19, D20, D26, D32: Affects and Carried columns match the new criterion numbers and steps.
- STANDARDS: STD-02 cite (US-20 AC9) and STD-13 licence (MIT, D41 and README LICENSE) are recorded as approved plain corrections K14 and K36; no departure without an ADR.
- Counts: JOURNAL.md, README.md and 03-stories/README.md (53 stories, 649 criteria, 366 main, 283 corner; 40 step 3 questions answered) match counts.py.
- Status: README status rows match the QUESTIONS.md files (0 open in steps 1 to 3) and JOURNAL.md.
