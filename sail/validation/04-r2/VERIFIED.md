# Validation 4-r2: verified findings

Verifier: the orchestrating session (session 8be79675, which took over the lock of session fb18103e after its process ended). One finding, checked against the drawing and SURFACES V6 with an own quote. Nothing decided: the approval below is Barry's.

Decided, not findings: D1 to D46, ADR-001, ADR-002 and the answered questions of steps 1 to 4. Bar: "good enough" (D37). This round is a closing check after the carry of 04-r1.

Lenses: CON. Findings in: 1. Kept: 1 in 1 cluster (blocker 0, major 0, minor 1). Refuted: 0. Merged: 0. Needs a choice: 0. Plain corrections: 1.

## Kept

| Cluster | Severity | Findings | Step and id | Verdict | Own quote | Proposed fix | Needs a choice |
|---|---|---|---|---|---|---|---|
| K1 | minor | CON-1 | 4, macos/wireframes/10-first-run.svg against SURFACES V6 E10, E11 | CONFIRMED | Drawing title: "Back on every step after the first"; the visible strings of the six panels hold no "Back" and no "Start". SURFACES V6: "E10 Start \| `first.start`", "E11 Back, on every step after E1 \| `first.back`". | Add Back to the five steps after the welcome and a Start step after the photo step. | no |

Re-rating: none. A drawing gap; the texts and the surface table already hold both elements.

## Refuted

| Finding | Why it does not hold | Own quote |
|---|---|---|
| none | | |

## Questions for the approver

None. V5 (raised in round 04-r1 by the carrier) was answered on 21 Dec 2026, as proposed.

## Approval

2026-12-21: Barry asked the orchestrator to take over step 4 and finish the round ("Yes, take over", after the proposal to fix the wireframe and commit round 2). Carried by the orchestrator by hand, no carrier run: 10-first-run.svg has Back as a plain text button at the bottom left of the five steps after the welcome, and a seventh panel, the last step, with Back and Start (default). The top-row buttons moved right to make room. The V6 review criterion (at most two buttons per step) counts the action buttons; Back is drawn as navigation, not as a third button.
