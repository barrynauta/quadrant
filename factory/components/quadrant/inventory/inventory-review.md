# Inventory review: quadrant (step 12b)

Reviewed: `inventory.json` and `inventory.md` against `specs/` (stories, README). The component uses the Personal App SAT: a macOS app and the `focus` command line. It has no HTTP API, no business processes and no CDM. So there are no API operations and no business process requirements to link, and `links.json` is an empty list `[]`.

Method: every one of the 53 stories and 674 acceptance criteria was compared clause by clause with the source by a script (clause keyword and text, heading, count per story). The 10 random stories below are the formal spot check. The full comparison found 11 criteria with a wrong split, all one parser problem (see below).

## Extraction issues

The script reports 0 extraction issues. Findings of this review:

| Issue | Parser error or real | What to change |
|---|---|---|
| Script lists no issues, but 11 criteria have a wrong clause split: `US-03/AC7`, `US-05/AC2`, `US-06/AC6`, `US-08/AC8`, `US-09/AC17`, `US-09/AC18`, `US-13/AC9`, `US-22/AC3`, `US-26/AC15`, `US-32/AC10`, `US-51/AC2` | Parser error | Split a clause only where a line starts with a bold keyword (`**Given**`, `**When**`, `**Then**`, `**And**`). Today the script also splits inside the text when it meets a lowercase "when" or "then" (for example "another program then changed", "its status then shows", ", when clocks in Brussels go forward", ", then undated tasks"). Effect: the Given text is cut short, a false When or Then clause appears, and in `US-03/AC7`, `US-05/AC2`, `US-06/AC6`, `US-08/AC8`, `US-09/AC17`, `US-09/AC18`, `US-22/AC3`, `US-32/AC10` and `US-51/AC2` the real When or And line is lost or replaced. In `US-26/AC15` and `US-13/AC9` the When clause is doubled. |
| `Traces to:` and `Needs:` lines under each criterion, and `Traces to:` under each story, are not kept (`other_text` is empty for all 674 criteria) | Parser limit, not an error | Optional: store them as fields (`traces`, `needs`) per story and per criterion. They name `FOC-R..`, `FLOW..`, `AD-..`, `I..`, `STD-..`, `D..` and `US-..` ids, and are the only links this component has. |
| Story fields Priority, "How" and "Independent test", and the `Kind` column (empty for all stories) are not extracted | Parser limit, not an error | Optional: extract Priority and the front end tag in the title (`[macOS]`, `[Core]`, `[CLI]`) into `Kind`. |
| `US-24` has no file | Real property of the spec | None. The stories index says the iOS widget is built outside the SAIL factory (D30, S3). 53 stories is correct. |
| `.feature` files in `specs/stories/features/` (one per story) are not read | By design | None. Step 12a reads the story markdown only. |

No story lacks criteria, no criterion lacks a Given, When or Then (checked on the source), no number is used twice, and none is struck.

## Spot check

Ten stories picked at random (seed fixed). Criteria count, headings and clauses compared with the source.

| Story | Criteria | Result |
|---|---|---|
| US-32 | 13 | `AC10`: Given cut after "fails the first stop request", false `Then` "accepts", the real `When` ("I run `focus done ...`") lost. All other criteria OK. |
| US-18 | 11 | OK |
| US-44 | 12 | OK |
| US-35 | 12 | OK |
| US-52 | 14 | OK |
| US-23 | 13 | OK |
| US-10 | 15 | OK |
| US-26 | 17 | `AC15`: Given cut after "capture hotkey", When "Quadrant launches" appears twice. All other criteria OK. |
| US-01 | 13 | OK |
| US-25 | 12 | OK |

8 of 10 fully OK, 2 with one wrong criterion each, both from the same parser problem. Over all 674 criteria: 663 match the source exactly, 11 do not.

## Coverage from the links

Links: none, because the component has no API operations and no business process requirements.

- Criteria with no operation and no requirement: all 674 (every criterion of `US-01` to `US-54`, except `US-24` which has no file).
- Operations with no criterion: none exist (0 operations).
- Requirements with no criterion: none exist (0 business process requirements).

Note for later steps: the specs do have their own trace ids. Each story and criterion names `FOC-R01` to `FOC-R98` (requirements), `FLOW.01` to `FLOW.12` (flows), `AD-01` to `AD-45` (architecture decisions), `I1` to `I13` (interfaces), `STD-01` to `STD-15` (standards) and `D..` (decisions). These are not in the inventory yet. Capturing them (see the second row of the issues table) would give the traceability matrix its links for this component.

