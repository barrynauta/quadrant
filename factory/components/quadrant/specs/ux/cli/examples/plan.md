# Example: focus plan

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## At a time

Given: the day plan of the fixture: Pay the invoice from 10:30 to 11:00, armed; the quick item Lunch from 12:00 to 12:30. Draft the trip budget is not on it.

```console
$ focus plan 7f3k9x2m4q --at 12:15
Planned 7f3k9x2m4q on 2026-12-21 from 12:15 to 13:00.
```

Exit code: 0

With `--json`:

```console
$ focus plan 7f3k9x2m4q --at 12:15 --json
{
  "schema": 1,
  "entry": {
    "entryId": "e3",
    "kind": "task",
    "taskId": "7f3k9x2m4q",
    "board": "Errands",
    "title": "Draft the trip budget",
    "date": "2026-12-21",
    "start": "12:15",
    "end": "13:00",
    "arm": "unarmed",
    "state": "open",
    "overlaps": true
  },
  "notices": [],
  "effects": []
}
```

Exit code: 0

## The next free quarter hour

Given: today holds an entry from 10:00 to 10:30; Call the plumber has no duration; the default block is 30 minutes.

```console
$ focus plan c2d3e4f5g6
Planned c2d3e4f5g6 on 2026-12-21 from 10:30 to 11:00.
```

Exit code: 0

## A bad time

```console
$ focus plan c2d3e4f5g6 --at 25:00
```

stderr:

```text
focus: --at cannot be 25:00: use HH:MM from 00:00 to 23:59. See focus plan --help.
```

Exit code: 1

## The day plan is locked by another program

```console
$ focus plan c2d3e4f5g6 --at 14:00
```

stderr:

```text
focus: The day plan and settings are busy, try again.
```

Exit code: 5
