# Generated from US-19.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-19 @P2
Feature: US-19 [macOS] Set up the app in one settings screen
  As a Quadrant user,
  I want to change names, sources, timers and my other choices in one settings screen,
  so that the app fits how I work without changes to the program.

  @AC_US-19_AC1 @main @FOC-R07 @FOC-R63 @FLOW.11
  Scenario: US-19 AC1 (main)
    Given the quadrant with key `#low` is labelled low
    When Barry renames it to "someday" in settings
    Then the matrix shows the label "someday"
    And the board file still holds `#low` on its tasks

  @AC_US-19_AC2 @main @FOC-R63 @AD-31
  Scenario: US-19 AC2 (main)
    Given another app holds the key combination Control Option Command K
    When Barry sets that combination as the capture hotkey
    Then the setting is refused with the one-line reason
    And the old hotkey stays

  @AC_US-19_AC3 @main @FOC-R63 @AD-32
  Scenario: US-19 AC3 (main)
    Given the weather seam finds no place for the name entered
    When Barry sets that name as the weather place
    Then the setting is refused with the one-line reason
    And the old place stays

  @AC_US-19_AC4 @main @FOC-R63
  Scenario: US-19 AC4 (main)
    Given the photo album Barry picked earlier no longer exists
    When Barry selects that album in settings
    Then the setting is refused with the one-line reason
    And the old photo setting stays

  @AC_US-19_AC5 @main @FOC-R07 @FOC-R63
  Scenario: US-19 AC5 (main)
    Given the board files have known content
    When Barry changes any setting
    Then every board file is byte for byte unchanged

  @AC_US-19_AC6 @main @FOC-R63 @I4
  Scenario: US-19 AC6 (main)
    Given the app runs for the first time with an empty state folder
    When Barry opens settings
    Then the settings show Barry's defaults: blocks of 30 minutes, Pomodoro 25 and 5, a threshold of 20, a break of 5, a snap of 15, a minimum length of 15, a restore window of 24 hours, the horizon next month, the system theme and launch at login off

  @AC_US-19_AC7 @main @FOC-R07 @AD-40
  Scenario: US-19 AC7 (main)
    Given four quadrants are configured
    When Barry adds a quadrant labelled "Waiting on"
    Then the new quadrant has the key `#waiting-on`
    And the matrix shows five quadrants

  @AC_US-19_AC8 @main @FOC-R98 @FOC-R96 @FOC-R85
  Scenario: US-19 AC8 (main)
    Given board B has a task armed on today's day
    When Barry unticks board B in settings
    Then the views no longer show board B or its tasks
    And the task of board B leaves the day and is no longer armed
    And one notice says that 1 day entry left the day because board B was unticked
    And the file of board B is unchanged

  @AC_US-19_AC9 @main @FOC-R31
  Scenario: US-19 AC9 (main)
    Given the day holds a scheduled task of the KB backend and a quick item
    When Barry switches the backend to the folder backend, which does not hold that task
    Then the views reload from the folder backend
    And the scheduled task leaves the day and the quick item stays
    And one notice says that 1 day entry left the day because the backend changed

  @AC_US-19_AC10 @main @FOC-R31 @AD-39
  Scenario: US-19 AC10 (main)
    Given a failed save of a task waits with its retry
    When Barry switches the backend
    Then the switch is refused with the one-line reason
    And the backend stays the same

  @AC_US-19_AC11 @corner @FOC-R63
  Scenario: US-19 AC11 (corner)
    Given the default block is 30 minutes
    When Barry sets it to 481 minutes
    Then the setting is refused with the one-line reason
    And the default block stays 30 minutes

  @AC_US-19_AC12 @corner @FOC-R63
  Scenario: US-19 AC12 (corner)
    Given six quadrants are configured
    When Barry adds another quadrant
    Then the setting is refused with the one-line reason
    And six quadrants stay

  @AC_US-19_AC13 @corner @FOC-R63
  Scenario: US-19 AC13 (corner)
    Given the short-task threshold is 20 minutes
    When Barry sets the break length to 20 minutes
    Then the setting is refused with the one-line reason

  @AC_US-19_AC14 @corner @FOC-R63
  Scenario: US-19 AC14 (corner)
    Given urgent is the only quadrant on the home view
    When Barry takes urgent off the home view
    Then the setting is refused with the one-line reason

  @AC_US-19_AC15 @corner @FOC-R07
  Scenario: US-19 AC15 (corner)
    Given board A holds tasks with the key `#low`
    When Barry removes the quadrant low in settings
    Then those tasks show in the unsorted strip
    And the board file still holds `#low` on them

  @AC_US-19_AC16 @corner @FOC-R98
  Scenario: US-19 AC16 (corner)
    Given Barry unticked board B, its task left the day and the notice said so
    When Barry ticks board B again
    Then the task of board B is not put back on the day

  @AC_US-19_AC17 @corner @D45
  Scenario: US-19 AC17 (corner)
    Given a file exists that other users can write
    When Barry sets it as the Stint command
    Then the setting is refused with the one-line reason
    And the old Stint command stays

  @AC_US-19_AC18 @corner @I4
  Scenario: US-19 AC18 (corner)
    Given the write of the settings file fails
    When Barry changes the theme
    Then the change is not shown as saved
    And the failed-save error with a retry shows

  @AC_US-19_AC19 @main @FOC-R63 @FOC-R79 @I5 @V1
  Scenario: US-19 AC19 (main)
    Given the KB backend is active and the KB write command is set
    When Barry picks another trusted file as the KB write command in settings
    Then the settings hold the new KB write command
    And the next KB write runs the new command

  @AC_US-19_AC20 @corner @FOC-R63 @I5 @V1 @D45
  Scenario: US-19 AC20 (corner)
    Given a file exists that other users can write
    When Barry sets it as the KB write command
    Then the setting is refused with the one-line reason
    And the old KB write command stays

  @AC_US-19_AC21 @corner @FOC-R31 @FOC-R86 @AD-39
  Scenario: US-19 AC21 (corner)
    Given a failed save of a task waited with its retry, and Barry discarded the change
    When Barry switches the backend
    Then the switch is done
    And the views reload from the new backend

  @AC_US-19_AC22 @main @FOC-R63 @D47 @D53
  Scenario: US-19 AC22 (main)
    Given six quadrants are configured and the matrix columns setting is 2
    When Barry sets the matrix columns to 1
    Then the matrix in the window shows the six quadrants in one column
    And the matrix in the popover keeps two columns

  @AC_US-19_AC23 @corner @FOC-R63 @D47
  Scenario: US-19 AC23 (corner)
    Given `settings.json` holds 4 as the matrix columns
    When Quadrant reads its settings
    Then the matrix in the window shows the quadrants in two columns

  @AC_US-19_AC24 @main @FOC-R63 @FOC-R27 @D56
  Scenario: US-19 AC24 (main)
    Given no folder for Claude Code is set
    When Barry picks a folder for Claude Code in settings
    Then the settings hold that folder and show its path

  @AC_US-19_AC25 @main @FOC-R63 @FOC-R101 @D59 @needs_US-57
  Scenario: US-19 AC25 (main)
    Given a file in the form of the waiting-on-me list
    When Barry picks it as the waiting-on-me list in settings
    Then the settings hold that file
    And the home view shows its items

  @AC_US-19_AC26 @corner @FOC-R63 @FOC-R101 @D59
  Scenario: US-19 AC26 (corner)
    Given a file that is not in the form of the waiting-on-me list
    When Barry picks it as the waiting-on-me list in settings
    Then the setting is refused with the line `settings.refuse.waiting`
    And the old choice stays
