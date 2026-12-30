# Example: focus unplan

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

The plain output of unplan prints the removal first, then the effects; the JSON `effects` list both, in the order they happened.

## Take a task off today while its timer runs

Given: Stint runs the timer Quadrant started for Pay the invoice.

```console
$ focus unplan m4n5p6q7r8
Took m4n5p6q7r8 off 2026-12-21.
Stopped the timer of m4n5p6q7r8.
```

Exit code: 0

With `--json`:

```console
$ focus unplan m4n5p6q7r8 --json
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
  "effects": [
    {
      "kind": "timerStopped",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    },
    {
      "kind": "entryRemoved",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    }
  ]
}
```

Exit code: 0

## Not on the day

```console
$ focus unplan c2d3e4f5g6
```

stderr:

```text
focus: c2d3e4f5g6 is not on the day plan of 2026-12-21; nothing changed.
```

Exit code: 0

With `--json`:

```console
$ focus unplan c2d3e4f5g6 --json
{
  "schema": 1,
  "entry": null,
  "notices": [
    {
      "kind": "notOnDay",
      "taskId": "c2d3e4f5g6",
      "message": "c2d3e4f5g6 is not on the day plan of 2026-12-21; nothing changed."
    }
  ],
  "effects": []
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"notOnDay","taskId":"c2d3e4f5g6","message":"c2d3e4f5g6 is not on the day plan of 2026-12-21; nothing changed."}}
```

Exit code: 0
