# Generated from US-13.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-13 @P2
Feature: US-13 [macOS] Put a task on my day
  As a Quadrant user,
  I want to put a task on my day by dragging it onto a time, or with one menu choice,
  so that I can plan my day from my boards.

  @ui
  @AC_US-13_AC1 @main @FOC-R40 @FLOW.04
  Scenario: US-13 AC1 (main)
    Given the clock reads 09:05, the day is empty and a task has no duration
    When Barry chooses send-to-my-day on the task in the matrix
    Then the day view shows the task from 09:15 to 09:45
    And the board file is unchanged
    And the task in the matrix shows that it is on today's day with its start time

  @ui
  @AC_US-13_AC2 @main @FOC-R40
  Scenario: US-13 AC2 (main)
    Given the clock reads 09:05, the day is empty and a task has a duration of 45 minutes
    When Barry chooses send-to-my-day in the item view of the task
    Then the day view shows the task from 09:15 to 10:00
    And the task in the matrix shows that it is on today's day with its start time

  @ui @manual
  @AC_US-13_AC3 @main @FOC-R40
  Scenario: US-13 AC3 (main)
    Given a task has a duration of 60 minutes and today's day view shows 14:00 free
    When Barry drags the task from the matrix onto 14:00
    Then the day view shows the task from 14:00 to 15:00

  @ui
  @AC_US-13_AC4 @main @FOC-R40
  Scenario: US-13 AC4 (main)
    Given the clock reads 09:05 and a quick item runs from 09:15 to 09:45
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view shows the task from 09:45 to 10:15

  @ui
  @AC_US-13_AC5 @main @FOC-R40
  Scenario: US-13 AC5 (main)
    Given the clock reads 21 Dec 2026 10:00
    When Barry opens the day view
    Then it shows 21 Dec
    And the back and forward actions show 20 Dec and 22 Dec

  @ui
  @AC_US-13_AC6 @main @FOC-R40 @I4
  Scenario: US-13 AC6 (main)
    Given the write of the day plan fails
    When Barry chooses send-to-my-day on a task
    Then the task is not shown as placed
    And the failed-save error with a retry shows

  @ui
  @AC_US-13_AC7 @corner @FOC-R40 @FOC-R38
  Scenario: US-13 AC7 (corner)
    Given the clock reads 09:05, calendar inclusion is on and an event runs from 09:15 to 10:00
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view shows the task from 10:00 to 10:30

  @ui
  @AC_US-13_AC8 @corner @FOC-R40 @S7
  Scenario: US-13 AC8 (corner)
    Given the clock reads 09:05 and a task is on today's day from 11:00 to 11:30
    When Barry chooses send-to-my-day on that task
    Then the day holds one entry for the task, from 09:15 to 09:45

  @ui @manual
  @AC_US-13_AC9 @corner @AD-22
  Scenario: US-13 AC9 (corner)
    Given the day view shows 28 Mar 2027, when clocks in Brussels go forward at 02:00
    When Barry drags a task onto 02:15
    Then the task starts at 03:00

  @ui
  @AC_US-13_AC10 @corner @FOC-R98
  Scenario: US-13 AC10 (corner)
    Given a task of the unticked board B was put on today's day from the terminal
    When Barry opens the day view
    Then the task shows in its slot with the name of board B

  @ui
  @AC_US-13_AC11 @main @FOC-R96 @FOC-R85
  Scenario: US-13 AC11 (main)
    Given a task is armed on today's day from 14:00 to 14:30
    When Barry chooses the take-off-the-day menu item of the task in the day view
    Then the day view no longer shows the task
    And the board file is unchanged
    And the task is no longer armed

  @ui
  @AC_US-13_AC12 @corner @FOC-R96 @FOC-R85 @I6
  Scenario: US-13 AC12 (corner)
    Given the timer of a task on today's day runs in the Stint stand-in
    When Barry chooses the take-off-the-day menu item of the task
    Then the Stint stand-in receives one stop request
    And the day view no longer shows the task

  @ui
  @AC_US-13_AC13 @corner @FOC-R40 @AD-22 @C53
  Scenario: US-13 AC13 (corner)
    Given the clock reads 23:50 and today's day is empty
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view of today shows the task from 23:45, cut at midnight
    And the task is not placed on tomorrow

  @ui
  @AC_US-13_AC14 @corner @FOC-R40 @FOC-R43 @C53
  Scenario: US-13 AC14 (corner)
    Given the clock reads 09:05 and today's day has no free quarter hour left
    When Barry chooses send-to-my-day on a task without a duration
    Then the day view of today shows the task from 23:45, cut at midnight
    And the task shows the overlap marker
