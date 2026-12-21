# Example: focus disarm

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## Disarm

Given: Pay the invoice is armed for 10:30 to 11:00.

```console
$ focus disarm m4n5p6q7r8
Disarmed m4n5p6q7r8.
```

Exit code: 0

With `--json`:

```console
$ focus disarm m4n5p6q7r8 --json
{
  "schema": 1,
  "entry": {
    "entryId": "e1",
    "kind": "task",
    "taskId": "m4n5p6q7r8",
    "board": "Errands",
    "title": "Pay the invoice",
    "date": "2026-12-21",
    "start": "10:30",
    "end": "11:00",
    "arm": "unarmed",
    "state": "open",
    "overlaps": false
  },
  "notices": [],
  "effects": []
}
```

Exit code: 0

## Not armed

```console
$ focus disarm 7f3k9x2m4q
```

stderr:

```text
focus: 7f3k9x2m4q is not armed; nothing changed.
```

Exit code: 0
