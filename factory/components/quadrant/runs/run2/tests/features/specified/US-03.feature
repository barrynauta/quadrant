# Generated from US-03.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-03 @P2
Feature: US-03 [macOS] Start a classic Pomodoro with one click
  As a Quadrant user,
  I want to start a classic Pomodoro from the home view or the menu with one click, without picking a task,
  so that a focus timer is always one click away.

  @ui
  @AC_US-03_AC1 @main @FOC-R13 @AD-29 @I6
  Scenario: US-03 AC1 (main)
    Given the Stint stand-in is idle and the clock reads 10:00
    And the Pomodoro durations are the defaults of 25 and 5 minutes
    When Barry clicks the Pomodoro button on the home view
    Then the Stint stand-in receives one start request with focus until 10:25 and a break until 10:30, from Quadrant and without a task
    And the app shows the timer as a timer without a task

  @ui
  @AC_US-03_AC2 @main @FOC-R13
  Scenario: US-03 AC2 (main)
    Given the Stint stand-in is idle and the clock reads 10:00
    When Barry chooses the Pomodoro menu item
    Then the Stint stand-in receives one start request with focus until 10:25 and a break until 10:30

  @ui
  @AC_US-03_AC3 @main @FOC-R13 @FOC-R63
  Scenario: US-03 AC3 (main)
    Given the Pomodoro durations are set to 50 and 10 minutes and the clock reads 10:00
    When Barry clicks the Pomodoro button
    Then the start request has focus until 10:50 and a break until 11:00

  @ui
  @AC_US-03_AC4 @main @FOC-R13 @FOC-R49 @FOC-R97
  Scenario: US-03 AC4 (main)
    Given the Stint stand-in shows a running timer and refuses a start with its own message
    When Barry clicks the Pomodoro button
    Then the Stint stand-in receives the start request
    And the app shows Stint's refusal message (cleaned as ARCHITECTURE 5.6 says, otherwise as Stint worded it)
    And the running timer is left alone

  @ui @manual
  @AC_US-03_AC5 @main @FOC-R97 @FOC-R95
  Scenario: US-03 AC5 (main)
    Given Stint is not installed
    When Barry clicks the Pomodoro button
    Then the failed-request notice names what failed
    And the Stint-missing notice shows
    And one quiet system notification is sent

  @ui
  @AC_US-03_AC6 @corner @AD-24 @FOC-R97
  Scenario: US-03 AC6 (corner)
    Given the Stint stand-in does not answer within 3 seconds
    And its status then shows a timer from Quadrant started at the request time
    When Barry clicks the Pomodoro button
    Then the app shows that timer as the running timer without a task
    And no notice is shown

  @ui
  @AC_US-03_AC7 @corner @AD-24 @FOC-R97
  Scenario: US-03 AC7 (corner)
    Given the Stint stand-in does not answer within 3 seconds and its status then shows no timer
    When Barry clicks the Pomodoro button
    Then the failed-request notice names what failed

  @ui
  @AC_US-03_AC8 @corner @AD-29 @I6
  Scenario: US-03 AC8 (corner)
    Given the Stint stand-in plays contract v1
    When Barry clicks the Pomodoro button
    Then the Stint stand-in receives one `start` request with `--until` at 10:25 and `--from quadrant`, and no `--focus`, `--break` or break end (2-V8)
