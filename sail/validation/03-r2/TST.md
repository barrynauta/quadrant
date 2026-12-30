# Validation 3-r2: lens TST (testability)

Reviewer: one fresh agent, this lens only. Read only the files named in the brief. The writer's reasoning was not available. Closing check after round 03-r1 was carried: the review looked mainly at the criteria added or changed since e712f84 (`git diff e712f84..HEAD`), now 649 in all. Answered questions in QUESTIONS.md are decisions and are not reported again.

Files read: validation/03-r1/TST.md (to check the carried fixes); the step 3 diff since e712f84 (features and stories); 03-stories/US-13.md, US-15.md, US-20.md, US-30.md, US-35.md, US-37.md, US-41.md, US-47.md (sections); 03-stories/QUESTIONS.md (S1 to S9, C1 to C15, C50 to C57); 02-architecture/ARCHITECTURE.md (3.4, 3.5, 4.1, 4.12, I2, I5, I13, 5.2, 5.6, 6.4, 6.12, AD-06, AD-13, AD-15, AD-22, AD-23, AD-28); adr/ (listing); 01-requirements/REQUIREMENTS.md (FOC-R68 and the FLOW.12 row); the check output checks-03r2.txt (check_criteria and check_ids: 0 errors, 0 warnings, PASS).

No blocker and no major found. Two minors are listed because each is fixed with one line.

| Id | Severity | Step and id | Quote | Problem | Proposed fix |
|---|---|---|---|---|---|
| TST-1 | minor | 3, US-41/AC12; 2, 6.12 | "When the Eisenhower preset is chosen through the core settings Then the quadrants carry the Eisenhower labels" | Step 2 never names the Eisenhower labels or keys (6.12 says only "the Eisenhower set is an optional preset"), and the core has no command that picks a preset, so the When and the Then have no fixed value a test can check. | Name the preset's keys and labels in the quadrants row of 6.12 (step 2), and write the When as a concrete action, for example "settings.json holds the quadrants of the Eisenhower preset and I run `focus matrix --json`", with the Then listing the labels. |
| TST-2 | minor | 3, US-47/AC8; 2, I2 `focus day`, I13 | US-47 AC8: "Given calendar access is refused When I run `focus day` Then the event log holds one `permissionRefused` event"; I2: "otherwise ... one line, \"open Quadrant to allow the calendar\", and exit 0" | I13 lists the class `permissionRefused`, but I2 does not say that the CLI logs it when `focus day` finds no calendar access, so a build that follows I2 literally fails this criterion. It also does not say whether a run on every `focus day` logs again (one event per run or once). | Add to the I2 `focus day` row (step 2): "logs one `permissionRefused` event per run when access is not granted". Or keep I2 as is and drop the first Then from AC8. Preference: the I2 line. |

Areas checked without a finding:
- 03-r1 TST-1 to TST-13 carried: US-30 AC1 and AC6 now follow FOC-R47 (no request while a timer runs), US-30 AC7 keeps the refusal path for an unknown timer; US-42 AC16 re-reads `completedAt` and checks the restore window; US-43 AC11 counts 4 merges; US-15 AC1, AC2, AC10 give exact times that match "snaps to the nearest 15 min step" (3.5); US-46 AC6 gives a range and the class `busy` (5.2); US-47 AC4 gives the byte count and matches the I13 rotation rule; US-03 AC8 names the arguments; US-35 AC1 uses a stand-in that writes nothing; US-20 AC5 and AC9 now observable; US-05 AC9 and US-01 AC7 swap the dates; US-08 AC12 checks the app writes through `focus` (I5); US-40 AC16, US-50 AC16, US-31 AC12, US-49 AC15 cover the I2 options and notices named in TST-12; US-35 AC4 follows AD-13 (00:00 local time).
- Placing at 23:45 (US-13 AC13, AC14, US-50 AC17): match 3.5 and C53, never moved to another day.
- Calendar overlap (US-15 AC14): matches C54 and 3.5 "Free".
- Late start (US-17 AC22: 10:20 launch gives focus to 10:55, break to 11:00): matches AD-23, 6.4 and the v2 request form of 5.6.
- Restore interrupted after the board write (US-42 AC15): matches AD-06 (move journal names the restore, the board copy is kept).
- `arm` ended and arming again (US-31 AC12): matches the 3.4 transitions and the I2 `focus start` row.
- Quick item remove and rename (US-14 AC10 to AC12): match 3.5 and V8 (day.json only, title limit of AD-19).
- KB write command at first run and in settings (US-37 AC13, AC14, US-19 AC19, AC20): match I5, 6.5 trust check and C7.
- Backend switch after discard (US-19 AC21) and discard of a failed save (US-44 AC11): match AD-39 and FOC-R86.
- First run without boards and a gone folder (US-37 AC15, AC16): match 4.1 (5-second retry for 60 seconds) and the loading state of 4.12.
- Conflict copy question and answer kept (US-49 AC11 to AC14): match AD-14 and STD-03.
- Unsorted drop and menu item (US-07 AC8, AC9): match C52.
- Not-available-offline retry (US-04 AC15): matches AD-15.
- Quarantine leaves no task text in state, cache or log (US-26 AC16): matches I13 and the memory-only rule of FOC-R86.
- Accessibility additions (US-20 AC11, AC12, US-23 AC13): each has one action and a spoken result.
- Main and corner marks of the new criteria: no business rule found marked corner by mistake.
