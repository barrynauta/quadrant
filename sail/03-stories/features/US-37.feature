# Generated from US-37.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-37 @P1
Feature: US-37 [macOS] Get started on first run
  As a Quadrant user,
  I want the app to be ready the first time I open it, and to link my knowledge base, my calendar and my photos when I choose to,
  so that I can start at once, without knowing how the app is built.

  @AC_US-37_AC1 @main @FOC-R35 @FOC-R32 @FLOW.01 @D35 @D51
  Scenario: US-37 AC1 (main)
    Given the KB write command is set and a test KB folder has a `boards.json` that lists two invented boards
    When Barry chooses the knowledge base in settings and picks that folder
    Then the matrix shows the two boards
    And the settings hold the KB backend with that folder

  @AC_US-37_AC2 @main @FOC-R35 @D51
  Scenario: US-37 AC2 (main)
    Given the app uses its own first folder
    When Barry chooses the knowledge base in settings and picks a folder without `boards.json`
    Then the choice is refused with the line `first.notKB`
    And the boards stay as they were

  @AC_US-37_AC3 @main @FOC-R35 @D51
  Scenario: US-37 AC3 (main)
    Given the settings show the folder picker for the knowledge base
    When Barry cancels the picker
    Then the backend stays the same
    And the settings file is unchanged

  @AC_US-37_AC4 @main @FOC-R35 @FOC-R33 @D51 @needs_US-36
  Scenario: US-37 AC4 (main)
    Given the app uses the KB backend
    When Barry chooses the folder in iCloud Drive in settings
    Then the settings hold the folder backend with the iCloud Drive folder

  @AC_US-37_AC5 @main @FOC-R35 @FLOW.01 @D51
  Scenario: US-37 AC5 (main)
    Given the Mac has no Quadrant settings
    When Barry opens Quadrant for the first time
    Then no question is asked
    And the matrix offers the two empty boards Work and Personal
    And the settings hold the folder backend

  @AC_US-37_AC6 @main @FOC-R37 @FOC-R38 @C50 @D51 @needs_US-12
  Scenario: US-37 AC6 (main)
    Given no calendar was ever chosen, the calendar seam holds Home, Sport and Personal, and macOS names Personal as the default calendar for new events
    When Barry turns the calendar on in settings and macOS grants access
    Then the calendar list shows with only Personal selected

  @AC_US-37_AC7 @main @FOC-R90 @FLOW.01 @D51 @needs_US-12
  Scenario: US-37 AC7 (main)
    Given Barry turned the calendar on in settings and refused access
    When Barry opens the day view
    Then the day view shows the calendar-off line

  @AC_US-37_AC8 @main @FOC-R35
  Scenario: US-37 AC8 (main)
    Given the saved KB folder is gone at launch and stays gone
    When the clock moves 60 seconds past the launch
    Then the app shows the state without boards with one line and the choose-folder-again action
    And nothing is written

  @AC_US-37_AC9 @main @FOC-R35 @needs_US-36
  Scenario: US-37 AC9 (main)
    Given the folder backend uses the iCloud Drive folder and iCloud Drive is off
    When the app launches
    Then the app shows the state without boards with one line and the choose-folder-again action
    And nothing is written

  @AC_US-37_AC10 @corner @FOC-R35
  Scenario: US-37 AC10 (corner)
    Given the saved KB folder is gone at launch
    When the folder appears 20 seconds after the launch
    Then the boards load without any action from Barry

  @AC_US-37_AC11 @corner @FOC-R35 @ADR-001
  Scenario: US-37 AC11 (corner)
    Given Barry chose a test KB folder in settings
    When the file access test records every file the app reads
    Then the app reads no folder outside the picked folder, its state folder, Warp's launch configuration folder and Stint's status folder
    And the app writes only in the picked folder, its state folder and Warp's launch configuration folder

  @AC_US-37_AC12 @corner @FOC-R90 @needs_US-02
  Scenario: US-37 AC12 (corner)
    Given Barry chose Apple Photos as the photo source in settings and refused photo access
    When Barry opens the home view
    Then the home view shows no photo and the rest shows as usual

  @AC_US-37_AC13 @main @FOC-R35 @FOC-R79 @I5 @D35 @V1 @D51
  Scenario: US-37 AC13 (main)
    Given no KB write command is set, and Barry picked a test KB folder in settings
    When the app asks for the KB write command and Barry picks a trusted file
    Then the settings hold that file as the KB write command and the KB backend
    And the first KB write runs that file

  @AC_US-37_AC14 @corner @FOC-R35 @I5 @D45 @V1 @D51
  Scenario: US-37 AC14 (corner)
    Given no KB write command is set, and Barry picked a test KB folder in settings
    When Barry picks a file that other users can write as the KB write command
    Then the app refuses it with one line that says why
    And the settings hold no KB write command and the old backend stays

  @AC_US-37_AC15 @main @FOC-R33 @FOC-R35 @V5 @D51 @needs_US-36
  Scenario: US-37 AC15 (main)
    Given the iCloud Drive folder holds no board file
    When Barry chooses the folder in iCloud Drive in settings
    Then the app shows the no-boards state
    And it shows one line that says a board is added as a `.md` file in that folder

  @AC_US-37_AC16 @corner @FOC-R35 @FOC-R68
  Scenario: US-37 AC16 (corner)
    Given the saved KB folder is gone at launch
    When the clock moves 30 seconds past the launch
    Then the app shows the loading state

  @AC_US-37_AC17 @corner @FOC-R87 @FOC-R95 @I1
  Scenario: US-37 AC17 (corner)
    Given the app shows the boards "Errands" and "Garden" of a test KB
    When the test replaces the KB's `boards.json` with text that is not valid JSON
    Then the app still lists "Errands" and "Garden"
    And the sticky notice `notice.boardsListUnreadable` shows
    And no board file changes

  @AC_US-37_AC18 @corner @FOC-R35 @D51
  Scenario: US-37 AC18 (corner)
    Given the state folder has no settings, and its folder for boards already holds the board "Errands"
    When Barry opens Quadrant
    Then the matrix offers "Errands"
    And no board is added and no board file is changed

  @AC_US-37_AC19 @corner @FOC-R35 @FOC-R31 @AD-39 @D51
  Scenario: US-37 AC19 (corner)
    Given no KB write command is set, and Barry picked a test KB folder in settings
    When Barry cancels the picker for the KB write command
    Then the backend stays the same
