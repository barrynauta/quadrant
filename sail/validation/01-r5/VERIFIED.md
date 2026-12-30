# Validation 1-r5: verified findings

Round 5, the final confirmation round of step 1, scoped to the round 4 carry (FOC-R31, R45, R47, R56, R59, R85, R95, R97, R98 against V29, V30, V33 to V36). One lens (REQ). Verified by the orchestrating session against the text itself (two findings, both minor; no agent run).

**Result against the stop condition of D37 ("no new high or medium verifier findings"): met.** Blocker 0, major 0, minor 2. None refuted.

| # | Severity | Lens finding | Where | Quote | Plain correction |
|---|---|---|---|---|---|
| K1 | minor | REQ-1 | FOC-R59 | "A start while another timer runs is refused by Stint, and the CLI shows the message;" | Add "and exits with an error", in line with FOC-R97 and V35. Carried. |
| K2 | minor | REQ-2 | FOC-R85 | "moved off a shown board (FOC-R98)" | Reworded to "moved to a board that is not shown (FOC-R98)". Carried. |

Questions for the approver: none.
