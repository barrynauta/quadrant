# Example: focus show

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## One task, by a unique start of its id

```console
$ focus show 7f3k
Draft the trip budget
id           7f3k9x2m4q
board        Errands
quadrant     Important (#important)
state        open
due          2026-12-24
duration     45m
added        2026-12-19
completed    none
hash         527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c
description
  Compare the two offers first.
subtasks
  1  [x]  Get the train prices
  2  [ ]  Ask about the hotel
links
  https://example.org/offer
notes
  Ask before the 23rd.
```

Exit code: 0

With `--json`:

```console
$ focus show 7f3k9x2m4q --json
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
    "hash": "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c"
  }
}
```

Exit code: 0

## Unknown id

```console
$ focus show zzzz9999zz
```

stderr:

```text
focus: No task has the id zzzz9999zz.
```

Exit code: 2

With `--json`:

```console
$ focus show zzzz9999zz --json
```

stderr:

```text
{"schema":1,"error":{"class":"notFound","message":"No task has the id zzzz9999zz.","taskId":"zzzz9999zz"}}
```

Exit code: 2

## An id start that matches two tasks

Given: tasks 7f3k9x2m4q and 7f3kaa2m4q exist.

```console
$ focus show 7f3k
```

stderr:

```text
focus: The id 7f3k matches 7f3k9x2m4q, 7f3kaa2m4q. Give more characters.
```

Exit code: 2

With `--json`:

```console
$ focus show 7f3k --json
```

stderr:

```text
{"schema":1,"error":{"class":"ambiguousId","message":"The id 7f3k matches 7f3k9x2m4q, 7f3kaa2m4q. Give more characters.","taskId":null,"matches":["7f3k9x2m4q","7f3kaa2m4q"]}}
```

Exit code: 2
