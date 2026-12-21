# Example: focus backend, focus backend set

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

`focus backend` and `focus backend set` work without a backend; they never exit 8.

## Show the backend

```console
$ focus backend
kb <home>/kb
```

Exit code: 0

With `--json`:

```console
$ focus backend --json
{
  "schema": 1,
  "backend": "kb",
  "folder": "<home>/kb"
}
```

Exit code: 0

## No backend set

```console
$ focus backend
No backend is set. Set one with: focus backend set kb <folder>
```

Exit code: 0

With `--json`:

```console
$ focus backend --json
{
  "schema": 1,
  "backend": null,
  "folder": null
}
```

Exit code: 0

## Switch to a folder, with an armed task

Given: Pay the invoice (KB) is armed on today's plan; the quick item Lunch is on today's plan.

```console
$ focus backend set folder ~/Tasks
The backend is now folder <home>/Tasks.
Disarmed the slot of m4n5p6q7r8 on 2026-12-21.
Took m4n5p6q7r8 off 2026-12-21.
```

stderr:

```text
focus: 1 entries left the day plan: their backend is no longer active.
```

Exit code: 0

With `--json`:

```console
$ focus backend set folder ~/Tasks --json
{
  "schema": 1,
  "backend": "folder",
  "folder": "<home>/Tasks",
  "effects": [
    {
      "kind": "entryDisarmed",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    },
    {
      "kind": "entryRemoved",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    }
  ],
  "notices": [
    {
      "kind": "entriesLeftDay",
      "taskId": null,
      "message": "1 entries left the day plan: their backend is no longer active."
    }
  ]
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"entriesLeftDay","taskId":null,"message":"1 entries left the day plan: their backend is no longer active."}}
```

Exit code: 0

## A folder that is not a KB

```console
$ focus backend set kb ~/Tasks
```

stderr:

```text
focus: The folder <home>/Tasks holds no boards.json, so it is not a KB. Nothing was changed.
```

Exit code: 4

With `--json`:

```console
$ focus backend set kb ~/Tasks --json
```

stderr:

```text
{"schema":1,"error":{"class":"invalid","message":"The folder <home>/Tasks holds no boards.json, so it is not a KB. Nothing was changed.","taskId":null,"field":"boards.json"}}
```

Exit code: 4
