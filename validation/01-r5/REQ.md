# Validation 1-r5: lens REQ

Reviewer: one fresh agent, this lens only. Scope: round 4 carry (FOC-R31, R45, R47, R56, R59, R85, R95, R97, R98) against V29, V30, V33 to V36.

Files read: STANDARDS.md (not needed for scope), 01-requirements/REQUIREMENTS.md (nine rows), 01-requirements/QUESTIONS.md (V29, V30, V33 to V36), JOURNAL.md (round 4 carried).

| Id | Severity | Step and id | Quote | Problem | Proposed fix |
|---|---|---|---|---|---|
| REQ-1 | minor | 1, FOC-R59 / FOC-R97 | R59: "A start while another timer runs is refused by Stint, and the CLI shows the message; any failed request to Stint ... makes the CLI exit with an error"; R97: "A refusal because a timer already runs is not a failure" | For the CLI, the refusal because a timer runs is both "not a failure" (R97) and shown with the message (R59). The exit status of that case is not stated. | Add to R59: that refusal makes the CLI exit with an error and the message (the CLI does not wait), or say it exits normally. Preference: error exit, as the CLI request did not start a timer. |
| REQ-2 | minor | 1, FOC-R85 / FOC-R98 | R85: "taken off the day or moved off a shown board (FOC-R98)"; R98: "its timer works as for any other task (FOC-R59)" | "Moved off a shown board" is not defined anywhere in R98 (no rule says that moving a task to an unticked board through the CLI disarms it), while a task of an unticked board put on the day works normally. A builder cannot tell the two cases apart. | In R98 add one sentence: moving a task to an unticked board through the CLI takes it off the day, as unticking does; or drop the phrase from R85. |

Areas checked with no finding:
- V34: CLI on any board, day view with board name, timer as usual, choice change applied at once (R98, R59, R31, R85): agree.
- V35: wait versus missed, "not installed" as failed request, one line stays (R47, R45, R97, R59): agree, no loop between R45, R47 and R97.
- V36: all boards unticked, capture box and views (R56, R98): agree, V29/V30 still hold.
- R95 notice rule and R97 failed-request rule: agree. R85 "a stop sends no end notification" and R31 stop of a running timer: agree with V30.
- R98 first sentence (app does not show unticked tasks in the day view) versus the CLI exception: stated as an exception in the same row, read as consistent.
