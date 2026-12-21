# Handover to the factory, steps 5 and 6

Prepared 21 Dec 2026 (session 8be79675), from main after the step 4 approval (PR #9). Factory project: `factory/` (engine `~/src/spec-factory`, SAT `pna`, channels macOS and CLI). Component: `factory/components/quadrant`.

## What was handed over

| Item | State |
|---|---|
| Steps 1 to 4 | approved 21 Dec 2026, all four unchanged since approval (health.py) |
| Copied files | 172, sha256 in `specs/SOURCES.json` |
| Stories and criteria | 53 stories, 651 criteria (367 main, 284 corner), 53 feature files |
| Story markup | `gherkin.py --check` and `check_criteria.py`: 0 errors, 0 warnings |
| Scripted checks (12a, 20a) | 0 extraction issues, 0 spec feedback findings |
| Gate (step 30) | NOT passed: no decisions yet; AI risk proposed, not confirmed |

## What the operator decides next

1. **Full validation before the handover** (SKILL.md, "The seven steps"): the seven lenses of `lifecycle.yaml` `full_lenses` over steps 1 to 4 together, then a verifier. Steps 2 to 4 have had two or three lenses each so far.
2. **AI risk**: confirm or change `factory/governance/ai-risk.yaml` (proposed: minimal tier, data level 1).
3. **Agent parts of the factory** (separate agents, the engine's briefs in `pipeline/`): 12b inventory review, 20b criteria review, 29 spec feedback, 30 decisions. A decision of step 30 that changes the meaning of an approved step goes back to that step's QUESTIONS.md.
4. **Gate**: `./factory check_gate quadrant`. Nothing runs past a failing gate.
5. **Build profile**: `build.yaml`, drafted after the gate: Swift 6, the phase 0 spike first (A4: mutation tool, App Group check), which stories the first build implements (D1: the CLI and core first), and the models (the strongest for the code writer).
6. **The run** (not started): `./factory run quadrant run1 --dry-run`, then `./factory run quadrant run1`. It stops at the gate of step 45; the operator reads the step 70 report before step 7.
