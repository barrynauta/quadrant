# Example: focus disarm

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## Disarm

Given: Pay the invoice is armed for 10:30 to 11:00.

```console
$ focus disarm m4n5p6q7r8
Disarmed m4n5p6q7r8.
```

Exit code: 0

With `--json`:

```console
$ focus disarm m4n5p6q7r8 --json
{
  "schema": 1,
  "entry": {
    "entryId": "e1",
    "kind": "task",
    "taskId": "m4n5p6q7r8",
    "board": "Errands",
    "title": "Pay the invoice",
    "date": "2026-12-21",
    "start": "10:30",
    "end": "11:00",
    "arm": "unarmed",
    "state": "open",
    "overlaps": false
  },
  "notices": [],
  "effects": []
}
```

Exit code: 0

## Not armed

```console
$ focus disarm 7f3k9x2m4q
```

stderr:

```text
focus: 7f3k9x2m4q is not armed; nothing changed.
```

Exit code: 0

## Stint fails to stop the running timer

Given: Pay the invoice is running and the `stint stop` call fails with exit 1.

```console
$ focus disarm m4n5p6q7r8
```

stderr:

```text
focus: Stint failed (exit1) to stop the timer of m4n5p6q7r8; m4n5p6q7r8 is disarmed.
```

Exit code: 7

With `--json`:

```console
$ focus disarm m4n5p6q7r8 --json
```

stderr:

```text
{"schema":1,"error":{"class":"stintFailed","message":"Stint failed (exit1) to stop the timer of m4n5p6q7r8; m4n5p6q7r8 is disarmed.","taskId":"m4n5p6q7r8","errorClass":"exit1"}}
```

Exit code: 7

`focus day --json` shows the entry with `arm` `unarmed`; the timer shows in `focus status` as a timer without a task.

