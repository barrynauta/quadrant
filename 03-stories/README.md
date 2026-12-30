# Quadrant: user stories (step 3)

Status: approved by Barry on 21 Dec 2026 (validation/approvals.json), after validation rounds 03-r1 and 03-r2 (the answers S1 to S9, C1 to C15, C50 to C57 and V1 to V10 carried). Changed after approval on 21 Dec 2026 by D47, by the validation round full-r1 (the answers 1-V37 to 1-V39, 2-V6 to 2-V16, 3-V11, 3-V12, 4-V6 and 4-V7 and its 36 plain corrections; new criteria US-03 AC4 and AC8 reworded, US-09 AC24 and AC25, US-10 AC15, US-17 AC23, US-20 AC13 and AC14, US-25 AC11 and AC12, US-30 AC9 and AC10, US-31 AC13, US-32 AC10 to AC13, US-35 AC11 and AC12, US-37 AC17, US-42 AC17 to AC19, US-44 AC12, US-47 AC9), by the step 4 answers U11 and U55 and the plain corrections K23 and K31 of validation/04-r1 (US-21 AC1, US-27 AC2, US-31 AC12, US-41 AC2; date-times with seconds in US-35 AC4, US-42 AC1, AC6, AC7, AC10, AC16 and US-52 AC12), and on 30 Dec 2026 by D51 to D60 (new stories US-55 to US-59; new criteria at the end of US-01, US-02, US-04, US-09, US-10, US-14, US-15, US-19, US-26, US-35 and US-37; criteria reworded in US-01, US-04, US-14, US-17, US-19, US-26, US-37, US-38 and US-48), as listed in JOURNAL.md; health.py shows the change since approval. `gherkin.py` writes a `.feature` file per story from the criteria (D38). Approver: Barry (product owner). Barry chose that AI drafts the stories and the main criteria and he reviews them as if he had written them; every choice the drafts make that the earlier steps do not settle is a question in [QUESTIONS.md](QUESTIONS.md).

Inputs: [STANDARDS.md](../STANDARDS.md) (STD-01 to STD-15), [ADR-001](../adr/ADR-001-run-the-app-outside-the-sandbox.md), [01-requirements](../01-requirements/REQUIREMENTS.md) (FOC-R01 to FOC-R102, FLOW.01 to FLOW.12), [02-architecture](../02-architecture/ARCHITECTURE.md) (AD-01 to AD-49, I1 to I14), [DECISIONS.md](../DECISIONS.md) (D1 to D60), the Personal App SAT rules and the dictated stories US-01 to US-28 in `inputs/dictation/`.

Front ends: `[Core]` is behaviour of the shared core, seen through every front end and tested through the CLI; `[macOS]` is what only the Mac app (or its widget) shows or does; `[CLI]` is what only the `focus` command does. The epic is [EPIC.md](EPIC.md).

Story numbers: Barry's numbers US-01 to US-28 are kept, so decisions that name them point to the right story; the criterion numbers are those of step 3; new stories start at US-29. US-24 (the iOS widget) has no file: it is built outside the SAIL factory (D30, S3).

Words: "at once" in a criterion means before the fake clock advances; "unchanged" for a message of Stint means after the cleaning of ARCHITECTURE 5.6.

## Story index

