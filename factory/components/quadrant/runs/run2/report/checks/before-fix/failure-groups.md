## Failure groups (35 failed scenarios, 16 distinct causes)

Grouped by the normalised message of the first failed step (pipeline/failure_groups.py). Scenarios in one group most likely share one cause: look for that cause first, in the build or the stack, before fixing scenarios one by one.

1. **19 scenarios**: `shown:`
   - failed step: Given board A shows a task with the key `#someday` in the unsorted strip (1); When Barry opens the matrix of board A (1); Then the failed-save error with a retry shows (1)
   - in 9 features, for example: US-04 AC2 (main); US-04 AC5 (main)
2. **2 scenarios**: `ASSERT FAILED: []`
   - failed step: Then boards A and B are offered and board C is not (1); Then the quick item shows no tomato icon and cannot be armed (1)
   - in 2 features, for example: US-04 AC3 (main); US-14 AC3 (main)
3. **1 scenarios**: `ASSERT FAILED: (('done', '<n>:<n>', '<n>:<n>', 'unarmed'), ('done', '<n>:<n>', '<n>:<n>', 'unarmed'))`
   - failed step: Then the entry of X is still the done entry, unchanged (1)
   - in 1 features, for example: a restored task that was done on today's plan starts again after unplan and plan
4. **1 scenarios**: `ASSERT FAILED: expected exit <n> [focus done xxxxxxxxxx -> exit <n>; stdout ''; stderr 'focus: xxxxxxxxxx was changed by another program since you read it; nothing was written. Its hash is now <hex>.\n']`
   - failed step: Then the command exits 0 (1)
   - in 1 features, for example: a task open on its board and done in the done file is repaired by a repeated done
5. **1 scenarios**: `ASSERT FAILED: [{'id': 'xxxxxxxxxx', 'title': 'Task X', 'description': [], 'due': None, 'durationMinutes': None, 'quadrant': None, 'state': 'open', 'added': None, 'completedAt': None, 'board': 'Errands', 'notes': [], 'links': [], 'subtasks': [], 'hash': '<hex>`
   - failed step: Then `focus list` does not show X as open and `focus completed` shows the done copy of X once (1)
   - in 1 features, for example: reads of a task open and done at once show the done copy
6. **1 scenarios**: `ASSERT FAILED: expected one copy of X, found <n>`
   - failed step: And X is stored once in the board files and the done file (1)
   - in 1 features, for example: a task open and done at once is repaired by the next write to its board
7. **1 scenarios**: `ASSERT FAILED: no stintRequestFailed event names X: [{'t': '<time>+<n>:<n>', 'event': 'stintRequestFailed', 'source': 'cli:cli', 'taskId': None, 'boardId': None, 'hash': None, 'error': 'retime:refused'}]`
   - failed step: Then a notice of kind `stintRequestFailed` names X (1)
   - in 1 features, for example: US-31 AC5 (main)
8. **1 scenarios**: `ASSERT FAILED: no stintRequestFailed event names X: [{'t': '<time>+<n>:<n>', 'event': 'stintRequestFailed', 'source': 'cli:cli', 'taskId': None, 'boardId': None, 'hash': None, 'error': 'start:refused'}]`
   - failed step: And the entry of X shows `arm` missed with a notice that names X (1)
   - in 1 features, for example: US-31 AC10 (corner)
9. **1 scenarios**: `ASSERT FAILED: only 157 of 501 tasks can be read`
   - failed step: And all 501 tasks can be read in the matrix (1)
   - in 1 features, for example: US-04 AC12 (corner)
10. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Board: A, choose another board | Up to next month | Urgent | Important | Follow-up | Low | Unsorted | Urgent, <n> | Important, <n> | Drop tasks here | Follow-up, <n> | Low, <n> | Unsorted, <n> | Mark Plain task as done, Open | Plain task, A, `
   - failed step: When Barry chooses send-to-my-day on a task without a duration (1)
   - in 1 features, for example: US-13 AC7 (corner)
11. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Previous day, Sun, <n> Dec <n> | Mon, <n> Dec <n> | Today | Next day, Tue, <n> Dec <n> | Focus, <n> min left, Timed one | Stop the timer | Add quick item | Timed one, A, <n>:<n> to <n>:<n>, Running | Timed one, <n>:<n> to <n>:<n>, Running | `
   - failed step: When Barry chooses the take-off-the-day menu item of the task (1)
   - in 1 features, for example: US-13 AC12 (corner)
12. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Previous day, Sun, <n> Dec <n> | Mon, <n> Dec <n> | Today | Next day, Tue, <n> Dec <n> | Add quick item | Team mtg, quick item, <n>:<n> to <n>:<n> | Team mtg, <n>:<n> to <n>:<n>`
   - failed step: When Barry changes its title to "Team meeting" (1)
   - in 1 features, for example: US-14 AC11 (main)
13. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Previous day, Sun, <n> Dec <n> | Mon, <n> Dec <n> | Today | Next day, Tue, <n> Dec <n> | Add quick item | Quickie, quick item, <n>:<n> to <n>:<n> | Quickie, <n>:<n> to <n>:<n>`
   - failed step: When Barry changes its title to one of 201 characters (1)
   - in 1 features, for example: US-14 AC12 (corner)
14. **1 scenarios**: `shown: Quadrant Settings | General | Boards | Quadrants | Home | Day and focus | Capture | Appearance | The setting was not saved: the file could not be written. | Try again | Open Quadrant at login | Show tasks due up to | next month | Done tasks can be restored for | Done tasks can be restored for`
   - failed step: Then the change is not shown as saved (1)
   - in 1 features, for example: US-19 AC18 (corner)
15. **1 scenarios**: `shown: New task | New task title | Board | B | Date: No date | Duration | None | Saves to B, Unsorted | Return saves, Escape closes.`
   - failed step: And it shows the default-board-not-available line (1)
   - in 1 features, for example: US-26 AC5 (main)

1 smaller groups (1 scenarios) are in the list below.
