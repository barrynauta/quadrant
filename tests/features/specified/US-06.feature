# Generated from US-06.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-06 @P2
Feature: US-06 [macOS] Change a date in place
  As a Quadrant user,
  I want to change or clear a task's date right where I see it, in the matrix or in the item view,
  so that I can reschedule without leaving the view.

  @ui
  @AC_US-06_AC1 @main @FOC-R16 @FLOW.03
  Scenario: US-06 AC1 (main)
    Given the clock reads 21 Dec 2026 10:00
    And the urgent quadrant shows a task due on 23 Dec above a task due on 24 Dec
    When Barry picks 22 Dec in the in-place date picker of the task due on 24 Dec
    Then the task moves to the top of the urgent quadrant within 200 ms
    And it shows the saving state until the save is confirmed
    And after the save the board file holds 22 Dec as its date

  @ui
  @AC_US-06_AC2 @main @FOC-R16
  Scenario: US-06 AC2 (main)
    Given the urgent quadrant shows a task due on 22 Dec above a task without a date
    When Barry clears the date of the task due on 22 Dec
    Then the task is listed after the task without a date that was already there
    And after the save the board file holds no date on that task

  @ui
  @AC_US-06_AC3 @main @FOC-R16 @FOC-R26
  Scenario: US-06 AC3 (main)
    Given the item view of a task due on 24 Dec is open
    When Barry picks 22 Dec in the date picker of the item view
    Then after the save the board file holds 22 Dec as its date
    And the matrix lists the task at its new place

  @ui
  @AC_US-06_AC4 @main @FOC-R86
  Scenario: US-06 AC4 (main)
    Given the KB write stand-in fails every write
    When Barry picks a new date for a task
    Then the task is not shown as saved
    And the failed-save error with a retry shows
    And the board file still holds the old date

  @ui
  @AC_US-06_AC5 @main @FOC-R86
  Scenario: US-06 AC5 (main)
    Given a date change failed and shows the failed-save error with a retry
    And the KB write stand-in now accepts writes
    When Barry chooses retry
    Then the board file holds the new date
    And the board file holds the task once

  @ui
  @AC_US-06_AC6 @main @FOC-R30 @FLOW.03
  Scenario: US-06 AC6 (main)
    Given the app read a task, and another program then changed that task's title in the board file
    When Barry picks a new date for that task
    Then the outside change stays in the board file and the new date is not written
    And the outside-change notice names the task and the writer
    And the view shows the stored date

  @ui
  @AC_US-06_AC7 @corner @FOC-R18 @FOC-R20
  Scenario: US-06 AC7 (corner)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next month
    When Barry picks 1 Mar 2027 for a task
    Then the task leaves the quadrant
    And the hidden-count line shows one more hidden task

  @ui
  @AC_US-06_AC8 @corner @FOC-R09
  Scenario: US-06 AC8 (corner)
    Given the clock reads 21 Dec 2026 10:00
    When Barry picks 20 Dec for a task
    Then the task shows the overdue marker

  @ui
  @AC_US-06_AC9 @corner @FOC-R86 @D45
  Scenario: US-06 AC9 (corner)
    Given the KB write stand-in does not answer within 10 seconds
    When Barry picks a new date for a task
    Then the failed-save error with a retry shows
    And the board file still holds the old date

  @ui
  @AC_US-06_AC10 @corner @FOC-R86 @D45
  Scenario: US-06 AC10 (corner)
    Given a first try stored the new date but its answer was lost, and the failed-save error with a retry shows
    When Barry chooses retry
    Then the date shows as saved
    And no outside-change notice shows
