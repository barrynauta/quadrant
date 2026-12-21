# Example: focus state

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

`focus state <id> done` is the same as `focus done <id>`.

## Back to open

```console
$ focus state a1b2c3d4e5 open
a1b2c3d4e5 is now open.
```

Exit code: 0

With `--json`:

```console
$ focus state a1b2c3d4e5 open --json
{
  "schema": 1,
  "task": {
    "id": "a1b2c3d4e5",
    "title": "Write the release note",
    "description": [],
    "due": null,
    "durationMinutes": null,
    "quadrant": "#urgent",
    "state": "open",
    "added": "2026-12-20",
    "completedAt": null,
    "board": "Errands",
    "notes": [],
    "links": [],
    "subtasks": [],
    "hash": "bff9d792505c28f589a198a927ea40194be03634b0c9569e768cdf4f7fc69a58"
  },
  "gate": "unchanged",
  "notices": [],
  "effects": []
}
```

Exit code: 0

## In progress

```console
$ focus state a1b2c3d4e5 in-progress
a1b2c3d4e5 is now in_progress.
```

Exit code: 0

## A bad state

```console
$ focus state a1b2c3d4e5 later
```

stderr:

```text
focus: state cannot be later: use open, in-progress or done. See focus state --help.
```

Exit code: 1
