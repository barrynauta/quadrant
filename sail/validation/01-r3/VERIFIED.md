# Validation 01-r3: verified findings

Verifier: one fresh agent. Every finding of every lens checked against the text itself, with an own quote. Duplicates merged into clusters. Nothing decided: the questions at the end go to the approver.

Lenses: REQ, TST, CON (scope D42, the timer as the separate app Stint, and D43, the board setting FOC-R98). Findings in: 24 (REQ 7, TST 7, CON 10). Kept: 24 in 13 clusters (blocker 0, major 8, minor 5). Refuted: 0. Merged: 24 findings into 13 clusters.

Of the 13 clusters: 5 need a choice (V29 to V33); 8 are plain corrections, some with a part for step 2.

Guidance applied: Q1 to Q24, V1 to V28, D42 (Quadrant has no pause; Stint can pause for other apps), D43 (all boards ticked by default, configuration over code) and V4 (no per-board "hidden from agents" setting) are decisions. Stint's contract details go to "For step 2". Stale text, counts and ranges are plain corrections. A finding that touches several clusters is counted once, in its main cluster; the other cluster names it as "also".

## Kept

| Cluster | Severity | Findings | Step and id | Verdict | Own quote | Proposed fix | Needs a choice |
|---|---|---|---|---|---|---|---|
| K1 | major | REQ-4, TST-1, CON-1 | 1 FLOW.05 | CONFIRMED | FLOW.05 failure exits: "Barry stops, pauses or resumes: FOC-R91" against FOC-R91: "There is no pause in Quadrant" | Change to "Barry stops a running timer or disarms an armed task: FOC-R91 (no pause in Quadrant)". | no |
| K2 | minor | CON-3 | JOURNAL.md, round 2 carry entry | CONFIRMED | "asks Stint to start, stop, pause or resume" and "D42 lets Quadrant ask Stint to pause and resume; this supersedes \"no pause in v2\" of V6" | Add a dated correcting line: D42 as finally decided, Stint can pause for other apps, Quadrant never asks it to, V6 holds; the Stint contract item "what a pause does to the slot" is dropped. Severity down: the journal is the record, the requirements already read right. | no |
| K3 | major | TST-2, CON-4 | 1 FOC-R63, FLOW.11 | CONFIRMED | FOC-R63: "A settings screen configures: quadrant names and count, which quadrants the home view shows, weather location, ..." (no boards); FLOW.11: "Change settings: quadrants, sources, calendar, backend, timers, horizon, theme, launch at login, hotkey" | Add "which boards are shown (FOC-R98)" to FOC-R63 with D43 in its source; add "boards shown" and FOC-R98 to FLOW.11. | no |
| K4 | major | CON-2 | 1 FOC-R08, section 2 scope | CONFIRMED | FOC-R08: "urgent and important tasks from every board"; scope: "urgent and important tasks from all boards" | "from every shown board (FOC-R98)" in both; add D43 to the source of FOC-R08. | no |
| K5 | minor | CON-5, CON-10 | README, DECISIONS intro, STANDARDS, REQUIREMENTS intro | CONFIRMED | README: "Requirements (97)" and "Decisions (D1 to D42)"; REQUIREMENTS line 5: "DECISIONS.md rows D1 to D42"; README status: "timer requirements rewritten for Stint (D42); a short round 3 on them is next" | 98 requirements; D1 to D43 in README, DECISIONS intro (D15 to D43), STANDARDS and REQUIREMENTS intro; README status names the board setting (D43) in round 3. Severity down: counts only. | no |
| K6 | major | REQ-1, REQ-2, CON-8 | 1 FOC-R98, FOC-R81, FOC-R56, FOC-R58, FOC-R26 | CONFIRMED | FOC-R98: "does not show its tasks in ... the CLI lists, and never writes to it"; FOC-R81: "There is no per-board \"hidden from agents\" setting in v2." | See V29. Whichever answer, FOC-R98 says what the CLI sees and whether an unticked board can be the capture default or a move target. | yes, V29 |
| K7 | major | REQ-3, TST-3, CON-6, CON-7 | 1 FOC-R98 vs FOC-R31, FOC-R85, FOC-R55, FOC-R25 | CONFIRMED | FOC-R98: "An unticked board is left untouched in its backend"; FOC-R31 gives a day outcome for a backend switch, FOC-R98 none. FOC-R98 names "the menu bar count", which no requirement defines (FOC-R95: the icon shows a waiting notice) | See V30. Also, as plain corrections: name the widget among the app's surfaces, drop "menu bar count". TST-3 point (1) is in V29; point (5) goes to step 2. | yes, V30 |
| K8 | major | REQ-5, TST-7 | 1 FOC-R85, FOC-R48, FOC-R49, FOC-R55, FOC-R91, FOC-R97 | CONFIRMED | FOC-R49: "There is one running timer, wherever it was started (the Quadrant app, the CLI or the classic Pomodoro, Focus Board or Stint itself)"; FOC-R85: "a running timer is stopped by Quadrant asking Stint to stop it" | See V31. Where the refusal message text comes from (Stint's, shown unchanged) is contract: step 2. | yes, V31 |
| K9 | major | REQ-6 | 1 FOC-R91, FOC-R49, FOC-R47, FOC-R71 | CONFIRMED | FOC-R91: "Stint can pause for other apps, but Quadrant never asks it to"; FOC-R71: "The end time of a timer is right to within 1 second" | See V32. | yes, V32 |
| K10 | major | REQ-7, TST-4 | 1 FOC-R97, FOC-R45, FOC-R48, FOC-R59, FOC-R85, FOC-R95 | CONFIRMED | FOC-R97: "asks Stint to start or stop ... If Stint is not installed, Quadrant shows one line"; FOC-R48: "Quadrant tells Stint the new end times" | See V33. Plain correction either way: FOC-R97 lists the three requests (start, stop, change the end). Time limit and status checks: step 2. | yes, V33 |
| K11 | minor | TST-5 | 1 FOC-R50, FOC-R51, FOC-R71 | CONFIRMED | FOC-R50: "each state has a spoken label for VoiceOver (Stint's own specification; Quadrant relies on it)"; FOC-R51: "A timer started late ... sends only the notifications that still lie ahead." | Mark the Stint-side sentences "covered by Stint's own specification, outside Quadrant's acceptance"; Quadrant's criteria are what it sends to the stand-in (end times from the slot, no notifications) and what it shows. Severity down: the text already marks R50 as Stint's. | no |
| K12 | minor | TST-6 | 1 FOC-R47 | CONFIRMED | "When two overlapping tasks both have an armed task, the one that started first keeps running" | Reword the Given: "When two armed tasks have overlapping slots". Say that "ends" means Stint's status no longer shows a running timer, for any reason (finished, stopped, task completed), and that the wait holds for any running timer, wherever started (follows V31). The delay before Quadrant asks for the next one: step 2. Severity down: wording. | no |
| K13 | minor | CON-9 | 1 FOC-R97, section 7 | CONFIRMED | D42: "through its contract (URL scheme, `stint` CLI, status file)"; FOC-R97: "The contract between the two is named in step 2." | FOC-R97: "through the means named in D42 (URL scheme, `stint` CLI, status file); the fields and behaviour are step 2". | no |

## Refuted

| Finding | Why it does not hold | Own quote |
|---|---|---|
| (none) | All 24 findings hold against the text. | |

## For step 2

Stint's contract and the how. Any item that changes what Barry sees comes back as a question.

- The Stint contract over the means of D42: the requests (start with task id, slot and end times; stop; change the end), the status fields (running, paused, task id, focus or break, ends at), the refusal message, which Quadrant shows unchanged (K8, K10, K12, K13).
- The time limit for an answer from Stint, and when a status counts as stale (K10).
- How fast Quadrant notices that a timer ended, before it asks for the next armed task (K12).
- Where the board choice is stored, and whether it is kept per backend when the backend is switched (K7, TST-3 point 5).
- The Stint stand-in behind the seam of FOC-R80: it must produce each outcome of V33 (not installed, not running, no answer, refusal, unreadable status) and a paused timer (V32).

## Questions for the approver

| # | Finding | Proposed answer | Why | Level | Affects | Approver |
|---|---|---|---|---|---|---|
| V29 | K6: Is the board setting only a choice of what the app shows, or does it also hide boards from the terminal tool and agents? | Only what the app shows. The terminal tool, Claude Code and nightly-pass still see and change every board; `focus boards` marks the unticked ones. In the app an unticked board is not offered for quick capture or "move to board"; if the capture board is unticked, capture uses the first shown board and says so, as when the board is gone. | V4 said no per-board "hidden from agents" setting; configuration over code keeps it a plain view setting. | l1 | FOC-R98, FOC-R56, FOC-R58, FOC-R81, FOC-R26 | |
| V30 | K7: You untick a board while some of its tasks are on today's day view, armed, or with a timer running. And what if you untick every board? | Its tasks leave the day as with "take off the day": armed tasks are disarmed, a running timer for them is stopped (FOC-R85). Ticking the board again does not put them back. The widget follows the app. With every board unticked, the views show one line that says so, with a link to the setting. | The same outcome as the existing rules for a backend switch and for taking a task off the day; nothing new to learn. | story | FOC-R98, FOC-R31, FOC-R85, FOC-R96, FOC-R55 | |
| V31 | K8: Which running timer is Quadrant's? A timer started in Focus Board or in Stint has no task. | A timer Quadrant starts carries its task. Completing or moving a task acts only on the timer of that task. Any other timer is shown as "timer without a task" and left alone, but Barry's stop button in Quadrant stops whatever runs. | Otherwise completing a task could stop a timer you started elsewhere. | l1 | FOC-R85, FOC-R48, FOC-R49, FOC-R55, FOC-R91, FOC-R97 | |
| V32 | K9: Another app (Focus Board) pauses a timer Quadrant started. What does Quadrant do? | Shows it as paused, never resumes it, and counts it as the running timer, so armed tasks wait and are shown as missed when their slot ends. The 1 second rule covers timers that were never paused. | D42 lets other apps pause; Quadrant must still show the truth without using pause itself. | story | FOC-R91, FOC-R49, FOC-R47, FOC-R45, FOC-R71 | |
| V33 | K10: Stint is installed but does not answer, refuses, or its status cannot be read. What does Quadrant do? | One rule for every failed request: a notice (FOC-R95) naming what failed and the task; an armed task whose start failed is shown as missed; the CLI exits with an error and a message. The time limit is set in step 2. | Today only "not installed" is covered, so an armed task could silently never start. | story | FOC-R97, FOC-R45, FOC-R48, FOC-R59, FOC-R85, FOC-R95 | |

## Approval

Plain corrections K1 to K5 and K11 to K13, and the plain parts of K7 and K10, are carried as a group after the approver accepts the round.

## Approval

2026-12-21: Barry answered V29 to V33 and approved the plain corrections of this round as a group: "all as proposed".