| Key | Kind | Title | Component | Priority | Main | Corner | Traces to |
|---|---|---|---|---|---|---|---|
| [US-01](US-01.md) | Story | See what matters across my boards | macOS | P1 | 9 | 6 | FOC-R08, FOC-R09, FOC-R10, FOC-R19, FOC-R98, FLOW.03, AD-21, FOC-R20 |
| [US-02](US-02.md) | Story | Weather and photo of the day on the home view | macOS | P3 | 13 | 9 | FOC-R11, FOC-R12, FOC-R78, FOC-R81, FOC-R90, FLOW.03, I9, I10, I12, AD-32, AD-33, AD-44 |
| [US-03](US-03.md) | Story | Start a classic Pomodoro with one click | macOS | P2 | 5 | 3 | FOC-R13, FOC-R49, FOC-R97, FLOW.05, I6, AD-29 |
| [US-04](US-04.md) | Story | Prioritise each board in a matrix | macOS | P1 | 10 | 9 | FOC-R14, FOC-R06, FOC-R07, FOC-R03, FOC-R69, FOC-R98, FLOW.03, AD-40, AD-43 |
| [US-05](US-05.md) | Story | Order tasks by date and mark overdue ones | Core | P1 | 4 | 5 | FOC-R09, FOC-R15, FOC-R71, FOC-R82, FLOW.03, I2, AD-21, STD-07 |
| [US-06](US-06.md) | Story | Change a date in place | macOS | P2 | 6 | 4 | FOC-R16, FOC-R86, FLOW.03 |
| [US-07](US-07.md) | Story | Drag a task to another quadrant | macOS | P2 | 5 | 4 | FOC-R17, FOC-R82, FLOW.03 |
| [US-08](US-08.md) | Story | Tick off a task and undo a mistake | macOS | P1 | 7 | 5 | FOC-R23, FOC-R24, FOC-R25, FOC-R22, FLOW.06 |
| [US-09](US-09.md) | Story | See and edit everything about a task | macOS | P1 | 18 | 11 | FOC-R26, FOC-R01, FOC-R03, FOC-R04, FOC-R94, FOC-R95, FLOW.03, AD-19, FOC-R42 |
| [US-10](US-10.md) | Story | Hand a task to Claude Code | macOS | P2 | 11 | 8 | FOC-R27, FOC-R28, FOC-R79, FOC-R81, FLOW.07, I7, AD-30, ADR-001 |
| [US-11](US-11.md) | Story | See outside changes at once | macOS | P1 | 6 | 5 | FOC-R29, FOC-R70, FLOW.08, FLOW.07, AD-10 |
| [US-12](US-12.md) | Story | See my calendar in the day view | macOS | P2 | 6 | 2 | FOC-R37, FOC-R38, FOC-R39, FOC-R90, FLOW.04, I11, AD-34 |
| [US-13](US-13.md) | Story | Put a task on my day | macOS | P2 | 7 | 7 | FOC-R40, FOC-R96, FLOW.04 |
| [US-14](US-14.md) | Story | Add quick items to my day | macOS | P2 | 9 | 8 | FOC-R41, FLOW.04, AD-19 |
| [US-15](US-15.md) | Story | Move and resize items on my day | macOS | P2 | 9 | 7 | FOC-R42, FOC-R43, FOC-R82, FLOW.04, AD-22 |
| [US-16](US-16.md) | Story | Give a task an optional duration | Core | P2 | 5 | 4 | FOC-R01, FOC-R40, FOC-R83, I2, I3 |
| [US-17](US-17.md) | Story | Arm a task so focus starts at its time | macOS | P2 | 14 | 9 | FOC-R44, FOC-R45, FOC-R51, FOC-R71, FLOW.05, I6, AD-21, AD-28 |
| [US-18](US-18.md) | Story | See the running timer in Quadrant | macOS | P2 | 7 | 4 | FOC-R50, FOC-R49, FOC-R91, FOC-R97, FOC-R82, FLOW.05, I6, AD-24, AD-26 |
| [US-19](US-19.md) | Story | Set up the app in one settings screen | macOS | P2 | 14 | 12 | FOC-R63, FOC-R07, FOC-R18, FOC-R54, FLOW.11, AD-31, AD-40, STD-03, FOC-R27, FOC-R101 |
| [US-20](US-20.md) | Story | An attractive, themeable and accessible app | macOS | P2 | 11 | 3 | FOC-R64, FOC-R82, FOC-R84, STD-01, STD-02, STD-08 |
| [US-21](US-21.md) | Story | Quadrant lives in the menu bar | macOS | P1 | 8 | 2 | FOC-R52, FOC-R54, FOC-R68, FOC-R72, FOC-R74, FOC-R79, FLOW.12, AD-37, AD-45, STD-15 |
| [US-22](US-22.md) | Story | Detach the app into a window | macOS | P2 | 4 | 2 | FOC-R53, FOC-R95, FLOW.12, AD-37 |
| [US-23](US-23.md) | Story | Glance at a desktop widget | macOS | P3 | 6 | 7 | FOC-R55, FLOW.10, I8, AD-35, AD-36 |
| [US-25](US-25.md) | Story | Use one storage backend, chosen in settings | Core | P1 | 8 | 4 | FOC-R31, FOC-R35, FOC-R36, FOC-R58, FOC-R80, FLOW.11, I1, I2, AD-03, AD-39 |
| [US-26](US-26.md) | Story | Capture a task from anywhere | macOS | P2 | 8 | 10 | FOC-R56, FOC-R67, FOC-R94, FOC-R98, FLOW.02, AD-31 |
| [US-27](US-27.md) | Story | Read my boards and tasks in the terminal | CLI | P1 | 8 | 3 | FOC-R57, FOC-R58, FOC-R60, FOC-R73, FOC-R98, FLOW.09, I2, AD-38 |
| [US-28](US-28.md) | Story | Hide tasks due beyond a time horizon | Core | P2 | 7 | 3 | FOC-R18, FOC-R19, FOC-R21, FOC-R22, FOC-R62, FLOW.03, AD-21, STD-07 |
| [US-29](US-29.md) | Story | Split a slot into focus and break | Core | P2 | 4 | 5 | FOC-R46, FOC-R59, FLOW.05, I6, AD-23, AD-25 |
| [US-30](US-30.md) | Story | Run one timer at a time | Core | P2 | 5 | 5 | FOC-R47, FOC-R49, FOC-R45, FLOW.05, I6, AD-26, AD-27 |
| [US-31](US-31.md) | Story | Keep the timer with a task when I replan it | Core | P2 | 5 | 8 | FOC-R48, FLOW.05, I6, AD-22, AD-25 |
| [US-32](US-32.md) | Story | End a timer when its task is completed or leaves my day | Core | P2 | 6 | 7 | FOC-R85, FOC-R96, FOC-R31, FOC-R98, FLOW.05, I2, AD-26 |
| [US-33](US-33.md) | Story | Stop a timer or disarm a task in the app | macOS | P2 | 5 | 3 | FOC-R91, FOC-R49, FLOW.05 |
| [US-34](US-34.md) | Story | Choose which boards Quadrant shows | Core | P2 | 5 | 5 | FOC-R98, FOC-R58, FLOW.11, I2, AD-17 |
| [US-35](US-35.md) | Story | Use my knowledge base boards as the backend | Core | P1 | 9 | 8 | FOC-R32, FOC-R34, FOC-R76, FOC-R79, FLOW.08, I3, I5, AD-04, AD-07, AD-09, FOC-R02, FOC-R23, AD-46 |
| [US-36](US-36.md) | Story | Use a plain folder of files as the backend | Core | P2 | 5 | 6 | FOC-R33, FOC-R75, FOC-R76, FOC-R88, FOC-R89, FLOW.08, I1, I3, AD-08, AD-12, AD-14, AD-15 |
| [US-37](US-37.md) | Story | Get started on first run | macOS | P1 | 11 | 8 | FOC-R35, FOC-R37, FOC-R90, FOC-R31, FOC-R32, FOC-R33, FLOW.01, ADR-001 |
| [US-38](US-38.md) | Story | Give every task a stable id | Core | P1 | 6 | 7 | FOC-R02, FLOW.07, I2, I3, AD-05, AD-06 |
| [US-39](US-39.md) | Story | Add a task with its details | Core | P1 | 5 | 9 | FOC-R01, FOC-R04, FOC-R86, FOC-R94, FLOW.02, I2, I3, AD-05, AD-19 |
| [US-40](US-40.md) | Story | Change a task | Core | P1 | 10 | 6 | FOC-R03, FOC-R26, FOC-R58, FOC-R83, FOC-R94, FLOW.03, FLOW.09, I2, AD-07 |
| [US-41](US-41.md) | Story | Boards and quadrants come from configuration | Core | P1 | 5 | 7 | FOC-R05, FOC-R06, FOC-R07, FLOW.11, AD-40, STD-03 |
| [US-42](US-42.md) | Story | Complete a task and restore it within a day | Core | P1 | 8 | 11 | FOC-R23, FOC-R24, FOC-R25, FOC-R28, FOC-R02, FOC-R83, FLOW.06, FLOW.07, I2, AD-12, AD-13 |
| [US-43](US-43.md) | Story | Merge changes from other programs without losing any | Core | P1 | 5 | 7 | FOC-R30, FOC-R75, FLOW.08, FLOW.03, FLOW.06, I1, I2, AD-08, AD-11 |
| [US-44](US-44.md) | Story | Never show a failed save as saved | Core | P1 | 7 | 5 | FOC-R86, FOC-R34, FOC-R16, FLOW.02, I2, I5, AD-07, AD-39 |
| [US-45](US-45.md) | Story | Keep what the app does not understand | Core | P1 | 6 | 8 | FOC-R87, FOC-R77, FLOW.08, I3, AD-04, AD-20 |
| [US-46](US-46.md) | Story | Share my day plan and settings safely between app and terminal | Core | P1 | 5 | 6 | FOC-R57, FOC-R93, FLOW.09, I4, AD-16 |
| [US-47](US-47.md) | Story | Keep a log without my task contents | Core | P2 | 4 | 5 | FOC-R92, FOC-R66, FOC-R65, FOC-R83, I13, AD-18, STD-09 |
| [US-48](US-48.md) | Story | See how many tasks the horizon hides, and show them | macOS | P2 | 5 | 3 | FOC-R20, FOC-R10, FOC-R18, FLOW.03 |
| [US-49](US-49.md) | Story | Problems that need me stay until I deal with them | macOS | P2 | 9 | 6 | FOC-R95, FOC-R30, FOC-R88, FOC-R82, FLOW.08 |
| [US-50](US-50.md) | Story | Plan a task on my day and take it off again | Core | P2 | 7 | 10 | FOC-R40, FOC-R41, FOC-R43, FOC-R59, FOC-R96, FLOW.04, I2, I4, AD-22 |
| [US-51](US-51.md) | Story | Keep working when the timer app is missing or fails | Core | P2 | 6 | 3 | FOC-R97, FOC-R45, FOC-R79, FOC-R80, FLOW.05, I6, AD-24, AD-25, AD-27, AD-41 |
| [US-52](US-52.md) | Story | Rely on the terminal commands from scripts and agents | CLI | P1 | 11 | 3 | FOC-R83, FOC-R60, FOC-R73, FLOW.09, FLOW.07, FLOW.02, I2, AD-38 |
| [US-53](US-53.md) | Story | Use the time horizon in the terminal | CLI | P2 | 5 | 6 | FOC-R62, FOC-R18, FOC-R19, FOC-R22, FLOW.09, I2 |
| [US-54](US-54.md) | Story | See my day and control the timer in the terminal | CLI | P2 | 9 | 5 | FOC-R59, FOC-R61, FOC-R91, FOC-R49, FLOW.09, FLOW.05, FLOW.04, I2, I6, AD-28, AD-34 |
| [US-55](US-55.md) | Story | Start focus now on a task | macOS | P2 | 3 | 3 | FOC-R99, FOC-R97, FLOW.05, I6, AD-29 |
| [US-56](US-56.md) | Story | A bell on the items of my day | macOS | P2 | 4 | 5 | FOC-R100, FOC-R51, FOC-R95, FLOW.04, AD-47 |
| [US-57](US-57.md) | Story | See what waits on me outside my boards | macOS | P3 | 7 | 5 | FOC-R101, FOC-R63, FOC-R81, FLOW.03, I14, AD-48 |
| [US-58](US-58.md) | Story | Add and delete a board | macOS | P2 | 4 | 4 | FOC-R102, FOC-R05, FOC-R63, FLOW.11, AD-49, I5 |
| [US-59](US-59.md) | Story | Add and delete a board in the terminal | CLI | P2 | 4 | 5 | FOC-R102, FOC-R58, FLOW.09, I2, I5, AD-49 |

