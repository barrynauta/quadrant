# Spec feedback: Quadrant

Step 29 of SAIL, assembled on 21 Dec 2026 by `spec-factory/pipeline/build_feedback.py` (engine 11282c6). For the owners of the stories, the API definitions, the CDMs and the business process. Every point cites the ids it is about and the question that needs an answer; the full evidence is in the linked files.

**What this is.** An automated reading of the published specifications, as a builder would read them, before anything is built. A finding says where two careful readers would build different things, or where a builder would have to guess. It is not a judgement on the people who wrote the specs: most points are normal for specifications written by several teams over time.

## In short

- **Input:** 53 stories with 674 live acceptance criteria, 0 API operations, 0 business process requirements, and the CDMs of each API.
- **Findings:** 7: **0 to decide before building**, 3 to confirm, 4 small.
- **Mechanical checks:** 51 hits on the acceptance criteria and 0 on the API and CDM names; the agents triaged them, and the real ones are part of the findings above.
- **Coverage:** 674 of 674 criteria link to no operation and no process requirement; 0 of 0 operations and 0 of 0 process requirements have no criterion.

## Decide first

The blockers. A builder or tester cannot proceed on these without a decision, and two builders would decide differently.

## To confirm

The majors: the build can proceed on a sensible default, but the default should be confirmed.

| Id | Theme | Where | Finding | Question |
|---|---|---|---|---|
| F-002 | Behaviour and interactions | cross: US-13/AC10, US-23/AC8, US-19/AC8 | A task of an unticked board may be placed on the day later (from the terminal) and then shows in the day view, while the widget criterion says no widget lists a task of an unticked board. Whether the medium widget's next day items include it is open. | Do the next day items of the medium widget include a day entry of an unticked board? |
| F-003 | Behaviour and interactions | US-31/AC8 | When a resize leaves less than the 5 minute break before the clock, AC8 asks for a focus end at the clock plus a short break, while US-29/AC5 and US-17/AC17 ask for a break only when the focus end has passed. | When the computed focus end (slot end minus break) is already past, is the request a break only until the slot end, or a focus until now plus the break? |
| F-001 | Other | cross: US-25/AC9, US-52/AC9, US-38/AC13, US-16/AC8, US-39/AC13 | The CLI specs give one exit code per failure but not the order in which checks run when several apply at once (no backend, bad option, unknown board or id, invalid field, conflict, busy). | In which order does the CLI decide: usage (1), backend not set (8), board or id not found (2), field validation (4), conflict (3), storage errors (5)? |

The 4 minor findings (wording, numbering, duplicates) are in [`ac-findings.json`](./ac-findings.json) and [`domain-findings.json`](./domain-findings.json).

## Coverage

From the links between criteria, operations and process requirements (step 12b, [`../inventory/inventory-review.md`](../inventory/inventory-review.md)). A gap is not always wrong, but each one is a place where the specs do not say how the parts connect.

- Operations with no criterion (0): none
- Process requirements with no criterion (0): none
- Criteria with no operation and no process requirement: 674, listed in the review.

## The data models (CDMs)

| API | CDM | Register status | Approved | Branch |
|---|---|---|---|---|

See [`cdm/README.md`](../../../cdm/README.md) for the state of the CDM register as a whole.

## How this was made

| Step | What | File |
|---|---|---|
| 12 | every story, criterion, operation and process requirement with a stable id, and the links between them | [`../inventory/`](../inventory/inventory.md) |
| 20a, 20b | the acceptance criteria: structure and wording (script), then completeness, testability, ambiguity, consistency and correctness (agent) | [`ac-checks.md`](./ac-checks.md), [`ac-review.md`](./ac-review.md) |
| 21a, 21b | the API definitions against the API, security and OWASP rules, and the coverage between operations and stories | [`api-checks.md`](./api-checks.md), [`api-review.md`](./api-review.md) |
| 22a, 22b | the business process as a flow: coverage, order against the decided states, hand-overs between parties, failure paths | [`bp-checks.md`](./bp-checks.md), [`bp-review.md`](./bp-review.md) |
| 23a, 23b | the domain language: API against CDM against the stories, by the `DDD-` and CDM rules; the draft glossary | [`domain-checks.md`](./domain-checks.md), [`domain-review.md`](./domain-review.md) |

The agents worked only from the published specs and each other's output, not from code or earlier builds. Their findings were not checked one by one by a person; treat each as a well-argued question, not a verdict.

