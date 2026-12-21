# Validation 1-r4: verified findings

Verifier: one fresh agent. Every finding of every lens checked against the text itself, with an own quote. Duplicates merged into clusters. Nothing decided: the questions at the end go to the approver. V1 to V33, Q1 to Q24, D42 and D43 are decisions, not findings.

Lenses: CON, REQ, TST. Findings in: 10. Kept: 6 clusters (blocker 0, major 2, minor 4). Refuted: 0. Merged: 8 findings into 4 clusters (REQ-1 with TST-1, REQ-2 with TST-2, REQ-3 with TST-3, CON-1 with CON-2).

## Kept

| Cluster | Severity | Findings | Step and id | Verdict | Own quote | Proposed fix | Needs a choice |
|---|---|---|---|---|---|---|---|
| K1 | major | REQ-1, TST-1 | 1 FOC-R98, FOC-R59, FOC-R85 | CONFIRMED | FOC-R98: "The CLI, Claude Code and nightly-pass still see and change every board"; "the app ... do not show its tasks in the matrix, home, day or done views"; FOC-R59: "`focus start` works for a task on today's day view" | Say what happens when the CLI puts a task of an unticked board on the day, arms or starts it, and what a change of the choice through the CLI does while the app is closed. See V34. | yes |
| K2 | major | REQ-2, TST-2 | 1 FOC-R97, FOC-R45, FOC-R47, FOC-R59 | CONFIRMED | FOC-R97: "If Stint is installed but does not answer, refuses, or its status cannot be read, one rule holds for every failed request ... an armed task whose start failed is shown as missed"; FOC-R47: "the armed task waits" | A refusal because a timer already runs is a wait (FOC-R47), not a failure; say whether "Stint not installed" falls under the failure rule for an armed start and for the CLI. See V35. TST rated "Stint not installed" a plain correction; kept in this cluster because it changes the same sentence. | yes |
| K3 | minor | REQ-3, TST-3 | 1 FOC-R56, FOC-R98, FOC-R31 | CONFIRMED | FOC-R56: "it uses the first shown board"; FOC-R98: "With every board unticked, the views show one line"; FOC-R31: "scheduled tasks that the new backend does not hold, and their armed timers, are removed from the day" | (1) Quick capture with every board unticked, see V36. (2) Plain correction: in FOC-R31 add "and a running timer for them is stopped (FOC-R85)", so it matches FOC-R98 and FOC-R96 ("its armed or running timer ends as in FOC-R85"), as V30 already said "the same outcome". Re-rated from major (REQ): a state reached only by unticking every board, and part (2) only aligns wording with V30. | yes, part 1 only |
| K4 | minor | TST-4 | 1 FOC-R95, FOC-R85 | CONFIRMED | FOC-R95: "stays until he dismisses it or the cause is gone"; FOC-R85: "a stop sends no end notification" | (1) FOC-R95: a notice for a failed request to Stint stays until dismissed. (2) FOC-R85: mark "a stop sends no end notification" as Stint's own specification, as in FOC-R97. | no |
| K5 | minor | CON-1, CON-2 | 1 QUESTIONS.md status line; LOGBOOK.md heading | CONFIRMED | QUESTIONS.md: "Q1 to Q24 and V1 to V27 by Barry (as proposed or in his own words), V28 by decision D41."; LOGBOOK.md: "step 1 written and reviewed twice" | Add "V29 to V33 by Barry (all as proposed)" (and the round 4 answers once given); change the heading to "reviewed three times" (four after this round is carried). | no |
| K6 | minor | CON-3 | 1 README.md DoD list, DECISIONS.md D40, lifecycle.yaml `dod` | CONFIRMED | lifecycle.yaml: "committed, and pushed to GitHub where the project has a repository there"; README.md: "committed and pushed to GitHub" | Align README.md and D40 to the lifecycle.yaml wording. | no |

Verdicts: CONFIRMED (checked in the source, own quote given), PLAUSIBLE (consistent with the source, not settled by it).

## Refuted

| Finding | Why it does not hold | Own quote |
|---|---|---|
| none | | |

## Questions for the approver

| # | Finding | Proposed answer | Why | Level | Affects | Approver |
|---|---|---|---|---|---|---|
| V34 | K1: The CLI puts a task of an unticked board on today's day view, or arms or starts it. And the CLI changes the board choice while the app is closed. What happens? | The CLI may act on any board (V29). A task of an unticked board that is on the day is shown in the day view with its board name, and its timer works as for any other task. A change of the choice through the CLI has the same outcome as in settings (V30), applied at once by the CLI. | The CLI and agents see every board (V4, V29); a timer must never run for a task the app does not show. | story | FOC-R98, FOC-R59, FOC-R85, FOC-R96 | |
| V35 | K2: Quadrant asks Stint to start an armed task, but Stint refuses because a timer already runs (Quadrant did not know yet). And Stint is not installed at all. What happens? | A refusal because a timer already runs means wait (FOC-R47): the task starts when that timer ends, if its slot still runs. Every other failed request means missed, as in V33. "Stint not installed" counts as a failed request: an armed start is missed with a notice, the CLI exits with an error; the one line stays where the timer would be. | Today the same event leads to "wait" in FOC-R47 and "missed" in FOC-R97, and "not installed" has no outcome for an armed task. | story | FOC-R97, FOC-R45, FOC-R47, FOC-R59, FOC-R95 | |
| V36 | K3: Every board is unticked and Barry uses the quick capture hotkey. What happens? | The capture box says in one line that no board is shown, with a link to the setting, and saves nothing. | There is no "first shown board" to fall back to; saving to a hidden board would lose the task from view. | story | FOC-R56, FOC-R98 | |

## Approval

2026-12-21: Barry answered V34 to V36 "All three as proposed" and chose to carry them and confirm with a short round 5 ("Go for a"); the plain corrections of this round are carried with them.
