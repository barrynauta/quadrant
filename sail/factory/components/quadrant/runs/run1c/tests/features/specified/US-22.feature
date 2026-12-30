# Generated from US-22.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-22 @P2
Feature: US-22 [macOS] Detach the app into a window
  As a Quadrant user,
  I want to turn the menu bar popover into a normal window and back,
  so that I have a larger view when I plan.

  @ui
  @AC_US-22_AC1 @main @FOC-R53 @AD-37 @FLOW.12
  Scenario: US-22 AC1 (main)
    Given the app is in menu bar only mode
    When Barry detaches the popover
    Then the app opens a resizable window
    And the app shows in the Dock and in Cmd-Tab

  @ui
  @AC_US-22_AC2 @main @FOC-R53
  Scenario: US-22 AC2 (main)
    Given the app is detached into a window
    When Barry closes the window
    Then the app is back in menu bar only mode, without a Dock icon

  @ui
  @AC_US-22_AC3 @main @FOC-R53
  Scenario: US-22 AC3 (main)
    Given Barry moved and resized the detached window, then closed it
    When Barry detaches again
    Then the window opens at the same position and size

  @ui
  @AC_US-22_AC4 @main @FOC-R95
  Scenario: US-22 AC4 (main)
    Given Barry typed a new title in the item view of the popover and has not saved it
    When Barry detaches the popover
    Then the window shows the item view with his unsaved title

  @ui
  @AC_US-22_AC5 @corner @FOC-R95 @FOC-R53
  Scenario: US-22 AC5 (corner)
    Given Barry typed a new title in the item view of the detached window and has not saved it
    When Barry closes the window
    Then the popover shows the item view with his unsaved title

  @ui
  @AC_US-22_AC6 @corner @FOC-R53 @I4 @C57
  Scenario: US-22 AC6 (corner)
    Given Barry moved and resized the detached window, closed it and quit the app
    When the app starts again and Barry detaches the popover
    Then the window opens at the same position and size
