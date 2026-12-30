# Generated from US-01.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-01 @P1
Feature: US-01 [macOS] See what matters across my boards
  As a Quadrant user,
  I want to see the urgent and important tasks of all my shown boards in one home view,
  so that I see what matters first.

  @ui
  @AC_US-01_AC1 @main @FOC-R08 @FOC-R98 @FLOW.03
  Scenario: US-01 AC1 (main)
    Given the test backend holds the shown boards A and B, and the home quadrants are the default urgent and important
    And board A holds one urgent, one important and one low task, and board B holds one urgent task
    When Barry opens the home view
    Then the home view lists the three urgent and important tasks and not the low task
    And each task shows the name of its board

  @ui
  @AC_US-01_AC2 @main @FOC-R09 @FLOW.03
  Scenario: US-01 AC2 (main)
    Given the clock reads 21 Dec 2026 10:00
    And the home tasks are due on 23 Dec, on 22 Dec and on no date
    When Barry opens the home view
    Then the tasks are listed in the order 22 Dec, 23 Dec, then the task without a date

  @ui
  @AC_US-01_AC3 @main @FOC-R09 @FOC-R82
  Scenario: US-01 AC3 (main)
    Given the clock reads 21 Dec 2026 10:00
    And an urgent task is due on 20 Dec
    When Barry opens the home view
    Then the task shows the marker `icon.overdue` in `color.overdue`
    And VoiceOver reads the overdue marker with the task

  @ui
  @AC_US-01_AC4 @main @FOC-R08 @FOC-R63
  Scenario: US-01 AC4 (main)
    Given the home quadrant setting holds only the follow-up quadrant
    And each shown board holds urgent, important and follow-up tasks
    When Barry opens the home view
    Then only the follow-up tasks are listed

  @ui @manual
  @AC_US-01_AC5 @main @FOC-R10 @FOC-R11 @FOC-R12 @needs_US-02
  Scenario: US-01 AC5 (main)
    Given no shown board holds an urgent or important task
    And the weather and the photo of the day are available
    When Barry opens the home view
    Then the home view shows the weather, the photo and the nothing-urgent line

  @ui
  @AC_US-01_AC6 @main @FOC-R10 @FOC-R20 @D39 @needs_US-28 @needs_US-48
  Scenario: US-01 AC6 (main)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next month
    And the only urgent task is due on 1 Mar 2027
    When Barry opens the home view
    Then the hidden-count line shows 1 hidden task
    And the nothing-urgent line is not shown

  @ui
  @AC_US-01_AC7 @main @FOC-R03 @FOC-R09
  Scenario: US-01 AC7 (main)
    Given an urgent task in progress is due on 23 Dec and an open urgent task is due on 22 Dec
    When Barry opens the home view
    Then the task in progress shows the in-progress marker
    And it is listed after the open task of 22 Dec, sorted by its date as an open task

  @ui
  @AC_US-01_AC8 @corner @FOC-R09 @AD-21
  Scenario: US-01 AC8 (corner)
    Given the clock reads 21 Dec 2026 23:59 and the home view shows an urgent task due on 21 Dec without the overdue marker
    When the clock moves to 22 Dec 2026 00:00
    Then the task shows the overdue marker without any action from Barry

  @ui @manual
  @AC_US-01_AC9 @corner @FOC-R09 @FOC-R71
  Scenario: US-01 AC9 (corner)
    Given the clock reads 21 Dec 2026 23:30 in Brussels and an urgent task is due on 21 Dec
    When the time zone of the Mac changes to one where the local date is 22 Dec
    Then the task shows the overdue marker

  @ui @manual
  @AC_US-01_AC10 @corner @FOC-R09 @AD-21
  Scenario: US-01 AC10 (corner)
    Given the Mac sleeps from 21 Dec 2026 23:50 with an urgent task due on 21 Dec shown without the overdue marker
    When the Mac wakes at 22 Dec 2026 00:10
    Then the task shows the overdue marker

  @ui
  @AC_US-01_AC11 @corner @FOC-R09
  Scenario: US-01 AC11 (corner)
    Given board A comes before board B in `boards.json`
    And each holds one urgent task due on 22 Dec
    When Barry opens the home view
    Then the task of board A is listed before the task of board B

  @ui
  @AC_US-01_AC12 @corner @FOC-R98
  Scenario: US-01 AC12 (corner)
    Given board B is unticked in the board setting and holds an urgent task
    When Barry opens the home view
    Then no task of board B is listed

  @ui
  @AC_US-01_AC13 @corner @FOC-R98
  Scenario: US-01 AC13 (corner)
    Given every board is unticked in the board setting
    When Barry opens the home view
    Then the home view shows the no-boards-shown line with a link to the board setting
    And no task is listed
