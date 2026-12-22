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
| `--json` | Every command; documents on stdout, one line per error or notice on stderr. |
| Exit codes | 0 to 8, see CLI.md. Stable per class. |
| In-process CLI | `FocusCLI.run(arguments, RunEnvironment)` returns exit code, stdout and stderr; stdin, terminal state, current folder and clock are injectable. |

The environment variables are honoured in every build, release included: the CLI that the finish
line runs is the release build (DEVIATIONS.md D1).
