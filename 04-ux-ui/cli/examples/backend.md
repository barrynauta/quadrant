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
focus: 1 entry left the day plan: their backend is no longer active.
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
      "message": "1 entry left the day plan: their backend is no longer active."
    }
  ]
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"entriesLeftDay","taskId":null,"message":"1 entry left the day plan: their backend is no longer active."}}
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

## Set the KB and its write command (2-V7)

Given: the KB write stand-in at `<home>/bin/kb-write` is a regular file owned by the user that others cannot write.

```console
$ focus backend set kb ~/kb --write-command ~/bin/kb-write
The backend is now kb <home>/kb.
```

Exit code: 0

`settings.json` now holds `kbWriteCommand`. The event log gets a `backendSwitched` and a `commandPathSet` event with the setting name and no path.

## A write command that is not trusted

Given: `<home>/bin/kb-write` may be written by others.

```console
$ focus backend set kb ~/kb --write-command ~/bin/kb-write
```

stderr:

```text
focus: The KB write command was not run: it is not a regular file owned by you, or others may change it. Fix KB write command (kbWriteCommand) in Quadrant Settings.
```

Exit code: 5

With `--json`:

```console
$ focus backend set kb ~/kb --write-command ~/bin/kb-write --json
```

stderr:

```text
{"schema":1,"error":{"class":"commandMissing","message":"The KB write command was not run: it is not a regular file owned by you, or others may change it. Fix KB write command (kbWriteCommand) in Quadrant Settings.","taskId":null,"setting":"kbWriteCommand"}}
```

Exit code: 5

The settings stay unchanged.

