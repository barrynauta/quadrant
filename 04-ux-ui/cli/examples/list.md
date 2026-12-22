# Example: focus list

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

`--state open` keeps open tasks only, so Write the release note (in progress) is left out. The list is in file order per board, boards in backend order. Without `--board`, every board, hidden ones included.

## Filtered

```console
$ focus list --board Errands --state open --limit 3
7f3k9x2m4q  [ ]  Draft the trip budget  Errands  Important  due 2026-12-24  45m
m4n5p6q7r8  [ ]  Pay the invoice  Errands  Urgent and important  due 2026-12-18  overdue 3d
c2d3e4f5g6  [ ]  Call the plumber  Errands  Unsorted
1 more not shown
```

Exit code: 0

With `--json`:

```console
$ focus list --board Errands --state open --limit 3 --json
{
  "schema": 1,
  "tasks": [
    {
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
    },
    {
      "id": "m4n5p6q7r8",
      "title": "Pay the invoice",
      "description": [],
      "due": "2026-12-18",
      "durationMinutes": null,
      "quadrant": "#urgent",
      "state": "open",
      "added": "2026-12-10",
      "completedAt": null,
      "board": "Errands",
      "notes": [],
      "links": [],
      "subtasks": [],
      "hash": "a80b743928738348a7fa53d6efcbd38bd4b4b9653197eb36208f4e2b05d81c33"
    },
    {
      "id": "c2d3e4f5g6",
      "title": "Call the plumber",
      "description": [],
      "due": null,
      "durationMinutes": null,
      "quadrant": null,
      "state": "open",
      "added": "2026-12-20",
      "completedAt": null,
      "board": "Errands",
      "notes": [],
      "links": [],
      "subtasks": [],
      "hash": "bd66ef7a303f6f9faf773cdaf722a3699405d32f15d75edc188da356e3594226"
    }
  ],
  "hiddenCount": 0,
  "truncated": true,
  "total": 4
}
```

Exit code: 0

## Unknown option

```console
$ focus list --bogus
```

stderr:

```text
focus: There is no option --bogus. See focus list --help.
```

Exit code: 1

With `--json`:

```console
$ focus list --bogus --json
```

stderr:

```text
{"schema":1,"error":{"class":"usage","message":"There is no option --bogus. See focus list --help.","taskId":null}}
```

Exit code: 1

## A bad horizon

```console
$ focus list --within 0d
```

stderr:

```text
focus: --within cannot be 0d: use <n>d with n from 1 to 3650, week, month, 3months or all. See focus list --help.
```

Exit code: 1
