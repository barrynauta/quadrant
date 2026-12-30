# Generated from US-27.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-27 @P1
Feature: US-27 [CLI] Read my boards and tasks in the terminal
  As a Quadrant user,
  I want to list my boards and see a board's matrix, the home list, one task and the done list in the terminal,
  so that I see my tasks where I work with Claude Code, without switching to the app.

  @NAT-15
  @AC_US-27_AC1 @main @FOC-R58 @FOC-R98 @I2 @I1 @boards @C14
  Scenario: US-27 AC1 (main)
    Given the backend is a test KB with the boards "Errands" and "Garden", in that order in `boards.json`
    When I run `focus boards --json`
    Then the command exits 0
    And stdout is one JSON object with `schema` 1 that lists "Errands" and then "Garden"
    And neither board is marked hidden

  @NAT-15
  @AC_US-27_AC2 @main @FOC-R58 @I2 @I1 @read
  Scenario: US-27 AC2 (main)
    Given the configured quadrants are the defaults: the keys `#urgent`, `#important`, `#followup` and `#low` with the labels Urgent, Important, Follow-up and Low
    And the board "Errands" holds tasks with each of these keys and one task without a key
    When I run `focus matrix Errands`
    Then the output shows each quadrant by its label with its tasks, and an unsorted part with the task without a key
    And every task line shows its id

  @NAT-15
  @AC_US-27_AC3 @main @FOC-R58 @I2 @C3
  Scenario: US-27 AC3 (main)
    Given the board "Errands" is hidden and "Garden" is the first shown board
    When I run `focus matrix`
    Then the output shows the quadrants of "Garden"

  @NAT-15
  @AC_US-27_AC4 @main @FOC-R58 @FOC-R98 @I2 @C3
  Scenario: US-27 AC4 (main)
    Given the quadrants urgent and important are shown on home
    And the shown boards "Errands" and "Garden" each hold one urgent and one low task, and the hidden board "Books" holds one urgent task
    When I run `focus home --json`
    Then the list holds the two urgent tasks of "Errands" and "Garden" only

  @NAT-15
  @AC_US-27_AC5 @main @FOC-R58 @I2
  Scenario: US-27 AC5 (main)
    Given the board "Errands" holds the six-line block of "Draft the trip budget" from the I3 example
    When I run `focus show 7f3k9x2m4q --json`
    Then the task object holds `id`, `title`, `description`, `due`, `durationMinutes`, `quadrant`, `state`, `added`, `completedAt`, `board`, `notes`, `links`, `subtasks` and `hash`
    And `hash` is `527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c`

  @NAT-15
  @AC_US-27_AC6 @main @FOC-R58 @FOC-R83 @I2
  Scenario: US-27 AC6 (main)
    Given the board "Errands" holds open and done tasks in several quadrants, some due before 2026-12-31
    When I run `focus list --board Errands --quadrant important --state open --due-before 2026-12-31 --json`
    Then the list holds exactly the open tasks of "Errands" with the key `#important` due before 2026-12-31

  @NAT-15
  @AC_US-27_AC7 @main @FOC-R83 @I2
  Scenario: US-27 AC7 (main)
    Given the board "Errands" holds 5 open tasks
    When I run `focus list --board Errands --limit 2`
    Then the output lists 2 tasks and ends with the line `3 more not shown`

  @NAT-15
  @AC_US-27_AC8 @corner @FOC-R83 @I2
  Scenario: US-27 AC8 (corner)
    Given the board "Errands" holds 5 open tasks
    When I run `focus list --board Errands --limit 2 --json`
    Then the JSON holds 2 tasks, `truncated` true and `total` 5

  @NAT-15 @NAT-07
  @AC_US-27_AC9 @main @FOC-R57 @FLOW.09 @I2
  Scenario: US-27 AC9 (main)
    Given the app is closed
    And another program has changed the title of task X in the board file to "New title"
    When I run `focus show <id of X>`
    Then the output shows the title "New title"

  @load @NAT-15
  @AC_US-27_AC10 @corner @FOC-R73 @AD-43 @I2
  Scenario: US-27 AC10 (corner)
    Given the performance fixture of ARCHITECTURE section 7 with 10 boards of 500 tasks, on the reference machine of that section
    When I run each of `focus boards`, `focus matrix`, `focus home`, `focus list`, `focus show` and `focus completed` 20 times, on the success path (not the Stint no-answer path, which waits up to 3 seconds by design)
    Then the 95th percentile of each command is under 500 ms

  @negative @NAT-15 @FD1
  @AC_US-27_AC11 @corner @FOC-R58 @I2
  Scenario: US-27 AC11 (corner)
    Given the backend holds no board "Nosuch"
    When I run `focus matrix Nosuch`
    Then the command exits 2 with one line on stderr
    And stdout is empty
