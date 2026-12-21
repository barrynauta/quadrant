# Generated from US-51.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-51 @P2
Feature: US-51 [Core] Keep working when the timer app is missing or fails
  As a Quadrant user,
  I want the app to tell me clearly when the timer app is missing or does not answer, and to keep working,
  so that a timer problem never blocks my planning.

  @negative @NAT-15 @NAT-09
  @AC_US-51_AC1 @main @FOC-R97 @FOC-R79 @AD-27 @I6 @I2 @C14
  Scenario: US-51 AC1 (main)
    Given no program exists at the configured Stint command path
    And the clock reads 2026-12-21 10:05 and task X is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the command exits 7 with the error class `commandMissing` naming the Stint command setting
    And `focus day --json` shows the entry of X with `arm` missed

  @negative @NAT-15 @NAT-09
  @AC_US-51_AC2 @main @FOC-R97 @AD-24 @I6
  Scenario: US-51 AC2 (main)
    Given the Stint stand-in gives no answer to a start request within 3 seconds, and its status then shows no timer
    And the clock reads 2026-12-21 10:05 and task X is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of X> --json`
    Then the command exits 7
    And stderr holds one error line with the class of the failure and the id of X
    And `focus day --json` shows the entry of X with `arm` missed

  @negative @NAT-15 @NAT-09
  @AC_US-51_AC3 @main @FOC-R97 @AD-27 @I6
  Scenario: US-51 AC3 (main)
    Given the Stint stand-in refuses a start with exit 1 and the message "bad end time" while no timer runs
    And the clock reads 10:05 and task X is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the command exits 7
    And stderr shows "bad end time" unchanged

  @NAT-15
  @AC_US-51_AC4 @main @FOC-R97 @AD-24 @I6
  Scenario: US-51 AC4 (main)
    Given the Stint stand-in plays contract v2, starts the timer, but its answer is lost
    And its status then shows a running timer with `ref` equal to the id of task X
    When I run `focus start <id of X>`
    Then the command exits 0
    And `focus day --json` shows the entry of X with `arm` running

  @NAT-15
  @AC_US-51_AC5 @corner @FOC-R97 @AD-24 @I6
  Scenario: US-51 AC5 (corner)
    Given the Stint stand-in plays contract v1, starts the timer, but its answer is lost
    And its status then shows a running timer with `from` quadrant and `started` 3 seconds after the request time
    When I run `focus start <id of X>`
    Then the entry of X shows `arm` running

  @NAT-15 @NAT-09
  @AC_US-51_AC6 @main @FOC-R97 @AD-25 @I6
  Scenario: US-51 AC6 (main)
    Given the Stint status file carries no contract version and `stint --version` reports contract 2
    And the clock reads 10:00 and task X is on the day from 10:00 to 11:00
    When I run `focus start <id of X>`
    Then the start request carries `--break-until` and `--ref`

  @negative @NAT-15 @NAT-09
  @AC_US-51_AC7 @corner @FOC-R97 @AD-24 @I6
  Scenario: US-51 AC7 (corner)
    Given the Stint status file holds text that is not JSON
    And the clock reads 10:05 and task X is on the day from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the command exits 7
    And the entry of X shows `arm` missed

  @NAT-15
  @AC_US-51_AC8 @main @FOC-R97 @FOC-R80 @I2
  Scenario: US-51 AC8 (main)
    Given no program exists at the configured Stint command path
    When I run `focus status --json`
    Then the command exits 0
    And the timer part says Stint is not installed
    And the backend part is shown as usual

  @NAT-15 @NAT-09
  @AC_US-51_AC9 @corner @FOC-R97 @NAT-18 @I6
  Scenario: US-51 AC9 (corner)
    Given the Stint stand-in plays contract v2 and task X has the title "--until=2030-01-01T00:00+01:00"
    And X is on the day from 10:00 to 10:30 and the clock reads 10:00
    When I run `focus start <id of X>`
    Then the Stint stand-in receives the title only after `--`, as one argument
    And the request's `--until` is 10:25