Totals: 58 stories: 23 [Core], 30 [macOS], 5 [CLI]; 21 P1, 34 P2, 3 P3. Criteria of the [Core] and [CLI] stories: 174 main, 166 corner; [macOS]: 241 main, 174 corner. All stories: 415 main, 340 corner. P1 together is the smallest useful build: the KB backend, the core task rules, the CLI, and the menu bar app with the home view, the matrix, the item view, completing and outside changes (S6). A criterion of a P1 story that needs a P2 or P3 story stays in place and names that story on a `Needs:` line (for example `Needs: US-12`); the P1 acceptance skips it until that story is built (V3).

## Requirement coverage

Every requirement and the stories that trace to it. The Criteria column lists every criterion whose Traces line names the requirement.

| Requirement | Stories | Criteria |
|---|---|---|
| FOC-R01 | US-09, US-16, US-39 | US-09 AC1, US-09 AC24, US-09 AC25, US-16 AC1, US-16 AC2, US-16 AC7, US-39 AC1, US-39 AC2 |
| FOC-R02 | US-35, US-38, US-42 | US-08 AC9, US-09 AC16, US-10 AC14, US-23 AC12, US-26 AC2, US-35 AC13, US-38 AC1, US-38 AC2, US-38 AC3, US-38 AC4, US-38 AC5, US-38 AC6, US-38 AC7, US-38 AC8, US-38 AC9, US-38 AC10, US-38 AC11, US-38 AC12, US-38 AC13, US-42 AC9, US-42 AC15 |
| FOC-R03 | US-04, US-09, US-40 | US-01 AC7, US-04 AC5, US-05 AC9, US-09 AC3, US-09 AC4, US-28 AC9, US-40 AC3, US-40 AC6, US-40 AC7, US-40 AC8, US-42 AC7 |
| FOC-R04 | US-09, US-39 | US-09 AC1, US-09 AC8, US-26 AC2, US-39 AC2 |
| FOC-R05 | US-41, US-58 | US-41 AC1 |
| FOC-R06 | US-04, US-41 | US-04 AC1, US-41 AC2, US-41 AC3, US-41 AC11, US-41 AC12 |
| FOC-R07 | US-04, US-19, US-41 | US-04 AC1, US-04 AC2, US-04 AC6, US-04 AC9, US-07 AC5, US-07 AC7, US-19 AC1, US-19 AC5, US-19 AC7, US-19 AC15, US-41 AC3, US-41 AC4, US-41 AC5, US-41 AC6, US-41 AC7, US-41 AC8, US-41 AC9, US-41 AC10, US-41 AC12 |
| FOC-R08 | US-01 | US-01 AC1, US-01 AC4, US-01 AC14, US-48 AC5 |
| FOC-R09 | US-01, US-05 | US-01 AC2, US-01 AC3, US-01 AC7, US-01 AC8, US-01 AC9, US-01 AC10, US-01 AC11, US-05 AC2, US-05 AC3, US-05 AC7, US-06 AC8 |
| FOC-R10 | US-01, US-48 | US-01 AC5, US-01 AC6 |
| FOC-R11 | US-02 | US-01 AC5, US-02 AC1, US-02 AC2, US-02 AC3, US-02 AC4, US-02 AC22 |
| FOC-R12 | US-02 | US-01 AC5, US-02 AC5, US-02 AC6, US-02 AC7, US-02 AC9, US-02 AC10, US-02 AC11, US-02 AC12, US-02 AC17, US-02 AC18, US-02 AC19, US-02 AC20 |
| FOC-R13 | US-03 | US-03 AC1, US-03 AC2, US-03 AC3, US-03 AC4, US-17 AC12, US-30 AC5 |
| FOC-R14 | US-04 | US-04 AC1, US-04 AC3, US-04 AC16, US-04 AC17, US-04 AC18 |
| FOC-R15 | US-05 | US-04 AC4, US-05 AC1, US-05 AC2, US-05 AC4, US-05 AC8, US-05 AC9 |
| FOC-R16 | US-06, US-44 | US-06 AC1, US-06 AC2, US-06 AC3 |
| FOC-R17 | US-07 | US-07 AC1, US-07 AC2, US-07 AC5, US-07 AC6, US-07 AC7, US-07 AC8, US-07 AC9 |
| FOC-R18 | US-19, US-28, US-48, US-53 | US-04 AC7, US-06 AC7, US-28 AC1, US-28 AC2, US-28 AC3, US-28 AC4, US-28 AC9, US-28 AC10, US-48 AC7, US-48 AC8 |
| FOC-R19 | US-01, US-28, US-53 | US-04 AC7, US-28 AC4, US-53 AC11 |
| FOC-R20 | US-01, US-48 | US-01 AC6, US-01 AC14, US-01 AC15, US-06 AC7, US-23 AC7, US-48 AC1, US-48 AC2, US-48 AC3, US-48 AC4, US-48 AC5, US-48 AC8 |
| FOC-R21 | US-28 | US-28 AC5, US-28 AC6, US-48 AC6 |
| FOC-R22 | US-08, US-28, US-53 | US-08 AC2, US-08 AC7, US-12 AC8, US-28 AC7, US-28 AC8, US-53 AC5, US-53 AC6 |
| FOC-R23 | US-08, US-35, US-42 | US-08 AC1, US-09 AC4, US-09 AC7, US-35 AC4, US-35 AC15, US-42 AC1, US-42 AC7, US-42 AC10, US-42 AC14, US-42 AC16, US-42 AC19 |
| FOC-R24 | US-08, US-42 | US-08 AC2, US-35 AC4, US-35 AC15, US-42 AC2, US-42 AC3 |
| FOC-R25 | US-08, US-42 | US-08 AC3, US-08 AC4, US-08 AC6, US-08 AC9, US-42 AC4, US-42 AC5, US-42 AC8, US-42 AC9, US-42 AC11, US-42 AC12, US-42 AC15, US-42 AC16, US-42 AC17, US-42 AC18 |
| FOC-R26 | US-09, US-40 | US-06 AC3, US-09 AC1, US-09 AC2, US-09 AC3, US-09 AC5, US-09 AC6, US-09 AC7, US-09 AC19, US-09 AC22, US-09 AC23, US-09 AC24, US-09 AC25, US-09 AC26, US-09 AC27, US-09 AC28, US-09 AC29, US-40 AC1, US-40 AC5, US-40 AC16 |
| FOC-R27 | US-10, US-19 | US-10 AC1, US-10 AC2, US-10 AC3, US-10 AC4, US-10 AC5, US-10 AC6, US-10 AC7, US-10 AC11, US-10 AC15, US-10 AC16, US-10 AC17, US-10 AC18, US-10 AC19, US-19 AC24 |
| FOC-R28 | US-10, US-42 | US-10 AC2, US-32 AC1, US-42 AC1, US-42 AC6, US-42 AC17, US-52 AC12 |
| FOC-R29 | US-11 | US-10 AC9, US-11 AC1, US-11 AC2, US-11 AC3, US-11 AC11, US-32 AC13, US-43 AC12 |
| FOC-R30 | US-43, US-49 | US-06 AC6, US-07 AC4, US-08 AC8, US-09 AC15, US-09 AC17, US-09 AC18, US-11 AC5, US-11 AC6, US-11 AC8, US-43 AC1, US-43 AC2, US-43 AC3, US-43 AC4, US-43 AC10, US-49 AC15 |
| FOC-R31 | US-25, US-32, US-37 | US-14 AC7, US-19 AC9, US-19 AC10, US-19 AC21, US-25 AC4, US-25 AC5, US-25 AC6, US-25 AC7, US-32 AC5, US-37 AC19 |
| FOC-R32 | US-35, US-37 | US-35 AC2, US-35 AC3, US-35 AC4, US-35 AC13, US-35 AC14, US-35 AC15, US-35 AC16, US-35 AC17, US-37 AC1, US-45 AC13 |
| FOC-R33 | US-36, US-37 | US-36 AC1, US-36 AC2, US-36 AC11, US-37 AC4, US-37 AC15 |
| FOC-R34 | US-35, US-44 | US-08 AC12, US-26 AC13, US-26 AC14, US-26 AC16, US-35 AC1, US-35 AC5, US-35 AC6, US-35 AC7, US-35 AC11, US-44 AC1, US-44 AC6 |
| FOC-R35 | US-25, US-37 | US-25 AC1, US-25 AC2, US-25 AC3, US-25 AC9, US-25 AC10, US-25 AC11, US-25 AC12, US-37 AC1, US-37 AC2, US-37 AC3, US-37 AC4, US-37 AC5, US-37 AC8, US-37 AC9, US-37 AC10, US-37 AC11, US-37 AC13, US-37 AC14, US-37 AC15, US-37 AC16, US-37 AC18, US-37 AC19 |
| FOC-R36 | US-25 | US-25 AC8 |
| FOC-R37 | US-12, US-37 | US-12 AC3, US-37 AC6, US-50 AC8 |
| FOC-R38 | US-12 | US-12 AC1, US-12 AC2, US-13 AC7, US-15 AC14, US-37 AC6 |
| FOC-R39 | US-12 | US-12 AC3, US-12 AC4 |
| FOC-R40 | US-13, US-16, US-50 | US-08 AC10, US-13 AC1, US-13 AC2, US-13 AC3, US-13 AC4, US-13 AC5, US-13 AC6, US-13 AC7, US-13 AC8, US-13 AC13, US-13 AC14, US-15 AC2, US-16 AC4, US-16 AC5, US-16 AC6, US-50 AC1, US-50 AC2, US-50 AC6, US-50 AC7, US-50 AC8, US-50 AC9, US-50 AC10, US-50 AC17 |
| FOC-R41 | US-14, US-50 | US-14 AC1, US-14 AC2, US-14 AC3, US-14 AC4, US-14 AC5, US-14 AC6, US-14 AC10, US-14 AC11, US-14 AC12, US-14 AC13, US-14 AC14, US-14 AC15, US-14 AC16, US-14 AC17, US-50 AC11 |
| FOC-R42 | US-09, US-15 | US-09 AC26, US-09 AC27, US-15 AC1, US-15 AC2, US-15 AC3, US-15 AC4, US-15 AC5, US-15 AC6, US-15 AC10, US-15 AC13, US-15 AC15, US-15 AC16 |
| FOC-R43 | US-15, US-50 | US-13 AC14, US-15 AC7, US-15 AC8, US-15 AC9, US-15 AC14, US-50 AC1, US-50 AC12 |
| FOC-R44 | US-17 | US-14 AC3, US-17 AC1, US-17 AC3, US-20 AC11, US-31 AC12, US-33 AC7 |
| FOC-R45 | US-17, US-30, US-51 | US-17 AC2, US-17 AC6, US-17 AC7, US-17 AC8, US-17 AC14, US-17 AC17, US-17 AC22, US-17 AC23, US-29 AC4, US-29 AC5, US-30 AC1, US-30 AC3, US-31 AC2, US-33 AC7, US-49 AC3, US-54 AC4 |
| FOC-R46 | US-29 | US-17 AC2, US-17 AC4, US-17 AC5, US-17 AC20, US-29 AC1, US-29 AC2, US-29 AC3, US-29 AC6, US-29 AC7, US-29 AC8, US-29 AC9 |
| FOC-R47 | US-30 | US-17 AC9, US-17 AC10, US-17 AC11, US-17 AC12, US-17 AC15, US-17 AC16, US-30 AC1, US-30 AC2, US-30 AC3, US-30 AC4, US-30 AC5, US-30 AC6, US-30 AC7, US-30 AC8, US-30 AC9, US-30 AC10, US-33 AC6 |
| FOC-R48 | US-31 | US-15 AC11, US-31 AC1, US-31 AC2, US-31 AC3, US-31 AC4, US-31 AC5, US-31 AC6, US-31 AC7, US-31 AC8, US-31 AC9, US-31 AC10, US-31 AC11, US-31 AC12, US-31 AC13 |
| FOC-R49 | US-03, US-18, US-30, US-33, US-54 | US-03 AC4, US-17 AC15, US-18 AC4, US-18 AC5, US-18 AC6, US-30 AC4, US-32 AC3, US-32 AC7, US-33 AC3, US-54 AC11 |
| FOC-R50 | US-18 | US-18 AC1, US-18 AC2, US-18 AC3 |
| FOC-R51 | US-17, US-56 | US-17 AC19, US-56 AC2 |
| FOC-R52 | US-21 | US-04 AC17, US-21 AC1 |
| FOC-R53 | US-22 | US-22 AC1, US-22 AC2, US-22 AC3, US-22 AC5, US-22 AC6 |
| FOC-R54 | US-19, US-21 | US-21 AC4, US-21 AC5 |
| FOC-R55 | US-23 | US-23 AC1, US-23 AC2, US-23 AC3, US-23 AC4, US-23 AC5, US-23 AC6, US-23 AC7, US-23 AC8, US-23 AC13 |
| FOC-R56 | US-26 | US-26 AC1, US-26 AC2, US-26 AC3, US-26 AC4, US-26 AC5, US-26 AC6, US-26 AC8, US-26 AC17, US-26 AC18 |
| FOC-R57 | US-27, US-46 | US-18 AC6, US-27 AC9, US-46 AC1 |
| FOC-R58 | US-25, US-27, US-34, US-40, US-59 | US-25 AC2, US-25 AC4, US-25 AC11, US-27 AC1, US-27 AC2, US-27 AC3, US-27 AC4, US-27 AC5, US-27 AC6, US-27 AC11, US-34 AC2, US-34 AC5, US-39 AC1, US-39 AC12, US-39 AC13, US-40 AC1, US-40 AC3, US-40 AC9, US-40 AC10, US-40 AC11, US-42 AC2, US-59 AC1, US-59 AC2 |
| FOC-R59 | US-29, US-50, US-54 | US-29 AC1, US-30 AC7, US-30 AC9, US-50 AC1, US-50 AC2, US-50 AC3, US-50 AC4, US-50 AC13, US-50 AC14, US-50 AC15, US-50 AC16, US-54 AC1, US-54 AC4, US-54 AC5, US-54 AC6, US-54 AC11, US-54 AC13 |
| FOC-R60 | US-27, US-52 | US-52 AC1, US-52 AC10 |
| FOC-R61 | US-54 | US-54 AC1, US-54 AC2, US-54 AC3 |
| FOC-R62 | US-28, US-53 | US-28 AC1, US-28 AC10, US-53 AC1, US-53 AC2, US-53 AC3, US-53 AC4, US-53 AC5, US-53 AC6, US-53 AC7, US-53 AC8, US-53 AC9, US-53 AC10, US-53 AC11 |
| FOC-R63 | US-19, US-57, US-58 | US-01 AC4, US-03 AC3, US-04 AC6, US-10 AC16, US-15 AC10, US-17 AC20, US-19 AC1, US-19 AC2, US-19 AC3, US-19 AC4, US-19 AC5, US-19 AC6, US-19 AC11, US-19 AC12, US-19 AC13, US-19 AC14, US-19 AC19, US-19 AC20, US-19 AC22, US-19 AC23, US-19 AC24, US-19 AC25, US-19 AC26, US-57 AC11 |
| FOC-R64 | US-20 | US-20 AC1, US-20 AC2, US-20 AC3, US-20 AC10, US-20 AC13 |
| FOC-R65 | US-47 | US-47 AC7 |
| FOC-R66 | US-47 | US-47 AC7 |
| FOC-R67 | US-26 | US-26 AC1, US-26 AC2 |
| FOC-R68 | US-21 | US-21 AC2, US-21 AC6, US-21 AC10, US-37 AC16 |
| FOC-R69 | US-04 | US-04 AC8 |
| FOC-R70 | US-11 | US-11 AC1, US-11 AC4, US-11 AC9 |
| FOC-R71 | US-05, US-17 | US-01 AC9, US-05 AC4, US-05 AC5, US-05 AC6, US-18 AC9 |
| FOC-R72 | US-21 | US-21 AC3 |
| FOC-R73 | US-27, US-52 | US-27 AC10, US-52 AC13 |
| FOC-R74 | US-21 | US-21 AC7, US-21 AC8 |
| FOC-R75 | US-36, US-43 | US-36 AC2, US-36 AC9, US-36 AC10, US-38 AC6, US-43 AC9 |
| FOC-R76 | US-35, US-36 | US-35 AC8 |
| FOC-R77 | US-45 | US-04 AC12, US-42 AC14, US-45 AC10, US-45 AC11, US-45 AC12 |
| FOC-R78 | US-02 | US-02 AC3, US-02 AC4, US-02 AC10, US-02 AC11, US-02 AC15, US-02 AC16, US-02 AC19, US-02 AC21, US-21 AC10 |
| FOC-R79 | US-10, US-21, US-35, US-51 | US-18 AC7, US-19 AC19, US-21 AC9, US-25 AC11, US-25 AC12, US-35 AC1, US-35 AC9, US-35 AC10, US-37 AC13, US-51 AC1 |
| FOC-R80 | US-25, US-51 | US-25 AC8, US-51 AC8 |
| FOC-R81 | US-02, US-10, US-57 | US-02 AC2, US-02 AC18, US-02 AC20, US-10 AC8, US-10 AC10 |
| FOC-R82 | US-05, US-07, US-15, US-18, US-20, US-49 | US-01 AC3, US-02 AC22, US-04 AC19, US-05 AC4, US-05 AC8, US-07 AC2, US-07 AC9, US-09 AC20, US-09 AC25, US-11 AC5, US-12 AC5, US-15 AC5, US-15 AC6, US-15 AC9, US-18 AC3, US-20 AC4, US-20 AC5, US-20 AC6, US-20 AC7, US-20 AC8, US-20 AC11, US-20 AC12, US-23 AC13, US-26 AC18, US-49 AC6, US-56 AC9 |
| FOC-R83 | US-16, US-40, US-42, US-47, US-52 | US-16 AC2, US-16 AC3, US-16 AC8, US-27 AC6, US-27 AC7, US-27 AC8, US-39 AC2, US-40 AC2, US-40 AC4, US-40 AC5, US-40 AC10, US-40 AC12, US-40 AC13, US-40 AC15, US-40 AC16, US-42 AC6, US-42 AC13, US-47 AC1, US-47 AC2, US-47 AC3, US-52 AC1, US-52 AC2, US-52 AC3, US-52 AC4, US-52 AC5, US-52 AC6, US-52 AC7, US-52 AC8, US-52 AC9, US-52 AC10, US-52 AC11, US-52 AC12, US-52 AC14, US-53 AC2 |
| FOC-R84 | US-20 | US-20 AC9, US-20 AC13, US-20 AC14 |
| FOC-R85 | US-32 | US-08 AC10, US-13 AC11, US-13 AC12, US-19 AC8, US-25 AC5, US-25 AC6, US-32 AC1, US-32 AC2, US-32 AC3, US-32 AC4, US-32 AC6, US-32 AC7, US-32 AC8, US-32 AC9, US-32 AC10, US-32 AC11, US-32 AC12, US-32 AC13, US-34 AC8 |
| FOC-R86 | US-06, US-39, US-44 | US-04 AC2, US-06 AC4, US-06 AC5, US-06 AC9, US-06 AC10, US-07 AC3, US-08 AC5, US-19 AC21, US-26 AC7, US-26 AC9, US-26 AC14, US-26 AC16, US-35 AC6, US-39 AC3, US-43 AC5, US-43 AC6, US-43 AC7, US-43 AC8, US-43 AC11, US-44 AC1, US-44 AC2, US-44 AC3, US-44 AC4, US-44 AC5, US-44 AC6, US-44 AC7, US-44 AC8, US-44 AC9, US-44 AC10, US-44 AC11, US-44 AC12, US-49 AC1, US-49 AC9 |
| FOC-R87 | US-45 | US-04 AC10, US-04 AC11, US-11 AC10, US-35 AC11, US-35 AC12, US-37 AC17, US-41 AC4, US-45 AC1, US-45 AC2, US-45 AC3, US-45 AC4, US-45 AC5, US-45 AC6, US-45 AC7, US-45 AC8, US-45 AC9, US-45 AC14 |
| FOC-R88 | US-36, US-49 | US-36 AC3, US-36 AC7, US-36 AC8, US-49 AC2, US-49 AC8, US-49 AC11, US-49 AC12, US-49 AC13, US-49 AC14 |
| FOC-R89 | US-36 | US-04 AC13, US-04 AC14, US-04 AC15, US-36 AC4, US-36 AC5, US-36 AC6 |
| FOC-R90 | US-02, US-12, US-37 | US-02 AC8, US-02 AC9, US-02 AC12, US-12 AC5, US-12 AC6, US-37 AC7, US-37 AC12, US-47 AC8 |
| FOC-R91 | US-18, US-33, US-54 | US-18 AC1, US-18 AC4, US-32 AC11, US-33 AC1, US-33 AC2, US-33 AC3, US-33 AC4, US-33 AC5, US-33 AC6, US-54 AC7, US-54 AC8, US-54 AC9, US-54 AC10, US-54 AC12, US-54 AC14 |
| FOC-R92 | US-47 | US-11 AC7, US-26 AC16, US-44 AC10, US-47 AC1, US-47 AC2, US-47 AC4, US-47 AC5, US-47 AC6, US-47 AC8, US-47 AC9, US-52 AC14, US-54 AC11 |
| FOC-R93 | US-46 | US-46 AC1, US-46 AC2, US-46 AC3, US-46 AC4, US-46 AC5, US-46 AC6, US-46 AC7, US-46 AC8, US-46 AC9, US-46 AC10, US-46 AC11 |
| FOC-R94 | US-09, US-26, US-39, US-40 | US-09 AC10, US-09 AC11, US-09 AC12, US-09 AC13, US-09 AC14, US-09 AC24, US-16 AC9, US-20 AC12, US-26 AC10, US-26 AC11, US-26 AC12, US-39 AC4, US-39 AC5, US-39 AC6, US-39 AC7, US-39 AC8, US-39 AC9, US-39 AC10, US-39 AC11, US-39 AC14, US-40 AC13, US-40 AC14 |
| FOC-R95 | US-09, US-22, US-49, US-56 | US-03 AC5, US-09 AC9, US-09 AC15, US-09 AC17, US-09 AC18, US-09 AC19, US-09 AC20, US-09 AC21, US-11 AC8, US-15 AC15, US-17 AC7, US-17 AC13, US-20 AC8, US-22 AC4, US-22 AC5, US-33 AC5, US-37 AC17, US-44 AC11, US-49 AC1, US-49 AC3, US-49 AC4, US-49 AC5, US-49 AC6, US-49 AC7, US-49 AC10, US-49 AC15, US-56 AC8 |
| FOC-R96 | US-13, US-32, US-50 | US-09 AC28, US-13 AC11, US-13 AC12, US-19 AC8, US-32 AC4, US-50 AC4, US-50 AC5, US-50 AC16 |
| FOC-R97 | US-03, US-18, US-51, US-55 | US-03 AC4, US-03 AC5, US-03 AC6, US-03 AC7, US-17 AC13, US-17 AC18, US-18 AC7, US-18 AC8, US-30 AC9, US-31 AC5, US-31 AC10, US-32 AC9, US-32 AC10, US-33 AC8, US-49 AC4, US-49 AC5, US-51 AC1, US-51 AC2, US-51 AC3, US-51 AC4, US-51 AC5, US-51 AC6, US-51 AC7, US-51 AC8, US-51 AC9, US-55 AC4, US-55 AC5 |
| FOC-R98 | US-01, US-04, US-26, US-27, US-32, US-34 | US-01 AC1, US-01 AC12, US-01 AC13, US-04 AC3, US-04 AC16, US-08 AC11, US-09 AC6, US-13 AC10, US-19 AC8, US-19 AC16, US-23 AC8, US-26 AC5, US-26 AC6, US-26 AC8, US-27 AC1, US-27 AC4, US-32 AC5, US-32 AC6, US-34 AC1, US-34 AC2, US-34 AC3, US-34 AC4, US-34 AC5, US-34 AC6, US-34 AC7, US-34 AC8, US-34 AC9, US-34 AC10, US-50 AC13, US-54 AC13 |
| FOC-R99 | US-55 | US-55 AC1, US-55 AC2, US-55 AC3, US-55 AC4, US-55 AC5, US-55 AC6 |
| FOC-R100 | US-56 | US-56 AC1, US-56 AC2, US-56 AC3, US-56 AC4, US-56 AC5, US-56 AC6, US-56 AC7, US-56 AC8, US-56 AC9 |
| FOC-R101 | US-19, US-57 | US-19 AC25, US-19 AC26, US-57 AC1, US-57 AC2, US-57 AC3, US-57 AC4, US-57 AC5, US-57 AC6, US-57 AC7, US-57 AC8, US-57 AC9, US-57 AC10, US-57 AC11, US-57 AC12 |
| FOC-R102 | US-58, US-59 | US-58 AC1, US-58 AC2, US-58 AC3, US-58 AC4, US-58 AC5, US-58 AC6, US-58 AC7, US-58 AC8, US-59 AC1, US-59 AC2, US-59 AC3, US-59 AC4, US-59 AC5, US-59 AC6, US-59 AC7, US-59 AC8, US-59 AC9 |

