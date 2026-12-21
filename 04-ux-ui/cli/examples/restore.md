# Example: focus restore

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

The restored task returns at the end of its board, under its section heading when the board still has it. It gets no `(done` token and the state open.

## Within the restore window

```console
$ focus restore q9w8e7r6t5
Restored q9w8e7r6t5 to Errands: Renew the library card
```

Exit code: 0

With `--json`:

```console
$ focus restore q9w8e7r6t5 --json
{
  "schema": 1,
  "task": {
    "id": "q9w8e7r6t5",
    "title": "Renew the library card",
    "description": [],
    "due": null,
    "durationMinutes": null,
    "quadrant": "#low",
    "state": "open",
    "added": null,
    "completedAt": null,
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "d585df41947141fe511054f025becff34967bf264c5a15933a4caf5b34873828"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## After the window

Given: the clock reads 2026-12-22 10:01; the task was completed at 2026-12-21 09:12.

```console
$ focus restore q9w8e7r6t5
```

stderr:

```text
focus: q9w8e7r6t5 was completed more than 24 hours ago, so it can no longer be restored.
```

Exit code: 4

With `--json`:

```console
$ focus restore q9w8e7r6t5 --json
```

stderr:

```text
{"schema":1,"error":{"class":"restoreWindowPassed","message":"q9w8e7r6t5 was completed more than 24 hours ago, so it can no longer be restored.","taskId":"q9w8e7r6t5"}}
```

Exit code: 4

## Its board is gone

Given: the board Errands no longer exists in the backend.

```console
$ focus restore q9w8e7r6t5
```

stderr:

```text
focus: q9w8e7r6t5 cannot be restored: its board Errands no longer exists.
```

Exit code: 4
