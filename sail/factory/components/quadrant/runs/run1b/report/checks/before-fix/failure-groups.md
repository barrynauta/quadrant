## Failure groups (5 failed scenarios, 5 distinct causes)

Grouped by the normalised message of the first failed step (pipeline/failure_groups.py). Scenarios in one group most likely share one cause: look for that cause first, in the build or the stack, before fixing scenarios one by one.

1. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus completed --json -> exit <n>; stdout '{\n  "schema": <n>,\n  "tasks": [],\n  "hiddenCount": <n>\n}\n'; stderr '']`
   - failed step: Then the command exits 5 with the error class `unreadable` (1)
   - in 1 features, for example: a done file that is not valid UTF-8 is never listed as empty
2. **1 scenarios**: `ASSERT FAILED: expected the one failed stop, got <n>: [['start', '--until', '<time>+<n>:<n>', '--break-until', '<time>+<n>:<n>', '--from', 'quadrant', '--ref', 'xxxxxxxxxx', '--', 'Task X'], ['stop'], ['stop']]`
   - failed step: Then the Stint stand-in received exactly one stop request in all (1)
   - in 1 features, for example: a retried stop never stops a timer that is not Quadrant's own
3. **1 scenarios**: `ASSERT FAILED: {'state': 'running', 'phase': 'focus', 'ends': '<time>+<n>:<n>', 'remaining': <n>, 'ref': 'xxxxxxxxxx', 'from': 'quadrant', 'taskId': 'xxxxxxxxxx', 'title': 'Task X', 'lastError': None}`
   - failed step: And the timer of X no longer shows and the entry of X is marked done with no `arm` state (1)
   - in 1 features, for example: done on a task that is already done still stops its timer and marks its entry
4. **1 scenarios**: `ASSERT FAILED: {'entryId': 'e1', 'kind': 'task', 'taskId': 'xxxxxxxxxx', 'board': 'Errands', 'title': 'Task X', 'date': '<n>-<n>-<n>', 'start': '<n>:<n>', 'end': '<n>:<n>', 'arm': 'requested', 'state': 'open', 'overlaps': False}`
   - failed step: Then the entry of X shows `arm` running (1)
   - in 1 features, for example: an entry left in requested is resolved when Stint runs the timer of that task
5. **1 scenarios**: `ASSERT FAILED: [{'id': '7f3k9x2m4q', 'title': 'Second title', 'description': [], 'due': None, 'durationMinutes': None, 'quadrant': None, 'state': 'open', 'added': None, 'completedAt': None, 'board': 'Garden', 'notes': [], 'links': [], 'subtasks': [], 'hash': '<hex>`
   - failed step: And the task on "Garden" has a new id (1)
   - in 1 features, for example: US-38 AC7 (main)