Not covered: none.

## User flow coverage

Every user flow, the stories that carry it, and the criteria that check its failure exits. Where an exit is checked only by a [macOS] story, the cell names that story and its criteria.

| Flow | Name | Stories | Failure exits and their criteria |
|---|---|---|---|
| FLOW.01 | First run | US-25, US-37 | access refused, cancel: US-37 AC3, AC7, AC12, AC19; folder without `boards.json`: US-25 AC3 (CLI), app side US-37 AC2; saved folder gone: US-25 AC10 (CLI), app side US-37 AC8 to AC10, AC16; KB write command not trusted: US-37 AC14; empty folder: US-37 AC15 |
| FLOW.02 | Capture a task | US-26, US-39, US-44, US-52 | write fails: US-44 AC1, AC3 to AC7; CLI misuse: US-52 AC9, US-39 AC4, AC5, AC9 to AC13 |
| FLOW.03 | Review and prioritise | US-01, US-02, US-04, US-05, US-06, US-07, US-09, US-28, US-40, US-43, US-48, US-57 | same task changed outside: US-43 AC1, AC3, AC4; weather or photo unavailable: US-02 AC4, AC8, AC11, AC12, AC19; waiting-on-me list unreadable: US-57 AC9 |
| FLOW.04 | Plan the day | US-12, US-13, US-14, US-15, US-28, US-50, US-54, US-56 | items overlap: US-50 AC12 (allowed), marker US-15 AC7, AC9; calendar unavailable or refused: US-54 AC2, AC3 (CLI), app side US-12 AC5, AC6 |
| FLOW.05 | Focus through Stint | US-03, US-17, US-18, US-29, US-30, US-31, US-32, US-33, US-51, US-54, US-55 | overlapping armed tasks: US-30 AC1 to AC4, AC6; task moved or resized: US-31 AC1 to AC11; asleep or closed at slot start: US-17 AC6, AC7, AC14, AC17, AC22, late start rule US-29 AC4, AC5; Stint not installed or failing: US-51 AC1 to AC3, AC7, AC8; task completed or taken off the day: US-32 AC1 to AC6; Pomodoro running: US-30 AC5; stop or disarm: US-54 AC7 to AC10, app side US-33 AC1, AC2, AC5, AC6 |
| FLOW.06 | Complete and restore | US-08, US-42, US-43 | restore after the window: US-42 AC5, AC14; board gone: US-42 AC8; task changed outside: US-43 AC1, AC8 |
| FLOW.07 | Hand a task to Claude Code | US-10, US-11, US-38, US-42, US-52 | unknown id: US-52 AC1; ambiguous prefix: US-52 AC2; no Enter, no confirmation, Warp or Claude Code cannot start: US-10 AC1, AC2, AC4, AC6, AC7; folder missing or not trusted: US-10 AC18, AC19 |
| FLOW.08 | Pick up an outside change | US-11, US-35, US-36, US-43, US-45, US-49 | watch misses a change: US-11 AC2, AC3, AC7, AC11; change stream: US-43 AC12; same task changed on both sides: US-43 AC1 to AC4; conflict copy: US-36 AC3, AC7, AC8, notice US-49 AC2, AC7, AC8; unreadable file: US-45 AC5 to AC7, AC9; file not downloaded: US-36 AC4 to AC6 |
| FLOW.09 | Work from the terminal | US-27, US-40, US-46, US-52, US-53, US-54, US-59 | bad input or unknown id: US-52 AC1, AC9, US-38 AC13, US-53 AC5, AC8, AC9; no terminal attached: US-52 AC5 |
| FLOW.10 | Glance at the macOS widget | US-23 | no data or snapshot not reachable: US-23 AC6, AC10 |
| FLOW.11 | Change settings | US-19, US-25, US-34, US-41, US-58 | backend switched: US-25 AC4 to AC7; setting cannot be applied: US-41 AC9, AC10, US-46 AC4, AC6, app side US-19 AC2 to AC4, AC11 to AC14, AC17, AC18, AC26; board cannot be added or deleted: US-58 AC3, AC5 to AC8 |
| FLOW.12 | Open and detach | US-21, US-22 | data still loading: US-21 AC6; window position remembered: US-22 AC3 |

