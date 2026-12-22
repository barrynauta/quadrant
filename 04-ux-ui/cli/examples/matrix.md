# Example: focus matrix

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Without a board, `focus matrix` shows the first shown board, here Errands. In a terminal, `overdue 3d` is red and the quadrant labels are bold; the words carry the meaning without colour.

## One board

```console
$ focus matrix Errands
Errands

Urgent and important
  m4n5p6q7r8  [ ]  Pay the invoice  due 2026-12-18  overdue 3d
  a1b2c3d4e5  [~]  Write the release note

Important
  7f3k9x2m4q  [ ]  Draft the trip budget  due 2026-12-24  45m

Follow-up
  (no tasks)

Later
  p3q4r5s6t7  [ ]  Renew the passport  due 2027-06-01

Unsorted
  c2d3e4f5g6  [ ]  Call the plumber
```

Exit code: 0

With `--json`:

```console
$ focus matrix Errands --json
{
  "schema": 1,
  "board": {
    "id": "Errands",
    "title": "Errands",
    "hidden": false,
    "health": "ok"
  },
  "quadrants": [
    {
      "key": "#urgent",
      "label": "Urgent and important",
      "tasks": [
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
          "id": "a1b2c3d4e5",
          "title": "Write the release note",
          "description": [],
          "due": null,
          "durationMinutes": null,
          "quadrant": "#urgent",
          "state": "in_progress",
          "added": "2026-12-20",
          "completedAt": null,
          "board": "Errands",
          "notes": [],
          "links": [],
          "subtasks": [],
          "hash": "3931b6d265e506a96567394f547697d8f3a87bc2f9627035890464c19159e021"
        }
      ]
    },
    {
      "key": "#important",
      "label": "Important",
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
        }
      ]
    },
    {
      "key": "#followup",
      "label": "Follow-up",
      "tasks": []
    },
    {
      "key": "#low",
      "label": "Later",
      "tasks": [
        {
          "id": "p3q4r5s6t7",
          "title": "Renew the passport",
          "description": [],
          "due": "2027-06-01",
          "durationMinutes": null,
          "quadrant": "#low",
          "state": "open",
          "added": "2026-12-01",
          "completedAt": null,
          "board": "Errands",
          "notes": [],
          "links": [],
          "subtasks": [],
          "hash": "1e549d1ba75627af4b6f0b11c49df4b4ed7534de1826adf2188b9344501d0a32"
        }
      ]
    }
  ],
  "unsorted": [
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
  "hiddenCount": 0
}
```

Exit code: 0

## With a horizon

```console
$ focus matrix Errands --within month
Errands

Urgent and important
  m4n5p6q7r8  [ ]  Pay the invoice  due 2026-12-18  overdue 3d
  a1b2c3d4e5  [~]  Write the release note

Important
  7f3k9x2m4q  [ ]  Draft the trip budget  due 2026-12-24  45m

Follow-up
  (no tasks)

Later
  (no tasks)

Unsorted
  c2d3e4f5g6  [ ]  Call the plumber

1 later task hidden
```

Exit code: 0

With `--json`:

```console
$ focus matrix Errands --within month --json
{
  "schema": 1,
  "board": {
    "id": "Errands",
    "title": "Errands",
    "hidden": false,
    "health": "ok"
  },
  "quadrants": [
    {
      "key": "#urgent",
      "label": "Urgent and important",
      "tasks": [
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
          "id": "a1b2c3d4e5",
          "title": "Write the release note",
          "description": [],
          "due": null,
          "durationMinutes": null,
          "quadrant": "#urgent",
          "state": "in_progress",
          "added": "2026-12-20",
          "completedAt": null,
          "board": "Errands",
          "notes": [],
          "links": [],
          "subtasks": [],
          "hash": "3931b6d265e506a96567394f547697d8f3a87bc2f9627035890464c19159e021"
        }
      ]
    },
    {
      "key": "#important",
      "label": "Important",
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
        }
      ]
    },
    {
      "key": "#followup",
      "label": "Follow-up",
      "tasks": []
    },
    {
      "key": "#low",
      "label": "Later",
      "tasks": []
    }
  ],
  "unsorted": [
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
  "hiddenCount": 1
}
```

Exit code: 0

## A board that is not downloaded (folder backend)

Given: the folder backend; iCloud Drive has not downloaded Errands.md.

```console
$ focus matrix Errands
```

stderr:

```text
focus: Errands is not downloaded from iCloud Drive yet; nothing was read or written. Try again in a moment.
```

Exit code: 5

With `--json`:

```console
$ focus matrix Errands --json
```

stderr:

```text
{"schema":1,"error":{"class":"notDownloaded","message":"Errands is not downloaded from iCloud Drive yet; nothing was read or written. Try again in a moment.","taskId":null,"board":"Errands"}}
```

Exit code: 5
