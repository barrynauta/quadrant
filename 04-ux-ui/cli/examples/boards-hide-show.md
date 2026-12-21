# Example: focus boards hide, focus boards show

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## Hide a board with a task on today's plan

Given: Prune the roses (Garden) is armed on today's plan from 11:00 to 11:30.

```console
$ focus boards hide Garden
Garden is hidden. Its file is untouched.
Disarmed the slot of r5s6t7v8w9 on 2026-12-21.
Took r5s6t7v8w9 off 2026-12-21.
```

stderr:

```text
focus: 1 entries left the day plan: their board is hidden.
```

Exit code: 0

With `--json`:

```console
$ focus boards hide Garden --json
{
  "schema": 1,
  "board": {
    "id": "Garden",
    "title": "Garden",
    "hidden": true,
    "health": "ok"
  },
  "effects": [
    {
      "kind": "entryDisarmed",
      "taskId": "r5s6t7v8w9",
      "date": "2026-12-21"
    },
    {
      "kind": "entryRemoved",
      "taskId": "r5s6t7v8w9",
      "date": "2026-12-21"
    }
  ],
  "notices": [
    {
      "kind": "entriesLeftDay",
      "taskId": null,
      "message": "1 entries left the day plan: their board is hidden."
    }
  ]
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"entriesLeftDay","taskId":null,"message":"1 entries left the day plan: their board is hidden."}}
```

Exit code: 0

## Show it again

```console
$ focus boards show Books
Books is shown.
```

Exit code: 0

With `--json`:

```console
$ focus boards show Books --json
{
  "schema": 1,
  "board": {
    "id": "Books",
    "title": "Books",
    "hidden": false,
    "health": "ok"
  },
  "effects": [],
  "notices": []
}
```

Exit code: 0

## Unknown board

```console
$ focus boards hide Nosuch
```

stderr:

```text
focus: There is no board Nosuch. See focus boards.
```

Exit code: 2

With `--json`:

```console
$ focus boards hide Nosuch --json
```

stderr:

```text
{"schema":1,"error":{"class":"boardNotFound","message":"There is no board Nosuch. See focus boards.","taskId":null,"board":"Nosuch"}}
```

Exit code: 2
