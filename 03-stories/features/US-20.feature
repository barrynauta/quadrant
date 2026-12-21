# Generated from US-20.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-20 @P2
Feature: US-20 [macOS] An attractive, themeable and accessible app
  As a Quadrant user,
  I want an attractive app with a light and a dark theme that I can also use with VoiceOver,
  so that I enjoy using it every day.

  @AC_US-20_AC1 @main @FOC-R64
  Scenario: US-20 AC1 (main)
    Given the theme setting follows the system and the system is in dark mode
    When Barry opens the app
    Then every screen shows in the dark theme

  @AC_US-20_AC2 @main @FOC-R64
  Scenario: US-20 AC2 (main)
    Given the system is in dark mode
    When Barry sets the theme to light
    Then every screen shows in the light theme

  @AC_US-20_AC3 @main @FOC-R64
  Scenario: US-20 AC3 (main)
    Given Reduce Motion is on
    When a task moves to another quadrant
    Then the task changes place without a motion animation

  @AC_US-20_AC4 @main @FOC-R82
  Scenario: US-20 AC4 (main)
    Given the app shows each screen in turn
    When the UI test reads every control
    Then every control has an accessibility label that contains its visible text

  @AC_US-20_AC5 @main @FOC-R82
  Scenario: US-20 AC5 (main)
    Given the system text size is set larger
    When Barry opens the app
    Then the text of the app is larger where macOS offers it

  @AC_US-20_AC6 @main @FOC-R82
  Scenario: US-20 AC6 (main)
    Given the screens show an overdue task, an in-progress task, a saving task and two overlapping items
    When the screens are shown in grayscale
    Then each of these states shows its text or icon marker

  @AC_US-20_AC7 @main @FOC-R82
  Scenario: US-20 AC7 (main)
    Given the matrix and the day view are open
    When the UI test looks for a menu equivalent of each drag
    Then moving a task to a quadrant, placing a task on the day, moving an item and resizing an item each have a menu item

  @AC_US-20_AC8 @main @FOC-R82 @FOC-R95
  Scenario: US-20 AC8 (main)
    Given VoiceOver is on
    When a notice appears
    Then VoiceOver reads the notice

  @AC_US-20_AC9 @main @FOC-R84 @STD-02
  Scenario: US-20 AC9 (main)
    Given the scripted walkthrough covers every screen
    When the walkthrough runs in light and in dark
    Then each screen passes its review criterion

  @AC_US-20_AC10 @corner @FOC-R64
  Scenario: US-20 AC10 (corner)
    Given the theme setting follows the system and the app is open in light mode
    When the system switches to dark mode
    Then the app redraws in the dark theme without a restart
