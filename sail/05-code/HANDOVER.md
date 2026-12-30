# Handover to the factory, steps 5 and 6

Prepared 21 Dec 2026 (session 8be79675), from main after the step 4 approval (PR #9). Factory project: `factory/` (engine `~/src/spec-factory`, SAT `pna`, channels macOS and CLI). Component: `factory/components/quadrant`.

## What was handed over

| Item | State |
|---|---|
| Steps 1 to 4 | approved 21 Dec 2026, all four unchanged since approval (health.py) |
| Copied files | 172, sha256 in `specs/SOURCES.json` |
| Stories and criteria | 53 stories, 674 criteria (372 main, 302 corner), 53 feature files (after the full validation full-r1) |
| Story markup | `gherkin.py --check` and `check_criteria.py`: 0 errors, 0 warnings |
| Scripted checks (12a, 20a) | 0 extraction issues, 0 spec feedback findings |
| Gate (step 30) | PASSED on 21 Dec 2026: 22 decisions (16 follow the specs, 6 provisional), 0 blockers; waits for the operator's decision |

## What the operator decides next

1. **Full validation before the handover**: done, round full-r1 (validation/full-r1/VERIFIED.md), carried and steps 1 to 4 re-approved on 21 Dec 2026.
2. **AI risk**: confirmed by Barry on 21 Dec 2026.
3. **Agent parts of the factory** (separate agents, the engine's briefs in `pipeline/`): 12b inventory review, 20b criteria review, 29 spec feedback, 30 decisions. A decision of step 30 that changes the meaning of an approved step goes back to that step's QUESTIONS.md.
4. **Gate**: `./factory check_gate quadrant`. Nothing runs past a failing gate.
5. **Build profile**: `factory/components/quadrant/build.yaml`, drafted 21 Dec 2026. Proposed scope of run 1: phase 1 (core, KB backend, CLI, Stint adapter, contract suite; the 27 [Core] and [CLI] stories). Scope confirmed by Barry on 21 Dec 2026 ("Yes").
6. **The run** (started 21 Dec 2026 22:25:55): `./factory run quadrant run1 --dry-run`, then `./factory run quadrant run1`. It stops at the gate of step 45; the operator reads the step 70 report before step 7.
