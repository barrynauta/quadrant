# Second opinion on the step 1 requirements (DeepSeek V4 Pro, 21 Dec 2026)

A blind review by a non-Claude model: it saw only `01-requirements/REQUIREMENTS.md`, no answers, decisions or verdicts. Model `deepseek-v4-pro` with reasoning, through Ollama Cloud, off-peak, about 0.03 USD. The text below is the model's answer, unedited (dashes in the original kept as the model wrote them in the table).

| # | Requirement IDs | Finding | One-line fix |
|---|---|---|---|
| 1 | FOC-R44 to R51, R71, R85, R91, R97 | The timer/Stint contract is external and largely "step 2"; late start after sleep/DST, overlapping timers, stop/refusal, and status polling are not implementable or testable as written. | Specify Stint's API/status file and Quadrant's timer state machine now, or phase timer integration out of v2. |
| 2 | FOC-R34, R57, R79, R93, R35, R83 | The app is sandboxed but must share core/data/settings with a separate CLI, write through kb-gate, and launch Warp/Stint/CLI; no mechanism is chosen and an ADR exception is allowed. | Pick one sandbox/helper/XPC process model and state it as a requirement before architecture. |
| 3 | FOC-R30, R34, R75, R79, R02 | "No task lost" across app, CLI, KB write tools, nightly-pass, and iCloud with plain files is not realistic to guarantee. | Limit atomic coordination to the app/CLI core and treat KB tools/nightly-pass as eventual outside changes, or centralize all writes. |
| 4 | FOC-R32, Known limits, R79 | The KB backend says it accepts the previous line format, but Known limits says no boards exist in the format it reads until a separate migration; primary backend is unusable/contradictory. | Decide whether v2 supports the existing KB format or explicitly requires migration first, and remove the contradiction. |
| 5 | FOC-R33, R88, R89, R78, R75 | iCloud Drive backend as a full replacement with conflict copies, not-downloaded files, offline, and atomicity is a second large backend. | Make iCloud Drive best-effort/read-only for v2 or cut it until the KB backend is proven. |
| 6 | FOC-R38, R61, R55, R57 | Calendar/Photos permissions are per app, so CLI/widget cannot share EventKit/PhotoKit data under "same core/data" without an extra mechanism. | Restrict calendar/photo display to the app; CLI/widget show only stored tasks and day plan. |
| 7 | FOC-R18, R40, R71, R45, R46 | Time-horizon, day-plan slots, DST/midnight, sleep, and late-start rules are deferred but required for correctness and 1-second accuracy. | Define wall-clock vs absolute time and late-start shortening rules now. |
| 8 | FOC-R93, R57, R98, R31 | Shared app state (day plan, settings, armed tasks, board choice) location, format, owner, and app-vs-CLI conflict resolution are step 2. | Specify the shared store and a single-writer/conflict rule before architecture. |
| 9 | FOC-R69, R72, R73, R80 | 2,000-task boards with 200 ms/2 s/500 ms and 80% mutation coverage are aggressive for a one-person local app. | Lower v2 capacity/performance targets or phase them. |
| 10 | FOC-R55, O1 | The macOS widget may be impossible with a free personal team but is still in scope. | Resolve O1 before architecture; if not possible, remove the widget from v2. |

**Verdict (model):** Not ready. The specification is unusually detailed for a step-1 draft, but it still leaves core architectural decisions to step 2 (process model, shared state, time model, and the Stint contract) and contains at least one blocking contradiction around KB format support. I would not start architecture until the top five items are closed and the iCloud/widget/performance scope is cut or phased.

## How it was used (operator, 21 Dec 2026)

- Items 1, 2, 3, 7 and 8 are step 2 work by design (step 1 says what, step 2 decides how): input for the architecture writer.
- Item 4 is a deliberate prerequisite, not a contradiction (D4, FOC-R79).
- Item 6 is partly covered by FOC-R61 (the CLI shows calendar events only when it may read the calendar).
- Items 5, 9 and 10: Barry decided the scope (D44).
