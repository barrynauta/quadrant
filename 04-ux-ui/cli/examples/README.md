# Quadrant CLI examples (step 4)

One transcript per command: the command, its plain output, its `--json` output and its exit code, plus the error cases that matter most. Written from [COMMANDS.md](../COMMANDS.md); every text comes from [texts.json](../texts.json). The hashes are real: each is the sha256 of the task block shown below (I3).

## Fixture

Invented test data (STD-12, D15). Clock 2026-12-21 10:00 (a Monday), time zone Europe/Brussels. Backend: a test KB at `<home>/kb` (`<home>` stands for the home folder; focus prints the full path), with the KB write stand-in. Quadrants: the defaults, keys `#urgent`, `#important`, `#followup`, `#low`, with the labels Urgent, Important, Follow-up and Low (U55); Urgent and Important are on home. `boards.json` lists Errands, Garden and Books, in that order; Books is hidden.

`Errands.md`:

```
## This week
- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->
  Compare the two offers first.
  - [x] Get the train prices
  - [ ] Ask about the hotel
  link: https://example.org/offer
  note: Ask before the 23rd.
- [~] Write the release note #urgent (added 2026-12-20) <!-- id:a1b2c3d4e5 -->
- [ ] Pay the invoice #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:m4n5p6q7r8 -->
- [ ] Call the plumber (added 2026-12-20) <!-- id:c2d3e4f5g6 -->
- [ ] Renew the passport #low (due 2027-06-01) (added 2026-12-01) <!-- id:p3q4r5s6t7 -->
```

`Errands-done.md`:

```
## This week
- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->
```

`Garden.md`:

```
- [ ] Prune the roses #urgent (due 2026-12-23) (added 2026-12-15) <!-- id:r5s6t7v8w9 -->
```

`Books.md` (hidden):

```
- [ ] Read the docs #important <!-- id:b7c8d9e0f1 -->
```

Day plan of 2026-12-21, unless an example says otherwise: Pay the invoice from 10:30 to 11:00, armed; the quick item Lunch from 12:00 to 12:30. The calendar holds Dentist from 09:00 to 09:30. Stint runs no timer.

A "Given" line above an example changes this fixture for that example only; a Given on the day plan replaces the day plan above.

## Files

| Command | File |
|---|---|
| `focus --version` | [version.md](version.md) |
| `--help` | [help.md](help.md) |
| `focus boards` | [boards.md](boards.md) |
| `focus boards hide`, `focus boards show` | [boards-hide-show.md](boards-hide-show.md) |
| `focus boards add`, `focus boards delete` | [boards-add-delete.md](boards-add-delete.md) |
| `focus matrix` | [matrix.md](matrix.md) |
| `focus home` | [home.md](home.md) |
| `focus list` | [list.md](list.md) |
| `focus show` | [show.md](show.md) |
| `focus add` | [add.md](add.md) |
| `focus edit` | [edit.md](edit.md) |
| `focus move` | [move.md](move.md) |
| `focus state` | [state.md](state.md) |
| `focus done` | [done.md](done.md) |
| `focus restore` | [restore.md](restore.md) |
| `focus due` | [due.md](due.md) |
| `focus completed` | [completed.md](completed.md) |
| `focus day` | [day.md](day.md) |
| `focus plan` | [plan.md](plan.md) |
| `focus unplan` | [unplan.md](unplan.md) |
| `focus start` | [start.md](start.md) |
| `focus stop` | [stop.md](stop.md) |
| `focus disarm` | [disarm.md](disarm.md) |
| `focus status` | [status.md](status.md) |
| `focus backend`, `focus backend set` | [backend.md](backend.md) |
| `focus log` | [log.md](log.md) |
