# Generated from US-42.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-42 @P1
Feature: US-42 [Core] Complete a task and restore it within a day
  As a Quadrant user,
  I want to complete a task and, within a day, bring it back as an open task,
  so that a mistaken tick can be undone.

  @NAT-15 @NAT-09
  @AC_US-42_AC1 @main @FOC-R23 @FOC-R28 @AD-13 @I1 @complete
  Scenario: US-42 AC1 (main)
    Given the clock reads 2026-12-21 10:00 in time zone Europe/Brussels
    And task X of the board "Errands" is open
    When I run `focus done <id of X> --json`
    Then the command exits 0
    And the JSON task has `state` done and `completedAt` 2026-12-21T10:00:00+01:00
    And `focus matrix Errands` no longer lists X

  @NAT-15 @NAT-09
  @AC_US-42_AC2 @main @FOC-R24 @FOC-R58 @I1 @readDone
  Scenario: US-42 AC2 (main)
    Given the clock reads 2026-12-21 18:00
    And X was completed at 2026-12-21 10:00 and is in the done file of "Errands"
    And Y was completed at 2026-12-21 11:00 and is still on the board "Errands" with state done
    When I run `focus completed --json`
    Then the list holds X and Y

  @NAT-15 @NAT-09
  @AC_US-42_AC3 @corner @FOC-R24 @D20
  Scenario: US-42 AC3 (corner)
    Given the clock reads 2026-12-22 10:01
    And X was completed at 2026-12-21 10:00 and is in the done file of "Errands"
    When I run `focus completed`
    Then X is not listed
    And the done file still holds X

  @NAT-15 @NAT-09
  @AC_US-42_AC4 @main @FOC-R25 @I1 @restore @STD-07
  Scenario: US-42 AC4 (main)
    Given task X was completed at 2026-12-21 10:00 and is in the done file of "Errands"
    And the clock reads 2026-12-22 10:00
    When I run `focus restore <id of X> --json`
    Then the command exits 0
    And the JSON task has `state` open
    And the board "Errands" holds X and its done file no longer does

  @negative @NAT-15 @NAT-09 @FD1
  @AC_US-42_AC5 @main @FOC-R25 @STD-07
  Scenario: US-42 AC5 (main)
    Given task X was completed at 2026-12-21 10:00
    And the clock reads 2026-12-22 10:01
    When I run `focus restore <id of X>`
    Then the command exits 4 with the error class `restoreWindowPassed`
    And no board file and no done file changes

  @NAT-15 @NAT-09 @FD21
  @AC_US-42_AC6 @main @FOC-R83 @FOC-R28 @I2
  Scenario: US-42 AC6 (main)
    Given the clock reads 2026-12-21 10:05
    And task X was completed at 2026-12-21 10:00
    When I run `focus done <id of X> --json`
    Then the command exits 0
    And `completedAt` is still 2026-12-21T10:00:00+01:00
    And no file changes

  @NAT-15 @NAT-09
  @AC_US-42_AC7 @main @FOC-R23 @FOC-R03 @I2
  Scenario: US-42 AC7 (main)
    Given the clock reads 2026-12-21 10:00 in time zone Europe/Brussels and task X is open
    When I run `focus state <id of X> done --json`
    Then the JSON task has `state` done and `completedAt` 2026-12-21T10:00:00+01:00

  @negative @NAT-15 @NAT-09 @FD1
  @AC_US-42_AC8 @main @FOC-R25 @C12
  Scenario: US-42 AC8 (main)
    Given task X of the board "Errands" was completed 1 hour before the clock
    And the board "Errands" no longer exists in the backend
    When I run `focus restore <id of X>`
    Then the command exits 4 with a message that names the board "Errands"
    And no file changes

  @NAT-15
  @AC_US-42_AC9 @main @FOC-R25 @FOC-R02 @AD-06
  Scenario: US-42 AC9 (main)
    Given after an interrupted archive, task X with one id is on the board "Errands" and in its done file, both done
    When I run `focus completed --json`
    Then X is listed once
    And a following `focus matrix Errands` does not list X

  @NAT-15 @NAT-09
  @AC_US-42_AC10 @corner @FOC-R23 @AD-13 @STD-07 @V2
  Scenario: US-42 AC10 (corner)
    Given the clock reads 2026-12-21 08:00 in time zone Europe/Brussels
    And the board "Errands" holds the line of task X with state `x` and no `(done` token
    When I run `focus show <id of X> --json`
    Then `completedAt` is 2026-12-21T08:00:00+01:00

  @NAT-15 @NAT-09
  @AC_US-42_AC11 @corner @FOC-R25 @STD-03
  Scenario: US-42 AC11 (corner)
    Given the restore window setting is 48 hours
    And task X was completed at 2026-12-21 10:00 and the clock reads 2026-12-22 16:00
    When I run `focus restore <id of X>`
    Then the command exits 0 and X is open

  @NAT-15 @NAT-09
  @AC_US-42_AC12 @corner @FOC-R25 @AD-22 @STD-07
  Scenario: US-42 AC12 (corner)
    Given task X was completed at 2027-03-27T10:00+01:00 in time zone Europe/Brussels
    And the clock reads 2027-03-28 10:30, which is 2027-03-28T10:30+02:00, 23.5 hours later
    When I run `focus restore <id of X>`
    Then the command exits 0

  @NAT-15
  @AC_US-42_AC13 @corner @FOC-R83 @I2
  Scenario: US-42 AC13 (corner)
    Given task X was restored and is open on its board
    When I run `focus restore <id of X>`
    Then the command exits 0
    And no file changes

  @negative @NAT-15 @NAT-09 @FD1
  @AC_US-42_AC14 @corner @FOC-R23 @FOC-R77
  Scenario: US-42 AC14 (corner)
    Given task X was completed 30 days before the clock
    When I run `focus restore <id of X>`
    Then the command exits 4
    And the done file still holds X

  @NAT-15 @NAT-09
  @AC_US-42_AC15 @corner @FOC-R02 @FOC-R25 @AD-06 @I1
  Scenario: US-42 AC15 (corner)
    Given task X of the board "Errands" was completed 1 hour before the clock and is in the done file
    And the file writer seam stops `focus restore <id of X>` after the write of `Errands.md`
    When I run `focus list --json`
    Then X is listed once, open, on "Errands"

  @NAT-15 @NAT-09
  @AC_US-42_AC16 @corner @FOC-R23 @FOC-R25 @AD-13 @STD-07
  Scenario: US-42 AC16 (corner)
    Given the board "Errands" holds the line of task X with state `x` and no `(done` token
    And `focus show <id of X> --json` ran at 2026-12-21 08:00 in time zone Europe/Brussels
    When I run `focus show <id of X> --json` at 2026-12-21 10:00
    Then `completedAt` is still 2026-12-21T08:00:00+01:00
    And at 2026-12-22 08:01 `focus restore <id of X>` exits 4 with the error class `restoreWindowPassed`

  @NAT-15 @NAT-09
  @AC_US-42_AC17 @corner @FOC-R25 @FOC-R28 @I2 @AD-12
  Scenario: US-42 AC17 (corner)
    Given task X was completed at 2026-12-21 10:00 and is in the done file of "Errands"
    And the clock reads 2026-12-21 18:00
    When I run `focus state <id of X> open --json`
    Then the command exits 0 and the JSON task has `state` open
    And the board "Errands" holds X and its done file no longer does

  @negative @NAT-15 @NAT-09 @FD1
  @AC_US-42_AC18 @corner @FOC-R25 @I2 @STD-07
  Scenario: US-42 AC18 (corner)
    Given task X was completed at 2026-12-21 10:00
    And the clock reads 2026-12-22 10:01
    When I run `focus state <id of X> in-progress`
    Then the command exits 4 with the error class `restoreWindowPassed`
    And no board file and no done file changes

  @NAT-15 @NAT-09
  @AC_US-42_AC19 @corner @FOC-R23 @AD-13 @STD-07 @I3
  Scenario: US-42 AC19 (corner)
    Given the clock reads 2026-12-21 08:00 in time zone Europe/Brussels
    And the board "Errands" holds the line of task X with state `x` and no `(done` token
    And I ran `focus show <id of X> --json` once
    When the clock moves to 2026-12-21 20:00 and I run `focus show <id of X> --json` again, and then `focus edit <id of X> --add-note "n"`
    Then `completedAt` is still 2026-12-21T08:00:00+01:00 on the second read
    And the line of X in the board then holds the token `(done 2026-12-21T08:00+01:00)`
