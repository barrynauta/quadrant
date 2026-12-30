# Generated from US-55.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-55 @P2
Feature: US-55 [macOS] Start focus now on a task
  As a Quadrant user,
  I want to start a focus timer for the task in front of me with one click,
  so that I can begin without planning it first.

  @AC_US-55_AC1 @main @FOC-R99 @I6 @D55
  Scenario: US-55 AC1 (main)
    Given the clock reads 10:00, the Pomodoro is 25 and 5 minutes, and the Stint stand-in plays contract v2
    When Barry chooses "Start focus now" in the menu of a task
    Then the Stint stand-in receives one start request with focus until 10:25 and a break until 10:30, with the id and the title of the task
    And the day plan is unchanged

  @AC_US-55_AC2 @main @FOC-R99 @D55
  Scenario: US-55 AC2 (main)
    Given the page of an open task shows
    When Barry clicks "Start focus now"
    Then the Stint stand-in receives one start request for that task

  @AC_US-55_AC3 @main @FOC-R99 @D55
  Scenario: US-55 AC3 (main)
    Given a task is on today's day at a later time
    When Barry chooses "Start focus now" in the menu of its block
    Then the Stint stand-in receives one start request for that task
    And its slot stays where it was

  @AC_US-55_AC4 @corner @FOC-R99 @FOC-R97 @D55
  Scenario: US-55 AC4 (corner)
    Given a timer runs and the Stint stand-in refuses a second start
    When Barry chooses "Start focus now" on a task
    Then the message of Stint shows, and the running timer goes on

  @AC_US-55_AC5 @corner @FOC-R99 @FOC-R97 @D55
  Scenario: US-55 AC5 (corner)
    Given Stint is not installed
    When Barry chooses "Start focus now" on a task
    Then the failed-request notice names the task

  @AC_US-55_AC6 @corner @FOC-R99 @D55
  Scenario: US-55 AC6 (corner)
    Given a task is done
    When Barry opens its page
    Then "Start focus now" is not offered
