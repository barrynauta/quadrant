# Generated from US-16.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-16 @P2
Feature: US-16 [Core] Give a task an optional duration
  As a Quadrant user,
  I want to give a task an optional duration that is used when I plan it on my day,
  so that my day plan shows how long things take.

  @NAT-15 @NAT-09
  @AC_US-16_AC1 @main @FOC-R01 @I2 @I3
  Scenario: US-16 AC1 (main)
    Given the test board "Errands" exists and the clock reads 2026-12-21 10:00
    When I run `focus add "Paint the fence" --duration 1h30m --json`
    Then the command exits 0
    And the task line on the board holds the token `(dur 90m)`
    And the JSON task has `durationMinutes` 90

  @NAT-15
  @AC_US-16_AC2 @main @FOC-R01 @FOC-R83 @I2 @I3
  Scenario: US-16 AC2 (main)
    Given the task "Paint the fence" has no duration
    When I run `focus edit <id> --duration 45`
    Then the command exits 0
    And the task line holds `(dur 45m)`

  @NAT-15
  @AC_US-16_AC3 @main @FOC-R83 @I2 @I3
  Scenario: US-16 AC3 (main)
    Given the task "Paint the fence" has the duration 90 minutes
    When I run `focus edit <id> --clear-duration --json`
    Then the command exits 0
    And the task line holds no `(dur` token
    And the JSON task has `durationMinutes` null

  @NAT-15 @NAT-09
  @AC_US-16_AC4 @main @FOC-R40 @I2 @I4
  Scenario: US-16 AC4 (main)
    Given the clock reads 2026-12-21 08:00
    And the task "Paint the fence" has the duration 90 minutes and is not on the day
    When I run `focus plan <id> --at 10:00`
    Then `focus day` lists "Paint the fence" from 10:00 to 11:30

  @NAT-15 @NAT-09
  @AC_US-16_AC5 @main @FOC-R40 @I2 @I4
  Scenario: US-16 AC5 (main)
    Given the clock reads 2026-12-21 08:00
    And the task "Water the plants" has no duration
    And the default block setting is 30 minutes
    When I run `focus plan <id> --at 10:00`
    Then `focus day` lists "Water the plants" from 10:00 to 10:30

  @NAT-15
  @AC_US-16_AC6 @corner @FOC-R40 @I2
  Scenario: US-16 AC6 (corner)
    Given the task "Paint the fence" has the duration 90 minutes
    When I run `focus plan <id> --at 10:00 --length 20`
    Then `focus day` lists the entry from 10:00 to 10:20
    And the task line still holds `(dur 90m)`

  @NAT-15
  @AC_US-16_AC7 @corner @FOC-R01 @I2 @I3
  Scenario: US-16 AC7 (corner)
    Given the test board "Errands" exists
    When I run `focus add "Call the bank" --duration 1h`
    Then the task line holds `(dur 60m)`

  @negative @NAT-15 @FD1
  @AC_US-16_AC8 @corner @FOC-R83 @I2
  Scenario: US-16 AC8 (corner)
    Given the task "Paint the fence" has the duration 90 minutes
    When I run `focus edit <id> --duration 90x`
    Then the command exits 1 with one line on stderr
    And the board file is unchanged

  @negative @NAT-15 @FD1
  @AC_US-16_AC9 @corner @FOC-R94 @AD-19 @C1
  Scenario: US-16 AC9 (corner)
    Given the task "Paint the fence" has no duration
    When I run `focus edit <id> --duration 0`
    Then the command exits 4 with an error that names the field duration
    And the board file is unchanged