Not covered: none.

## Interface coverage

### Storage protocol (I1)

| Operation | What is checked | Criteria |
|---|---|---|
| `boards` | backend order, done files, temporary files and conflict copies never listed, KB boards from `boards.json` only | US-27 AC1, US-41 AC1, US-35 AC2, US-25 AC4, US-36 AC1, AC3, AC9 |
| `read` | tasks, health, unknown lines kept | US-27 AC2, US-45 AC1, AC2, AC5, US-36 AC4 |
| `readDone` | done file tasks, within the restore window (C51) | US-42 AC2, AC3, US-35 AC4 |
| `add` | caller's id, retry with a stored id writes nothing | US-39 AC1, AC3, US-38 AC3, US-35 AC1, US-44 AC2 |
| `update` | base hash, conflict, merge per task, retry already applied, additive edit kept once | US-40 AC1, US-43 AC1, AC2, AC5, AC6 |
| `complete` | completion time with offset, repeat keeps the first time, target before source, retry with a base | US-42 AC1, AC6, US-36 AC2, US-43 AC8 |
| `restore` | within the window, after it, board gone, repeat | US-42 AC4, AC5, AC8, AC13 |
| `move` | id kept, target first, retry finds the task on the target | US-40 AC5, US-36 AC10, US-43 AC7 |
| `assignIDs` | id given on first read, stable, best effort, never on a newer format, two writers at once | US-38 AC1, AC2, AC9, AC10, AC11 |
| `addBoard`, `deleteBoard` | title rules, open tasks, last board, archive folder, the KB write command | US-58 AC1, AC2, US-59 AC1 to AC9 |
| `changes` | board changed, conflict copy, not downloaded | US-43 AC12, US-36 AC3, AC6; the app's watcher: US-11 AC1 to AC3, AC7 |
| Shared contract suite (both backends) | every case of ARCHITECTURE 5.1 | US-25 AC8 |

