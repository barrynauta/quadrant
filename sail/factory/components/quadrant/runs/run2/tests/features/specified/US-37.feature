# Generated from US-37.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-37 @P1
Feature: US-37 [macOS] Get started on first run
  As a Quadrant user,
  I want the app to help me choose where my tasks live and which calendar to show the first time I open it,
  so that I get a working setup without knowing how the app is built.

  @ui
  @AC_US-37_AC1 @main @FOC-R35 @FLOW.01 @D35
  Scenario: US-37 AC1 (main)
    Given the Mac has no Quadrant settings
    And Barry picked a test KB folder whose `boards.json` lists two invented boards
    When Barry confirms the KB backend
    Then the matrix shows the two boards
    And the settings hold the KB backend with that folder

  @ui @wip
  @AC_US-37_AC2 @main @FOC-R35
  Scenario: US-37 AC2 (main)
    Given the Mac has no Quadrant settings
    When Barry picks a folder without `boards.json`
    Then the refusal shows with the choice to pick again or to use the iCloud Drive folder

  @ui
  @AC_US-37_AC3 @main @FOC-R35
  Scenario: US-37 AC3 (main)
    Given the first-run screen shows the folder picker
    When Barry cancels the picker
    Then the first-run screen stays as it was
    And no settings are written

  @ui @wip
  @AC_US-37_AC4 @main @FOC-R35 @FOC-R33 @needs_US-36
  Scenario: US-37 AC4 (main)
    Given the Mac has no Quadrant settings and no KB is picked
    When Barry accepts the proposed iCloud Drive folder
    Then the settings hold the folder backend with the iCloud Drive folder

  @ui @wip
  @AC_US-37_AC5 @main @FOC-R35 @FOC-R33 @needs_US-36
  Scenario: US-37 AC5 (main)
    Given the picked folder holds `boards.json`
    When Barry chooses the iCloud Drive folder instead of the KB backend
    Then the settings hold the folder backend with the iCloud Drive folder

  @ui @manual
  @AC_US-37_AC6 @main @FOC-R37 @FOC-R38 @C50 @needs_US-12
  Scenario: US-37 AC6 (main)
    Given calendar access is granted and the calendar seam holds Home, Sport and Personal, and macOS names Personal as the default calendar for new events
    When the first run reaches the calendar step
    Then the calendar list shows with only Personal selected

  @ui
  @AC_US-37_AC7 @main @FOC-R90 @FLOW.01 @needs_US-12
  Scenario: US-37 AC7 (main)
    Given Barry refuses calendar access during the first run
    When Barry opens the day view
    Then the day view shows the calendar-off line

  @ui @manual
  @AC_US-37_AC8 @main @FOC-R35
  Scenario: US-37 AC8 (main)
    Given the saved KB folder is gone at launch and stays gone
    When the clock moves 60 seconds past the launch
    Then the app shows the state without boards with one line and the choose-folder-again action
    And nothing is written

  @ui @wip
  @AC_US-37_AC9 @main @FOC-R35 @needs_US-36
  Scenario: US-37 AC9 (main)
    Given the folder backend uses the iCloud Drive folder and iCloud Drive is off
    When the app launches
    Then the app shows the state without boards with one line and the choose-folder-again action
    And nothing is written

  @ui @manual
  @AC_US-37_AC10 @corner @FOC-R35
  Scenario: US-37 AC10 (corner)
    Given the saved KB folder is gone at launch
    When the folder appears 20 seconds after the launch
    Then the boards load without any action from Barry

  @ui @manual
  @AC_US-37_AC11 @corner @FOC-R35 @ADR-001
  Scenario: US-37 AC11 (corner)
    Given the first run picks a test KB folder
    When the file access test records every file the app reads
    Then the app reads no folder outside the picked folder, its state folder, Warp's launch configuration folder and Stint's status folder
    And the app writes only in the picked folder, its state folder and Warp's launch configuration folder

  @ui @manual
  @AC_US-37_AC12 @corner @FOC-R90 @needs_US-02
  Scenario: US-37 AC12 (corner)
    Given Barry refuses photo access during the first run and the photo source is Apple Photos
    When Barry opens the home view
    Then the home view shows no photo and the rest shows as usual

  @ui
  @AC_US-37_AC13 @main @FOC-R35 @FOC-R79 @I5 @D35 @V1
  Scenario: US-37 AC13 (main)
    Given the Mac has no Quadrant settings and Barry confirmed the KB backend on a test KB folder
    When the app asks for the KB write command and Barry picks a trusted file
    Then the settings hold that file as the KB write command
    And the first KB write runs that file

  @ui
  @AC_US-37_AC14 @corner @FOC-R35 @I5 @D45 @V1
  Scenario: US-37 AC14 (corner)
    Given Barry confirmed the KB backend at first run
    When Barry picks a file that other users can write as the KB write command
    Then the app refuses it with one line that says why
    And the settings hold no KB write command and the app asks again

  @ui @wip
  @AC_US-37_AC15 @main @FOC-R33 @FOC-R35 @V5 @needs_US-36
  Scenario: US-37 AC15 (main)
    Given the Mac has no Quadrant settings and no KB is picked
    When Barry accepts the proposed iCloud Drive folder, which holds no board file
    Then the app shows the no-boards state
    And it shows one line that says a board is added as a `.md` file in that folder

  @ui @manual
  @AC_US-37_AC16 @corner @FOC-R35 @FOC-R68
  Scenario: US-37 AC16 (corner)
    Given the saved KB folder is gone at launch
    When the clock moves 30 seconds past the launch
    Then the app shows the loading state

  @ui
  @AC_US-37_AC17 @corner @FOC-R87 @FOC-R95 @I1
  Scenario: US-37 AC17 (corner)
    Given the app shows the boards "Errands" and "Garden" of a test KB
    When the test replaces the KB's `boards.json` with text that is not valid JSON
    Then the app still lists "Errands" and "Garden"
    And the sticky notice `notice.boardsListUnreadable` shows
    And no board file changes
