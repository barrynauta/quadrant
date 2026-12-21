# ADR-002: Adopt the engine rules NAT-19 (design tokens) and NAT-20 (reference screenshots)

## 1. Context and scope

### 1.1 Metadata

| Field | Value |
|---|---|
| Id | ADR-002 |
| Title | Adopt the engine rules NAT-19 (design tokens) and NAT-20 (approved reference screenshots) into this process |
| Author(s) | carrier of validation round 04-r1 (AI), for the designer and architect |
| Date | 2026-12-21 |
| Status | Approved (Barry, 21 Dec 2026, answer V4 of step 4) |
| Baseline entries affected | rules NAT-19 and NAT-20 (adopt); STD-14 and STD-15 unchanged; the STANDARDS numbering stays |
| Scope | one process: Quadrant (Focus app v2) |
| Related process steps and requirements | FOC-R64, FOC-R82, FOC-R84 |
| Related non-functional requirements | FOC-R82, FOC-R84 |

### 1.2 Problem statement and context

The macOS design of step 4 (04-ux-ui/macos) keeps the look in one tokens file, `tokens.json`, and plans reference screenshots of every surface and state. It cited NAT-19 and NAT-20 for both. The engine's Personal App SAT gained these two rules on 21 Dec 2026, after this process copied its rules: RULES.md held NAT-01 to NAT-18, so the cites pointed at nothing. The design also cited STD-14 and STD-15, which in this process are test quality and the minimum macOS version (validation/04-r1, K14, findings CON-2 and UXM-14).

### 1.3 Scope and non-scope

Covers the two rules and the cites in step 4. Does not change STANDARDS.md: STD-14 and STD-15 keep their meaning and their numbers. Does not regenerate RULES.md from the engine: the other engine rules added since (the BDD and DOD packs) are not part of this decision.

## 2. Capability context

| Capability | Description | Related process steps | Importance | Domains affected |
|---|---|---|---|---|
| One source for the look | colours, type styles, spacing, radii, sizes and icon names come from one approved file | FLOW.01 to FLOW.12 (every screen) | high | application |
| A look that stays the same | each build is compared with approved images of every surface and state, light and dark | FLOW.01 to FLOW.12 | medium | application, operations |

## 3. Decision drivers

| Driver | What is assessed | Evidence |
|---|---|---|
| Functional coverage | the look of every screen | tokens and screenshots cover every surface and state of step 4 |
| Architectural fit | fit with the rules writers and reviewers apply | the cites in step 4 resolve only when the rules are in RULES.md |
| Maintainability | a change of look in one place | without tokens, values would sit in the UI code as literals |
| Risk | a look that drifts from build to build | screenshot comparison fails the build on an unapproved change |
| Cost | one person, personal app | the tokens file exists; the screenshots are made once, after the first build whose look is approved |

### 3.1 Governance check

Barry approves, as designer and architect: the rules apply to one personal app and add no standard to the baseline.

## 4. Considered options

- A. Adopt NAT-19 and NAT-20 into this process; the step 4 cites become NAT-19 for tokens and NAT-20 for screenshots; STD-14 and STD-15 leave those cites.
- B. Keep RULES.md at NAT-01 to NAT-18 and drop the cites; the tokens file and the screenshots stay as design choices without a rule.

## 6. Outcome

### 6.1 Decision

Approved: option A.

### 6.2 Justification

Tokens and approved screenshots are what keep the look stable from build to build; without the rules the cites point at nothing, and STANDARDS.md already has its own meaning for STD-14 and STD-15. Option B leaves the build free to put literal values in the code and gives the review nothing to check against.

### 6.3 Consequences

- UI code refers to token names of `04-ux-ui/macos/tokens.json` only; no literal colour, font size or spacing value (NAT-19, steps 5 and 7).
- Every surface in every state of step 4, in light and dark, gets an approved reference screenshot, rendered with the fake clock and stand-in data. The first set is made after the first build whose look Barry approves; from then on a differing image fails the build until Barry approves it (NAT-20, steps 6 and 7).

### 6.4 Change to the baseline

| Entry | Before | After |
|---|---|---|
| NAT-19 (rule) | not in RULES.md | in RULES.md, as in the engine's Personal App SAT |
| NAT-20 (rule) | not in RULES.md | in RULES.md, as in the engine's Personal App SAT |

STANDARDS.md is unchanged. Applies from step 4 on: 04-ux-ui/macos SURFACES.md (header, Inputs, section 7) and wireframes/README.md cite NAT-19 and NAT-20.

## 7. Related initiatives

The Personal App SAT of the engine (`sats/pna/rules.json`), where both rules are defined.

## 8. Approval

| Role | Decision | Date |
|---|---|---|
| owner of the baseline entry | Barry: "yes" (to: approve V1 to V4, the 41 remaining plain corrections including K23, and U1 to U13 and U50 to U63, all as proposed; answer to V4, 04-ux-ui/macos/QUESTIONS.md) | 2026-12-21 |
| designer and architect | Barry: "yes" (the same answer) | 2026-12-21 |
