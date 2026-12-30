# Generated from US-48.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-48 @P2
Feature: US-48 [macOS] See how many tasks the horizon hides, and show them
  As a Quadrant user,
  I want to see how many later tasks are hidden and show them with one click, without changing my settings,
  so that nothing disappears without me knowing.

  @AC_US-48_AC1 @main @FOC-R20 @D39 @FLOW.03
  Scenario: US-48 AC1 (main)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next month
    And board A holds two tasks due after 20 Jan 2027
    When Barry opens the matrix of board A
    Then the hidden-count line shows 2 hidden tasks

  @AC_US-48_AC2 @main @FOC-R20
  Scenario: US-48 AC2 (main)
    Given the matrix shows the hidden-count line with 2 hidden tasks
    When Barry clicks the hidden-count line
    Then the matrix shows the two later tasks

  @AC_US-48_AC3 @main @FOC-R20 @I4
  Scenario: US-48 AC3 (main)
    Given Barry used the quick switch and the matrix shows the later tasks
    When the app restarts
    Then the two later tasks are hidden again
    And the settings file holds the horizon next month

  @AC_US-48_AC4 @main @FOC-R20
  Scenario: US-48 AC4 (main)
    Given Barry used the quick switch and the matrix shows the later tasks
    When Barry switches back
    Then the two later tasks are hidden again

  @AC_US-48_AC5 @main @FOC-R20 @FOC-R08 @C55 @D55
  Scenario: US-48 AC5 (main)
    Given the clock reads 21 Dec 2026 10:00
    And one urgent task is due on 22 Dec, one urgent task has no date and one low task is due on 22 Dec
    When Barry opens the home view
    Then the hidden-count line shows 2 hidden tasks

  @AC_US-48_AC6 @corner @FOC-R21
  Scenario: US-48 AC6 (corner)
    Given the clock reads 20 Dec 2026 23:59, the horizon is next month and a task is due on 20 Jan 2027
    When the clock moves to 21 Dec 2026 00:00
    Then the task shows in the matrix
    And the hidden count is one lower

  @AC_US-48_AC7 @corner @FOC-R18
  Scenario: US-48 AC7 (corner)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next week
    And tasks are due on 28 Dec and on 29 Dec
    When Barry opens the matrix
    Then the task due on 28 Dec is shown and the hidden-count line shows 1

  @AC_US-48_AC8 @corner @FOC-R18 @FOC-R20 @C55
  Scenario: US-48 AC8 (corner)
    Given the horizon is all
    When Barry opens the matrix of a board with tasks due years ahead
    Then every task is shown
    And no hidden-count line is shown