## Vocabulary

Actors and roles
- Quadrant user (52 stories "As a"; first-person "I" in the CLI criteria). Written as "Barry" in the macOS criteria, for example `US-01/AC1`, `US-03`, `US-09`, `US-26`.
- Script or agent that uses the terminal commands (`US-52`).
- Claude Code (target of the hand-off in `US-10`; also `US-09`, `US-11`, `US-27`, `US-38`, `US-52`).
- Other program that changes the board files (`US-09`, `US-11`, `US-36`, `US-43`, `US-49`).
- Stint, the timer app, and its stand-in used in tests (`US-03`, `US-17`, `US-18`, `US-29` to `US-33`, `US-51`, `US-54`).
- Front ends: macOS app, widget, menu bar, detached window, `focus` command (`[macOS]`, `[Core]`, `[CLI]` tags in titles).

Statuses and states
- Story status: Draft (all 53 stories).
- Task: open, in progress (`US-01`, `US-04`, `US-09`, `US-40`), completed or done (`US-08`, `US-42`), archived (`US-08`, `US-38`, `US-42`), overdue (`US-01`, `US-05`, `US-06`, `US-20`, `US-28`, `US-53`), hidden by the horizon (`US-28`, `US-48`, `US-53`).
- Quadrants: urgent, important, follow-up, low (`US-01`, `US-04`, `US-05`, `US-41`).
- Timer: armed, disarmed, running, paused, stopped, "no timer" (`US-17`, `US-18`, `US-30` to `US-33`, `US-51`, `US-54`); slot split into focus and break (`US-29`).
- Save: saved, failed save (`US-44`); conflict between versions (`US-09`, `US-43`, `US-49`).
- Problems: stay until dealt with (`US-49`).

Main data objects
- Task (title, date, duration, tags, sub-tasks or checklist, stable id): `US-09`, `US-38`, `US-39`, `US-40`.
- Board, quadrant, matrix, home view, Done view, item view: `US-01`, `US-04`, `US-08`, `US-09`.
- Day plan, slot, quick item, calendar event: `US-12` to `US-17`, `US-50`.
- Timer, Pomodoro, focus and break: `US-03`, `US-17`, `US-29` to `US-33`.
- Time horizon and its hidden count: `US-28`, `US-48`, `US-53`.
- Storage backend: knowledge base boards (`US-35`), plain folder of files (`US-36`), test backend (`US-01`, `US-06` and others), chosen in settings (`US-25`).
- Settings and shared day plan: `US-19`, `US-46`; log without task contents (`US-47`).
- Weather and photo of the day (`US-02`); capture hotkey (`US-26`); widget (`US-23`); menu bar item (`US-21`); detached window (`US-22`).
- Failed-request notice, hotkey-not-registered notice, nothing-urgent line, hidden-count line (`US-01`, `US-03`, `US-26`).

Word pairs that may mean the same (not decided)
- "task" and "item" (item view in `US-09`; "quick item" in `US-14`; "items on my day" in `US-15`).
- "Barry" and "Quadrant user" and "I" (actor in `US-01` against `US-27`).
- "Stint" and "the timer app" and "Stint stand-in" (`US-51`, `US-18`, `US-03`).
- "timer", "focus" and "Pomodoro" (`US-03`, `US-17`, `US-30`).
- "slot" and "day plan item" and "quick item" (`US-13`, `US-14`, `US-50`).
- "complete" or "tick off" and "done" and "archive" (`US-08`, `US-42`).
- "arm" and "plan on my day" (`US-17` against `US-50`); "disarm" and "take it off the day" (`US-33`, `US-50`).
- "time horizon" and "horizon" and "hide ... beyond" (`US-28`, `US-48`, `US-53`).
- "backend" and "storage backend" and "knowledge base boards" and "plain folder" (`US-25`, `US-35`, `US-36`).
- "another program" and "outside version" and "outside changes" (`US-43`, `US-09`, `US-11`).
- "home view" and "matrix" (home lists urgent and important across boards, matrix is per board: `US-01`, `US-04`).
- "detached window" and "detach" (`US-22`) and "menu bar" popover (`US-21`).
- "test backend" and "stand-in" (`US-01`, `US-03`: both are test doubles, of different things).

## Totals

- Links named: 0
- Links inferred: 0
- Stories: 53. Live criteria: 674. Operations: 0. Business process requirements: 0.
