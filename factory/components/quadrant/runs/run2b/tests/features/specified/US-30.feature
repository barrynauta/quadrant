# Generated from US-30.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-30 @P2
Feature: US-30 [Core] Run one timer at a time
  As a Quadrant user,
  I want only one timer to run at a time, with a second armed task waiting until the first one ends,
  so that I focus on one thing at a time.

  @NAT-15 @NAT-09 @app
  @AC_US-30_AC1 @main @FOC-R47 @FOC-R45 @AD-27 @STD-07 @C14 @V4
  Scenario: US-30 AC1 (main)
    Given the Stint stand-in status shows a timer running, started by another app
    And task B is armed on today's day plan from 10:00 to 10:30
    When the fake clock reaches 2026-12-21 10:00
    Then the Stint stand-in receives no start request for B
    And `focus day --json` shows the entry of B with `arm` waiting
    And no notice is raised for B

  @NAT-15 @NAT-09 @app
  @AC_US-30_AC2 @main @FOC-R47 @AD-24 @STD-07
  Scenario: US-30 AC2 (main)
    Given the entry of task B from 10:00 to 10:30 is waiting on a running timer
    When the Stint stand-in status turns idle while the fake clock reads 10:20
    Then within 5 seconds of fake time the Stint stand-in receives one start request for B with `--until` at 10:25 and `--break-until` at 10:30
    And `focus day --json` shows the entry of B with `arm` running

  @NAT-15 @NAT-09 @app
  @AC_US-30_AC3 @main @FOC-R47 @FOC-R45 @STD-07
  Scenario: US-30 AC3 (main)
    Given the entry of task B from 10:00 to 10:30 is waiting on a running timer
    And the Stint stand-in status still shows that timer running
    When the fake clock reaches 10:30
    Then `focus day --json` shows the entry of B with `arm` missed
    And the Stint stand-in receives no start request for B

  @NAT-09 @app
  @AC_US-30_AC4 @main @FOC-R47 @FOC-R49 @AD-24
  Scenario: US-30 AC4 (main)
    Given the Stint stand-in status shows a timer in state `paused`, paused by another app
    And task B is armed from 10:00 to 10:30
    When the fake clock reaches 10:00
    Then the entry of B is waiting

  @NAT-09 @app
  @AC_US-30_AC5 @main @FOC-R47 @FOC-R13 @AD-29
  Scenario: US-30 AC5 (main)
    Given a classic Pomodoro is running in the Stint stand-in
    And task B is armed from 10:00 to 10:30
    When the fake clock reaches 10:00
    Then the entry of B is waiting
    And the Stint stand-in receives no stop request

  @NAT-09 @app
  @AC_US-30_AC6 @corner @FOC-R47 @AD-28 @V4
  Scenario: US-30 AC6 (corner)
    Given no timer runs in the Stint stand-in
    And task A was armed at 08:00 and task B at 08:10, both for the slot from 10:00 to 10:30
    When the fake clock reaches 10:00
    Then the first start request is for A
    And after the Stint stand-in accepts it, the Stint stand-in receives no start request for B while the timer of A runs
    And the entry of B is waiting

  @negative @NAT-15 @NAT-09
  @AC_US-30_AC7 @corner @FOC-R59 @FOC-R47 @AD-27 @I2
  Scenario: US-30 AC7 (corner)
    Given the Stint stand-in status shows no timer, yet the stand-in runs one that Quadrant does not know of and refuses a second start with exit 2 and the message "a timer is already running"
    And the clock reads 10:05 and task B is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of B>`
    Then the command exits 7
    And stderr shows the message "a timer is already running" (the cleaning of ARCHITECTURE 5.6 changes nothing in it)
    And `focus day --json` shows the entry of B with `arm` waiting

  @NAT-09 @app
  @AC_US-30_AC8 @corner @FOC-R47 @AD-24
  Scenario: US-30 AC8 (corner)
    Given the Stint stand-in status shows `running` with `ends` 6 seconds before the clock
    And task B is armed from 10:00 to 10:30
    When the fake clock reaches 10:00
    Then the timer counts as ended
    And the Stint stand-in receives a start request for B

  @negative @NAT-15 @NAT-09
  @AC_US-30_AC9 @corner @FOC-R59 @FOC-R47 @FOC-R97 @AD-27 @I2
  Scenario: US-30 AC9 (corner)
    Given the Stint stand-in status shows a timer running, started by another app, and refuses a second start with exit 2 and the message "a timer is already running"
    And the clock reads 10:05 and task B is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of B>`
    Then the Stint stand-in receives one start request for B
    And the command exits 7 and stderr shows the message "a timer is already running"
    And stdout shows the `done.waiting` text
    And `focus day --json` shows the entry of B with `arm` waiting

  @NAT-15 @NAT-09 @app
  @AC_US-30_AC10 @corner @FOC-R47 @AD-24
  Scenario: US-30 AC10 (corner)
    Given the Stint stand-in status shows `paused` with `updated` 11 minutes before the clock, and no Stint process runs
    And task B is armed from 10:00 to 10:30
    When the fake clock reaches 10:00
    Then the timer counts as no timer and the Stint stand-in receives one start request for B
    And a sticky notice of kind `stintStatusStale` is raised
    And `focus day --json` shows the entry of B with `arm` running
