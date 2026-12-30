# Generated from US-31.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-31 @P2
Feature: US-31 [Core] Keep the timer with a task when I replan it
  As a Quadrant user,
  I want an armed or running timer to follow its task when I move or resize it on my day,
  so that replanning does not break my focus timer.

  @NAT-15 @NAT-09
  @AC_US-31_AC1 @main @FOC-R48 @D23 @AD-22 @S7
  Scenario: US-31 AC1 (main)
    Given the clock reads 2026-12-21 09:00
    And task X is armed on the day from 10:00 to 10:30
    When the entry of X is moved to 11:00 to 11:30 through the core day plan
    Then `focus day --json` shows the entry from 11:00 to 11:30 with `arm` armed
    And the Stint stand-in receives no request

  @NAT-09
  @AC_US-31_AC2 @main @FOC-R48 @FOC-R45 @S7
  Scenario: US-31 AC2 (main)
    Given the clock reads 2026-12-21 10:10
    And task X is armed on the day from 11:00 to 11:30
    When the entry of X is moved to 10:00 to 10:30 through the core day plan
    Then the Stint stand-in receives one start request for X with `--until` at 10:25 and `--break-until` at 10:30

  @NAT-09
  @AC_US-31_AC3 @main @FOC-R48 @AD-25 @I6 @S7
  Scenario: US-31 AC3 (main)
    Given the Stint stand-in plays contract v2 and runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:20 and X is on the day from 10:00 to 11:00
    When the entry of X is resized to 10:00 to 11:30 through the core day plan
    Then the Stint stand-in receives one `retime` request with `--until` at 11:25 and `--break-until` at 11:30
    And it receives no stop and no start request

  @NAT-09
  @AC_US-31_AC4 @main @FOC-R48 @D10 @AD-23 @S7
  Scenario: US-31 AC4 (main)
    Given the Stint stand-in plays contract v2 and runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:05 and X is on the day from 10:00 to 10:30
    When the entry of X is resized to 10:00 to 10:15 through the core day plan
    Then the Stint stand-in receives one `retime` request with `--until` at 10:15 and no `--break-until`

  @NAT-09
  @AC_US-31_AC5 @main @FOC-R48 @FOC-R97 @S7
  Scenario: US-31 AC5 (main)
    Given the Stint stand-in plays contract v2, runs the timer Quadrant started for task X, and fails every `retime`
    And X is on the day from 10:00 to 11:00 and the clock reads 10:20
    When the entry of X is resized to 10:00 to 11:30 through the core day plan
    Then a notice of kind `stintRequestFailed` names X
    And the Stint stand-in status keeps `ends` at 10:55

  @NAT-15 @NAT-09
  @AC_US-31_AC6 @corner @FOC-R48 @S7
  Scenario: US-31 AC6 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:20 and X is on the day from 10:00 to 11:00
    When the entry of X is moved to 10:40 to 11:40 through the core day plan
    Then the Stint stand-in receives one stop request
    And `focus day --json` shows the entry from 10:40 to 11:40 with `arm` armed

  @NAT-09
  @AC_US-31_AC7 @corner @FOC-R48 @S7
  Scenario: US-31 AC7 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:20 and X is on the day from 10:00 to 11:00
    When the entry of X is resized to 10:00 to 10:20 through the core day plan
    Then the Stint stand-in receives one stop request
    And the entry shows `arm` unarmed

  @NAT-09 @FD3
  @AC_US-31_AC8 @corner @FOC-R48 @AD-23 @S7
  Scenario: US-31 AC8 (corner)
    Given the Stint stand-in plays contract v2 and runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:50 and X is on the day from 10:00 to 11:00
    When the entry of X is resized to 10:00 to 10:54 through the core day plan
    Then the Stint stand-in receives one `retime` request with `--until` at 10:50 and `--break-until` at 10:54

  @wip @NAT-09
  @AC_US-31_AC9 @corner @FOC-R48 @S7
  Scenario: US-31 AC9 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task X
    And the clock reads 2026-12-21 10:20 and X is on the day of 2026-12-21 from 10:00 to 11:00
    When the entry of X is moved to 2026-12-22 from 10:00 to 11:00 through the core day plan
    Then the Stint stand-in receives one stop request
    And the entry on 2026-12-22 shows `arm` armed

  @NAT-09
  @AC_US-31_AC10 @corner @FOC-R48 @FOC-R97 @AD-25 @S7
  Scenario: US-31 AC10 (corner)
    Given the Stint stand-in plays contract v1, runs the timer Quadrant started for task X, and fails every start
    And the clock reads 2026-12-21 10:20 and X is on the day from 10:00 to 11:00
    When the entry of X is resized to 10:00 to 11:30 through the core day plan
    Then the Stint stand-in receives one stop request and then one start request with `--until` at 11:25
    And the entry of X shows `arm` missed with a notice that names X
    And no further request is sent

  @NAT-09
  @AC_US-31_AC11 @corner @FOC-R48 @S7
  Scenario: US-31 AC11 (corner)
    Given the entry of task X from 09:00 to 09:30 shows `arm` missed and the clock reads 09:45
    When the entry of X is moved to 11:00 to 11:30 through the core day plan
    Then the entry shows `arm` armed for 11:00 to 11:30

  @NAT-15 @NAT-09
  @AC_US-31_AC12 @corner @FOC-R48 @FOC-R44 @I2
  Scenario: US-31 AC12 (corner)
    Given the Stint stand-in ran the timer Quadrant started for task X and its status now shows no timer
    And the clock reads 2026-12-21 10:40 and X is on the day from 10:00 to 11:00
    When I run `focus day --json`
    Then the entry of X shows `arm` ended
    And after `focus start <id of X>` the entry of X shows `arm` running and the Stint stand-in receives one start request

  @wip @NAT-15
  @AC_US-31_AC13 @corner @FOC-R48 @AD-28
  Scenario: US-31 AC13 (corner)
    Given task B is armed on today's day plan from 10:00 to 10:30
    And the CLI disarms the entry of B between the moment the app reads it and the moment the app applies its transition armed to requested
    When the app applies its transition under `state.lock`
    Then the transition is not applied, because the entry is no longer armed
    And the core re-reads `day.json` and plans again
    And the Stint stand-in receives no start request for B
    And `focus day --json` shows the entry of B with `arm` unarmed
