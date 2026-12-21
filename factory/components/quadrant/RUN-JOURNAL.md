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
- Run 1 (21 Dec 2026, 22:25 to 23:44, 53.66 USD, session fb18103e). Stopped once at `suite`: `tests.environment.APP_CLI` was `work/build/focus`, read from tests/work, so no scenario ran; fixed to `../../build/work/build/focus` and resumed. The export failed on SwiftPM's `.build` (398 MB); removed from the run folder, export resumed (268 files). Result: 366 passed, 6 failed (3 test bugs, 3 spec gaps), 389 not run (348 `@ui` app scenarios, 40 `@wip`, 1 manual). Verdict NOT GOOD ENOUGH at 279 of 674; the engine counted the app's criteria (SAIL #54 limits the count to `scope.stories`: 279 of 326, 85.6 %). Design review 70c: paths to data loss, half-done states that do not heal, test seams active in the release binary, domain rules in the CLI layer. The folder backend was built although not in scope (deviation D2). Size: 6,285 own lines, 19.3 per in-scope criterion (PRIN-04 baseline).
- Run 1b (patch round 1 on run 1, 22 Dec 2026, 00:00 to 00:20, 55.83 USD cumulative agent cost incl. run 1; session fb18103e). Barry's go ("yes, right now"): 41 criteria left out of scope (build.yaml `scope.left_out`), test bugs F2 to F4 fixed in the suite, US-54 steps assert the contract text, 8 new integrity scenarios from the design review (all pass); suite resealed with that reason. Fix round: 4 of 5 failures fixed, nothing broken. **Verdict GOOD ENOUGH**: 284 of 285 in-scope criteria (99.6 %); the one failure is US-38 AC7 (left out, spec gap F1). Observed, not blocking: security check (8 gitleaks hits in a SwiftPM cache, 0 new against run 1); the design review still reads paths to data loss in code no scenario reaches. Spec gaps for the next cycle: F1 (I5 has no id change), US-54 text vs COMMANDS, and the 6 gaps of the patch round in tests COVERAGE.md.
- Step 80 documentation of run 1b (22 Dec 2026, 00:24 to 00:29, model `claude-sonnet-5-6`, 1.64 USD, 36 turns; Barry: "step 80 please"). Run by hand from the brief `pipeline/80-documentation.md` with the isolation flags of `run.py`, adapted to a CLI build (INTERFACES.md and CLI.md in place of OpenAPI, macOS screens not covered); claims checked only in a sandbox with the stand-ins. Wrote README, user, operator and api guides and DOC-CHECK.md (exported in `runs/run1b/docs`). New differences for the next round of step 30: X1 restored task on today's plan cannot be started (US-42 AC4, US-50), X2 `status` says "none running" when Stint is missing but an old status file exists (US-51 AC8), X3 `focus help <command>` shows only the general help (US-52 AC3), X4 options before the command are refused (COMMANDS 0, wording ambiguous), X5 an interrupted `done` leaves the task both open and done until `done` runs again (AD-06, FOC-R02). 80b (Barry's check of DOC-CHECK.md and a sample of the guides) is open. Observed: the agent followed the user's global CLAUDE.md (date line, work-log remark) although `--setting-sources project,local` was set, so that flag does not keep the user's instructions out.
- Barry's answers on X1 to X5 (22 Dec 2026, 00:33), for the next cycle's step 30:
  - X1: "unplan and than plan". Keep the behaviour; the way to start a restored task again is `unplan`, then `plan`. The specs and the user guide say so.
  - X2: "This is realy borderline. Fix as you proposed." Fix: `status` checks that the program at the Stint path exists before it reads the status file, and says Stint is not installed when it does not (US-51 AC8).
  - X3: "Fix it". `focus help <command>` shows that command's help, as `--help` does (US-52 AC3).
  - X4: "I have no idea. Do what you think is best". Claude's choice: keep the build; the contract (COMMANDS 0) is reworded to say options come after the command name, before or after its arguments.
  - X5: "Repair gap". To be fixed in the next cycle with the data-loss paths of the run 1b design review: a task open on its board and done in the done file must be repaired (AD-06: the done copy wins); how and when (on read or by a repair command) is decided in step 30.

## 22 Dec 2026: decisions after run 1b

- Barry approved all of Claude's proposals on F1, US-54 and the six patch round gaps (00:36: "I approve all your proposals."). No 30a agent: the owner decided, so Claude wrote the run findings R-001 to R-013 (`validation/run-findings.json`) and the decisions FD9 to FD21 (owner decisions, rank with level 1) by hand; FD1, FD8 and Q4 refined. Gate 30b passed. Cost 0 USD.
