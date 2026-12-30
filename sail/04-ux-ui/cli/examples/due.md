# Example: focus due

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## A new date

```console
$ focus due 7f3k9x2m4q 2027-01-10
7f3k9x2m4q is now due 2027-01-10.
```

Exit code: 0

With `--json`:

```console
$ focus due 7f3k9x2m4q 2027-01-10 --json
{
  "schema": 1,
  "task": {
    "id": "7f3k9x2m4q",
    "title": "Draft the trip budget",
    "description": [
      "Compare the two offers first."
    ],
    "due": "2027-01-10",
    "durationMinutes": 45,
    "quadrant": "#important",
    "state": "open",
    "added": "2026-12-19",
    "completedAt": null,
    "board": "Errands",
    "notes": [
      "Ask before the 23rd."
    ],
    "links": [
      "https://example.org/offer"
    ],
    "subtasks": [
      {
        "text": "Get the train prices",
        "done": true
      },
      {
        "text": "Ask about the hotel",
        "done": false
      }
    ],
    "hash": "36118e6be64943320b71bbe2d602e311920fff9c2799967e02958503679a3b00"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## No date

```console
$ focus due 7f3k9x2m4q --clear-due
7f3k9x2m4q has no due date now.
```

Exit code: 0
