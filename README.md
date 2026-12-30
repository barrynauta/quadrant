# Quadrant

[![License](https://img.shields.io/github/license/barrynauta/quadrant)](LICENSE) ![Platform](https://img.shields.io/badge/platform-macOS%2027%2B-lightgrey?logo=apple) ![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white) [![Release](https://img.shields.io/github/v/release/barrynauta/quadrant?include_prereleases)](https://github.com/barrynauta/quadrant/releases)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/quadrant-logo-dark.png">
  <img src="media/quadrant-logo.png" width="640" alt="Quadrant: day planner and Eisenhower matrix">
</picture>

Quadrant is a macOS menu bar app to work through the day one task at a time: an Eisenhower matrix of your tasks, a day view with focus slots, and quick capture. Tasks stay in plain markdown files on your own Mac.

This repository holds **the specifications, written before a single line of code**, the record of how they were made, and the app built from them: the source code is in [05-code/quadrant/](05-code/quadrant/docs/README.md).

## Getting started

You need **macOS 27 on a Mac with Apple silicon**.

1. **Download** `Quadrant-<version>.zip` from the [newest release](https://github.com/barrynauta/quadrant/releases/latest), unzip it and drag `Quadrant.app` to Applications.
2. **Open it.** macOS says "Quadrant" Not Opened, because the app is not notarized by Apple. Click **Done**, not Move to Bin.
3. **Allow it.** In System Settings, Privacy & Security, scroll down to Security and click **Open Anyway**. Click Open Anyway once more and give an administrator's password (or Touch ID). This is needed only once.

<table>
  <tr>
    <td width="40%"><img src="media/screenshots/install-not-opened.png" alt="The macOS message that Quadrant was not opened, with the buttons Done and Move to Bin"></td>
    <td width="60%"><img src="media/screenshots/install-open-anyway.png" alt="System Settings, Privacy and Security: Quadrant was blocked, with the button Open Anyway"></td>
  </tr>
  <tr>
    <td>Step 2: click Done.</td>
    <td>Step 3: click Open Anyway.</td>
  </tr>
</table>

Quadrant is now in the menu bar, without questions or an account, with an empty Work and Personal board:

- **Add a task** from any app with Control Option Command Space.
- **Sort** your tasks in Matrix: urgent, important, follow-up or low.
- **Plan** your day in My day: drag over the timeline to add an item. Click its bell to be told when it starts and ends, and click Allow when macOS asks about notifications. No bell? See [For the bell to ring](#build-and-install).

### With Homebrew

With [Homebrew](https://brew.sh) you skip steps 2 and 3, because the cask removes the quarantine flag:

```sh
brew tap barrynauta/quadrant https://github.com/barrynauta/quadrant.git
brew install --cask barrynauta/quadrant/quadrant
```

It also links the `focus` command into Homebrew's `bin`. `brew upgrade --cask quadrant` gets a new release; `brew uninstall --zap --cask quadrant` also removes the cache, logs and defaults; your boards, day plan and settings stay.

Without Homebrew, this line in Terminal does the same as step 3: `xattr -dr com.apple.quarantine /Applications/Quadrant.app`

### Your tasks are plain files

You never have to open them, but every board is a markdown file in `~/Library/Application Support/Quadrant/Boards/`. Change one in any text editor and Quadrant picks it up. A task is one line:

```markdown
- [ ] Call the garage #urgent (due 2027-01-04)
```

Finished tasks move to a file next to the board, such as `Work-done.md`. The full format is in [FILE-FORMAT.md](05-code/quadrant/docs/FILE-FORMAT.md).

To build the app yourself, see [Build and install](#build-and-install).

## Screenshots

Quadrant opens from the menu bar. The tasks below are made up for these pictures.

<table>
  <tr>
    <td width="33%"><img src="media/screenshots/home.png" alt="Home: weather, photo of the day, what waits on you, and the urgent and important tasks due today or overdue"></td>
    <td width="33%"><img src="media/screenshots/matrix.png" alt="Matrix: tasks of all boards sorted into urgent, important, follow-up and low"></td>
    <td width="33%"><img src="media/screenshots/day.png" alt="My day: tasks and calendar events on a timeline, with a bell and a Pomodoro timer per item"></td>
  </tr>
  <tr>
    <td><b>Home</b>: today's weather and photo, and only the urgent and important tasks that are due today or overdue. A card can also list <a href="#the-waiting-on-me-card">what waits on you</a>.</td>
    <td><b>Matrix</b>: every open task of all boards in the four quadrants.</td>
    <td><b>My day</b>: tasks and calendar events on a timeline. The bell notifies at start and end; the tomato arms a Pomodoro timer.</td>
  </tr>
</table>

<table>
  <tr>
    <td width="40%"><img src="media/screenshots/item.png" alt="A task opened: due date, state, board, quadrant, duration, its place on the day, subtasks, links and notes"></td>
    <td width="60%"><img src="media/screenshots/settings-home.png" alt="Settings, Home tab: weather place, the source of the photo of the day and the waiting-on-me list"><br><br><img src="media/screenshots/settings-boards.png" alt="Settings, Boards tab: folders, the boards with their open to-dos, and the field for a new board"><br><br><img src="media/screenshots/settings-day.png" alt="Settings, Day and focus tab: default lengths, Pomodoro and break times"></td>
  </tr>
  <tr>
    <td><b>A task</b>: change everything in place, start focus now, send it to your day or to Claude Code.</td>
    <td><b>Settings</b>: the photo of the day (Photos album, Wikimedia, NASA or none), your boards and the timings of your day.</td>
  </tr>
</table>

## Your boards

*New in 1.0.0.*

Settings, Boards lists every board. Untick one to hide it; its file stays as it is.

- **Add:** type a title under the list and click Add board. The board is there at once, on Home, in the matrix and in the capture box.
- **Delete:** the button at the end of the line. It works when the board has no open to-dos; otherwise it says how many are left. Finished to-dos do not count.
- **Nothing is erased.** The files of a deleted board move to a folder `_archive` next to your boards, or to the place your knowledge base uses for it. The last board stays.

In a terminal: `focus boards add <title>` and `focus boards delete <board>`.

## The "Waiting on me" card

*New in 1.0.0.*

The follow-up quadrant holds what you wait for from someone else. This card on Home is the mirror: what waits on you, such as a pull request to merge or a build that needs your approval. It fills itself.

- Quadrant reads one JSON file that a script of your own writes. The format is in [FILE-FORMAT.md](05-code/quadrant/docs/FILE-FORMAT.md#the-waiting-on-me-list-waitingfile). Choose the file in Settings, Home, "Waiting-on-me list". Without a file there is no card.
- The longest waiting comes first. Five lines show, the rest is behind "2 more". An empty list hides the card.
- A click opens the web page, or shows the file or folder in Finder. "Task" puts the title in the capture box. "Done" takes an item off the card, with an undo for a few seconds; it comes back when your script still lists it a day later. An item also goes by itself when your script leaves it out.
- When a source was not checked for an hour, the card says so.

## A second run

Quadrant is the second run of [Focus Board](https://github.com/barrynauta/focus-board). Focus Board worked and I used it every day until Quadrant replaced it on 23 December 2026, but it was vibe coded: features were added when I thought of them, and the requirements lived only in the code and in my head.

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
| Requirements (102) and user flows (12) | [01-requirements/REQUIREMENTS.md](01-requirements/REQUIREMENTS.md) |
| Questions and my answers | [01-requirements/QUESTIONS.md](01-requirements/QUESTIONS.md), [02-architecture/QUESTIONS.md](02-architecture/QUESTIONS.md), [03-stories/QUESTIONS.md](03-stories/QUESTIONS.md), [04-ux-ui/macos/QUESTIONS.md](04-ux-ui/macos/QUESTIONS.md), [04-ux-ui/cli/QUESTIONS.md](04-ux-ui/cli/QUESTIONS.md) |
| Architecture | [02-architecture/ARCHITECTURE.md](02-architecture/ARCHITECTURE.md) |
| Architecture decision records | [adr/](adr/) (ADR-001: the app runs outside the sandbox, accepted; ADR-002: the rules NAT-19 design tokens and NAT-20 reference screenshots adopted, approved) |
| Decisions (D1 to D60) | [DECISIONS.md](DECISIONS.md) |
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
| 1 Requirements | approved 21 Dec 2026 after five review rounds (98 requirements, 12 user flows, 63 questions answered); changed by the full validation round full-r1 carried 21 Dec 2026 (18 questions and 36 corrections); brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 102 requirements |
| 2 Architecture | approved 21 Dec 2026 after four review rounds (A1 to A5, 2-V1 to 2-V5 and W1 to W3 answered, ADR-001 accepted); changed by the step 3 answers, the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: AD-46 to AD-49 and interface I14 added |
| 3 Stories and criteria (with Gherkin) | approved 21 Dec 2026 after two review rounds (53 stories, 674 criteria: 372 main, 302 corner, a `.feature` file per story; S1 to S9, C1 to C15, C50 to C57 and V1 to V10 answered); changed by the step 4 answers and the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 58 stories, 755 criteria |
| 4 UX and UI | in review: drafted 21 Dec 2026 (the Mac app's surfaces, 374 texts, 96 design tokens and 18 wireframes; the command line's commands, 281 texts and example transcripts); validation round 1 carried 21 Dec 2026 (U1 to U13, U50 to U63 and V1 to V4 answered, ADR-002 approved); V5 answered; closing round 04-r2 carried and D47 added 21 Dec 2026; approved 21 Dec 2026; changed by the full validation round full-r1 carried on 21 Dec 2026; brought up to date with the changes made by hand (D51 to D60) and approved again on 30 Dec 2026: 424 texts and 124 design tokens for the app, 294 texts for the command line |
| 5 to 7 Build | built by SAIL from the specifications (run 2b, verdict good enough, 22 Dec 2026), then tuned by hand on 22 and 23 Dec 2026; the "Waiting on me" card (25 Dec 2026) and adding and deleting boards (28 Dec 2026) were added by hand; the specifications of steps 1 to 4 describe all of it since 30 Dec 2026 (D51 to D60); source in [05-code/quadrant/](05-code/quadrant/) |

## Build and install

You need macOS 27 and Xcode 27 (Swift 6).

```sh
cd 05-code/quadrant
./stack.sh release        # builds and signs build/release/Quadrant.app, with the focus command inside
cp -R build/release/Quadrant.app /Applications/
swift test                # the unit, contract and app model tests
```

**The app is not notarized.** `stack.sh` signs with the identity in `QUADRANT_SIGN_IDENTITY`, else with my own local certificate when the Mac has it, else ad hoc. macOS blocks the first start of a downloaded copy: allow it with Open Anyway in System Settings, Privacy and Security (see [Getting started](#getting-started)). A copy you build yourself is not quarantined and opens directly. With an ad hoc signature macOS asks again for permissions (calendars, accessibility) after every rebuild; a self-made code signing certificate in `QUADRANT_SIGN_IDENTITY` avoids that.

**What it needs.** Nothing to start: at the first start Quadrant makes a folder `Boards` with the boards Work and Personal in `~/Library/Application Support/Quadrant/`. Optional:

- **Stint**, the focus timer app, for Pomodoros and armed slots. Quadrant looks for its command at `~/.local/bin/stint`; another path is a setting. Without Stint the timer controls say so and everything else works.
- **A knowledge base with its own write command** (`kbWriteCommand` in the settings, described in [FILE-FORMAT.md](05-code/quadrant/docs/FILE-FORMAT.md)). To add and delete boards the command must know [two more requests](05-code/quadrant/docs/FILE-FORMAT.md#adding-and-deleting-a-board); a command that does not is left as it is and Quadrant says so. Without a knowledge base, Quadrant writes plain markdown boards in a folder.
- **Warp and Claude Code**, for "Send to Claude". Claude Code starts in the folder set as "Folder for Claude Code" (default: the boards folder). When Claude Code has not yet trusted that folder, Quadrant does not paste: answer Claude's question, then press Command V.
- The `focus` command line is inside the app at `Quadrant.app/Contents/Helpers/focus`.

**For the bell to ring**, two macOS settings must allow it:

- **Notifications on for Quadrant**: System Settings > Notifications > Quadrant, with Allow notifications on and the alert style Banners or Alerts. Quadrant asks at the first bell; when notifications are off it shows a warning, because then no bell can ring.
- **Quadrant allowed in each Focus you use**: System Settings > Focus > (each Focus, such as Personal or Work) > Allowed Apps > add Quadrant. A Focus without Quadrant holds the bell back: it goes to Notification Center without a banner or sound. Quadrant cannot see this, because macOS does not tell an app about Focus without a restricted Apple entitlement.

## Known issues

- Seven screen scenarios failed in the acceptance run of 22 Dec 2026 (US-02 AC10, AC13, AC15; US-10 AC3, AC15; US-11 AC5; US-18 AC9) and were not run again since. Five are test bugs. The app bugs behind US-02 AC15 (no "as of" line after a rejected weather answer) and US-10 AC3 ("Send to Claude" was no button for VoiceOver while it started) were fixed on 28 Dec 2026, each with a test that failed first.
- A night look for the weather card is not there yet.
- The command line arms and disarms tasks only, not quick items of the day planner.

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
