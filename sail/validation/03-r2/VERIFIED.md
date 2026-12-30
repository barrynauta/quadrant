# Validation 3-r2: verified findings

Verifier: one fresh agent. Every finding of every lens checked against the text itself, with an own quote. Duplicates merged into clusters. Nothing decided: the questions at the end go to the approver.

Decided, not findings: D1 to D46 and the answered questions of steps 1 to 3 (V1 to V8 of round 1 in 03-stories/QUESTIONS.md). Bar: "good enough" (D37). This round is a closing check after the carry of 03-r1.

Lenses: CON, TST. Findings in: 5 (CON 3, TST 2). Kept: 5 in 5 clusters (blocker 0, major 0, minor 5). Refuted: 0. Merged: 0. Needs a choice: 2 clusters (V9, V10). Plain corrections: 3 clusters.

## Kept

| Cluster | Severity | Findings | Step and id | Verdict | Own quote | Proposed fix | Needs a choice |
|---|---|---|---|---|---|---|---|
| K1 | minor | CON-1 | 2, ARCHITECTURE sequence "Complete and restore" (line 407) | CONFIRMED | "App->>Store: done tasks of the last 24 h from board and done file (FOC-R24)"; FOC-R24 reads "tasks completed within the restore window (FOC-R25, default 24 hours)". | Change the line to "done tasks within the restore window (default 24 h) from board and done file (FOC-R24, C51)". | no |
| K2 | minor | CON-2 | 1, FOC-R25 | CONFIRMED | "up to and including 24 hours after completion (a setting, FOC-R63) ... After 24 hours it is not offered." FOC-R24 already says "restore window". | Reword to "up to and including the end of the restore window (a setting, FOC-R63, default 24 hours) ... After the window it is not offered." Same fix in the FLOW.06 wording if it names 24 hours (it says "after the restore window", so no change there). | no |
| K3 | minor | CON-3 | 3, 48 criteria headings in US-01 to US-50 | CONFIRMED | "**AC8 (corner)  " in US-47 (no closing `**`); a count of headings matching `^\*\*AC[0-9]+ \((main\|corner)\)  $` over US-*.md gives 48, the number of criteria added in the carry. | Close the bold on those 48 headings with one sed pass, then rerun gherkin.py and the checks. | no |
| K4 | minor | TST-1 | 3, US-41 AC12; 2, 6.12 quadrants row | CONFIRMED | US-41 AC12: "When the Eisenhower preset is chosen through the core settings Then the quadrants carry the Eisenhower labels". ARCHITECTURE 6.12: "the Eisenhower set is an optional preset (D5)". D5 and FOC-R06 only say "The Eisenhower names are an optional preset". No label or key is named anywhere, and no command picks a preset. | Name the preset keys and labels in the 6.12 quadrants row and write the When as a concrete action. See V9. | yes (V9) |
| K5 | minor | TST-2 | 3, US-47 AC8; 2, I2 `focus day`, I13 | CONFIRMED | US-47 AC8: "Given calendar access is refused When I run `focus day` Then the event log holds one `permissionRefused` event". I2 `focus day`: "otherwise ... one line, \"open Quadrant to allow the calendar\", and exit 0" and says nothing about the log. I13 lists the class `permissionRefused` only. | Add the logging to the I2 row, or drop the first Then of AC8. See V10. | yes (V10) |

Re-rating: none. All five stay minor: each is fixed with one line and none can make a build fail.

## Refuted

| Finding | Why it does not hold | Own quote |
|---|---|---|
| none | | |

## Questions for the approver

Rows for 03-stories/QUESTIONS.md, section "Validation round 2". Ids continue after V8 of that file. Both change step 2 and step 3 text. K1 to K3 are plain corrections for group approval.

| # | Finding | Proposed answer | Why | Level | Affects | Approver |
|---|---|---|---|---|---|---|
| V9 | K4 (TST-1): the Eisenhower preset has no named keys or labels, and no command picks it, so US-41 AC12 cannot be checked. Which labels, and how is it chosen? | Preset keys and labels: "do" = "Do first", "schedule" = "Schedule", "delegate" = "Delegate", "eliminate" = "Eliminate", all four on home. Chosen by editing the quadrants in `settings.json`; the core has no preset command. AC12 When becomes: settings.json holds the quadrants of the Eisenhower preset and I run `focus matrix --json`; Then it lists those four labels in that order. | A test needs fixed values. The classic Eisenhower names are the least surprising choice, and a preset command would be a new feature (D5 only calls it optional). | contract | step 2: ARCHITECTURE 6.12 quadrants row; FOC-R06, D5 (step 1 wording unchanged); step 3: US-41 AC12 | |
| V10 | K5 (TST-2): does `focus day` log a `permissionRefused` event when it finds no calendar access? | Yes: add to the I2 `focus day` row "logs one `permissionRefused` event per run when access is not granted", and keep US-47 AC8 as written. | I13 already has the class and AC8 expects it; the log is how you see why the calendar is missing. One event per run is simple and bounded by the I13 log rotation. | contract | step 2: I2 `focus day`, I13; step 3: US-47 AC8 | |

## Approval

2026-12-21: Barry approved the plain corrections K1 to K3 of this round and V9 and V10 as proposed ("Approve the minor fixes, then open the PR"). Carried by the orchestrator by hand, no carrier run.
