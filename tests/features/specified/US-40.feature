# Generated from US-40.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-40 @P1
Feature: US-40 [Core] Change a task
  As a Quadrant user,
  I want to change a task's details, move it to another quadrant or board, set its state and reschedule it,
  so that my tasks stay up to date.

  @NAT-15
  @AC_US-40_AC1 @main @FOC-R26 @FOC-R58 @AD-07 @I1 @update
  Scenario: US-40 AC1 (main)
    Given task X of the board "Errands" has the hash H
    When I run `focus edit <id of X> --title "Pay the rent" --expect H --json`
    Then the command exits 0
    And the JSON task has the title "Pay the rent" and a new `hash`
    And only the line of X changed in the board file

  @NAT-15
  @AC_US-40_AC2 @main @FOC-R83 @I2 @I3
  Scenario: US-40 AC2 (main)
    Given task X has a due date, notes, links and subtasks
    When I run `focus edit <id of X> --clear-due --clear-notes --clear-links --clear-subtasks --json`
    Then the JSON task has `due` null and empty `notes`, `links` and `subtasks`
    And the board holds the line of X without a `(due` token and without child lines other than description lines

  @NAT-15
  @AC_US-40_AC3 @main @FOC-R03 @FOC-R58 @I2 @I1 @update
  Scenario: US-40 AC3 (main)
    Given task X has no quadrant key
    When I run `focus move <id of X> --quadrant important`
    Then the line of X carries `#important`
    And `focus matrix Errands` lists X under the quadrant important

  @NAT-15
  @AC_US-40_AC4 @main @FOC-R83 @I2
  Scenario: US-40 AC4 (main)
    Given task X carries the key `#important`
    When I run `focus move <id of X> --quadrant none`
    Then the line of X carries no key token
    And `focus matrix Errands` lists X under unsorted

  @NAT-15
  @AC_US-40_AC5 @main @FOC-R26 @FOC-R83 @I1 @move
  Scenario: US-40 AC5 (main)
    Given task X with the id 7f3k9x2m4q is on the board "Errands"
    When I run `focus move 7f3k9x2m4q --board Garden`
    Then the command exits 0
    And `focus list --board Garden --json` lists X with the id 7f3k9x2m4q
    And the file of "Errands" no longer holds X

  @NAT-15
  @AC_US-40_AC6 @main @FOC-R03 @D37 @I2 @I3
  Scenario: US-40 AC6 (main)
    Given task X is open
    When I run `focus state <id of X> in-progress --json`
    Then the line of X starts with `- [~]`
    And the JSON task has `state` in_progress
    And `focus matrix Errands` shows X with the marker `[~]`

  @NAT-15
  @AC_US-40_AC7 @corner @FOC-R03 @I2
  Scenario: US-40 AC7 (corner)
    Given task X is open
    When I run `focus state <id of X> in_progress`
    Then the command exits 0 and the line of X starts with `- [~]`

  @NAT-15
  @AC_US-40_AC8 @main @FOC-R03 @I2
  Scenario: US-40 AC8 (main)
    Given task X is in progress
    When I run `focus state <id of X> open`
    Then the line of X starts with `- [ ]`

  @NAT-15 @NAT-09
  @AC_US-40_AC9 @main @FOC-R58 @I2
  Scenario: US-40 AC9 (main)
    Given the clock reads 2026-12-21 10:00 and task X is due 2026-12-24
    When I run `focus due <id of X> 2027-01-10`
    Then the line of X carries `(due 2027-01-10)`

  @NAT-15
  @AC_US-40_AC10 @main @FOC-R58 @FOC-R83 @I2
  Scenario: US-40 AC10 (main)
    Given task X is due 2026-12-24
    When I run `focus due <id of X> --clear-due`
    Then the line of X carries no `(due` token

  @negative @NAT-15 @FD1
  @AC_US-40_AC11 @main @FOC-R58 @I2
  Scenario: US-40 AC11 (main)
    Given a backend is set
    When I run `focus delete <id of X>`
    Then the command exits 1
    And no board file changes

  @NAT-15
  @AC_US-40_AC12 @corner @FOC-R83 @I2
  Scenario: US-40 AC12 (corner)
    Given task X has the subtasks "One" and "Two", both open
    When I run `focus edit <id of X> --tick-subtask 2`
    Then the child line `  - [x] Two` is in the board file
    And the subtask "One" stays open

  @negative @NAT-15 @FD1
  @AC_US-40_AC13 @corner @FOC-R83 @FOC-R94 @C11
  Scenario: US-40 AC13 (corner)
    Given task X has 2 subtasks
    When I run `focus edit <id of X> --tick-subtask 5`
    Then the command exits 4 with an error that names the field subtasks
    And the board file is unchanged

  @negative @NAT-15 @FD1
  @AC_US-40_AC14 @corner @FOC-R94 @AD-19
  Scenario: US-40 AC14 (corner)
    Given task X exists
    When I run `focus edit <id of X>` with a title that holds a line break
    Then the command exits 4 with an error that names the field title
    And the board file is unchanged

  @NAT-15
  @AC_US-40_AC15 @corner @FOC-R83 @I2
  Scenario: US-40 AC15 (corner)
    Given task X has the note "Ask first"
    When I run `focus edit <id of X> --add-note "Bring the receipt"`
    Then the child lines of X hold `  note: Ask first` and then `  note: Bring the receipt`

  @NAT-15
  @AC_US-40_AC16 @corner @FOC-R83 @FOC-R26 @I2
  Scenario: US-40 AC16 (corner)
    Given task X has the subtasks "One", ticked, and "Two", open, and no link
    When I run `focus edit <id of X> --untick-subtask 1 --add-link https://example.org/a --add-subtask "Three"`
    Then the child lines of X hold `  - [ ] One`, `  - [ ] Two` and `  - [ ] Three` in that order
    And the child lines of X hold `  link: https://example.org/a`
