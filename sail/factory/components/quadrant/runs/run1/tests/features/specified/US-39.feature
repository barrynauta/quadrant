# Generated from US-39.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-39 @P1
Feature: US-39 [Core] Add a task with its details
  As a Quadrant user,
  I want to add a task with just a title, or with details such as a date, quadrant, notes, links and subtasks,
  so that my tasks hold what I know about them.

  @NAT-15 @NAT-09
  @AC_US-39_AC1 @main @FOC-R01 @FOC-R58 @I1 @add @I3
  Scenario: US-39 AC1 (main)
    Given the clock reads 2026-12-21 10:00 and "Errands" is the first shown board
    When I run `focus add "Book the train" --json`
    Then the command exits 0
    And the JSON task has `board` Errands, `quadrant` null, `state` open and `added` 2026-12-21
    And the board "Errands" ends with a line `- [ ] Book the train (added 2026-12-21) <!-- id:<id> -->`

  @NAT-15 @NAT-09
  @AC_US-39_AC2 @main @FOC-R01 @FOC-R04 @FOC-R83 @I2 @I3
  Scenario: US-39 AC2 (main)
    Given the clock reads 2026-12-21 10:00 and the board "Errands" exists
    When I run `focus add "Book the train" --board Errands --quadrant important --due tomorrow --duration 45 --description - --note "window seat" --link https://example.org/trains --subtask "Compare prices" --json` with "Leave before nine" on stdin
    Then `focus show <id> --json` returns `quadrant` `#important`, `due` 2026-12-22, `durationMinutes` 45, `description` ["Leave before nine"], `notes` ["window seat"], `links` ["https://example.org/trains"] and one open subtask "Compare prices"
    And the board holds the task line followed by the child lines `  Leave before nine`, `  - [ ] Compare prices`, `  link: https://example.org/trains` and `  note: window seat`

  @NAT-15
  @AC_US-39_AC3 @main @FOC-R86 @AD-05 @I2
  Scenario: US-39 AC3 (main)
    Given the board "Errands" already holds the task 7f3k9x2m4q added by an earlier `focus add "Book the train" --id 7f3k9x2m4q`
    When I run `focus add "Book the train" --id 7f3k9x2m4q --json`
    Then the command exits 0 with the stored task
    And the board holds one task with the id 7f3k9x2m4q
    And the board file is unchanged

  @negative @NAT-15 @FD1
  @AC_US-39_AC4 @main @FOC-R94 @AD-19 @I2
  Scenario: US-39 AC4 (main)
    Given the board "Errands" exists
    When I run `focus add` with a title of 201 characters
    Then the command exits 4 with an error that names the field title
    And no board file changes

  @negative @NAT-15 @FD1
  @AC_US-39_AC5 @main @FOC-R94 @AD-19 @I2
  Scenario: US-39 AC5 (main)
    Given the board "Errands" exists
    When I run `focus add` with a title that holds a line break
    Then the command exits 4 with an error that names the field title
    And no board file changes

  @NAT-15
  @AC_US-39_AC6 @corner @FOC-R94 @I3 @C9
  Scenario: US-39 AC6 (corner)
    Given the board "Errands" holds 3 task lines
    When I run `focus add "Plan the party" --description -` with the stdin lines "- [ ] Fake task #urgent" and "Second line"
    Then the board holds 4 task lines
    And `focus show <id> --json` returns the task with `quadrant` null

  @NAT-15
  @AC_US-39_AC7 @corner @FOC-R94 @I3
  Scenario: US-39 AC7 (corner)
    Given the board "Errands" exists
    When I run `focus add "Read chapter (due 2026-01-01)" --json`
    Then the JSON task has the title "Read chapter (due 2026-01-01)" and `due` null
    And the task line holds the escaped token `\(due 2026-01-01)`

  @NAT-15
  @AC_US-39_AC8 @corner @FOC-R94 @I3
  Scenario: US-39 AC8 (corner)
    Given the board "Errands" exists
    When I run `focus add "Ask about #urgent"`
    Then `focus show <id> --json` returns the title "Ask about #urgent" and `quadrant` null

  @negative @NAT-15 @FD1
  @AC_US-39_AC9 @corner @FOC-R94 @AD-19 @NAT-18
  Scenario: US-39 AC9 (corner)
    Given the board "Errands" exists
    When I run `focus add` with a title that holds the escape character U+001B
    Then the command exits 4 with an error that names the field title
    And no board file changes

  @negative @NAT-15 @FD1
  @AC_US-39_AC10 @corner @FOC-R94 @AD-19
  Scenario: US-39 AC10 (corner)
    Given the board "Errands" exists
    When I run `focus add "Read the docs" --link ftp://example.org/file`
    Then the command exits 4 with an error that names the field links

  @negative @NAT-15 @FD1
  @AC_US-39_AC11 @corner @FOC-R94 @AD-19
  Scenario: US-39 AC11 (corner)
    Given the board "Errands" exists
    When I run `focus add "Read the docs"` with 51 `--note` options
    Then the command exits 4 with an error that names the field notes

  @negative @NAT-15 @FD1
  @AC_US-39_AC12 @corner @FOC-R58 @I2 @C10
  Scenario: US-39 AC12 (corner)
    Given no configured quadrant has the key `#someday`
    When I run `focus add "Learn the flute" --quadrant someday`
    Then the command exits 4 with an error that names the field quadrant
    And no board file changes

  @negative @NAT-15 @FD1
  @AC_US-39_AC13 @corner @FOC-R58 @I2
  Scenario: US-39 AC13 (corner)
    Given the backend has no board "Nosuch"
    When I run `focus add "Learn the flute" --board Nosuch`
    Then the command exits 2

  @NAT-15
  @AC_US-39_AC14 @corner @FOC-R94 @NAT-18 @I5
  Scenario: US-39 AC14 (corner)
    Given the KB backend with the KB write stand-in
    When I run `focus add -- "--help"`
    Then the KB write stand-in receives the title "--help" inside its JSON request
    And the command exits 0
