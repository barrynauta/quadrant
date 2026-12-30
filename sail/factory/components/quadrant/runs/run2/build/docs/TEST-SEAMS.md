# Test seams

| Seam | How |
|---|---|
| Data folder | `QUADRANT_STATE_DIR` sets the state folder (settings.json, day.json, log/). The backend folder comes from settings.json. Tests and scripts use folders under `work/checks/` or the system temporary folder, never the user's own. |
| Clock | `QUADRANT_NOW` (ISO 8601 with offset), `QUADRANT_CLOCK` = `fixed` (default when NOW is set) or `running` (starts at NOW and runs), `TZ`. In code: `TimeSource`, with `FixedClock` and `FakeClock` (set, advance). |
| Stint | `stintCommand` in settings.json (absolute path), `QUADRANT_STINT_STATUS` for the status file, the stint stand-in with `STANDIN_DIR`. In code: `TimerService`, faked by `FakeTimer` in the tests. |
| KB write command | `kbWriteCommand` in settings.json or `focus backend set kb <path> --write-command <path>`; the stand-in with `STANDIN_DIR` and `KB_DIR`. In code: `KBWriter`. |
| Calendar | `QUADRANT_CALENDAR_FIXTURE` (see FILE-FORMAT.md). Without it, EventKit status is read, never requested. |
| File faults | `FileWriter(fault:)`: crash before replace, full disk, rename failure, outside change before the replace (once or every time), stop after N writes. |
| iCloud state | `FileStatusSource`: not downloaded, conflict versions. |
| Moving clock | `QUADRANT_NOW_FILE`: a file with the instant on line 1 and optionally a time zone on line 2. The app looks at it five times a second and treats a change as a clock change of the Mac. |
| `--json` | Every command; documents on stdout, one line per error or notice on stderr. |
| Exit codes | 0 to 8, see CLI.md. Stable per class. |
| In-process CLI | `FocusCLI.run(arguments, RunEnvironment)` returns exit code, stdout and stderr; stdin, terminal state, current folder and clock are injectable. |

The environment variables are honoured in every build, release included: the CLI that the finish
line runs is the release build (DEVIATIONS.md D1).

## Seams of the app

The app reads the same variables as `focus`. With `QUADRANT_STATE_DIR` set it is in test mode: no
network, no Photos, no EventKit, no Warp, no login item and no notification centre are touched; the
fixtures below play them. Start the program inside the bundle directly, so it gets the environment:
`build/Quadrant.app/Contents/MacOS/Quadrant -AppleLocale en_GB`.

| Variable | Meaning |
|---|---|
| `QUADRANT_FOCUS_COMMAND` | The `focus` the app runs, instead of the bundled one. |
| `QUADRANT_ICLOUD_DIR` | The folder "Use iCloud Drive folder" makes. |
| `QUADRANT_PANEL_FIXTURE` | Answers of the open panels: paths split by a bar or a line break, `cancel` for Cancel. The last one repeats. |
| `QUADRANT_CALENDAR_FIXTURE` | `refused`, `notDetermined` or a JSON file (docs/FILE-FORMAT.md); the file may also hold `calendars` and `default`. |
| `QUADRANT_WEATHER_FIXTURE`, `QUADRANT_GEOCODING_FIXTURE` | A file with the answer of Open-Meteo; no file is no network. |
| `QUADRANT_PHOTO_FIXTURE` | A folder: each subfolder is an album, else the folder is the one album. `empty` or `refused` also work. |
| `QUADRANT_WIKIMEDIA_FIXTURE` | A folder with `wikimedia.json` and `wikimedia.jpg` or `.png`. |
| `QUADRANT_HANDOFF_FIXTURE` | `ok` (default), `ok:<seconds>`, `noStart`, `refused`, `notFront`, `warpMissing`. |
| `QUADRANT_WARP_CONFIG_DIR` | Where the launch configuration goes; `warp/` in the state folder by default in test mode. |
| `QUADRANT_PASTEBOARD` | The name of the pasteboard of the handoff, instead of the general one. |
| `QUADRANT_HOTKEY_FIXTURE` | `taken`: every combination is taken; `taken:control+option+command+k`: that one. |
| `QUADRANT_WATCH` | `off`: no file events, only the poll; `fail`: file events refuse to start. |
| `QUADRANT_TIMINGS` | A file that gets one JSON line per measure: `launchToLoaded`, `popoverToRow`, `outsideChange`, `refresh`, `captureReady`, `captureSaved`. |

In test mode the app writes what it would have done to files in `STANDIN_DIR`: `announcements.jsonl`
(VoiceOver, only the length of the text), `network-requests.jsonl`, `notifications.jsonl`,
`handoff.jsonl`, `login-item.jsonl` and `photo-requests.jsonl`.

## Finding things on screen

Every control has its accessible name from texts.json. Main identifiers: `menubar`, `nav.views`,
`nav.refresh`, `nav.more`, `home`, `matrix`, `quadrant.<key>`, `row`, `row.done`, `row.open`, `row.date`,
`item`, `item.<field>`, `field.<field>`, `day`, `day.block`, `day.open`, `arm`, `timer`, `editor`, `notices`,
`notice.<kind>`, `done`, `firstRun`, `storage`, `settings`, `setting.<key>`, `capture`, `capture.title`,
`window`, `settingsWindow` and `capturePanel`. `tools/ax.swift` is a small driver that finds, presses,
types and waits; its first lines list the commands.

In code the outside of the model is the `Surfaces` protocol (windows, panels, hotkey) and the
`HandoffWorld` protocol; the tests use `FakeSurfaces` and `FakeHandoffWorld`.
