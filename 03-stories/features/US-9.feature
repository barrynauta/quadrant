# Generated from US-09.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-9 @P1
Feature: US-9 [macOS] See and edit everything about a task
  As a Quadrant user,
  I want one item view where I see and change everything about a task, including its state and its subtasks,
  so that all information about a task is in one place.

  @AC_US-9_AC1 @main @FOC-R26 @FOC-R01 @FOC-R04
  Scenario: US-9 AC1 (main)
    Given a task has a title, a description, a date, the state open, board A, the urgent quadrant, a duration of 45 minutes, two notes, two links, two subtasks and the added date 1 Dec 2026
    When Barry opens the item view of the task
    Then the item view shows every one of these fields
    And the added date cannot be edited

  @AC_US-9_AC2 @main @FOC-R26
  Scenario: US-9 AC2 (main)
    Given the item view shows a task with two open subtasks
    When Barry ticks the first subtask
    Then after the save the board file holds the first subtask done and the second open

  @AC_US-9_AC3 @main @FOC-R03 @FOC-R26
  Scenario: US-9 AC3 (main)
    Given the item view shows an open task
    When Barry sets the state to in progress
    Then after the save the board file holds the task in progress
    And the matrix shows the in-progress marker on the task

  @AC_US-9_AC4 @main @FOC-R03 @FOC-R23
  Scenario: US-9 AC4 (main)
    Given the clock reads 21 Dec 2026 10:00 and the item view shows an open task
    When Barry sets the state to done
    Then the task is completed with the completion time 21 Dec 2026 10:00
    And it leaves the matrix

  @AC_US-9_AC5 @main @FOC-R26
  Scenario: US-9 AC5 (main)
    Given the item view shows a task of board A with id `k3m9q2x7ab`
    When Barry moves the task to board B
    Then after the save the task with id `k3m9q2x7ab` is in the file of board B and not in the file of board A

  @AC_US-9_AC6 @main @FOC-R26 @FOC-R98
  Scenario: US-9 AC6 (main)
    Given the backend holds boards A, B and C, board C is unticked, and the item view shows a task of board A
    When Barry opens the board choice of the item view
    Then board B is offered and board C is not

  @AC_US-9_AC7 @main @FOC-R26 @FOC-R23
  Scenario: US-9 AC7 (main)
    Given the item view shows a task
    When Barry looks for a way to delete the task
    Then the item view offers no delete action

  @AC_US-9_AC8 @main @FOC-R04
  Scenario: US-9 AC8 (main)
    Given a task has no added date
    When Barry opens its item view
    Then no added date is shown

  @AC_US-9_AC9 @main @FOC-R95
  Scenario: US-9 AC9 (main)
    Given Barry typed a new description in the item view and has not saved it
    When Barry closes the popover and opens it again
    Then the item view shows his unsaved description
    And the board file still holds the old description

  @AC_US-9_AC10 @main @FOC-R94 @AD-19
  Scenario: US-9 AC10 (main)
    Given the item view shows a task
    When Barry saves a title of 201 characters
    Then the refusal names the title field
    And nothing is written to the board file

  @AC_US-9_AC11 @corner @FOC-R94 @AD-19
  Scenario: US-9 AC11 (corner)
    Given the item view shows a task
    When Barry saves a description of 4,000 characters
    Then the description is stored in full

  @AC_US-9_AC12 @corner @FOC-R94 @AD-19
  Scenario: US-9 AC12 (corner)
    Given the item view shows a task
    When Barry saves a description of 4,001 characters
    Then the refusal names the description field
    And nothing is written to the board file

  @AC_US-9_AC13 @corner @FOC-R94 @AD-19
  Scenario: US-9 AC13 (corner)
    Given the item view shows a task
    When Barry pastes a title that holds a line break and saves
    Then the refusal names the title field
    And the board file holds no new task line

  @AC_US-9_AC14 @corner @FOC-R94 @AD-19
  Scenario: US-9 AC14 (corner)
    Given the item view shows a task
    When Barry adds the link `file:///etc/hosts` and saves
    Then the refusal names the links field
    And nothing is written to the board file

  @AC_US-9_AC15 @corner @FOC-R30 @FOC-R95
  Scenario: US-9 AC15 (corner)
    Given Barry is typing a new title for a task in the item view
    When another program changes the same task in the board file
    Then his typed title is kept on screen
    And the app offers him the choice between his version and the outside version

  @AC_US-9_AC16 @corner @FOC-R02
  Scenario: US-9 AC16 (corner)
    Given a task has no id yet
    When Barry opens its item view
    Then the actions that need an id, such as sending to Claude Code, are not offered
