# Example: focus stop

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

A timer another app started is stopped too; its effect has `taskId` null.

## Stop the running timer

Given: Stint runs the timer Quadrant started for Pay the invoice.

```console
$ focus stop
Asked Stint to stop the timer.
Disarmed the slot of m4n5p6q7r8 on 2026-12-21.
```

Exit code: 0

With `--json`:

```console
$ focus stop --json
{
  "schema": 1,
  "notices": [],
  "effects": [
    {
      "kind": "timerStopped",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    },
    {
      "kind": "entryDisarmed",
      "taskId": "m4n5p6q7r8",
      "date": "2026-12-21"
    }
  ]
}
```

Exit code: 0

## Nothing runs

```console
$ focus stop
```

stderr:

```text
focus: No timer is running; nothing changed.
```

Exit code: 0

## Stint fails to stop the timer

Given: Stint runs the timer Quadrant started for Pay the invoice, and the `stint stop` call fails with exit 1.

```console
$ focus stop
```

stderr:

```text
focus: Stint failed (exit1) to stop the timer.
```

Exit code: 7

With `--json`:

```console
$ focus stop --json
```

stderr:

```text
{"schema":1,"error":{"class":"stintFailed","message":"Stint failed (exit1) to stop the timer.","taskId":null,"errorClass":"exit1"}}
```

Exit code: 7

The timer keeps running and the entry stays `running`; `focus status` shows it.

