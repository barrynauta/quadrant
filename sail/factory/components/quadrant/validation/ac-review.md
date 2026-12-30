# AC review (step 20b): quadrant

Validated 674 live ACs in 53 stories against the specs (stories, ARCHITECTURE, COMMANDS, DECISIONS D1 to D47, SURFACES), the inventory and the 20a pointers. `inventory-review.md` and `links.json` do not exist in the inventory folder, and the component has no OpenAPI or business process (0 operations, 0 process requirements), so AC-C05 was checked against COMMANDS (CLI contract) and ARCHITECTURE instead, and the word pairs were taken from the stories themselves.

Parser note: the step 12a parser splits a clause at a lowercase "then" or "when" inside a sentence. These 11 criteria were read from the source stories, not from the inventory clauses, and the false split is not a finding: US-03/AC7, US-05/AC2, US-06/AC6, US-08/AC8, US-09/AC17, US-09/AC18, US-13/AC9, US-22/AC3, US-26/AC15, US-32/AC10, US-51/AC2.

## Summary

| Check | blocker | major | minor |
|---|---|---|---|
| AC-C02 | 0 | 0 | 2 |
| AC-C03 | 0 | 0 | 1 |
| AC-C04 | 0 | 2 | 1 |
| AC-C07 | 0 | 1 | 0 |
| Total | 0 | 3 | 4 |

The specs are mature: the seven-lens validation and decisions D1 to D47 already settle most questions (limits in AD-19, settings ranges in ARCHITECTURE 6.12, Stint limits in AD-24, UI states in SURFACES). Most gaps I looked for were answered there. AC-C01 and AC-C05 gave no finding. AC-C06 gave none: all stories belong to this component (US-24, the iOS widget, is outside the factory by D30).

Five findings with most impact on a build:

1. F-001 (major): order of CLI checks when several errors apply (exit 1, 8, 2, 4, 3, 5).
2. F-003 (major): focus/break split when the focus end is already past (US-31/AC8 against US-29/AC5).
3. F-002 (major): day entry of an unticked board and the widget (US-13/AC10 against US-23/AC8).
4. F-004 (minor): 5 s grace for an ended timer is never tested at the boundary.
5. F-007 (minor): the weather answer size limit is not in the criterion.

## Blockers

None. No question here stops a builder or tester. The three majors have a sensible default (F-001: usage, then backend, then not found, then validation; F-003: break only; F-002: widget follows the day view) that Barry should confirm in step 30.

## Per story

Only stories with findings are listed. All other stories (46 of 53) have no findings.

| Story | AC id | Findings | Severity |
|---|---|---|---|
| US-02 | AC15 | F-007 | minor |
| US-13 | AC10 | F-002, F-006 | major, minor |
| US-18 | AC10, AC11 | F-004 | minor |
| US-19 | AC8 | F-006 | minor |
| US-20 | AC9 | F-005 | minor |
| US-23 | AC8 | F-002 | major |
| US-30 | AC8 | F-004 | minor |
| US-31 | AC8 | F-003 | major |
| US-34 | AC2 | F-006 | minor |

## Cross-story (AC-C04)

- F-002: US-13/AC10, US-50/AC13, US-54/AC13 (entries of hidden boards stay plannable) against US-23/AC8.
- F-003: US-31/AC8 against US-29/AC5 and US-17/AC17.
- F-006: unticked (app) against hidden (CLI), one state, two words.
- Checked and consistent: horizon of 30 days (US-04/AC7, US-28, US-48, US-53), restore window boundary (US-08, US-42), overdue by local date (US-01, US-05), focus and break split (US-17, US-29), Stint exits (US-30, US-51, COMMANDS 2.13), `in-progress` and `in_progress` (accepted by COMMANDS, US-40/AC6, AC7).

## Cross-cutting (AC-C07)

HTTP checks (401, 403, 406, 415) do not apply: the product is a macOS app and a CLI. Dependencies down or slow are defined (weather 5 s and one retry, Stint 3 s, KB write 10 s, app call 15 s, lock 2 s), as are input limits (AD-19), untrusted content (handoff cleaning, link schemes http and https only, host allow list for photos, `quadrant://` path check) and logging without task text. The one open item is F-001 (order of checks). Rules used: OWT-A05, OWT-A10; OWT-A08, OWT-A09, OWA-API7 (as host allow list) and MSV-06 are met by US-02/AC16, US-47 and AD-24.

## 20a triage

| Code | Hits | Real | Harmless | Example of a harmless hit |
|---|---|---|---|---|
| AC-W05 | 40 | 0 | 40 | US-06/AC4 "failed-save error with a retry": the word retry, not a time limit; `--within week` is a value |
| AC-W01 | 6 | 0 | 6 | US-09/AC14 `file:///etc/hosts`: "etc" in a path |
| AC-W03 | 2 | 0 | 2 | US-25/AC12 "file ... may be written by others": a test fixture, not open wording |
| AC-S04 | 2 | 0 | 2 | US-13/AC9, US-26/AC15: parser split (see note), source has one When |
| AC-S12 | 1 | 0 | 1 | US-53/AC10 next to AC9: a boundary pair (3650d against 3651d) |
| Total | 51 | 0 | 51 | |

## Coverage

- Most ACs: US-09 (25), US-17 (23), US-19 (23). Most findings: US-13, US-18, US-31 (one to two each). Fewest ACs: US-22 (6).
- No operations or process requirements exist (0 APIs, 0 processes), so there is nothing uncovered from links.
- Story numbering skips US-24 (iOS widget, built outside the factory, D30).
