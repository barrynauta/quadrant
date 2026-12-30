## Failure groups (16 failed scenarios, 16 distinct causes)

Grouped by the normalised message of the first failed step (pipeline/failure_groups.py). Scenarios in one group most likely share one cause: look for that cause first, in the build or the stack, before fixing scenarios one by one.

1. **1 scenarios**: `ASSERT FAILED: expected 'bbbbbbbbbb already exists on Errands; nothing was added.' [focus add Buy stamps --id bbbbbbbbbb --board Errands -> exit <n>; stdout 'Added bbbbbbbbbb to Errands: Buy stamps\n'; stderr '']`
   - failed step: Then each write of the example prints the text of texts.json (1)
   - in 1 features, for example: plain output of the writes matches the texts of the contract
2. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus add Limit task --note nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn`
   - failed step: Then the command exits 4 (1)
   - in 1 features, for example: a task block of more than 16 KB is refused
3. **1 scenarios**: `ASSERT FAILED: expected one stop request, got [] [focus done aaaaaaaaaa --json -> exit <n>; stdout '{\n  "schema": <n>,\n  "task": {\n    "id": "aaaaaaaaaa",\n    "title": "Task A",\n    "description": [],\n    "due": null,\n    "durationMinutes": null,\n    "quadrant": null,\n    "state": "done",\n    `
   - failed step: And the Stint stand-in receives one stop request (1)
   - in 1 features, for example: US-32 AC1 (main)
4. **1 scenarios**: `ASSERT FAILED: no move journal entry in day.json: null`
   - failed step: And the move journal in `day.json` names "Garden" as the target (1)
   - in 1 features, for example: US-38 AC6 (main)
5. **1 scenarios**: `ASSERT FAILED: [{'id': '7f3k9x2m4q', 'title': 'Second title', 'description': [], 'due': None, 'durationMinutes': None, 'quadrant': None, 'state': 'open', 'added': None, 'completedAt': None, 'board': 'Garden', 'notes': [], 'links': [], 'subtasks': [], 'hash': '<hex>`
   - failed step: And the task on "Garden" has a new id (1)
   - in 1 features, for example: US-38 AC7 (main)
6. **1 scenarios**: `ASSERT FAILED: [{'id': '7f3k9x2m4q', 'title': 'Twin task', 'description': [], 'due': None, 'durationMinutes': None, 'quadrant': None, 'state': 'open', 'added': None, 'completedAt': None, 'board': 'Errands', 'notes': [], 'links': [], 'subtasks': [], 'hash': '<hex>`
   - failed step: Then the task is listed once, on "Garden" (1)
   - in 1 features, for example: US-38 AC8 (corner)
7. **1 scenarios**: `ASSERT FAILED: stdout is not one JSON object: '' [focus edit xxxxxxxxxx --clear-due --clear-notes --clear-links --clear-subtasks --json -> exit <n>; stdout ''; stderr '{"schema":<n>,"error":{"class":"writeFailed","message":"The change could not be saved (exit1); nothing was written.","taskId":null,"erro`
   - failed step: Then the JSON task has `due` null and empty `notes`, `links` and `subtasks` (1)
   - in 1 features, for example: US-40 AC2 (main)
8. **1 scenarios**: `ASSERT FAILED: - [x] Task X <!-- id:xxxxxxxxxx -->`
   - failed step: And the line of X in the board then holds the token `(done 2026-12-21T08:00+01:00)` (1)
   - in 1 features, for example: US-42 AC19 (corner)
9. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus edit xxxxxxxxxx --title My title --expect <hex> -> exit <n>; stdout ''; stderr 'focus: xxxxxxxxxx was changed by cli:cli since you read it; nothing was written. Its hash is now <hex>`
   - failed step: Then the command exits 0 (1)
   - in 1 features, for example: US-43 AC5 (main)
10. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus edit xxxxxxxxxx --add-note Call first --expect <hex> -> exit <n>; stdout ''; stderr 'focus: xxxxxxxxxx was changed by cli:cli since you read it; nothing was written. Its hash is now <hex>`
   - failed step: Then the command exits 0 (1)
   - in 1 features, for example: US-43 AC6 (corner)
11. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus add Buy milk --board Errands -> exit <n>; stdout 'Added 78gw3x0nca to Errands: Buy milk\n'; stderr 'focus: Errands uses a newer board format. It is read only here; update focus to change it.\n']`
   - failed step: Then the command exits 5 with the error class `newerVersion` (1)
   - in 1 features, for example: US-44 AC8 (corner)
12. **1 scenarios**: `ASSERT FAILED: - [ ] New title (added <n>-<n>-<n> via phone) #urgent <!-- id:7f3k9x2m4q -->`
   - failed step: Then the line of X follows the version 1 grammar of I3 (1)
   - in 1 features, for example: US-45 AC13 (corner)
13. **1 scenarios**: `ASSERT FAILED: {'entryId': 'e1', 'kind': 'task', 'taskId': 'xxxxxxxxxx', 'board': 'Errands', 'title': 'X', 'date': '<n>-<n>-<n>', 'start': '<n>:<n>', 'end': '<n>:<n>', 'arm': 'unarmed', 'state': 'done', 'overlaps': False}`
   - failed step: Then `focus day --json` still lists the entry of X, marked done, with the title X had at completion (1)
   - in 1 features, for example: US-50 AC7 (main)
14. **1 scenarios**: `ASSERT FAILED: [focus day --date <n>-<n>-<n> -> exit <n>; stdout 'Monday <n>-<n>-<n>\n12:<n>-<n>:<n>  quick  Lunch\n'; stderr '']`
   - failed step: Then "Lunch" is not listed (1)
   - in 1 features, for example: US-50 AC11 (corner)
15. **1 scenarios**: `ASSERT FAILED: [focus day -> exit <n>; stdout 'Monday <n>-<n>-<n>\n12:<n>-<n>:<n>  task   xxxxxxxxxx  [ ]  Task X  Errands\n'; stderr 'focus: Calendar events are not shown: calendar access is not granted to focus\n']`
   - failed step: And one line says "open Quadrant to allow the calendar" (1)
   - in 1 features, for example: US-54 AC2 (main)

1 smaller groups (1 scenarios) are in the list below.
