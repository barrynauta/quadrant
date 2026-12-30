# SAIL and Quadrant

This folder shows how [Quadrant](../README.md) was made: the specifications, the decisions, the reviews and the build runs. To use the app you need nothing from here.

## What SAIL does

[SAIL](https://github.com/barrynauta/sail) (Specification-based AI Lab) is an orchestrator that, together with human experts, writes the specifications, builds from them and referees the result.

- **Specify.** Agents draft and review the specifications. People answer the open questions, and every answer becomes a recorded decision.
- **Build.** A test writer and a code writer work from the same specifications and never see each other's work.
- **Referee.** SAIL runs the sealed tests, the security scans and the reviews, and gives a verdict against limits that were set before the run.

A change starts in a specification or a decision, not in the code.

## Why Quadrant was made this way

Quadrant is the second run of [Focus Board](https://github.com/barrynauta/focus-board). Focus Board worked and I used it every day until Quadrant replaced it on 23 December 2026, but it was vibe coded: features were added when I thought of them, and the requirements lived only in the code and in my head.

This time I want a more structural approach:

1. **Specify first.** Requirements, user flows, decisions, a baseline of standards, user stories with acceptance criteria written as Gherkin scenarios, then architecture and UX. Each step is reviewed and approved before the next one starts.
2. **Build from the specifications only**, with [SAIL](https://github.com/barrynauta/sail).
3. **Compare** the result with Focus Board: what did the structure add, what did it cost?

The focus and break timer is not part of Quadrant: it lives in its own small app, Stint, which Focus Board and Quadrant both use (D42).

## How it was applied

| SAIL step | In this folder |
|---|---|
| 1 Requirements | [01-requirements/](01-requirements/REQUIREMENTS.md) |
| 2 Architecture | [02-architecture/](02-architecture/ARCHITECTURE.md) |
| 3 Stories and acceptance criteria | [03-stories/](03-stories/README.md) |
| 4 UX and UI | [04-ux-ui/](04-ux-ui/macos/SURFACES.md) |
| 5 Code | [05-code/](05-code/README.md): the handover to the build; the source code itself is in [app/](../app/) |
| 6 Testing | [06-testing/](06-testing/README.md): the acceptance tests themselves are in [tests/](../tests/README.md) |
| 7 Documentation | empty folder here; the documentation is in [app/docs/](../app/docs/README.md) |

### The specifications

Steps 1 to 4 (requirements, architecture, stories, UX and UI) each follow the same loop:

- **Write**: an agent drafts the step from the inputs (my dictated notes, the decisions, the baseline).
- **Review**: independent reviewers read it through different lenses: requirements, architecture, security, testability, UX for the Mac app, UX for the command line, consistency and operations.
- **Verify**: one fresh agent checks every finding against the text, merges duplicates and drops what does not hold. What needs a choice becomes a plain question for me; the rest is a plain correction.
- **Decide and carry**: I answer the questions and approve the corrections; a carrier agent writes them into the specifications. Decisions always show their current state, never "changed by" pointers.
- **Approve**: the step is done when the checks are green, every question is answered and a review round finds nothing new of high or medium weight.

Nothing is decided by an agent. Every answer in `QUESTIONS.md` is mine, in my own words.

### The build

SAIL built the app from the approved specifications in five runs on 21 and 22 December 2026, each going on from the one before.

- **Run 2** was not good enough: 525 of 629 live criteria met (83.5 %, the minimum is 90 %).
- **Run 2b** was good enough: 574 of 629 (91.3 %). What still failed is in the [known issues](../README.md#known-issues).

After that I tuned the app by hand (22 to 28 December 2026). That turned the rule around: the code changed first. On 30 December the specifications were brought up to date with it (D51 to D60).

## Where things are

| What | Where |
|---|---|
| Requirements (102) and user flows (12) | [01-requirements/REQUIREMENTS.md](01-requirements/REQUIREMENTS.md) |
| Questions and my answers | [01-requirements/QUESTIONS.md](01-requirements/QUESTIONS.md), [02-architecture/QUESTIONS.md](02-architecture/QUESTIONS.md), [03-stories/QUESTIONS.md](03-stories/QUESTIONS.md), [04-ux-ui/macos/QUESTIONS.md](04-ux-ui/macos/QUESTIONS.md), [04-ux-ui/cli/QUESTIONS.md](04-ux-ui/cli/QUESTIONS.md) |
| Architecture | [02-architecture/ARCHITECTURE.md](02-architecture/ARCHITECTURE.md) |
| Architecture decision records | [adr/](adr/) (ADR-001: the app runs outside the sandbox, accepted; ADR-002: the rules NAT-19 design tokens and NAT-20 reference screenshots adopted, approved; ADR-003: the macOS widget moved out of this version, accepted) |
| Decisions (D1 to D60) | [DECISIONS.md](DECISIONS.md) |
| Baseline standards (STD-01 to STD-15) | [STANDARDS.md](STANDARDS.md) |
| Definition of Done (13 items) | `dod` in [lifecycle.yaml](lifecycle.yaml), summary below |
| User stories and acceptance criteria | [03-stories/](03-stories/README.md): the specified stories with their criteria, and a Gherkin `.feature` file per story in `03-stories/features/`; my first draft (US-01 to US-28) is in [inputs/dictation/](inputs/dictation/) |
| UX and UI: the Mac app's surfaces, texts, design tokens and wireframes; the command line's commands, texts and example transcripts | [04-ux-ui/macos/](04-ux-ui/macos/SURFACES.md), [04-ux-ui/cli/](04-ux-ui/cli/COMMANDS.md) |
| The build: component, inputs and the record of every run | [factory/](factory/components/quadrant/README.md), [RUN-JOURNAL.md](factory/components/quadrant/RUN-JOURNAL.md), [HANDOVER.md](05-code/HANDOVER.md) |
| The app's source code, with its unit tests | [app/](../app/docs/README.md) |
| The acceptance tests | [tests/](../tests/README.md) |
| Review rounds and verified findings | [validation/](validation/) |
| Rules from the Personal App SAT | [RULES.md](RULES.md), [SAT.md](SAT.md) |
| What happened, step by step | [LOGBOOK.md](LOGBOOK.md) (summary), [JOURNAL.md](JOURNAL.md) (detail) |
| The notes I dictated on my phone | [inputs/dictation/](inputs/dictation/) |

## Status

| Step | Status |
|---|---|
| Baseline (STANDARDS.md) | approved, 21 Dec 2026 |
| 1 Requirements | approved 21 Dec 2026 after five review rounds (98 requirements, 12 user flows, 63 questions answered); changed by the full validation round full-r1 carried 21 Dec 2026 (18 questions and 36 corrections); brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 102 requirements |
| 2 Architecture | approved 21 Dec 2026 after four review rounds (A1 to A5, 2-V1 to 2-V5 and W1 to W3 answered, ADR-001 accepted); changed by the step 3 answers, the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: AD-46 to AD-49 and interface I14 added |
| 3 Stories and criteria (with Gherkin) | approved 21 Dec 2026 after two review rounds (53 stories, 674 criteria: 372 main, 302 corner, a `.feature` file per story; S1 to S9, C1 to C15, C50 to C57 and V1 to V10 answered); changed by the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 58 stories, 755 criteria |
| 4 UX and UI | approved 21 Dec 2026: drafted 21 Dec 2026 (the Mac app's surfaces, 374 texts, 96 design tokens and 18 wireframes; the command line's commands, 281 texts and example transcripts); validation round 1 carried 21 Dec 2026 (U1 to U13, U50 to U63 and V1 to V4 answered, ADR-002 approved); V5 answered; closing round 04-r2 carried and D47 added 21 Dec 2026; changed by the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 424 texts and 124 design tokens for the app, 294 texts for the command line |
| 5 to 7 Build | built by SAIL from the specifications (run 2b, verdict good enough, 22 Dec 2026), then tuned by hand on 22 and 23 Dec 2026; the "Waiting on me" card (25 Dec 2026) and adding and deleting boards (28 Dec 2026) were added by hand; the specifications of steps 1 to 4 describe all of it since 30 Dec 2026 (D51 to D60); source in [app/](../app/) |

## Definition of Done

The source is `dod` in [lifecycle.yaml](lifecycle.yaml). A check right after delivery, before I start using the app (D40). Daily use is not part of it.

- Every acceptance criterion is met; a criterion without a test counts as not met.
- Every specified Gherkin scenario runs unchanged and passes.
- No earlier bug comes back; every bug got a failing test first.
- Nothing is lost: the markdown round trip keeps unknown lines, both storage backends pass one shared contract suite.
- The app never writes a KB board file itself, only through the CLI or the KB's own write tools.
- Time logic is right with a fake clock: overdue at midnight, slots, breaks, the time horizon.
- Line coverage and mutation score of at least 80 % on the core logic.
- No critical or high security finding; secrets only in the Keychain; task contents never logged.
- Swift 6 with complete concurrency checking, Apple frameworks first, macOS 27 minimum.
- Every screen passes its UX review, with VoiceOver labels and dark mode.
- Known bugs are fixed or accepted.
- README and CLI help match the delivered app.
- Code and documentation are committed, and pushed to GitHub where the project has a repository there.
