# Generated from US-09.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-09 @P1
Feature: US-09 [macOS] See and edit everything about a task
  As a Quadrant user,
  I want one item view where I see and change everything about a task, including its state and its subtasks,
  so that all information about a task is in one place.

  @ui
  @AC_US-09_AC1 @main @FOC-R26 @FOC-R01 @FOC-R04
  Scenario: US-09 AC1 (main)
    Given a task has a title, a description, a date, the state open, board A, the urgent quadrant, a duration of 45 minutes, two notes, two links, two subtasks and the added date 1 Dec 2026
    When Barry opens the item view of the task
    Then the item view shows every one of these fields
    And the added date cannot be edited

  @ui
  @AC_US-09_AC2 @main @FOC-R26
  Scenario: US-09 AC2 (main)
    Given the item view shows a task with two open subtasks
    When Barry ticks the first subtask
    Then after the save the board file holds the first subtask done and the second open

  @ui
  @AC_US-09_AC3 @main @FOC-R03 @FOC-R26
  Scenario: US-09 AC3 (main)
    Given the item view shows an open task
    When Barry sets the state to in progress
    Then after the save the board file holds the task in progress
    And the matrix shows the in-progress marker on the task

  @ui
  @AC_US-09_AC4 @main @FOC-R03 @FOC-R23
  Scenario: US-09 AC4 (main)
    Given the clock reads 21 Dec 2026 10:00 and the item view shows an open task
    When Barry sets the state to done
    Then the task is completed with the completion time 21 Dec 2026 10:00
    And it leaves the matrix

  @ui
  @AC_US-09_AC5 @main @FOC-R26
  Scenario: US-09 AC5 (main)
    Given the item view shows a task of board A with id `k3m9q2x7ab`
    When Barry moves the task to board B
    Then after the save the task with id `k3m9q2x7ab` is in the file of board B and not in the file of board A

  @ui
  @AC_US-09_AC6 @main @FOC-R26 @FOC-R98
  Scenario: US-09 AC6 (main)
    Given the backend holds boards A, B and C, board C is unticked, and the item view shows a task of board A
    When Barry opens the board choice of the item view
    Then board B is offered and board C is not

  @ui
  @AC_US-09_AC7 @main @FOC-R26 @FOC-R23
  Scenario: US-09 AC7 (main)
    Given the item view shows a task
    When Barry looks for a way to delete the task
    Then the item view offers no delete action

  @ui
  @AC_US-09_AC8 @main @FOC-R04
  Scenario: US-09 AC8 (main)
    Given a task has no added date
    When Barry opens its item view
    Then no added date is shown

  @ui
  @AC_US-09_AC9 @main @FOC-R95
  Scenario: US-09 AC9 (main)
    Given Barry typed a new description in the item view and has not saved it
    When Barry closes the popover and opens it again
    Then the item view shows his unsaved description
    And the board file still holds the old description

  @ui
  @AC_US-09_AC10 @main @FOC-R94 @AD-19
  Scenario: US-09 AC10 (main)
    Given the item view shows a task
    When Barry saves a title of 201 characters
    Then the refusal names the title field
    And nothing is written to the board file

  @ui
  @AC_US-09_AC11 @corner @FOC-R94 @AD-19
  Scenario: US-09 AC11 (corner)
    Given the item view shows a task
    When Barry saves a description of 4,000 characters
    Then the description is stored in full

  @ui
  @AC_US-09_AC12 @corner @FOC-R94 @AD-19
  Scenario: US-09 AC12 (corner)
    Given the item view shows a task
    When Barry saves a description of 4,001 characters
    Then the refusal names the description field
    And nothing is written to the board file
    And the typed value stays in the field

  @ui
  @AC_US-09_AC13 @corner @FOC-R94 @AD-19
  Scenario: US-09 AC13 (corner)
    Given the item view shows a task
    When Barry pastes a title that holds a line break and saves
    Then the refusal names the title field
    And the board file holds no new task line

  @ui
  @AC_US-09_AC14 @corner @FOC-R94 @AD-19
  Scenario: US-09 AC14 (corner)
    Given the item view shows a task
    When Barry adds the link `file:///etc/hosts` and saves
    Then the refusal names the links field
    And nothing is written to the board file

  @ui
  @AC_US-09_AC15 @corner @FOC-R30 @FOC-R95
  Scenario: US-09 AC15 (corner)
    Given Barry is typing a new title for a task in the item view
    When another program changes the same task in the board file
    Then his typed title is kept on screen
    And the app offers him the choice between his version and the outside version

  @ui
  @AC_US-09_AC16 @corner @FOC-R02
  Scenario: US-09 AC16 (corner)
    Given a task has no id yet
    When Barry opens its item view
    Then the actions that need an id, such as sending to Claude Code, are not offered

  @ui
  @AC_US-09_AC17 @corner @FOC-R30 @FOC-R95 @AD-07
  Scenario: US-09 AC17 (corner)
    Given Barry typed a new title for a task in the item view, another program then changed the same task, and the app offers the choice between his version and the outside version
    When Barry chooses his version
    Then the board file holds his title, written with a fresh base hash
    And the outside change to the other fields of the task stays in the board file

  @ui
  @AC_US-09_AC18 @corner @FOC-R30 @FOC-R95
  Scenario: US-09 AC18 (corner)
    Given Barry typed a new title for a task in the item view, another program then changed the same task, and the app offers the choice between his version and the outside version
    When Barry chooses the outside version
    Then the title field shows the stored title
    And the board file is unchanged

  @ui
  @AC_US-09_AC19 @main @FOC-R26 @FOC-R95 @V6
  Scenario: US-09 AC19 (main)
    Given the item view shows a task with the title "Renew the card"
    When Barry types "Renew the library card" in the title field and presses Return
    Then after the save the board file holds the title "Renew the library card"
    And the unsaved marker is not shown

  @ui
  @AC_US-09_AC20 @main @FOC-R95 @FOC-R82 @V6
  Scenario: US-09 AC20 (main)
    Given the item view shows a task
    When Barry types in the notes field and has not pressed Return
    Then the item view shows the unsaved marker as text or an icon, not as colour alone
    And nothing is written to the board file

  @ui
  @AC_US-09_AC21 @main @FOC-R95 @V6
  Scenario: US-09 AC21 (main)
    Given Barry typed a new title in the item view and has not pressed Return
    When Barry presses Escape
    Then the title field shows the stored title
    And the unsaved marker is not shown and nothing is written to the board file

  @ui
  @AC_US-09_AC22 @corner @FOC-R26 @V6
  Scenario: US-09 AC22 (corner)
    Given the item view shows a task with a description
    When Barry types a new line in the description and presses Cmd-Return
    Then after the save the board file holds the new description

  @ui
  @AC_US-09_AC23 @corner @FOC-R26 @V6
  Scenario: US-09 AC23 (corner)
    Given the item view shows a task without a duration
    When Barry sets the duration to 45 minutes
    Then the duration is saved at once, without Return
    And no unsaved marker is shown

  @ui
  @AC_US-09_AC24 @main @FOC-R26 @FOC-R01 @FOC-R94 @FLOW.03
  Scenario: US-09 AC24 (main)
    Given the item view shows a task with the link `https://example.org/a`
    When Barry edits that link in place to `https://example.org/b` and presses Return
    Then after the save the board file holds the link `https://example.org/b` and not `https://example.org/a`
    And the same edit in place works for a note and for a subtask text, and Escape cancels the edit

  @ui
  @AC_US-09_AC25 @main @FOC-R26 @FOC-R01 @FLOW.03 @FOC-R82
  Scenario: US-09 AC25 (main)
    Given the item view shows a task with two subtasks, two links and two notes
    When Barry presses the remove button of the second subtask, of the second link and of the second note, named by the texts `item.removeSubtask`, `item.removeLink` and `item.removeNote`
    Then after the save the board file holds one subtask, one link and one note
    And each remove button has an accessible name that names its entry
