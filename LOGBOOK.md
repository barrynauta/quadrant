# Logbook

The steps and their outcomes, in short. The detail is in [JOURNAL.md](JOURNAL.md), the reasons in [DECISIONS.md](DECISIONS.md).

## 19 Dec 2026: prepared

- 13 notes dictated on my phone: what the app must do, a first set of user stories (US-01 to US-26), the data model, storage, widgets.
- D1 to D14 taken from the dictation before any agent ran.
- A baseline of standards for a native macOS app proposed (STD-01 to STD-13).
- Engine gaps found: SAIL's first projects were server components, not a Mac app (PREP.md, E1 to E7).

## 20 Dec 2026: an engine for personal apps

- SAIL got a Personal App SAT: rules, build and test channels for a Mac app and a command line. Engine gaps E1 to E5 closed.
- D32: the calendar in the day view can be switched on or off, default on with the personal calendar.

## 21 Dec 2026: baseline approved, step 1 written, reviewed five times and approved

**Baseline.** STD-01 to STD-15 approved, with macOS 27 as minimum and a test quality rule: 80 % line coverage and 80 % mutation score on the core logic, tests traced to criteria (D33).

**Decisions before step 1.** One storage backend at a time: KB boards for me, an iCloud Drive folder for anyone without a KB (D34, D35); launch at login off, notifications without sound (D36); an in-progress state and the definition of "spec complete" (D37); every story as "As a, I want, so that", with Gherkin scenarios as part of the specifications (D38); a time horizon that hides tasks due far ahead (D39, US-28).

**Step 1, written.** 84 requirements, 11 user flows, 24 questions.

**Round 1.** Eight review lenses, 135 findings. The verifier kept 132, merged into 38 points, and turned 21 of them into questions. I answered all 45 questions and approved the plain corrections as a group. Carried: 92 requirements, 12 user flows.

**Definition of Done** (D40): 13 items, checked right after delivery, before use.

**Round 2.** Eight lenses again, 139 findings, no blockers. A second session ran the same round at the same time into the same folder; the two results were reconciled so nothing was lost. Result: 43 points, 7 questions (V22 to V28), 33 plain corrections.

**Round 3.** A short round on the timer requirements and the new board setting (D43): 24 findings in 13 points, 5 questions answered (V29 to V33), 8 plain corrections. Quadrant has no pause; Stint can pause for other apps. The setting only decides what the app shows.

**Round 4.** 10 findings, 2 of medium weight, in 6 points; 3 questions answered (V34 to V36), plain corrections carried. A short round 5 confirms it.

**Round 5.** One reviewer on the last changes: nothing of medium or high weight, two wording fixes. Step 1 meets the stop rule (D37).

**Published** as Quadrant (D41).

**Timer out** (D42): the focus and break timer becomes its own app, Stint, shared by Focus Board and Quadrant. The timer requirements are rewritten before step 1 is approved.

## 21 Dec 2026: step 2, architecture

**Draft.** The architecture of Quadrant: parts, domain and state model, sequences per user flow, 13 interfaces, 45 architecture decisions, the NFR targets, and one ADR: the app runs outside Apple's sandbox, the widget stays inside (ADR-001). D44: the iCloud Drive backend comes after the KB backend, 500 tasks per board, the widget stays conditional.

**Second opinions.** A blind review of the requirements by DeepSeek and of the architecture draft by Kimi, both non-Claude models. Kimi challenged the sandbox decision; I kept it.

**Answers.** A1 to A5, all five as proposed (D45): the sandbox exception, Stint contract v2, the idle limits, a short spike before the build, a ready marker for the Claude Code handoff.

**Round 1.** Seven lenses, 79 findings, 78 kept in 36 points (2 blockers). Five questions (V1 to V5), answered as proposed: the handoff marker proves Claude Code runs; Focus Board stops writing the KB boards before the migration (D46); where the app and `focus` live; time limits on KB writes; a quiet notification when a timer cannot start. The 31 plain corrections are carried.

**Round 2.** Three lenses, 19 findings, 0 blockers, all kept in 15 points (4 major). Three questions (W1 to W3), yes on all three: a retry that finds its own change already stored succeeds; programs running as me can redirect the two command paths, a known limit; the handoff checks the Warp tab title if Warp exposes it. The 12 plain corrections are carried. Not yet at the stop rule: one more round.

## What the numbers mean (21 Dec 2026)

- Rounds 1 and 2 were full rounds: eight reviewers over all requirements, 135 and 139 findings. That is where the hardening happened: 45 questions for me and about 60 plain corrections.
- Rounds 3 to 5 only looked at what changed, after two new decisions (Stint, the board setting). Their findings went from 24 to 10 to 2 minor: the fixes converged and did not create new problems.
- So "2 minor" says the last changes are sound, not that a fresh full review would find only 2 issues.
- Every reviewer is a Claude model, so they share blind spots; a human reviewer would look differently. And specifications have not met reality yet: steps 2 and 3 will expose gaps no requirements review can see.
- The comparison that counts comes after the build: does Quadrant need fewer fixes than Focus Board did?

## What the process taught the engine

Changes to SAIL that came out of this run:

- Gherkin as a core rule: every story in full form, a generated feature file per story, and the build must run the specified scenarios unchanged (rules BDD-01 to BDD-04).
- A Definition of Done as an input next to patterns and guidelines (DOD-01 to DOD-03).
- No stale decisions: a decision row always holds what is true now; a check fails on "changed by" pointers.
- One session per process: a lock, after two sessions overwrote each other's round 2.

## Cost so far

About 36 agent runs for step 1 and its five review rounds (writer, reviewers, verifiers, carrier), about 17 for step 2 (four rounds) and 18 for step 3 (three writers, two rounds, one helper), plus two non-Claude second opinions (DeepSeek for step 1, Kimi for steps 2 and 3, under 0.30 USD together). No code built yet.
