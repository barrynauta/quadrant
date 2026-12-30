# Example: focus completed

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Newest completion first. `hiddenCount` is always 0: the Done list is never filtered.

## The Done list

```console
$ focus completed
q9w8e7r6t5  [x]  Renew the library card  Errands  Eliminate  done 2026-12-21 09:12
```

Exit code: 0

With `--json`:

```console
$ focus completed --json
{
  "schema": 1,
  "tasks": [
    {
      "id": "q9w8e7r6t5",
      "title": "Renew the library card",
      "description": [],
      "due": null,
      "durationMinutes": null,
      "quadrant": "#low",
      "state": "done",
      "added": null,
      "completedAt": "2026-12-21T09:12:00+01:00",
      "board": "Errands",
      "notes": [],
      "links": [],
      "subtasks": [],
      "hash": "1fed4eb5eea018158c70b82f9152d48ca2d236b9b59b1e5deabcb9126bd6abe1"
    }
  ],
  "hiddenCount": 0
}
```

Exit code: 0

## Nothing completed

Given: no task was completed in the last 24 hours.

```console
$ focus completed
No task was completed in the last 24 hours.
```

Exit code: 0

With `--json`:

```console
$ focus completed --json
{
  "schema": 1,
  "tasks": [],
  "hiddenCount": 0
}
```

Exit code: 0

## A horizon is not allowed here

```console
$ focus completed --within week
```

stderr:

```text
focus: --within does not apply to focus completed; this view is never filtered. See focus completed --help.
```

Exit code: 1