Errors of `StoreError`: `notConfigured` US-25 AC1, AC9; `folderGone` US-25 AC10; `unreadable` US-45 AC6; `notDownloaded` US-36 AC4; `notFound` US-52 AC1; `boardNotFound` US-27 AC11; `conflict` US-43 AC1; `invalid` US-39 AC4; `quarantined` US-44 AC6; `writeFailed` US-44 AC1; `restoreWindowPassed` US-42 AC5; `overCapacity` US-45 AC10 (a warning, the board stays readable); `busy` US-44 AC4; `timedOut` US-44 AC3; `commandMissing` US-44 AC5; `newerVersion` US-44 AC8.

### CLI commands (I2)

| Command or option | Criteria |
|---|---|
| `focus boards` | US-27 AC1, US-34 AC1, AC6 |
| `focus boards show`, `focus boards hide` | US-34 AC2, AC3, AC8, AC9, US-32 AC5 |
| `focus boards add`, `focus boards delete` | US-59 AC1 to AC9 |
| `focus matrix` | US-27 AC2, AC3, AC11, US-05 AC1, AC2 |
| `focus home` | US-27 AC4, US-05 AC3, US-34 AC4 |
| `focus list` | US-27 AC6, AC7, AC8 |
| `focus show` | US-27 AC5, AC9 |
| `focus add` | US-39 AC1 to AC14, US-38 AC3, AC4 |
| `focus edit` | US-40 AC1, AC2, AC12 to AC16, US-16 AC2, AC3 |
| `focus move` | US-40 AC3, AC4, AC5, US-32 AC6 |
| `focus state` | US-40 AC6, AC7, AC8, US-42 AC7, AC17, AC18 |
| `focus done` | US-42 AC1, AC6, US-52 AC12, US-32 AC1 |
| `focus restore` | US-42 AC4, AC5, AC8, AC13, AC15, AC16 |
| `focus due` | US-40 AC9, AC10, US-45 AC3 |
| `focus completed` | US-42 AC2, AC3, US-28 AC8 |
| `focus day` | US-54 AC1, AC2, AC3, US-50 AC3, US-28 AC7 |
| `focus plan` | US-50 AC1, AC2, AC3, AC6, AC17, US-16 AC4, AC5, AC6 |
| `focus unplan` | US-50 AC4, AC5, AC16, US-32 AC4 |
| `focus start` | US-54 AC4, AC5, AC6, US-29 AC1, US-30 AC9 |
| `focus stop` | US-54 AC7, AC8, AC12 |
| `focus disarm` | US-54 AC9, AC10 |
| `focus status` | US-54 AC11, US-51 AC8, US-47 AC5 |
| `focus backend`, `focus backend set` | US-25 AC2, AC3, AC4, AC11, AC12 |
| `focus log` | US-47 AC1, AC6, AC9 |
| `--help`, `--version` | US-52 AC3, AC4 |
| `--json` (schema, task fields, `gate`, `notices`, `effects`, errors) | US-52 AC1, AC10, AC11, US-25 AC5 |
| `--source`, `FOCUS_SOURCE` | US-47 AC1, AC2, AC3 |
| `--no-color`, `NO_COLOR`, no colour when piped | US-52 AC6, AC7, AC8 |
| `--expect` | US-43 AC1, AC5, US-40 AC1 |
| `--id` | US-38 AC3, US-39 AC3, US-44 AC2 |
| `--within` | US-53 AC1 to AC11, US-28 AC1 to AC10 |
| `--limit` | US-27 AC7, AC8 |
| Id prefix, ambiguous prefix | US-38 AC5, US-52 AC2 |
| Value grammar: dates, durations | US-39 AC2, US-16 AC1, AC7, AC8 |
| Never prompts | US-52 AC5 |
| 500 ms per command | US-27 AC10, US-52 AC13 |

