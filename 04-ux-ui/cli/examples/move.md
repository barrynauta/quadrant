# Example: focus move

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## To a quadrant

```console
$ focus move c2d3e4f5g6 --quadrant important
Moved c2d3e4f5g6 to Important.
```

Exit code: 0

With `--json`:

```console
$ focus move c2d3e4f5g6 --quadrant important --json
{
  "schema": 1,
  "task": {
    "id": "c2d3e4f5g6",
    "title": "Call the plumber",
    "description": [],
    "due": null,
    "durationMinutes": null,
    "quadrant": "#important",
    "state": "open",
    "added": "2026-12-20",
    "completedAt": null,
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "b31c9d9c6f592aa1a06954254b71e97b1f3db1c60ef8ea4383f9ff182726944e"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## Back to unsorted

```console
$ focus move c2d3e4f5g6 --quadrant none
Moved c2d3e4f5g6 to unsorted.
```

Exit code: 0

## To a hidden board, while its timer runs

Given: Stint runs the timer Quadrant started for Pay the invoice; Books is hidden.

```console
$ focus move m4n5p6q7r8 --board Books
Moved m4n5p6q7r8 to Books.
Stopped the timer of m4n5p6q7r8.
Took m4n5p6q7r8 off 2026-12-21.
```

Exit code: 0
