# `focus` command reference

The contract is `specs/ux/cli/COMMANDS.md` with the wording of `specs/ux/cli/texts.json`; this page
is the short reference of what is built. Every command takes `--json`, `--source <name>`,
`--no-color` and `-h`/`--help`. `focus --version` prints `focus 1.0.0`. `focus` alone prints the help.

| Command | Options | Main line |
|---|---|---|
| `focus boards` | | the boards, `hidden` and the health word when not ok |
| `focus boards add <title>` | | `X is added.` |
| `focus boards delete <board>` | | `X is deleted. Its files are in the folder _archive.` Refused (4) while the board has open tasks, and for the last board |
| `focus boards show <board>`, `focus boards hide <board>` | | `X is shown.` / `X is hidden. Its file is untouched.` plus effects |
| `focus matrix [<board>]` | `--within W` | quadrants of one board, Unsorted last |
| `focus home` | `--within W` | home quadrants of every shown board |
| `focus list` | `--board B --quadrant K\|none --state S --due-before D --within W --limit N` | task lines with board and quadrant |
| `focus show <id>` | | every field |
| `focus add <title>` | `--id --board --quadrant --due --duration --description - --note... --link... --subtask...` | `Added <id> to <board>: <title>` |
| `focus edit <id>` | `--title --description - --due --clear-due --duration --clear-duration --add-note --clear-notes --add-link --clear-links --add-subtask --tick-subtask N --untick-subtask N --clear-subtasks --expect H` | `Changed <id>: <title>` |
| `focus move <id>` | `--quadrant K\|none` or `--board B`, `--expect H` | `Moved <id> to ...` |
| `focus state <id> <open\|in-progress\|done>` | `--expect H` | `<id> is now <state>.` |
| `focus done <id>` | `--expect H` | `Done: <id> <title>` |
| `focus restore <id>` | `--expect H` | `Restored <id> to <board>: <title>` |
| `focus due <id> (<date> \| --clear-due)` | `--expect H` | `<id> is now due D.` |
| `focus completed` | | the Done list of the restore window |
| `focus day` | `--date D` | events, planned tasks and quick items in time order |
| `focus plan <id>` | `--at HH:MM --date D --length L` | `Planned <id> on D from S to E.` |
| `focus unplan <id>` | `--date D` | `Took <id> off D.` For a task you completed and restored: its done entry stays on the day and `plan` does not change it. Run `focus unplan <id>`, then `focus plan <id>`. |
| `focus start <id>` | | started, armed, waiting (exit 7) or a Stint error |
| `focus stop` | | `Asked Stint to stop the timer.` |
| `focus disarm <id>` | | `Disarmed <id>.` |
| `focus status` | | timer, backend, app mode, last 5 events, versions |
| `focus backend`, `focus backend set (kb\|folder) <path>` | `--write-command <path>` (kb only) | `kb <folder>` / `The backend is now ...` |
| `focus log` | `--limit N` (default 20) | events, newest first |

Values: dates `YYYY-MM-DD`, `today`, `tomorrow`; durations `45`, `25m`, `1h`, `1h30m`; times
`HH:MM`; horizons `<n>d` (1 to 3650), `week`, `month`, `3months`, `all`; ids 10 characters of
`0-9a-z` without `i l o u`, or a unique start of at least 4.

## Exit codes

| Code | Classes |
|---|---|
| 0 | success, also a repeat that changes nothing |
| 1 | `usage` |
| 2 | `notFound`, `ambiguousId`, `boardNotFound`, `ambiguousBoard` |
| 3 | `conflict` (JSON extras `hash`, `writer`) |
| 4 | `invalid` (extra `field`), `noShownBoard`, `restoreWindowPassed`, `boardGone`, `notPlanned` |
| 5 | `folderGone`, `unreadable`, `notDownloaded`, `writeFailed`, `busy`, `timedOut`, `commandMissing` (KB), `boardsListUnreadable`, `newerVersion` |
| 6 | `quarantined` |
| 7 | `stintRefused`, `stintFailed`, `stintNoAnswer`, `commandMissing` (Stint) |
| 8 | `notConfigured` |

Checks run in the order of decision FD1: help and version, then usage (no file is read), then
the backend, read failures, target resolution, field rules, the write, then Stint.

## Output

- Plain output on stdout; errors and notices on stderr as `focus: <message>`.
- With `--json`: one pretty JSON document on stdout (`"schema": 1` first, every field present, except
  `"unchanged": true`, which is there only when the change was stored already and nothing was written);
  errors as one compact line `{"schema":1,"error":{...}}` on stderr; notices as compact
  `{"schema":1,"notice":{...}}` lines on stderr and, for writing commands, in `notices`.
- Colour only when stdout is a terminal, `NO_COLOR` is unset and `--no-color` is not given.

## Built beyond or besides the contract

- `focus start` on a slot that already ended: exit 4, class `notPlanned`, message "The slot of
  <id> today is over. Plan it again: focus plan <id>" (no text in texts.json covers it).
- Edit pairs given together (`--due` with `--clear-due`, and so on) and `due` with both a date and
  `--clear-due`: exit 1 with "<a> and <b> cannot be given together.".
- `--limit` and the subtask numbers take whole numbers from 1; other values are exit 1.
