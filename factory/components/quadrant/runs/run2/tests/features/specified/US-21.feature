# Generated from US-21.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-21 @P1
Feature: US-21 [macOS] Quadrant lives in the menu bar
  As a Quadrant user,
  I want the app to live in the menu bar, open with one click, and start with my Mac if I choose,
  so that it is always one click away.

  @ui
  @AC_US-21_AC1 @main @FOC-R52 @AD-37
  Scenario: US-21 AC1 (main)
    Given the main view is not detached to a window
    When the app launches
    Then the menu bar shows the app's icon
    And the Dock shows no icon for the app

  @ui @manual
  @AC_US-21_AC2 @main @FOC-R68 @AD-43 @FLOW.12
  Scenario: US-21 AC2 (main)
    Given the full fixture is loaded and the app runs, on the reference machine and fixture of ARCHITECTURE section 7
    When Barry clicks the menu bar icon, 20 times
    Then the 95th percentile from the click to the first row drawn and clickable is under 1 second

  @ui @manual
  @AC_US-21_AC3 @main @FOC-R72 @AD-43
  Scenario: US-21 AC3 (main)
    Given the full fixture is loaded, on the reference machine and fixture of ARCHITECTURE section 7
    When the app launches, 20 times
    Then the 95th percentile from the launch to the first row drawn and clickable is under 2 seconds

  @ui
  @AC_US-21_AC4 @main @FOC-R54 @AD-37
  Scenario: US-21 AC4 (main)
    Given the app runs for the first time
    When Barry opens settings
    Then launch at login is offered and off

  @ui @manual
  @AC_US-21_AC5 @main @FOC-R54
  Scenario: US-21 AC5 (main)
    Given launch at login is off
    When Barry turns it on
    Then the app is registered to start at login

  @ui @manual
  @AC_US-21_AC6 @main @FOC-R68 @FLOW.12
  Scenario: US-21 AC6 (main)
    Given the boards are still loading
    When Barry clicks the menu bar icon
    Then the popover shows the loading state

  @ui @manual
  @AC_US-21_AC7 @main @FOC-R74
  Scenario: US-21 AC7 (main)
    Given the full fixture is loaded, the popover is closed and the watch is on, on the reference machine and fixture of ARCHITECTURE section 7
    When the app rests for 10 minutes
    Then it uses under 0.2 % of one core over the 10 minutes (1.2 s of CPU time) and under 120 MB physical footprint

  @ui @manual
  @AC_US-21_AC8 @main @FOC-R74 @needs_US-18
  Scenario: US-21 AC8 (main)
    Given the full fixture is loaded and a Stint timer runs, on the reference machine and fixture of ARCHITECTURE section 7
    When the app rests for 10 minutes with the popover closed
    Then it uses under 0.5 % of one core over the 10 minutes and under 2 wake-ups per second

  @ui
  @AC_US-21_AC9 @corner @FOC-R79 @STD-15
  Scenario: US-21 AC9 (corner)
    Given the app is built
    When the build settings are read
    Then the minimum macOS version is 27.0
    And the app is signed with the local certificate

  @ui
  @AC_US-21_AC10 @corner @FOC-R78 @FOC-R68 @needs_US-02
  Scenario: US-21 AC10 (corner)
    Given the weather and photo seams do not answer
    When Barry clicks the menu bar icon
    Then the first row is drawn and clickable within 1 second
