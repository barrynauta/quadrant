# Generated from US-58.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-58 @P2
Feature: US-58 [macOS] Add and delete a board
  As a Quadrant user,
  I want to add a board and delete one I no longer use, in the settings,
  so that I can keep my boards in order without leaving the app.

  @AC_US-58_AC1 @main @FOC-R102 @FLOW.11 @AD-49 @D60
  Scenario: US-58 AC1 (main)
    Given the folder backend holds the boards "Work" and "Personal"
    When Barry types "Music" as a new board in settings and clicks "Add board"
    Then the folder holds an empty `Music.md`
    And the board "Music" is offered in the matrix and in the capture box

  @AC_US-58_AC2 @main @FOC-R102 @AD-49 @D60
  Scenario: US-58 AC2 (main)
    Given the board "Music" holds no open task and 3 done tasks
    When Barry clicks its delete button and confirms
    Then no view offers the board "Music"
    And its board file and done file are in the folder `_archive`
    And the notice `notice.boardDeleted` names it

  @AC_US-58_AC3 @main @FOC-R102 @D60
  Scenario: US-58 AC3 (main)
    Given the board "Work" holds 2 open tasks
    When Barry opens the boards in settings
    Then its delete button cannot be used
    And the line says that 2 open to-dos are left

  @AC_US-58_AC4 @main @FOC-R102 @D60
  Scenario: US-58 AC4 (main)
    Given the confirmation for deleting the board "Music" shows
    When Barry cancels it
    Then the board "Music" and its files are unchanged

  @AC_US-58_AC5 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-58 AC5 (corner)
    Given the board "Work" exists
    When Barry adds a board with the title "work"
    Then the title is refused with one line that says why
    And no file is added or changed

  @AC_US-58_AC6 @corner @FOC-R102 @D60
  Scenario: US-58 AC6 (corner)
    Given "Work" is the only board and holds no open task
    When Barry opens the boards in settings
    Then its delete button cannot be used and the line `settings.boards.last` shows

  @AC_US-58_AC7 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-58 AC7 (corner)
    Given the confirmation for deleting the board "Music" shows
    And another program adds an open task to the board
    When Barry confirms
    Then the board is not deleted
    And one line says why

  @AC_US-58_AC8 @corner @FOC-R102 @I5 @D60
  Scenario: US-58 AC8 (corner)
    Given the KB backend is active and the KB write command does not know the request to add a board
    When Barry adds a board
    Then one line says that nothing was changed and why
    And `boards.json` is unchanged
