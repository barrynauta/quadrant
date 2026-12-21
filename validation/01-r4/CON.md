# Validation 01-r4: consistency (CON)

Scope: round 4, the confirmation round after round 3. D42 (Stint, no pause in Quadrant), D43 (board setting, view choice only) and the counts. Files read: REQUIREMENTS.md, QUESTIONS.md, DECISIONS.md (all columns), STANDARDS.md, README.md, LOGBOOK.md, lifecycle.yaml, JOURNAL.md (round 3 entries only). counts.py: 98 requirements, 12 process steps, QUESTIONS.md 57 answered, 0 open.

| Id | Severity | Step and id | Quote | Problem | Proposed fix |
|---|---|---|---|---|---|
| CON-1 | minor | 1, QUESTIONS.md line 5 | "Q1 to Q24 and V1 to V27 by Barry (as proposed or in his own words), V28 by decision D41." | The top line lists answers up to V28 only. V29 to V33 are answered and carried (section "Validation round 3", counts.py 57 answered), so the status line is incomplete. Nothing contradicts a decision. | Add "V29 to V33 by Barry (all as proposed)" to the line. |
| CON-2 | minor | 1, LOGBOOK.md heading of 21 Dec 2026 | "baseline approved, step 1 written and reviewed twice" | The same section reports round 3 and D42, so "twice" is stale next to README ("three review rounds carried"). | Change to "reviewed three times". |
| CON-3 | minor | lifecycle.yaml `dod` item checked_in vs README.md and DECISIONS.md D40 | yaml: "committed, and pushed to GitHub where the project has a repository there"; README: "committed and pushed to GitHub" | The two wordings of the same DoD item differ. The yaml wording follows V28 and is the wider one. | Align README (and the D40 text) to the yaml wording, or the reverse. |

Checked without a finding:
- D42 (Stint can pause for other apps, Quadrant never asks it to): same in D42, FOC-R91, FOC-R97, FOC-R49, FOC-R47, FOC-R59, section 7, QUESTIONS V6 and V32, LOGBOOK round 3. The JOURNAL round 2 line that said otherwise is corrected in its own later entry.
- D43 (board setting, view choice only, all ticked by default, CLI and agents see every board): same in D43, FOC-R98, FOC-R63, FOC-R81, FOC-R56, FOC-R58, FOC-R55, FOC-R31, FOC-R96, FLOW.11, V29, V30, LOGBOOK.
- Counts: 98 requirements, 12 flows, D1 to D43 (43 rows) match README, STANDARDS.md, DECISIONS.md intro, JOURNAL and counts.py. The DoD has 13 items in README, D40 (9 by SAIL, 4 by Barry) and lifecycle.yaml.
- Affects lists of V29 to V33 are reflected in the named requirements, including FOC-R45, FOC-R48, FOC-R59, FOC-R95, FOC-R97 for V33.
- DECISIONS.md rows D7, D23, D28, D29, D36 and D42 read as true now (Stint); no "changed by" pointers; Carried column empty on purpose.
- README status table, STANDARDS.md (STD-04, STD-11, STD-15) and lifecycle.yaml (interface comment, prefixes) agree with the above.