### CLI exit codes (I2)

| Code | Class | Criteria |
|---|---|---|
| 0 | success, also a repeated `done` or `restore` | US-39 AC1, US-42 AC6, AC13, US-52 AC12 |
| 1 | usage error | US-52 AC9, US-53 AC5, AC6, US-38 AC13, US-16 AC8, US-40 AC11 |
| 2 | not found or ambiguous prefix | US-52 AC1, AC2, US-27 AC11, US-34 AC9, US-39 AC13, US-59 AC7 |
| 3 | conflict | US-43 AC1, AC3, AC4 |
| 4 | refused by validation or by a rule | US-39 AC4, AC5, US-42 AC5, US-54 AC6, US-25 AC3, US-59 AC3, AC5, AC6, AC8 |
| 5 | storage failure; classes `busy`, `timedOut`, `commandMissing`, `newerVersion` | US-44 AC1, AC3, AC4, AC5, AC8, AC12, US-36 AC4, US-45 AC6, US-46 AC6, US-35 AC11, AC12, US-25 AC12 |
| 6 | quarantined by the KB's write gate | US-44 AC6, US-35 AC6 |
| 7 | Stint request failed or refused, Stint not installed | US-51 AC1, AC2, AC3, US-30 AC7, AC9 |
| 8 | not configured | US-25 AC1, AC9 |

