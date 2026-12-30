# Focus app v2 with SAIL: preparation for Sunday 20 Dec 2026 (evening)

Prepared 19 Dec 2026 by Claude Code. Two of Barry's to-dos meet here: the SAIL experiment (build a second Focus app from specs only) and the KB todo migration (D4). This page says what is ready, what to decide first, what SAIL still lacks for a native Mac app, and the order of the evening.

## Ready

- `inputs/dictation/`: the 13 phone notes of 19 Dec (requirements draft US-01 to US-20, addenda US-21 to US-26, decisions, data model, test strategy, migration brief).
- `inputs/dictation/`: addendum of 20 Dec, CLI front end (US-27) on the same core; ties in with gap E3.
- `DECISIONS.md`: D1 to D14, your decisions of 19 Dec, with the steps each one reaches.
- `STANDARDS.md`: a proposed baseline for a native macOS app (13 rows, all `proposed`).
- `lifecycle.yaml`: ids FOC-R (requirements), FLOW (user flows instead of business processes), AD (architecture decisions), I (interfaces), US (stories, one file each).
- Xcode 27.3 and Swift 6.4.4 are installed.

## Decide first (about 15 minutes)

1. **Baseline:** approve, change or drop each STANDARDS.md row.
2. **Open points from the dictation** (not yet decided):
   - Markdown backend: one file per board, or one file per item?
   - Loose dates in the migration ("January 2027", ranges, "daily").
   - Weather and photo-of-the-day sources (WeatherKit needs the entitlement and a paid developer account; PhotoKit needs a permission prompt).
   - An armed tomato when its task is moved or resized.
   - Very short tasks: under 20 minutes no break (D10); what about a 5-minute block?
3. **Order of the evening:** the migration (D4) changes the format the KB backend reads. Proposal: write the data model in step 2 first, then migrate the boards to it, then build. The markdown-folder backend does not wait on the migration.

## The evening, step by step (spec-lifecycle skill, `~/src/spec-factory/skills/spec-lifecycle/SKILL.md`)

1. **Step 1 Requirements.** Writer agent from `inputs/dictation/`; checks; two reviewers (consistency, testability); verifier; you answer the questions; carrier.
2. **Step 2 Architecture.** Data model, storage interface (the seam the tests use), Claude Code handoff through Warp (D9), iCloud for app state (D1), clock interface (STD-07). Same loop.
3. **Step 3 Stories and criteria.** US-01 to US-26 with Given/When/Then; the AI adds corner cases (fake clock, overlaps, sleep and wake).
4. **Step 4 UX and UI.** Screens, texts, states; no copy of the current Focus Board (D14).
5. **Steps 5 to 7.** Handover to the factory: a factory project in `factory/` with its own `project.yaml` (story_key US), then validate, decide, gate, build, test, report.

Steps 1 to 4 with two lenses each: roughly 15 to 25 agent calls. Expect the whole of Sunday evening for steps 1 to 4; the factory build is a separate evening.

## What SAIL lacks for a native Mac app (engine changes, on a branch with a PR)

| # | Gap | Where | Proposal |
|---|---|---|---|
| E1 | The build checks only read Maven (`pom.xml`) and npm (`package.json`) | `pipeline/check_stack.py` | **Built 19 Dec: barrynauta/sail PR #26** (Maven, npm, Swift Package Manager; `build_systems` in the stack file). Barry, 19 Dec: make them configurable. One reader per build system behind a small interface (Maven, npm, Swift Package Manager, later Gradle, pip, Go); the technology stack YAML names the build systems it expects; a build system without a reader is reported "not checked", never failed |
| E2 | The build is assumed to be a container stack | `run.py` steps `stack`, `scans` (`stack.sh images`), `store_down` | `stack.sh up` builds and starts the app (xcodebuild, then `open`); `images` lists nothing; store-down becomes "storage folder unreadable" |
| E3 | The black-box suites speak HTTP (behave, requests) and a browser (Playwright) | briefs 40 and 60 | Test seam for a Mac app: the markdown storage folder (write files, read files), App Intents or a small CLI on the same core, and XCUITest for the screens. Brief 40 needs a Mac variant |
| E4 | Fuzzing and the load test assume an OpenAPI and a server | `fuzz_api.py`, `run.sh load` | Skip without a `fuzz` section (already so); load becomes a large-board test (thousands of tasks, sort and render time) |
| E5 | The validation steps 20 to 23 expect stories in SAIL's default format, OpenAPI files and CDM | `extract_inventory.py`, `check_api.py`, `check_domain.py` | Stories in the same markdown format with key US; 21 and 23 skip without OpenAPI and CDM; 22 reads user flows (FLOW) instead of BPs |
| E6 | Interface checks know only WireMock and exact folder names (found in Contract Manager run 4) | `interfaces.py`, `outbound_check.py`, `stub_lint.py` | Not needed for this app; fix separately |
| E7 | Security scans | Semgrep, gitleaks, Trivy, Sonar | gitleaks works; Semgrep has Swift rules; Trivy reads `Package.resolved`; Sonar Community has no Swift (observed only) |
| E8 | Gherkin is written by the factory (brief 40), not in the specifications; step 3 makes stories and criteria only (21 Dec, D38) | `skills/spec-lifecycle` (writer 03, template 03-story, check scripts), `sats/pna/factory/40-test-writer.md` | Step 3 also writes `features/<story>.feature`; a script checks it parses and that every criterion has its tagged scenario; brief 40 takes specified scenarios as fixed input and adds only harness, steps, negative and regression scenarios |
| E9 | Before step 3 exists, check_ids reports every requirement as COV-REQ "no story traces to it" as an error, so health shows step 1 red although nothing is wrong (21 Dec, step 1) | `scripts/check_ids.py`, `health.py` | Coverage against stories is a warning ("waiting for step 3") while the stories folder is empty; an error once step 3 is drafted |
| E10 | The architecture reviewer brief names `{GUIDELINES}` and a reuse catalogue the Personal App SAT does not provide, so reuse is not checked (21 Dec, step 1 ARC review) | `agents/reviewer-architecture.md`, `sats/pna` | The SAT names its reuse catalogue (Apple frameworks first, NAT-14), or the brief skips the reuse check and says so |

E1 to E5 are needed before the factory build (steps 5 to 7), not before steps 1 to 4. **Closed 20 Dec 2026** by the Personal App SAT (`sat: pna` in lifecycle.yaml; sail PRs for rule packs, `dsc`, `pna` and branch `feat/sat-factory`): E2 stack.sh builds with Swift and Xcode, no images, no store-down; E3 tests through the CLI and data files, XCUITest for the screens; E4 no fuzzing, a large data test as load; E5 steps 21 to 23 skip, stories in the US format. E6 stays a separate fix. See SAT.md.

## On GitHub

Since 21 Dec 2026 this folder is published as the public repository Quadrant (D41). The engine changes E1 to E5 do go to `barrynauta/sail` on a branch with a PR, because they are engine features, not Focus app content.
