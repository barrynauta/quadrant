# Quadrant

<img src="media/quadrant-logo.png" width="640" alt="Quadrant: day planner and Eisenhower matrix">

Quadrant is a macOS menu bar app to work through the day one task at a time: an Eisenhower matrix of your tasks, a day view with focus slots, and quick capture. Tasks stay in plain markdown files on your own Mac.

This repository does not hold the app yet. It holds **the specifications, written before a single line of code**, and the record of how they were made.

## A second run

Quadrant is the second run of [Focus Board](https://github.com/barrynauta/focus-board). Focus Board works and I use it every day, but it was vibe coded: features were added when I thought of them, and the requirements live only in the code and in my head.

This time I want a more structural approach:

1. **Specify first.** Requirements, user flows, decisions, a baseline of standards, user stories with acceptance criteria written as Gherkin scenarios, then architecture and UX. Each step is reviewed and approved before the next one starts.
2. **Build from the specifications only**, with [SAIL](https://github.com/barrynauta/sail), a specification-based AI lab: an orchestrator that, together with human experts, writes the specifications, builds from them and referees the result.
3. **Compare** the result with Focus Board: what did the structure add, what did it cost?

The focus and break timer is not part of Quadrant: it lives in its own small app, Stint, which Focus Board and Quadrant both use (D42).

## How the specifications are made

Every step follows the same loop of SAIL's spec lifecycle:

- **Write**: an agent drafts the step from the inputs (my dictated notes, the decisions, the baseline).
- **Review**: independent reviewers read it through different lenses: requirements, architecture, security, testability, UX for the Mac app, UX for the command line, consistency and operations.
- **Verify**: one fresh agent checks every finding against the text, merges duplicates and drops what does not hold. What needs a choice becomes a plain question for me; the rest is a plain correction.
- **Decide and carry**: I answer the questions and approve the corrections; a carrier agent writes them into the specifications. Decisions always show their current state, never "changed by" pointers.
- **Approve**: the step is done when the checks are green, every question is answered and a review round finds nothing new of high or medium weight.

Nothing is decided by an agent. Every answer in `QUESTIONS.md` is mine, in my own words.

## Where things are

| What | Where |
|---|---|
| Requirements (98) and user flows (12) | [01-requirements/REQUIREMENTS.md](01-requirements/REQUIREMENTS.md) |
| Questions and my answers | [01-requirements/QUESTIONS.md](01-requirements/QUESTIONS.md), [02-architecture/QUESTIONS.md](02-architecture/QUESTIONS.md), [03-stories/QUESTIONS.md](03-stories/QUESTIONS.md), [04-ux-ui/macos/QUESTIONS.md](04-ux-ui/macos/QUESTIONS.md), [04-ux-ui/cli/QUESTIONS.md](04-ux-ui/cli/QUESTIONS.md) |
| Architecture | [02-architecture/ARCHITECTURE.md](02-architecture/ARCHITECTURE.md) |
| Architecture decision records | [adr/](adr/) (ADR-001: the app runs outside the sandbox, accepted; ADR-002: the rules NAT-19 design tokens and NAT-20 reference screenshots adopted, approved) |
| Decisions (D1 to D47) | [DECISIONS.md](DECISIONS.md) |
| Baseline standards (STD-01 to STD-15) | [STANDARDS.md](STANDARDS.md) |
| Definition of Done (13 items) | `dod` in [lifecycle.yaml](lifecycle.yaml), summary below |
| User stories and acceptance criteria | [03-stories/](03-stories/README.md): the specified stories with their criteria, and a Gherkin `.feature` file per story in `03-stories/features/`; my first draft (US-01 to US-28) is in [inputs/dictation/](inputs/dictation/) |
| UX and UI: the Mac app's surfaces, texts, design tokens and wireframes; the command line's commands, texts and example transcripts | [04-ux-ui/macos/](04-ux-ui/macos/SURFACES.md), [04-ux-ui/cli/](04-ux-ui/cli/COMMANDS.md) |
| Review rounds and verified findings | [validation/](validation/) |
| Rules from the Personal App SAT | [RULES.md](RULES.md), [SAT.md](SAT.md) |
| What happened, step by step | [LOGBOOK.md](LOGBOOK.md) (summary), [JOURNAL.md](JOURNAL.md) (detail) |
| The notes I dictated on my phone | [inputs/dictation/](inputs/dictation/) |

## Status

| Step | Status |
|---|---|
| Baseline (STANDARDS.md) | approved, 21 Dec 2026 |
| 1 Requirements | approved 21 Dec 2026 after five review rounds (98 requirements, 12 user flows, 63 questions answered); changed by the full validation round full-r1 carried 21 Dec 2026 (18 questions and 36 corrections) |
| 2 Architecture | approved 21 Dec 2026 after four review rounds (A1 to A5, 2-V1 to 2-V5 and W1 to W3 answered, ADR-001 accepted); changed by the step 3 answers, the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026 |
| 3 Stories and criteria (with Gherkin) | approved 21 Dec 2026 after two review rounds (53 stories, 674 criteria: 372 main, 302 corner, a `.feature` file per story; S1 to S9, C1 to C15, C50 to C57 and V1 to V10 answered); changed by the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026 |
| 4 UX and UI | in review: drafted 21 Dec 2026 (the Mac app's surfaces, 374 texts, 96 design tokens and 18 wireframes; the command line's commands, 281 texts and example transcripts); validation round 1 carried 21 Dec 2026 (U1 to U13, U50 to U63 and V1 to V4 answered, ADR-002 approved); V5 answered; closing round 04-r2 carried and D47 added 21 Dec 2026; approved 21 Dec 2026; changed by the full validation round full-r1 carried on 21 Dec 2026 |
| 5 to 7 Build | not started; no build until the specifications are complete |

## Definition of Done

A check right after delivery, before I start using the app (D40). Daily use is not part of it.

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

## Licence

MIT, see [LICENSE](LICENSE).
