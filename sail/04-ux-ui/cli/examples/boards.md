# Example: focus boards

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## List the boards

```console
$ focus boards
Errands
Garden
Books  hidden
```

Exit code: 0

With `--json`:

```console
$ focus boards --json
{
  "schema": 1,
  "backend": "kb",
  "boards": [
    {
      "id": "Errands",
      "title": "Errands",
      "hidden": false,
      "health": "ok"
    },
    {
      "id": "Garden",
      "title": "Garden",
      "hidden": false,
      "health": "ok"
    },
    {
      "id": "Books",
      "title": "Books",
      "hidden": true,
      "health": "ok"
    }
  ]
}
```

Exit code: 0

## No backend set

Given: settings.json holds no backend.

```console
$ focus boards
```

stderr:

```text
focus: No backend is set. Set one with: focus backend set kb <folder>  or  focus backend set folder <folder>
```

Exit code: 8

With `--json`:

```console
$ focus boards --json
```

stderr:

```text
{"schema":1,"error":{"class":"notConfigured","message":"No backend is set. Set one with: focus backend set kb <folder>  or  focus backend set folder <folder>","taskId":null}}
```

Exit code: 8

## A board with an unreadable line, and a possible copy (folder backend)

Given: the folder backend holds Errands.md (line 4 is `- [?] odd line`) and Errands 2.md, with no saved answer about it.

```console
$ focus boards
Errands  has unreadable lines
Errands 2
```

stderr:

```text
focus: Errands, line 4: this line cannot be read. It is kept as it is.
focus: Errands 2 may be a copy of Errands. Confirm in the Quadrant app whether it is a board or a copy.
```

Exit code: 0
