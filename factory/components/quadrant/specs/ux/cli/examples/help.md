# Example: --help

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Help goes to stdout and exits 0 for every command and subcommand. `--help` has no `--json` form.

## Help of a command

```console
$ focus done --help
OVERVIEW: Complete a task. Running it again changes nothing.

The task moves to the done file of its board. A timer Quadrant started for it is stopped and its slot is disarmed.

USAGE: focus done <id> [--expect <hash>] [--json] [--source <name>] [--no-color]

ARGUMENTS:
  <id>                    A task id, or a unique start of it of at least 4 characters.

OPTIONS:
  --expect <hash>         The hash of the task as you last read it. If the task changed since, nothing is written and focus exits 3.
  --json                  Print one JSON object on stdout (schema 1); errors become one JSON line on stderr.
  --source <name>         Label the writer in the event log as cli:<name> (letters, digits and hyphen, 1 to 32). Default: FOCUS_SOURCE, else cli.
  --no-color              Print without colour (also when NO_COLOR is set or stdout is not a terminal).
  -h, --help              Show help for this command.
```

Exit code: 0
