## Failure groups (5 failed scenarios, 4 distinct causes)

Grouped by the normalised message of the first failed step (pipeline/failure_groups.py). Scenarios in one group most likely share one cause: look for that cause first, in the build or the stack, before fixing scenarios one by one.

1. **2 scenarios**: `ASSERT FAILED: the entry never showed requested`
   - failed step: Given task A is armed from 10:00 to 10:30 and the Stint stand-in delays its answer to the start request by 2 seconds, so the entry of A shows `arm` requested (2)
   - in 1 features, for example: US-32 AC11 (corner); US-32 AC12 (corner)
2. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus move xxxxxxxxxx --board Garden -> exit <n>; stdout 'Moved xxxxxxxxxx to Garden.\n'; stderr '']`
   - failed step: Then the command exits 3 (1)
   - in 1 features, for example: move after an outside edit between its two writes is a conflict and loses nothing
3. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus done xxxxxxxxxx -> exit <n>; stdout 'Done: xxxxxxxxxx Task X edited outside\n'; stderr '']`
   - failed step: Then the command exits 3 (1)
   - in 1 features, for example: done after an outside edit between its two writes is a conflict and loses nothing
4. **1 scenarios**: `ASSERT FAILED: [{'id': '7f3k9x2m4q', 'title': 'Second title', 'description': [], 'due': None, 'durationMinutes': None, 'quadrant': None, 'state': 'open', 'added': None, 'completedAt': None, 'board': 'Garden', 'notes': [], 'links': [], 'subtasks': [], 'hash': '<hex>`
   - failed step: And the task on "Garden" has a new id (1)
   - in 1 features, for example: US-38 AC7 (main)
