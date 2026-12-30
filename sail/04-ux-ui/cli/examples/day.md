# Example: focus day

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

Arm states print as words (`armed`, `starting`, `running`, `waiting`, `missed`, `ended`); unarmed prints nothing. A done task prints `[x]` and the title it had at completion. An entry cut at midnight ends at `24:00`.

## Today, calendar allowed

Given: the day plan holds Pay the invoice from 10:30 to 11:00, armed; the quick item Lunch from 12:00 to 12:30; Draft the trip budget from 12:15 to 13:00, not armed (planned as in [plan.md](plan.md)). macOS allows focus to read the calendar; the calendar holds Dentist from 09:00 to 09:30.

```console
$ focus day
Monday 2026-12-21
09:00-09:30  event  Dentist
10:30-11:00  task   m4n5p6q7r8  [ ]  Pay the invoice  Errands  armed
12:00-12:30  quick  Lunch  overlaps
12:15-13:00  task   7f3k9x2m4q  [ ]  Draft the trip budget  Errands  overlaps
```

Exit code: 0

With `--json`:

```console
$ focus day --json
{
  "schema": 1,
  "date": "2026-12-21",
  "calendar": "shown",
  "events": [
    {
      "title": "Dentist",
      "start": "09:00",
      "end": "09:30",
      "allDay": false,
      "overlaps": false
    }
  ],
  "entries": [
    {
      "entryId": "e1",
      "kind": "task",
      "taskId": "m4n5p6q7r8",
      "board": "Errands",
      "title": "Pay the invoice",
      "date": "2026-12-21",
      "start": "10:30",
      "end": "11:00",
      "arm": "armed",
      "state": "open",
      "overlaps": false
    },
    {
      "entryId": "e2",
      "kind": "quick",
      "taskId": null,
      "board": null,
      "title": "Lunch",
      "date": "2026-12-21",
      "start": "12:00",
      "end": "12:30",
      "arm": "unarmed",
      "state": null,
      "overlaps": true
    },
    {
      "entryId": "e3",
      "kind": "task",
      "taskId": "7f3k9x2m4q",
      "board": "Errands",
      "title": "Draft the trip budget",
      "date": "2026-12-21",
      "start": "12:15",
      "end": "13:00",
      "arm": "unarmed",
      "state": "open",
      "overlaps": true
    }
  ]
}
```

Exit code: 0

## Calendar access not given to focus

Given: the day plan of the first example; macOS has not decided, or refused, calendar access for focus.

```console
$ focus day
Monday 2026-12-21
10:30-11:00  task   m4n5p6q7r8  [ ]  Pay the invoice  Errands  armed
12:00-12:30  quick  Lunch  overlaps
12:15-13:00  task   7f3k9x2m4q  [ ]  Draft the trip budget  Errands  overlaps
```

stderr:

```text
focus: Calendar events are not shown: calendar access is not granted to focus
```

Exit code: 0

With `--json`:

```console
$ focus day --json
{
  "schema": 1,
  "date": "2026-12-21",
  "calendar": "notAllowed",
  "events": [],
  "entries": [
    {
      "entryId": "e1",
      "kind": "task",
      "taskId": "m4n5p6q7r8",
      "board": "Errands",
      "title": "Pay the invoice",
      "date": "2026-12-21",
      "start": "10:30",
      "end": "11:00",
      "arm": "armed",
      "state": "open",
      "overlaps": false
    },
    {
      "entryId": "e2",
      "kind": "quick",
      "taskId": null,
      "board": null,
      "title": "Lunch",
      "date": "2026-12-21",
      "start": "12:00",
      "end": "12:30",
      "arm": "unarmed",
      "state": null,
      "overlaps": true
    },
    {
      "entryId": "e3",
      "kind": "task",
      "taskId": "7f3k9x2m4q",
      "board": "Errands",
      "title": "Draft the trip budget",
      "date": "2026-12-21",
      "start": "12:15",
      "end": "13:00",
      "arm": "unarmed",
      "state": "open",
      "overlaps": true
    }
  ]
}
```

stderr:

```text
{"schema":1,"notice":{"kind":"calendarNotAllowed","taskId":null,"message":"Calendar events are not shown: calendar access is not granted to focus"}}
```

Exit code: 0

## An empty day

```console
$ focus day --date 2026-12-24
Thursday 2026-12-24
Nothing planned.
```

Exit code: 0

## The day plan file is damaged

Given: day.json holds text that is not JSON.

```console
$ focus day
Monday 2026-12-21
09:00-09:30  event  Dentist
```

stderr:

```text
focus: The day plan could not be read and was reset to empty. The old file is kept as day.bad-20261221T100000.json.
```

Exit code: 0
