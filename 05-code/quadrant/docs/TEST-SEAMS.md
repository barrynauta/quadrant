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
| Clock file (E6) | `QUADRANT_CLOCK_FILE` (app only): `{"now": "<ISO 8601>", "tz": "<IANA zone>"}`, both optional. Each time it is written the clock jumps to `now` and, with `QUADRANT_CLOCK=running`, runs on; a changed `tz` is a time zone change of the Mac. A file that was there at the launch does not count until it is written again. The app looks ten times a second. In code: `JumpClock`. |
| Sleep and wake (E6) | In test mode the distributed notification `be.nauta.quadrant.test.didWake` is handled as a wake of the Mac. `be.nauta.quadrant.test.willSleep` needs no action, as the real one. |
| `--json` | Every command; documents on stdout, one line per error or notice on stderr. |
| Exit codes | 0 to 8, see CLI.md. Stable per class. |
| In-process CLI | `FocusCLI.run(arguments, RunEnvironment)` returns exit code, stdout and stderr; stdin, terminal state, current folder and clock are injectable. |

The environment variables that start with `QUADRANT_` work in the test build only (`stack.sh up`). The build for
daily use (`stack.sh release`) ignores them.

## Seams of the app

The app reads the same variables as `focus`. With `QUADRANT_STATE_DIR` set it is in test mode: no
network, no Photos, no EventKit, no Warp, no login item and no notification centre (but see E10) are touched; the
fixtures below play them. Start the program inside the bundle directly, so it gets the environment:
`build/Quadrant.app/Contents/MacOS/Quadrant -AppleLocale en_GB`.

| Variable | Meaning |
|---|---|
| `QUADRANT_FOCUS_COMMAND` | The `focus` the app runs, instead of the bundled one. |
| `QUADRANT_ICLOUD_DIR` | The folder "Use iCloud Drive folder" makes. |
| `QUADRANT_PANEL_FIXTURE` | Answers of the open panels: paths split by a bar or a line break, `cancel` for Cancel. The last one repeats. |
| `QUADRANT_CALENDAR_FIXTURE` | `refused`, `notDetermined` or a JSON file (docs/FILE-FORMAT.md); the file may also hold `calendars` and `default`. |
| `QUADRANT_WEATHER_FIXTURE`, `QUADRANT_GEOCODING_FIXTURE` | A file with the answer of Open-Meteo; no file is no network. |
| `QUADRANT_PLACES_FIXTURE` (E13) | A list `[{"name", "latitude", "longitude"}]` for the place search. A name that is not on it is refused. |
| `QUADRANT_NETWORK` (E7) | `online` (default) or `offline`: every request is recorded and fails. |
| `QUADRANT_NETWORK_LOG` (E7) | No request leaves the Mac; each one is a line `{"time", "service", "method", "url"}`. Services: `weather`, `geocoding`, `wikimedia`. |
| `QUADRANT_PHOTO_FIXTURE` (E7, E13) | A folder: each subfolder is an album, else the folder is the one album. `empty` or `refused` also work. The images in the folder itself also play Wikimedia: the one of the day comes from those with a sidecar `<name>.json`, or from all when none has one. The source address of the sidecar (`source`, `sourceURL`, `source_url` or `url`) decides: `upload.wikimedia.org`, or a file page of `commons.wikimedia.org`; any other host counts as unavailable. |
| `QUADRANT_WIKIMEDIA_FIXTURE` | A folder with `wikimedia.json` and `wikimedia.jpg` or `.png`. |
| `QUADRANT_HANDOFF_FIXTURE` | `ok` (default), `ok:<seconds>`, `noStart`, `refused`, `notFront`, `warpMissing`. |
| `QUADRANT_HANDOFF_RECORD` (E8) | Nothing is written for Warp, opened, copied or pasted. Each step is a line with `time` and `step`: `launchConfig` (`path`, `text`), `open` (`url`), `marker` (`path`), `pasteboard` (`text`, `currentHostOnly`; two minutes later a line with an empty text and `cleared`, unless something else was copied), `paste` (`text`). It goes before `QUADRANT_HANDOFF_FIXTURE`. |
| `QUADRANT_HANDOFF_MARKER` (E8) | `ready` (default), `never`, or a delay in seconds. Delays and limits end by the injected clock or by real time, whichever is first. |
| `QUADRANT_NOTIFICATION_LOG` (E10) | Each notification is a line `{"time", "id", "title", "body", "sound"}` and is also posted to Notification Center, in test mode too. |
| `QUADRANT_WARP_CONFIG_DIR` | Where the launch configuration goes; `warp/` in the state folder by default in test mode. |
| `QUADRANT_PASTEBOARD` | The name of the pasteboard of the handoff, instead of the general one. |
| `QUADRANT_HOTKEY_FIXTURE` | `taken`: every combination is taken; `taken:control+option+command+k`: that one. |
| `QUADRANT_WATCH` | `off`: no file events, only the poll; `fail`: file events refuse to start. |
| `QUADRANT_TIMINGS` | A file that gets one JSON line per measure: `launchToLoaded`, `popoverToRow`, `outsideChange`, `refresh`, `captureReady`, `captureSaved`. |

In test mode the app writes what it would have done to files in `STANDIN_DIR`: `announcements.jsonl`
(VoiceOver, only the length of the text), `network-requests.jsonl`, `notifications.jsonl`,
`handoff.jsonl`, `login-item.jsonl`, `photo-requests.jsonl` and `opened.jsonl` (clicks on the
waiting-on-me card).

## Finding things on screen

Every control has its accessible name from texts.json. Main identifiers: `menubar`, `nav.views`,
`nav.refresh`, `nav.more`, `home`, `matrix`, `quadrant.<key>`, `row`, `row.done`, `row.open`, `row.date`,
`item`, `item.<field>`, `field.<field>`, `day`, `day.hour.<0 to 23>` (label `09:00`, takes a drop), `day.block`, `day.open`, `arm`, `timer`, `editor`, `notices`,
`notice.<kind>`, `done`, `firstRun`, `storage`, `settings`, `setting.<key>`, `capture`, `capture.title`,
`window`, `settingsWindow` and `capturePanel`. `tools/ax.swift` is a small driver that finds, presses,
types and waits; its first lines list the commands.

In code the outside of the model is the `Surfaces` protocol (windows, panels, hotkey) and the
`HandoffWorld` protocol; the tests use `FakeSurfaces` and `FakeHandoffWorld`.
