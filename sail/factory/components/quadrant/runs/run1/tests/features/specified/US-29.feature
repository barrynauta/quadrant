# Generated from US-29.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-29 @P2
Feature: US-29 [Core] Split a slot into focus and break
  As a Quadrant user,
  I want the focus and break times to follow from the length of the planned slot,
  so that long tasks get a break and short tasks are all focus.

  @NAT-15 @NAT-09
  @AC_US-29_AC1 @main @FOC-R46 @FOC-R59 @I6 @AD-23
  Scenario: US-29 AC1 (main)
    Given the Stint stand-in plays contract v2 with no timer running
    And the clock reads 2026-12-21 10:00 in time zone Europe/Brussels
    And task X is on today's day plan from 10:00 to 11:00
    When I run `focus start <id of X>`
    Then the command exits 0
    And the Stint stand-in receives one `start` request with `--until 2026-12-21T10:55+01:00`, `--break-until 2026-12-21T11:00+01:00`, `--from quadrant` and `--ref <id of X>`

  @NAT-15 @NAT-09
  @AC_US-29_AC2 @main @FOC-R46 @AD-23
  Scenario: US-29 AC2 (main)
    Given the Stint stand-in plays contract v2 with no timer running
    And the clock reads 2026-12-21 10:00 and task X is on the day from 10:00 to 10:20
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:15 and `--break-until` at 10:20

  @NAT-15 @NAT-09
  @AC_US-29_AC3 @main @FOC-R46 @AD-23 @D10
  Scenario: US-29 AC3 (main)
    Given the Stint stand-in plays contract v2 with no timer running
    And the clock reads 2026-12-21 10:00 and task X is on the day from 10:00 to 10:15
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:15
    And it has no `--break-until`

  @NAT-15 @NAT-09
  @AC_US-29_AC4 @main @FOC-R45 @AD-23 @STD-07
  Scenario: US-29 AC4 (main)
    Given the Stint stand-in plays contract v2 with no timer running
    And the clock reads 2026-12-21 10:20 and task X is on the day from 10:00 to 11:00
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:55 and `--break-until` at 11:00

  @NAT-15 @NAT-09 @FD3
  @AC_US-29_AC5 @corner @FOC-R45 @AD-23 @STD-07 @C4
  Scenario: US-29 AC5 (corner)
    Given the Stint stand-in plays contract v2 with no timer running
    And the clock reads 2026-12-21 10:57 and task X is on the day from 10:00 to 11:00
    When I run `focus start <id of X>`
    Then Quadrant asks Stint for the break only, ending at 11:00, with no focus time

  @NAT-15 @NAT-09
  @AC_US-29_AC6 @corner @FOC-R46 @STD-03
  Scenario: US-29 AC6 (corner)
    Given the short-task threshold is 30 minutes and the break length is 10 minutes
    And the clock reads 2026-12-21 10:00 and task X is on the day from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:20 and `--break-until` at 10:30

  @NAT-15 @NAT-09
  @AC_US-29_AC7 @corner @FOC-R46 @STD-03
  Scenario: US-29 AC7 (corner)
    Given the short-task threshold is 30 minutes
    And the clock reads 2026-12-21 10:00 and task X is on the day from 10:00 to 10:25
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:25 and no `--break-until`

  @NAT-15 @NAT-09
  @AC_US-29_AC8 @corner @FOC-R46 @AD-23
  Scenario: US-29 AC8 (corner)
    Given task X has the duration 15 minutes and is on the day from 10:00 to 11:00
    And the clock reads 2026-12-21 10:00
    When I run `focus start <id of X>`
    Then the start request has `--until` at 10:55 and `--break-until` at 11:00

  @NAT-15 @NAT-09
  @AC_US-29_AC9 @corner @FOC-R46 @AD-25 @I6
  Scenario: US-29 AC9 (corner)
    Given the Stint stand-in plays contract v1 with no timer running
    And the clock reads 2026-12-21 10:00 and task X is on the day from 10:00 to 11:00
    When I run `focus start <id of X>`
    Then the Stint stand-in receives one `start` request with `--until` at 10:55, `--from quadrant` and no `--break-until` or `--ref`
    And `day.json` holds the link record of X with `from` quadrant and the request time