### Board file format (I3)

| Rule | Criteria |
|---|---|
| One UTF-8 file per board, LF line ends | US-36 AC1, US-39 AC1 |
| CRLF line ends and a missing final newline kept byte for byte | US-45 AC8 |
| Byte order mark or invalid UTF-8: unreadable, never written | US-45 AC5, AC6, AC7 |
| Lines that are not task blocks kept untouched in place | US-45 AC1 |
| Format line: optional, kept; a newer version is read only | US-45 AC14, US-44 AC8, AC9, US-38 AC10 |
| Task line state ` `, `~`, `x` | US-40 AC6, AC8, US-36 AC2 |
| Fields read from the right; the rest is the title | US-35 AC3, US-39 AC7 |
| The last key token is the quadrant key | US-41 AC11, US-35 AC3, US-40 AC3 |
| `(due ...)` | US-40 AC9, AC10 |
| `(dur ...m)` | US-16 AC1, AC3 |
| `(added ...)` | US-39 AC1 |
| `(done <date>T<time><offset>)` | US-36 AC2, US-42 AC1 |
| Id mark and id grammar | US-38 AC1, AC3, AC4, AC13, US-35 AC13 |
| The KB's own form: block id, leading date, done in place | US-35 AC13 to AC17 |
| Child lines: description, subtask, link, note | US-39 AC2, US-40 AC12, US-45 AC4 |
| Unknown tokens kept in place | US-45 AC3 |
| Version 0 read; written lines are version 1 | US-35 AC3, AC4, US-45 AC13 |
| Unreadable task line kept, shown as a warning | US-45 AC1, AC2 |
| Task hash | US-27 AC5 |
| Escape of a title token that reads as a field | US-39 AC7, AC8 |
| Escape of a description line that reads as a subtask (C9) | US-39 AC6 |
| Done file `<stem>-done.md`, appended under the section heading (C15) | US-36 AC2, AC11 |
| Conflict copy: never a board; name pattern decided once | US-36 AC3, AC7, AC8 |
| Temporary file never listed, removed at launch | US-36 AC9 |
| Size and capacity limits (20 MB, 10 boards, 500 tasks, 20,000 done) | US-45 AC9 to AC12 |

### Other interfaces

I4 shared app state: US-46 AC1 to AC11. I14 waiting-on-me list: US-57 AC1 to AC12. I5 KB write command: US-35 AC1, AC5, AC6, AC7, AC16, US-59 AC4, US-44 AC1 to AC6 (its own conformance suite is a step 5 test, 5.5). I6 Stint contract: US-29, US-30, US-31, US-32, US-51, US-54. I13 event log: US-47 AC1 to AC6, AC9. I7 handoff: US-10 AC1 to AC8, AC16 to AC19. I8 URL scheme: US-23 AC4, AC5, AC11, AC12. I9 weather and I10 Wikimedia: US-02 AC1 to AC4, AC9, AC11, AC13 to AC16. I12 PhotoKit: US-02 AC5 to AC8, AC12, AC17, US-37 AC12. I11 EventKit in the app: US-12 AC1 to AC7 (in the CLI: US-54 AC1 to AC3).

## Not covered on purpose

- US-24, the iOS widget: outside the SAIL factory (D30); no story file.
- The timer itself (the tomato character, the countdown, the notifications): Stint's own specification (D42, FOC-R50, FOC-R51); Quadrant's stories cover only what Quadrant asks and shows.
- Recovery: the KB backend is checked from a fixture git history (US-35 AC8); the Time Machine restore of the folder backend, of the KB folder (the backup that covers a lost disk, 1-V39) and of the app state is a manual check by Barry (FOC-R76, ARCHITECTURE 6.10), with no criterion of its own. So is the two weeks that Focus Board stays installed read only after the migration (FOC-R79, 1-V39).
- Quadrants are added, renamed and limited through the core settings (US-41 AC6 to AC10): I2 has no command for them, so those criteria run on the core, not through the CLI.
- Nothing else. Anything a review round leaves uncovered goes here with the reason, and into `coverage_exceptions` of lifecycle.yaml once Barry agrees.
