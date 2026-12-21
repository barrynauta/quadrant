# Generated from US-13.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-13 @P2
Feature: US-13 [macOS] Put a task on my day
  As a Quadrant user,
  I want to put a task on my day by dragging it onto a time, or with one menu choice,
  so that I can plan my day from my boards.

  @AC_US-13_AC1 @main @FOC-R40 @FLOW.04
  Scenario: US-13 AC1 (main)
    Given the clock reads 09:05, the day is empty and a task has no duration
    When Barry chooses send-to-my-day on the task in the matrix
    Then the day view shows the task from 09:15 to 09:45
    And the board file is unchanged

  @AC_US-13_AC2 @main @FOC-R40
  Scenario: US-13 AC2 (main)
    Given the clock reads 09:05, the day is empty and a task has a duration of 45 minutes
    When Barry chooses send-to-my-day in the item view of the task
    Then the day view shows the task from 09:15 to 10:00

  @AC_US-13_AC3 @main @FOC-R40
  Scenario: US-13 AC3 (main)
    Given a task has a duration of 60 minutes and today's day view shows 14:00 free
    When Barry drags the task from the matrix onto 14:00
    Then the day view shows the task from 14:00 to 15:00

  @AC_US-13_AC4 @main @FOC-R40
  Scenario: US-13 AC4 (main)
    Given the clock reads 09:05 and a quick item runs from 09:15 to 09:45
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view shows the task from 09:45 to 10:15

  @AC_US-13_AC5 @main @FOC-R40
  Scenario: US-13 AC5 (main)
    Given the clock reads 21 Dec 2026 10:00
    When Barry opens the day view
    Then it shows 21 Dec
    And the back and forward actions show 20 Dec and 22 Dec

  @AC_US-13_AC6 @main @FOC-R40 @I4
  Scenario: US-13 AC6 (main)
    Given the write of the day plan fails
    When Barry chooses send-to-my-day on a task
    Then the task is not shown as placed
    And the failed-save error with a retry shows

  @AC_US-13_AC7 @corner @FOC-R40 @FOC-R38
  Scenario: US-13 AC7 (corner)
    Given the clock reads 09:05, calendar inclusion is on and an event runs from 09:15 to 10:00
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view shows the task from 10:00 to 10:30

  @AC_US-13_AC8 @corner @FOC-R40 @S7
  Scenario: US-13 AC8 (corner)
    Given the clock reads 09:05 and a task is on today's day from 11:00 to 11:30
    When Barry chooses send-to-my-day on that task
    Then the day holds one entry for the task, from 09:15 to 09:45

  @AC_US-13_AC9 @corner @AD-22
  Scenario: US-13 AC9 (corner)
    Given the day view shows 28 Mar 2027, when clocks in Brussels go forward at 02:00
    When Barry drags a task onto 02:15
    Then the task starts at 03:00

  @AC_US-13_AC10 @corner @FOC-R98
  Scenario: US-13 AC10 (corner)
    Given a task of the unticked board B was put on today's day from the terminal
    When Barry opens the day view
    Then the task shows in its slot with the name of board B
