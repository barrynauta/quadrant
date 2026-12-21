# Second opinion on the step 3 stories and criteria (Kimi K2.7 Code, 21 Dec 2026)

A blind review by a non-Claude model, after round 03-r1 was carried: it saw only REQUIREMENTS.md, 03-stories/README.md, EPIC.md and the 53 story files, no architecture, answers or verdicts. Model `kimi-k2.7-code` with reasoning, through Ollama Cloud, 106,934 input and 17,473 output tokens, about 0.17 USD. The text below is the model's answer, unedited.

## Reading by Claude (orchestrator)

Kimi did not see step 2, so most findings (2, 3, 4, 5, 7, 8, 10 and smaller points 1 to 3) say a value is "left to step 2" while step 2 has since decided it: the handoff limits, `--due-before`, the task hash, the idle targets (A3), the photo index (AD-33), the `--within` range and the conflict copy question (AD-14, Barry's UX-2 answer). These criteria test approved step 2 values, which is their job. Finding 1 misreads FOC-R30: it merges per task, and on the same task the outside change wins, which US-06 AC6 checks. Finding 6 is real and is what V3 (Needs: tags) and S6 (the P1 set) answer. Finding 9 (US-20 AC9 points to a step 4 review criterion) stays: step 4 defines it. Smaller point 5 is covered (FOC-R80: US-25 AC8, US-51 AC8). Nothing new to carry.

## The model's answer

1. **US-06 AC6, US-07 AC4**  
These criteria throw away Barry's whole change whenever any outside change touches the same task. FOC-R30 requires a per-task merge where the outside change wins only on fields that conflict; changes to different fields must still be written.  
Fix: rewrite US-06 AC6 so that if the outside program changed only the title, Barry's new date is still saved; rewrite US-07 AC4 to distinguish whether the outside change touched the quadrant or another field, and only drop Barry's move when the quadrant itself conflicted.

2. **US-19 AC10**  
This criterion hardcodes that a backend switch is refused while a failed save waits, but FOC-R31 explicitly leaves that behavior to step 2. Taking the decision now removes the architect's freedom and may contradict the eventual step-2 design.  
Fix: remove AC10 from US-19 and leave the pending-retry behavior to the step-2 ADR. Keep only a P1 criterion that the switch never loses data, never mixes backends, and reports any affected day entries.

3. **US-10 AC4, AC5, AC8**  
The handoff criteria fix a 15-second wait, an 8,000-character limit and a 120-second clipboard clear, none of which are in FOC-R27 or any decision. FOC-R27 says those exact values are for step 2.  
Fix: either get Barry to add those numbers to FOC-R27 or FOC-R63 as approved values, or replace them in the criteria with references to the step-2 ADR, such as "the handoff waits up to the configured settle limit".

4. **US-27 AC5, US-27 AC6**  
AC5 binds acceptance to a fixed SHA-256 hash of an example task block, which will break the moment the line grammar or whitespace changes in step 2. AC6 introduces a `--due-before` filter option that is not listed anywhere in the I2 CLI command inventory.  
Fix: drop the fixed hash from AC5 and assert only that the returned fields match the task and that a hash exists. Either add `--due-before` to the I2 command table and help text, or replace AC6 with the documented filter options.

5. **US-21 AC7, US-21 AC8**  
These criteria fix idle cost targets (0.2% CPU, 120 MB memory, 0.5% CPU, 2 wake-ups per second) even though FOC-R74 states the step-2 architect sets the numbers and Barry accepts them at the step-2 gate.  
Fix: move the actual numbers to the step-2 architecture. Replace the criteria with tests that measure and report idle cost, and check that the measured values are within the limits the architect documented and Barry approved.

6. **US-37 AC4, AC5, AC15**  
US-37 is P1 but three of its main acceptance criteria need US-36, which is P2 (folder/iCloud Drive backend). That means the P1 smallest useful build cannot fully pass first-run acceptance because the iCloud Drive path is not built yet.  
Fix: split first run into two stories, a P1 "Pick the KB backend on first run" and a P2 "Pick the folder backend on first run", or move AC4, AC5 and AC15 into US-36 and make US-37 explicitly depend on US-36.

7. **US-02 AC5, AC13, AC15**  
The weather and photo story invents specific behavior that is not in FOC-R11 or FOC-R12: a 30-minute refresh interval, a 300 KB response cap, and a "days since 1 Jan 2000 modulo 3" photo selection algorithm. FOC-R11 and FOC-R12 leave refresh intervals, timeouts and size caps to ARCHITECTURE 5.9.  
Fix: replace the algorithmic specifics with observable behavior, such as "the photo stays the same all day and changes at midnight" and "a failed network call falls back to the last photo or Apple Photos". Put the exact thresholds in the architecture, not in acceptance criteria.

8. **US-41 AC6, AC7, AC8**  
These criteria hardcode exactly how quadrant keys are generated from labels ("#waiting-on", "#waiting-on-2", "#qa-2027"). FOC-R07 says key generation is step 2, so step-3 tests should not assert the exact string.  
Fix: test the behavior instead: a new quadrant gets a stable key, renaming a label does not rewrite board files, and a duplicate label gets a unique key. Do not assert the exact slug format.

9. **US-20 AC9**  
AC9 makes acceptance depend on a "step 4 screen specification" that does not exist and on Barry's subjective judgement during a walkthrough. It also crams visual quality, accessibility and theming into one oversized story.  
Fix: move the scripted visual walkthrough to a separate P2 story or to the step-4 material, and keep US-20 focused on testable theme and accessibility behavior such as labels, grayscale markers, system text size and Reduce Motion.

10. **US-44 AC11, US-43 AC11, US-46 AC6**  
These criteria hardcode coordination internals that are left to step 2: US-44 AC11 expects exactly four merge attempts, US-43 AC11 expects exactly three redone merges after the first, and US-46 AC6 expects the state lock timeout to land between 2.0 and 2.5 seconds. FOC-R86 and FOC-R93 do not prescribe these counts or timeouts.  
Fix: replace them with behavior-only criteria. For example, a write that sees the file change during the merge is retried and reports the final state, and a command that cannot acquire the state lock within the configured timeout exits with class busy.

Smaller points:

- US-19 AC13 refuses a 20-minute break when the threshold is 20 minutes, and AC14 refuses zero home quadrants; neither constraint is in FOC-R63 and both should be removed or confirmed with Barry.
- US-53 AC8 to AC10 fix the `--within` maximum at 3650 days, a step-2 grammar detail that should not be in step-3 acceptance.
- US-49 AC11 to AC14 describe a conflict-copy "board or copy" question in the app, which FOC-R88 and FOC-R95 leave to steps 2 and 4, so these criteria should be deferred.
- US-54 AC2 and AC3 invent CLI calendar access behavior not covered by FOC-R90 and likely not testable on macOS; move them to a step-2/4 proposal or remove them.
- FOC-R80 maintainability targets (80% line coverage and mutation score) do not appear in any acceptance criteria or the "not covered on purpose" list; add them to the build gate or to a dedicated core quality story.