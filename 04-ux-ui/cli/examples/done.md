# Example: focus done

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## Complete a task that is armed on today's plan

Given: Pay the invoice is armed on today's plan from 10:30 to 11:00.

```console
$ focus done m4n5p6q7r8
Done: m4n5p6q7r8 Pay the invoice
Disarmed the slot of m4n5p6q7r8 on 2026-12-21.
```

Exit code: 0

With `--json`:

```console
$ focus done m4n5p6q7r8 --json
{
  "schema": 1,
  "task": {
    "id": "m4n5p6q7r8",
    "title": "Pay the invoice",
    "description": [],
    "due": "2026-12-18",
    "durationMinutes": null,
    "quadrant": "#urgent",
    "state": "done",
    "added": "2026-12-10",
    "completedAt": "2026-12-21T10:00:00+01:00",
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "c68aa9c208a5c1ccf2eb52b60d3f03ea66c7bbe57868a8f2165e9fbcd6aaf389"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": [
    {
      "kind": "entryDisarmed",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    }
  ]
}
```

Exit code: 0

## Again, five minutes later

```console
$ focus done m4n5p6q7r8
m4n5p6q7r8 was already done at 2026-12-21 10:00; nothing changed.
```

Exit code: 0

## Stint does not stop the timer

Given: Stint runs the timer of Pay the invoice and fails the stop request with "status file locked".

```console
$ focus done m4n5p6q7r8
Done: m4n5p6q7r8 Pay the invoice
```

stderr:

```text
focus: m4n5p6q7r8 is done, but Stint did not stop its timer: status file locked
```

Exit code: 0

With `--json`:

```console
$ focus done m4n5p6q7r8 --json
{
  "schema": 1,
  "task": {
    "id": "m4n5p6q7r8",
    "title": "Pay the invoice",
    "description": [],
    "due": "2026-12-18",
    "durationMinutes": null,
    "quadrant": "#urgent",
    "state": "done",
    "added": "2026-12-10",
    "completedAt": "2026-12-21T10:00:00+01:00",
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "c68aa9c208a5c1ccf2eb52b60d3f03ea66c7bbe57868a8f2165e9fbcd6aaf389"
  },
  "gate": "unchanged",
  "notices": [
    {
      "kind": "stintRequestFailed",
      "taskId": "m4n5p6q7r8",
      "message": "m4n5p6q7r8 is done, but Stint did not stop its timer: status file locked"
    }
  ],
  "effects": []
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"stintRequestFailed","taskId":"m4n5p6q7r8","message":"m4n5p6q7r8 is done, but Stint did not stop its timer: status file locked"}}
```

Exit code: 0
