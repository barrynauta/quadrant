# Generated from US-08.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-08 @P1
Feature: US-08 [macOS] Tick off a task and undo a mistake
  As a Quadrant user,
  I want to tick off a task with one click and bring it back from a Done view if I made a mistake,
  so that ticking off is easy and a mistaken tick can be undone.

  @ui
  @AC_US-08_AC1 @main @FOC-R23 @FLOW.06
  Scenario: US-08 AC1 (main)
    Given the clock reads 21 Dec 2026 10:00 and board A shows an open task
    When Barry clicks the done control of the task
    Then the task shows the saving state until the save is confirmed, then leaves the matrix
    And the stored task is done with the completion time 21 Dec 2026 10:00

  @ui
  @AC_US-08_AC2 @main @FOC-R24 @FOC-R22 @C51
  Scenario: US-08 AC2 (main)
    Given the clock reads 21 Dec 2026 10:00
    And the done file of board A holds task A1 completed on 20 Dec at 10:30 and task A2 completed on 20 Dec at 09:59
    And board A holds task A3, done, completed on 21 Dec at 09:00
    When Barry opens the Done view from the menu
    Then the Done view lists tasks A1 and A3
    And it does not list task A2

  @ui
  @AC_US-08_AC3 @main @FOC-R25 @FLOW.06
  Scenario: US-08 AC3 (main)
    Given the restore window is 24 hours and a task was completed on 20 Dec 2026 at 10:00
    And the clock reads 21 Dec 2026 10:00
    When Barry restores the task in the Done view
    Then the task is back on its board as an open task and is no longer in the done file
    And it shows again in the matrix

  @ui
  @AC_US-08_AC4 @main @FOC-R25 @C51
  Scenario: US-08 AC4 (main)
    Given the restore window is 24 hours and the Done view shows a task completed on 20 Dec 2026 at 10:00
    When the clock moves to 21 Dec 2026 10:01
    Then the restore action is no longer offered for that task

  @ui
  @AC_US-08_AC5 @main @FOC-R86
  Scenario: US-08 AC5 (main)
    Given the KB write stand-in fails every write
    When Barry clicks the done control of a task
    Then the task stays in the matrix and is not shown as done
    And the failed-save error with a retry shows

  @ui
  @AC_US-08_AC6 @main @FOC-R25
  Scenario: US-08 AC6 (main)
    Given the Done view shows a task of board C, and board C no longer exists in the backend
    When Barry restores the task
    Then the restore is refused with the board-gone message
    And the task stays in the done file

  @ui
  @AC_US-08_AC7 @main @FOC-R22 @needs_US-28
  Scenario: US-08 AC7 (main)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next month
    And a task due on 1 Mar 2027 was completed at 09:00
    When Barry opens the Done view
    Then the task is listed

  @ui
  @AC_US-08_AC8 @corner @FOC-R30 @FLOW.06
  Scenario: US-08 AC8 (corner)
    Given the Done view shows a completed task, and another program then changed that task
    When Barry restores the task
    Then the outside change stays and the restore is not written
    And the outside-change notice names the task and the writer

  @ui
  @AC_US-08_AC9 @corner @FOC-R25 @FOC-R02
  Scenario: US-08 AC9 (corner)
    Given an interrupted archive left a completed task both on its board and in its done file, with one id
    When Barry opens the Done view
    Then the task is listed once

  @ui
  @AC_US-08_AC10 @corner @FOC-R40 @FOC-R85 @needs_US-13 @needs_US-17
  Scenario: US-08 AC10 (corner)
    Given a task is armed on today's day
    When Barry clicks the done control of the task
    Then the day view shows the task marked done in its slot
    And the task is no longer armed

  @ui
  @AC_US-08_AC11 @corner @FOC-R98
  Scenario: US-08 AC11 (corner)
    Given board B is unticked and a task of board B was completed an hour ago
    When Barry opens the Done view
    Then the task of board B is not listed

  @ui @manual
  @AC_US-08_AC12 @corner @FOC-R34 @I5 @AD-07
  Scenario: US-08 AC12 (corner)
    Given the KB backend is active and the file-write recorder of ARCHITECTURE 6.5 runs
    When Barry clicks the done control of a task
    Then the KB write stand-in receives one request with the source app
    And the app process writes no file in the KB folder
