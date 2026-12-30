# Generated from US-26.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-26 @P2
Feature: US-26 [macOS] Capture a task from anywhere
  As a Quadrant user,
  I want a global shortcut that opens a small box where I type a task and press Enter to save it,
  so that capturing takes seconds.

  @AC_US-26_AC1 @main @FOC-R56 @FOC-R67 @FLOW.02
  Scenario: US-26 AC1 (main)
    Given the app runs and the default board is A
    When Barry presses the capture hotkey
    Then the capture box is ready within 1 second
    And it shows board A as the board it will use

  @AC_US-26_AC2 @main @FOC-R56 @FOC-R67 @FOC-R02 @FOC-R04
  Scenario: US-26 AC2 (main)
    Given the clock reads 21 Dec 2026 10:00, the default board is A and the default quadrant is urgent
    And the capture box is open
    When Barry types a title and presses Enter
    Then within 2 seconds board A holds the task in the urgent quadrant, with a block id of the form `^t-20261221-xxxx` and the added date 21 Dec 2026
    And the capture box closes

  @AC_US-26_AC3 @main @FOC-R56
  Scenario: US-26 AC3 (main)
    Given the capture box holds a title, board B, the date 23 Dec and 45 minutes
    When Barry presses Enter
    Then board B holds the task with the date 23 Dec and a duration of 45 minutes

  @AC_US-26_AC4 @main @FOC-R56
  Scenario: US-26 AC4 (main)
    Given the capture box is open with an empty title
    When Barry presses Enter
    Then nothing is saved

  @AC_US-26_AC5 @main @FOC-R56 @FOC-R98
  Scenario: US-26 AC5 (main)
    Given the default board A is unticked and board B is the first shown board
    When Barry presses the capture hotkey
    Then the capture box shows board B and the unsorted quadrant
    And it shows the default-board-not-available line

  @AC_US-26_AC6 @main @FOC-R56 @FOC-R98
  Scenario: US-26 AC6 (main)
    Given every board is unticked and the capture box holds a title
    When Barry presses Enter
    Then nothing is saved
    And the capture box shows the no-boards-shown line with a link to the board setting

  @AC_US-26_AC7 @main @FOC-R86
  Scenario: US-26 AC7 (main)
    Given the KB write stand-in fails every write
    When Barry captures a task
    Then the task is not shown as saved
    And the failed-save error with a retry shows and the typed task is kept

  @AC_US-26_AC8 @main @FOC-R56 @FOC-R98
  Scenario: US-26 AC8 (main)
    Given board C is unticked
    When Barry opens the board choice of the capture box
    Then board C is not offered

  @AC_US-26_AC9 @corner @FOC-R86 @AD-05
  Scenario: US-26 AC9 (corner)
    Given a first try stored the captured task but its answer was lost
    When Barry chooses retry
    Then board A holds the task once

  @AC_US-26_AC10 @corner @FOC-R94 @AD-19
  Scenario: US-26 AC10 (corner)
    Given the capture box is open
    When Barry enters a title of 201 characters and presses Enter
    Then the refusal names the title field
    And nothing is saved
    And the typed value stays in the field

  @AC_US-26_AC11 @corner @FOC-R94 @AD-19
  Scenario: US-26 AC11 (corner)
    Given the capture box is open
    When Barry pastes a title with a line break and presses Enter
    Then the refusal names the title field
    And the board file holds no new task line

  @AC_US-26_AC12 @corner @FOC-R94
  Scenario: US-26 AC12 (corner)
    Given the default quadrant is urgent and the capture box is open
    When Barry saves the title "call #low supplier"
    Then the stored task is in the urgent quadrant

  @AC_US-26_AC13 @corner @FOC-R34
  Scenario: US-26 AC13 (corner)
    Given the KB write stand-in changes the text of the write as the KB's write gate would
    When Barry captures a task
    Then the gate-changed notice shows the stored text

  @AC_US-26_AC14 @corner @FOC-R34 @FOC-R86
  Scenario: US-26 AC14 (corner)
    Given the KB write stand-in quarantines the write
    When Barry captures a task
    Then the task is not shown as saved
    And the retry is not offered until Barry edits the text

  @AC_US-26_AC15 @corner @AD-31
  Scenario: US-26 AC15 (corner)
    Given another app holds the capture hotkey when Quadrant launches
    When Quadrant launches
    Then the hotkey-not-registered notice shows
    And settings show the hotkey line with the reason

  @AC_US-26_AC16 @corner @FOC-R34 @FOC-R86 @FOC-R92
  Scenario: US-26 AC16 (corner)
    Given the KB write stand-in quarantines the write
    When Barry captures the task "Call the dentist"
    Then no file under the state folder, the cache or the log holds the text "Call the dentist"

  @AC_US-26_AC17 @corner @FOC-R56
  Scenario: US-26 AC17 (corner)
    Given another app is in front and the capture box is open with a typed title
    When Barry presses Escape
    Then the capture box closes and nothing is saved
    And the app that was in front has the focus again

  @AC_US-26_AC18 @corner @FOC-R56 @FOC-R82
  Scenario: US-26 AC18 (corner)
    Given the capture box is open with a typed title
    When Barry clicks the close button
    Then the capture box closes and nothing is saved
