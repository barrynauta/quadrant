# Example: focus start

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

An explicit `focus start` always sends the request (2-V6). When Stint refuses because a timer is active, whether the status showed it or not (AD-27), the entry is `waiting`, stdout says so and the command exits 7; after any other refusal, a failure or no answer it is `missed` (see `focus day`).

## The slot runs now

Given: Pay the invoice is on today's plan from 10:00 to 11:00; Stint runs no timer.

```console
$ focus start m4n5p6q7r8
Started focus on m4n5p6q7r8 until 10:55, break until 11:00.
```

Exit code: 0

With `--json`:

```console
$ focus start m4n5p6q7r8 --json
{
  "schema": 1,
  "entry": {
    "entryId": "e1",
    "kind": "task",
    "taskId": "m4n5p6q7r8",
    "board": "Errands",
    "title": "Pay the invoice",
    "date": "2026-12-21",
    "start": "10:00",
    "end": "11:00",
    "arm": "running",
    "state": "open",
    "overlaps": false
  },
  "notices": [],
  "effects": []
}
```

Exit code: 0

## The slot is later today

Given: Pay the invoice is on today's plan from 10:30 to 11:00.

```console
$ focus start m4n5p6q7r8
Armed m4n5p6q7r8 for 10:30 to 11:00. Quadrant asks Stint at 10:30 while the app runs.
```

Exit code: 0

## Another timer runs

Given: Stint's status shows a timer that another app started, and Stint refuses the start with "a timer is already running".

```console
$ focus start m4n5p6q7r8
Another timer runs, so m4n5p6q7r8 waits. It starts when that timer ends, if its slot still runs.
```

stderr:

```text
focus: Stint refused: a timer is already running
```

Exit code: 7

`focus day --json` shows the entry with `arm` `waiting`.

## Not on today's plan

```console
$ focus start c2d3e4f5g6
```

stderr:

```text
focus: c2d3e4f5g6 is not on today's day plan. Plan it first: focus plan c2d3e4f5g6
```

Exit code: 4

## Stint refuses

Given: Stint's status showed no timer, but Stint refuses with "a timer is already running".

```console
$ focus start m4n5p6q7r8
Another timer runs, so m4n5p6q7r8 waits. It starts when that timer ends, if its slot still runs.
```

stderr:

```text
focus: Stint refused: a timer is already running
```

Exit code: 7

With `--json`:

```console
$ focus start m4n5p6q7r8 --json
{
  "schema": 1,
  "entry": {
    "entryId": "e1",
    "kind": "task",
    "taskId": "m4n5p6q7r8",
    "board": "Errands",
    "title": "Pay the invoice",
    "date": "2026-12-21",
    "start": "10:00",
    "end": "11:00",
    "arm": "waiting",
    "state": "open",
    "overlaps": false
  },
  "notices": [],
  "effects": []
}
```

stderr:

```text
{"schema":1,"error":{"class":"stintRefused","message":"Stint refused: a timer is already running","taskId":"m4n5p6q7r8"}}
```

Exit code: 7

The entry waits: `focus day --json` shows it with `arm` `waiting`.

## Stint does not answer

Given: Stint gives no answer to the start request within 3 seconds, and its status then shows no timer.

```console
$ focus start m4n5p6q7r8 --json
```

stderr:

```text
{"schema":1,"error":{"class":"stintNoAnswer","message":"Stint did not answer within 3 s for m4n5p6q7r8; the slot is marked missed.","taskId":"m4n5p6q7r8"}}
```

Exit code: 7

`focus day --json` shows the entry with `arm` `missed`.

## Stint is not installed

```console
$ focus start m4n5p6q7r8
```

stderr:

```text
focus: Stint is not installed at the path of Stint command (stintCommand) in Quadrant Settings. Install Stint or fix the path there.
```

Exit code: 7

With `--json`:

```console
$ focus start m4n5p6q7r8 --json
```

stderr:

```text
{"schema":1,"error":{"class":"commandMissing","message":"Stint is not installed at the path of Stint command (stintCommand) in Quadrant Settings. Install Stint or fix the path there.","taskId":"m4n5p6q7r8","setting":"stintCommand"}}
```

Exit code: 7
