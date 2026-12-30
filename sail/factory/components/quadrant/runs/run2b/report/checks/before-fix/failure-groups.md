## Failure groups (35 failed scenarios, 23 distinct causes)

Grouped by the normalised message of the first failed step (pipeline/failure_groups.py). Scenarios in one group most likely share one cause: look for that cause first, in the build or the stack, before fixing scenarios one by one.

1. **5 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Back to Matrix | Title | Trip budget | Due date | Due date <n> Dec, change | No date | State | Board | Errands | Urgent | Duration | None | Send to my day | Send to Claude Code | Subtasks | Get the train prices | Remove subtask: Get `
   - failed step: Then the launch configuration is written without any task text (1); Then the pasted text starts with the instruction lines, then the data block between two lines with the handoff token (1); Then the button shows the busy state right after the press (1)
   - in 1 features, for example: US-10 AC1 (main); US-10 AC2 (main)
2. **4 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Start a Pomodoro: <n> min focus, <n> min break | Mark Slot task as done, Open | Slot task, A, No date, On my day today at <n>:<n> | No date, change due date | On my day today at <n>:<n>`
   - failed step: Then the Stint stand-in receives one start request at once with focus until 10:55 and a break until 11:00 (1); Then the Stint stand-in receives one request that runs only the break, until 11:00 (1); And the entry shows `arm` missed (1)
   - in 2 features, for example: US-17 AC6 (main); US-17 AC17 (corner)
3. **3 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Weather in Brussels: <n>°C, cloudy. Today <n>°C to <n>°C | Start a Pomodoro: <n> min focus, <n> min break | Nothing on your home list right now.`
   - failed step: When the app asks for the weather (1); Then the weather tile shows the last weather with its time 09:30 (1); When the app refreshes the weather at 10:00 (1)
   - in 1 features, for example: US-02 AC2 (main); US-02 AC3 (main)
4. **2 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Start a Pomodoro: <n> min focus, <n> min break | Mark Due today as done, Open | Due today, A, <n> Dec | Due date <n> Dec, change`
   - failed step: Then the task shows the overdue marker (2)
   - in 1 features, for example: US-01 AC9 (corner); US-01 AC10 (corner)
5. **2 scenarios**: `ASSERT FAILED: the first fetch is not in the network record`
   - failed step: Given the last weather was fetched at 10:00 (1); Given the last weather was fetched at 09:00 and the Mac sleeps until 11:00 (1)
   - in 1 features, for example: US-02 AC13 (corner); US-02 AC14 (corner)
6. **2 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Previous day, Sun, <n> Dec <n> | Mon, <n> Dec <n> | Today | Next day, Tue, <n> Dec <n> | Add quick item | Plumber visit, cal-home, <n>:<n> to <n>:<n>, calendar event | Plumber visit, <n>:<n> to <n>:<n>`
   - failed step: Then the day view shows the event of Home with the name Home (1); Given the day view shows the events of Home (1)
   - in 1 features, for example: US-12 AC1 (main); US-12 AC7 (corner)
7. **1 scenarios**: `ASSERT FAILED: focus matrix Errands --no-color waited on the terminal`
   - failed step: When I run `focus matrix Errands --no-color` (1)
   - in 1 features, for example: US-52 AC8 (corner)
8. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Start a Pomodoro: <n> min focus, <n> min break | Nothing on your home list right now.`
   - failed step: Given the photo source is Wikimedia and the photo of 20 Dec is kept (1)
   - in 1 features, for example: US-02 AC10 (main)
9. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Start a Pomodoro: <n> min focus, <n> min break | Nothing on your home list right now. | Stint is not installed, so focus timers cannot start. | Dismiss notice: Stint is not installed, so focus timers cannot start. | Stint could not sta`
   - failed step: And one quiet system notification is sent (1)
   - in 1 features, for example: US-03 AC5 (main)
10. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Back to Matrix | Title | Trip budget | Due date | Due date <n> Dec, change | No date | State | Board | Errands | Urgent | Duration | None | Send to my day | Send to Claude Code | The task text is longer than <n> characters, so it w`
   - failed step: And the cleaned text is on the pasteboard of this Mac only (1)
   - in 1 features, for example: US-10 AC5 (main)
11. **1 scenarios**: `--- not the end`
   - failed step: Then the pasted text holds none of these characters and only LF line breaks (1)
   - in 1 features, for example: US-10 AC11 (corner)
12. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Back to Matrix | Title | Trip budget | Due date | Due date <n> Dec, change | No date | State | Board | Errands | Urgent | Duration | None | Send to my day | Send to Claude Code | Subtasks | Add subtask | Links | Add link | Notes | nn`
   - failed step: Given a task whose cleaned text is exactly 8,000 characters (1)
   - in 1 features, for example: US-10 AC15 (corner)
13. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Board: A, choose another board | Up to next month | Urgent | Important | Follow-up | Low | Unsorted | Urgent, <n> | Important, <n> | Drop tasks here | Follow-up, <n> | Low, <n> | Unsorted, <n> | Mark Seed task as done, Open | Seed task, A, No`
   - failed step: Then the matrix shows the change (1)
   - in 1 features, for example: US-11 AC2 (main)
14. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Board: A, choose another board | Up to next month | Urgent | Important | Follow-up | Low | Unsorted | Urgent, <n> | Important, <n> | Drop tasks here | Follow-up, <n> | Low, <n> | Unsorted, <n> | Mark Watched by other as done, Open | Watched b`
   - failed step: And the outside-change notice names task T and the writer `cli:nightly` (1)
   - in 1 features, for example: US-11 AC5 (main)
15. **1 scenarios**: `shown: Quadrant | Refresh | More actions | Home | Matrix | My day | Previous day, Sun, <n> Dec <n> | Mon, <n> Dec <n> | Today | Next day, Tue, <n> Dec <n> | Add quick item | Plumber visit, cal-home, <n>:<n> to <n>:<n>, calendar event | Plumber visit, <n>:<n> to <n>:<n> | Swim lesson, cal-sport, <n>:<n> to <n>:`
   - failed step: Then the day view shows the events of both, each with the name of its calendar (1)
   - in 1 features, for example: US-12 AC2 (main)

8 smaller groups (8 scenarios) are in the list below.
