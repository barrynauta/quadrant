# Generated from US-20.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-20 @P2
Feature: US-20 [macOS] An attractive, themeable and accessible app
  As a Quadrant user,
  I want an attractive app with a light and a dark theme that I can also use with VoiceOver,
  so that I enjoy using it every day.

  @ui @manual
  @AC_US-20_AC1 @main @FOC-R64
  Scenario: US-20 AC1 (main)
    Given the theme setting follows the system and the system is in dark mode
    When Barry opens the app
    Then every screen shows in the dark theme

  @ui @manual
  @AC_US-20_AC2 @main @FOC-R64
  Scenario: US-20 AC2 (main)
    Given the system is in dark mode
    When Barry sets the theme to light
    Then every screen shows in the light theme

  @ui @manual
  @AC_US-20_AC3 @main @FOC-R64
  Scenario: US-20 AC3 (main)
    Given Reduce Motion is on
    When a task moves to another quadrant
    Then the task changes place without a motion animation

  @ui @manual
  @AC_US-20_AC4 @main @FOC-R82
  Scenario: US-20 AC4 (main)
    Given the app shows each screen in turn
    When the UI test reads every control
    Then every control with visible text has an accessibility label that contains that text
    And every control without visible text has a label that names its action and its state where it has one

  @ui @manual
  @AC_US-20_AC5 @main @FOC-R82
  Scenario: US-20 AC5 (main)
    Given the system text size is set larger
    When Barry opens the matrix
    Then the task titles in the matrix use the system body text style and are shown larger

  @ui @manual
  @AC_US-20_AC6 @main @FOC-R82
  Scenario: US-20 AC6 (main)
    Given the screens show an overdue task, an in-progress task, a saving task, two overlapping items, tasks in the armed, starting (`requested`), waiting, missed and running states, and a board in the downloading state
    When the screens are shown in grayscale
    Then each of these states shows its text or icon marker

  @ui
  @AC_US-20_AC7 @main @FOC-R82
  Scenario: US-20 AC7 (main)
    Given the matrix and the day view are open
    When the UI test looks for a menu equivalent of each drag
    Then moving a task to a quadrant, placing a task on the day, taking a task off the day, moving an item and resizing an item each have a menu item

  @ui @manual
  @AC_US-20_AC8 @main @FOC-R82 @FOC-R95
  Scenario: US-20 AC8 (main)
    Given VoiceOver is on
    When a notice appears
    Then VoiceOver reads the notice

  @ui
  @manual @FD5
  @AC_US-20_AC9 @main @FOC-R84 @STD-02
  Scenario: US-20 AC9 (main)
    Given the scripted walkthrough covers every screen; this is a manual check owned by Barry, covered by the Definition of Done item `ux` and left out of the automated count (3-V11)
    When the walkthrough runs in light and in dark
    Then each screen passes its review criterion in the step 4 screen specification, judged by Barry in the walkthrough

  @ui @manual
  @AC_US-20_AC10 @corner @FOC-R64
  Scenario: US-20 AC10 (corner)
    Given the theme setting follows the system and the app is open in light mode
    When the system switches to dark mode
    Then the app redraws in the dark theme without a restart

  @ui
  @AC_US-20_AC11 @corner @FOC-R82 @FOC-R44
  Scenario: US-20 AC11 (corner)
    Given VoiceOver is on and the day view shows tasks in the armed, waiting and missed states
    When VoiceOver reads the tomato control of each task
    Then VoiceOver reads its action and the state armed, waiting or missed

  @ui @manual
  @AC_US-20_AC12 @corner @FOC-R82 @FOC-R94
  Scenario: US-20 AC12 (corner)
    Given VoiceOver is on and the item view shows a task
    When Barry saves a title of 201 characters
    Then VoiceOver reads the refusal that names the title field

  @ui @manual
  @AC_US-20_AC13 @main @NAT-19 @FOC-R64 @FOC-R84 @ADR-002
  Scenario: US-20 AC13 (main)
    Given the UI code of the app and of the widget, and the design tokens file `tokens.json`
    When a code scan looks in the UI code for a literal colour, a literal font size and a literal spacing value
    Then the scan finds none outside the tokens file
    And every colour, type style, spacing, radius and icon name in the UI code is a token name

  @ui @manual
  @AC_US-20_AC14 @main @NAT-20 @FOC-R84 @ADR-002
  Scenario: US-20 AC14 (main)
    Given approved reference images of every surface and state in light and dark, rendered with the fake clock and stand-in data
    And a build in which one surface differs from its approved image
    When the screenshot comparison runs
    Then the build fails and names the surface and the state
    And before the designer has approved the first set of images the same comparison is reported as skipped, not as failed
