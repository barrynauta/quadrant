# Example: focus boards add, focus boards delete

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden). Each command starts from a fresh fixture.

## Add a board

```console
$ focus boards add Music
Music is added.
```

Exit code: 0

With `--json`:

```console
$ focus boards add Music --json
{
  "schema": 1,
  "board": {
    "id": "Music",
    "title": "Music",
    "hidden": false,
    "health": "ok"
  },
  "effects": [],
  "notices": []
}
```

Exit code: 0

## A title that is taken

```console
$ focus boards add errands
```

stderr:

```text
focus: There is already a board or a file for errands. Use another title.
```

Exit code: 4

With `--json`:

```console
$ focus boards add errands --json
```

stderr:

```text
{"schema":1,"error":{"class":"invalid","message":"There is already a board or a file for errands. Use another title.","taskId":null,"field":"title"}}
```

Exit code: 4

## A board with open to-dos is not deleted

```console
$ focus boards delete Garden
```

stderr:

```text
focus: Garden has 1 open to-do left, so it was not deleted.
```

Exit code: 4

With `--json`:

```console
$ focus boards delete Garden --json
```

stderr:

```text
{"schema":1,"error":{"class":"invalid","message":"Garden has 1 open to-do left, so it was not deleted.","taskId":null,"field":"openTasks"}}
```

Exit code: 4

## A board that does not exist

```console
$ focus boards delete Nosuch
```

stderr:

```text
focus: There is no board Nosuch. See focus boards.
```

Exit code: 2

With `--json`:

```console
$ focus boards delete Nosuch --json
```

stderr:

```text
{"schema":1,"error":{"class":"boardNotFound","message":"There is no board Nosuch. See focus boards.","taskId":null,"board":"Nosuch"}}
```

Exit code: 2

## Delete an empty board

Given: the KB also has the board Music, without open tasks.

```console
$ focus boards delete Music
Music is deleted. Its files are in the folder _archive.
```

Exit code: 0

With `--json`:

```console
$ focus boards delete Music --json
{
  "schema": 1,
  "board": {
    "id": "Music",
    "title": "Music"
  },
  "effects": [],
  "notices": []
}
```

Exit code: 0
