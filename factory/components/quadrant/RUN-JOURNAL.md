# Run journal: quadrant

## 21 Dec 2026: handover prepared (steps 10 and 12a, 20a)

- Input frozen: 172 files copied from the approved steps 1 to 4 (sail-focus-v2 main after PR #9; approvals of steps 1 to 4 recorded on 21 Dec 2026). Stories in `specs/stories/` (US-01 to US-53), their 53 feature files in `specs/stories/features/`, the stories index and questions in `specs/stories-index/` (kept out of the stories folder so the parser does not read them as stories). Requirements, architecture, UX and UI, ADRs, decisions, standards and rules in their own folders.
- Story markup: `gherkin.py --check` and `check_criteria.py` pass with 0 errors and 0 warnings, so no markup was converted.
- `./factory all-checks quadrant` (engine 11282c6): 53 stories, 651 live criteria, 0 struck, 0 incomplete, 0 extraction issues; 0 spec feedback findings.
- The story files say "Status: Draft": that is the story template's field; the approval of step 3 is recorded in the parent's `validation/approvals.json`, not in the story files.
- Gate of step 30: NOT passed, as expected before the agent parts: no decisions yet ("levels missing"), and the AI risk classification is proposed but not confirmed (`governance/ai-risk.yaml`).

## 21 Dec 2026: input refreshed after the full validation

- The full validation full-r1 of steps 1 to 4 (7 lenses, 100 findings, 77 kept, 18 questions answered by Barry) was carried and steps 1 to 4 re-approved; `specs/` was copied again from commit 66190ed (172 files, new sha256 in `specs/SOURCES.json`).
- `./factory all-checks quadrant`: 53 stories, 674 live criteria, 0 extraction issues, 0 spec feedback findings.
- AI risk confirmed by Barry (minimal tier, data level 1) with an account exception for a personal project: the AI risk part of the gate passes. The gate still waits for the decisions of step 30 ("levels missing").

## 21 Dec 2026: steps 12b, 20b, 29 and 30 (agents and scripts)

- 12b (Sonnet): inventory review. Links empty (no API, no business processes). One parser bug in the engine: a lowercase "then" or "when" inside a sentence splits the clause, so 11 of the 674 criteria are wrongly split in inventory.json (US-03/AC7, US-05/AC2, US-06/AC6, US-08/AC8, US-09/AC17, US-09/AC18, US-13/AC9, US-22/AC3, US-26/AC15, US-32/AC10, US-51/AC2). The specs and feature files are right; 20b read these from the source. The `Traces to:` lines are not captured.
- 20b (Sonnet): 7 findings, 0 blocker, 3 major, 4 minor; the 51 pointers of 20a all harmless.
- 29 (script): spec-feedback.md, 7 findings.
- 30a (Opus): 22 decisions (FD, E and Q ids, so they cannot be confused with D1 to D47 of the process): 16 follow the specs, 6 provisional (FD1 CLI check order, FD2 widget leaves out hidden boards, E1 test environment variables, E2 file-backed stand-ins, E3 injected clock for expiries, Q1 timing targets). F-003 is not a contradiction (3.4 covers both cases). None changes an approved step.
- 30b (script): gate PASSED (0 blockers, 3 of 3 majors with a default, AI risk passed).

## 21 Dec 2026: build profile drafted, engine 47e6f4d

- SAIL PR #52 (merged, 47e6f4d) fixes the parser split: the inventory now matches the source for all 674 criteria (the 11 split ones included), and the `Traces to:` lines are kept. Gate still passed.
- `build.yaml` drafted for run 1. Proposed scope: phase 1 of ARCHITECTURE 2.1 (D22): the core, the KB backend, the `focus` CLI, the Stint adapter and the contract suite; the 27 [Core] and [CLI] stories. The macOS app, the folder backend and the widget wait for later runs; the phase 0 spike is done by hand before run 2.
- `./factory run quadrant run1 --dry-run` shows the plan: store_down and fuzz skipped by the SAT, nothing else missing.
- Barry confirmed the scope of run 1 on 21 Dec 2026 ("Yes"). Run 1 started the same evening, 21 Dec 2026 22:25:55 (session fb18103e).
