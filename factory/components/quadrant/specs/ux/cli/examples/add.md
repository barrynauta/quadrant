# Example: focus add

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Without `--id`, focus makes the id. A description comes from stdin with `--description -`: `printf 'Leave before nine\n' | focus add "Book the train" --description -`.

## Add a task

```console
$ focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45 --id h2j3k4m5n6
Added h2j3k4m5n6 to Errands: Book the train
```

Exit code: 0

With `--json`:

```console
$ focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45 --id h2j3k4m5n6 --json
{
  "schema": 1,
  "task": {
    "id": "h2j3k4m5n6",
    "title": "Book the train",
    "description": [],
    "due": "2026-12-22",
    "durationMinutes": 45,
    "quadrant": "#important",
    "state": "open",
    "added": "2026-12-21",
    "completedAt": null,
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "da811a66a2f7360d2e9a9f7a57ca911881b70e309226e567a048f5d3151249c3"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## The same add again (a retry)

```console
$ focus add "Book the train" --id h2j3k4m5n6
h2j3k4m5n6 already exists on Errands; nothing was added.
```

Exit code: 0

## A quadrant that is not configured

```console
$ focus add "Learn the flute" --quadrant someday
```

stderr:

```text
focus: The quadrant #someday is not configured. Configured: #urgent, #important, #followup, #low.
```

Exit code: 4

With `--json`:

```console
$ focus add "Learn the flute" --quadrant someday --json
```

stderr:

```text
{"schema":1,"error":{"class":"invalid","message":"The quadrant #someday is not configured. Configured: #urgent, #important, #followup, #low.","taskId":null,"field":"quadrant"}}
```

Exit code: 4

## Every board hidden

Given: every board is hidden.

```console
$ focus add "Buy milk"
```

stderr:

```text
focus: No board is shown, so there is no default board. Name one with --board.
```

Exit code: 4

## Held back by the KB gate

```console
$ focus add "Store the key abc"
```

stderr:

```text
focus: The KB gate held this text back; nothing was written.
```

Exit code: 6

## The KB write command cannot be trusted

Given: kbWriteCommand points to a file others may write.

```console
$ focus add "Buy milk"
```

stderr:

```text
focus: The KB write command was not run: it is not a regular file owned by you, or others may change it. Fix KB write command (kbWriteCommand) in Quadrant Settings.
```

Exit code: 5

With `--json`:

```console
$ focus add "Buy milk" --json
```

stderr:

```text
{"schema":1,"error":{"class":"commandMissing","message":"The KB write command was not run: it is not a regular file owned by you, or others may change it. Fix KB write command (kbWriteCommand) in Quadrant Settings.","taskId":null,"setting":"kbWriteCommand"}}
```

Exit code: 5

## The list of boards cannot be read (2-V10)

Given: the KB's `boards.json` is not valid JSON.

```console
$ focus add "Buy milk"
```

stderr:

```text
focus: The list of boards (boards.json) in the KB cannot be read, so nothing was written. Fix boards.json and try again.
```

Exit code: 5

With `--json`:

```console
$ focus add "Buy milk" --json
```

stderr:

```text
{"schema":1,"error":{"class":"boardsListUnreadable","message":"The list of boards (boards.json) in the KB cannot be read, so nothing was written. Fix boards.json and try again.","taskId":null}}
```

Exit code: 5

