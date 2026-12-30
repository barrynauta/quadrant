# Example: focus edit

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

In the conflict case the hash is shortened here (`0c1d...e9f0`) as it depends on the other program's change; focus prints the full 64 characters.

## Add a note, checked against the hash last read

```console
$ focus edit 7f3k9x2m4q --add-note "Bring the receipt." --expect 527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c
Changed 7f3k9x2m4q: Draft the trip budget
```

Exit code: 0

With `--json`:

```console
$ focus edit 7f3k9x2m4q --add-note "Bring the receipt." --expect 527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c --json
{
  "schema": 1,
  "task": {
    "id": "7f3k9x2m4q",
    "title": "Draft the trip budget",
    "description": [
      "Compare the two offers first."
    ],
    "due": "2026-12-24",
    "durationMinutes": 45,
    "quadrant": "#important",
    "state": "open",
    "added": "2026-12-19",
    "completedAt": null,
    "board": "Errands",
    "notes": [
      "Ask before the 23rd.",
      "Bring the receipt."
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
    "hash": "b3863faf2b808dc3beeb812498825b0409b2e7466aa6363cfb68d1ca1e86dae8"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## Changed by another program since it was read

Given: the task was changed with `--source nightly` after the hash was read.

```console
$ focus edit 7f3k9x2m4q --title "My title" --expect 527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c
```

stderr:

```text
focus: 7f3k9x2m4q was changed by cli:nightly since you read it; nothing was written. Its hash is now 0c1d...e9f0.
```

Exit code: 3

With `--json`:

```console
$ focus edit 7f3k9x2m4q --title "My title" --expect 527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c --json
```

stderr:

```text
{"schema":1,"error":{"class":"conflict","message":"7f3k9x2m4q was changed by cli:nightly since you read it; nothing was written. Its hash is now 0c1d...e9f0.","taskId":"7f3k9x2m4q","hash":"0c1d...e9f0","writer":"cli:nightly"}}
```

Exit code: 3

## A subtask that does not exist

```console
$ focus edit 7f3k9x2m4q --tick-subtask 5
```

stderr:

```text
focus: 7f3k9x2m4q has no subtask 5; it has 2.
```

Exit code: 4

## A bad duration

```console
$ focus edit 7f3k9x2m4q --duration 90x
```

stderr:

```text
focus: --duration cannot be 90x: use minutes, or 25m, 1h, 1h30m. See focus edit --help.
```

Exit code: 1

## Board busy

Given: the KB write command answers busy.

```console
$ focus edit 7f3k9x2m4q --title "New"
```

stderr:

```text
focus: Errands is busy, try again.
```

Exit code: 5
