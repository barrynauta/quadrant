# Quadrant

[![License](https://img.shields.io/github/license/barrynauta/quadrant)](LICENSE) ![Platform](https://img.shields.io/badge/platform-macOS%2027%2B-lightgrey?logo=apple) ![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white) [![Release](https://img.shields.io/github/v/release/barrynauta/quadrant?include_prereleases)](https://github.com/barrynauta/quadrant/releases)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/quadrant-logo-dark.png">
  <img src="media/quadrant-logo.png" width="640" alt="Quadrant: day planner and Eisenhower matrix">
</picture>

Quadrant is a macOS menu bar app to work through the day one task at a time: an Eisenhower matrix of your tasks, a day view with focus slots, and quick capture. Tasks stay in plain markdown files on your own Mac.

The source code is in [app/](app/docs/README.md) and the acceptance tests are in [tests/](tests/README.md). Quadrant was built from specifications with [SAIL](https://github.com/barrynauta/sail): what that is, how it went and the Definition of Done are in [sail/](sail/README.md).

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

Finished tasks move to a file next to the board, such as `Work-done.md`. The full format is in [FILE-FORMAT.md](app/docs/FILE-FORMAT.md).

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

- Quadrant reads one JSON file that a script of your own writes. The format is in [FILE-FORMAT.md](app/docs/FILE-FORMAT.md#the-waiting-on-me-list-waitingfile). Choose the file in Settings, Home, "Waiting-on-me list". Without a file there is no card.
- The longest waiting comes first. Five lines show, the rest is behind "2 more". An empty list hides the card.
- A click opens the web page, or shows the file or folder in Finder. "Task" puts the title in the capture box. "Done" takes an item off the card, with an undo for a few seconds; it comes back when your script still lists it a day later. An item also goes by itself when your script leaves it out.
- When a source was not checked for an hour, the card says so.

## Build and install

You need macOS 27 and Xcode 27 (Swift 6).

```sh
cd app
./stack.sh release        # builds and signs build/release/Quadrant.app, with the focus command inside
cp -R build/release/Quadrant.app /Applications/
swift test                # the unit, contract and app model tests
```

**The app is not notarized.** `stack.sh` signs with the identity in `QUADRANT_SIGN_IDENTITY`, else with my own local certificate when the Mac has it, else ad hoc. macOS blocks the first start of a downloaded copy: allow it with Open Anyway in System Settings, Privacy and Security (see [Getting started](#getting-started)). A copy you build yourself is not quarantined and opens directly. With an ad hoc signature macOS asks again for permissions (calendars, accessibility) after every rebuild; a self-made code signing certificate in `QUADRANT_SIGN_IDENTITY` avoids that.

**What it needs.** Nothing to start: at the first start Quadrant makes a folder `Boards` with the boards Work and Personal in `~/Library/Application Support/Quadrant/`. Optional:

- **Stint**, the focus timer app, for Pomodoros and armed slots. Quadrant looks for its command at `~/.local/bin/stint`; another path is a setting. Without Stint the timer controls say so and everything else works.
- **A knowledge base with its own write command** (`kbWriteCommand` in the settings, described in [FILE-FORMAT.md](app/docs/FILE-FORMAT.md)). To add and delete boards the command must know [two more requests](app/docs/FILE-FORMAT.md#adding-and-deleting-a-board); a command that does not is left as it is and Quadrant says so. Without a knowledge base, Quadrant writes plain markdown boards in a folder.
- **Warp and Claude Code**, for "Send to Claude". Claude Code starts in the folder set as "Folder for Claude Code" (default: the boards folder). When Claude Code has not yet trusted that folder, Quadrant does not paste: answer Claude's question, then press Command V.
- The `focus` command line is inside the app at `Quadrant.app/Contents/Helpers/focus`.

**For the bell to ring**, two macOS settings must allow it:

- **Notifications on for Quadrant**: System Settings > Notifications > Quadrant, with Allow notifications on and the alert style Banners or Alerts. Quadrant asks at the first bell; when notifications are off it shows a warning, because then no bell can ring.
- **Quadrant allowed in each Focus you use**: System Settings > Focus > (each Focus, such as Personal or Work) > Allowed Apps > add Quadrant. A Focus without Quadrant holds the bell back: it goes to Notification Center without a banner or sound. Quadrant cannot see this, because macOS does not tell an app about Focus without a restricted Apple entitlement.

## Known issues

- Seven screen scenarios failed in the acceptance run of 22 Dec 2026 (US-02 AC10, AC13, AC15; US-10 AC3, AC15; US-11 AC5; US-18 AC9) and were not run again since. Five are test bugs. The app bugs behind US-02 AC15 (no "as of" line after a rejected weather answer) and US-10 AC3 ("Send to Claude" was no button for VoiceOver while it started) were fixed on 28 Dec 2026, each with a test that failed first.
- A night look for the weather card is not there yet.
- The command line arms and disarms tasks only, not quick items of the day planner.

## How it was made

Quadrant was specified first and then built from the specifications by AI agents, with me deciding every open question. The requirements, architecture, stories, screens, decisions, build runs and the Definition of Done are in [sail/](sail/README.md).

## Licence

MIT, see [LICENSE](LICENSE).
