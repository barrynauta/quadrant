# Example: focus home

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Only the home quadrants (Urgent and important, and Important, by default) of the shown boards; Read the docs on the hidden board Books is not listed. Within a quadrant: by due date, then board order, then file order.

## The home list

```console
$ focus home
Urgent and important
  m4n5p6q7r8  [ ]  Pay the invoice  Errands  due 2026-12-18  overdue 3d
  r5s6t7v8w9  [ ]  Prune the roses  Garden  due 2026-12-23
  a1b2c3d4e5  [~]  Write the release note  Errands

Important
  7f3k9x2m4q  [ ]  Draft the trip budget  Errands  due 2026-12-24  45m
```

Exit code: 0

With `--json`:

```console
$ focus home --json
{
  "schema": 1,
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
          "id": "r5s6t7v8w9",
          "title": "Prune the roses",
          "description": [],
          "due": "2026-12-23",
          "durationMinutes": null,
          "quadrant": "#urgent",
          "state": "open",
          "added": "2026-12-15",
          "completedAt": null,
          "board": "Garden",
          "notes": [],
          "links": [],
          "subtasks": [],
          "hash": "b9527fee2a4d963131e7fb15e71d473babd9d6a1ae77c0d98183c7bc6ed11364"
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
    }
  ],
  "hiddenCount": 0
}
```

Exit code: 0
