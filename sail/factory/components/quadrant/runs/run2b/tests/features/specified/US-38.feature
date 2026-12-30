# Generated from US-38.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-38 @P1
Feature: US-38 [Core] Give every task a stable id
  As a Quadrant user,
  I want every task to carry a hidden id that never changes,
  so that the app, the terminal and Claude Code always find the same task.

  @NAT-15
  @AC_US-38_AC1 @main @FOC-R02 @AD-05 @I1 @assignIDs @I3
  Scenario: US-38 AC1 (main)
    Given the board "Errands" holds the line `- [ ] Water the plants` without an id mark
    When I run `focus list --board Errands --json`
    Then the task has an `id` of 10 characters from the I3 id grammar
    And the line in the board file now ends with `<!-- id:<that id> -->`

  @NAT-15
  @AC_US-38_AC2 @corner @FOC-R02 @AD-05
  Scenario: US-38 AC2 (corner)
    Given `focus list --json` has given the task "Water the plants" its id
    When I run `focus list --board Errands --json` again
    Then the task has the same id
    And the board file is unchanged by the second run

  @NAT-15
  @AC_US-38_AC3 @main @FOC-R02 @AD-05 @I2
  Scenario: US-38 AC3 (main)
    Given the board "Errands" holds no task with the id 7f3k9x2m4q
    When I run `focus add "Book the train" --id 7f3k9x2m4q --json`
    Then the task line ends with `<!-- id:7f3k9x2m4q -->`
    And the JSON task has `id` 7f3k9x2m4q

  @NAT-15
  @AC_US-38_AC4 @main @FOC-R02 @I2 @AD-05
  Scenario: US-38 AC4 (main)
    Given a backend is set
    When I run `focus add "Book the train" --json`
    Then the JSON task has an `id` of 10 characters from the I3 id grammar
    And the task line ends with that id mark

  @NAT-15
  @AC_US-38_AC5 @main @FOC-R02 @I2
  Scenario: US-38 AC5 (main)
    Given the only task whose id starts with `7f3k` has the id 7f3k9x2m4q
    When I run `focus show 7f3k --json`
    Then the command exits 0 with the task 7f3k9x2m4q

  @NAT-15
  @AC_US-38_AC6 @main @FOC-R02 @FOC-R75 @AD-06
  Scenario: US-38 AC6 (main)
    Given the id 7f3k9x2m4q is open on both "Errands" and "Garden" after an interrupted move
    And the move journal in `day.json` names "Garden" as the target
    When I run `focus list --json`
    Then the task 7f3k9x2m4q is listed once, on "Garden"
    And the file of "Errands" no longer holds it

  @NAT-15 @wip @FD14
  @AC_US-38_AC7 @main @FOC-R02 @AD-06
  Scenario: US-38 AC7 (main)
    Given the id 7f3k9x2m4q is open on both "Errands" and "Garden" with different titles
    And no move journal entry names it, and the file of "Garden" was changed last
    When I run `focus list --json`
    Then the task on "Errands" keeps 7f3k9x2m4q
    And the task on "Garden" has a new id
    And stderr holds one notice line that names both tasks

  @NAT-15
  @AC_US-38_AC8 @corner @FOC-R02 @AD-06
  Scenario: US-38 AC8 (corner)
    Given the id 7f3k9x2m4q is on both "Errands" and "Garden" with identical lines, the file of "Garden" changed last, and no journal entry
    When I run `focus list --json`
    Then the task is listed once, on "Garden"

  @NAT-15
  @AC_US-38_AC9 @corner @FOC-R02 @AD-05 @I2
  Scenario: US-38 AC9 (corner)
    Given the board "Errands" holds a task without an id
    And the KB write stand-in answers `assignIds` with exit 5 class `busy`
    When I run `focus list --board Errands --json`
    Then the command exits 0 and lists the task without an id
    And stderr holds one line
    And the board file is unchanged

  @NAT-15
  @AC_US-38_AC10 @corner @FOC-R02 @I2
  Scenario: US-38 AC10 (corner)
    Given the board "Errands" starts with `<!-- quadrant-board-format: 2 -->` and holds a task without an id
    When I run `focus list --board Errands`
    Then the command exits 0
    And the board file is unchanged

  @AC_US-38_AC11 @corner @FOC-R02 @AD-05
  Scenario: US-38 AC11 (corner)
    Given two programs read the board "Errands" with a task without an id at the same moment
    When both give the task an id
    Then the board holds one id mark for the task
    And both programs then show that same id

  @NAT-15 @NAT-07
  @AC_US-38_AC12 @corner @FOC-R02 @D46
  Scenario: US-38 AC12 (corner)
    Given the board "Errands" held task X with the id 7f3k9x2m4q
    And another program rewrote the line of X without its id mark
    When I run `focus list --board Errands --json`
    Then the rewritten line gets a new id
    And no task with the id 7f3k9x2m4q is listed

  @negative @NAT-15 @FD1
  @AC_US-38_AC13 @corner @FOC-R02 @I2
  Scenario: US-38 AC13 (corner)
    Given a backend is set
    When I run `focus add "Book the train" --id ABC`
    Then the command exits 1
    And no board file changes
