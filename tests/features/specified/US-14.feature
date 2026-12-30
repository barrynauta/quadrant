# Generated from US-14.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-14 @P2
Feature: US-14 [macOS] Add quick items to my day
  As a Quadrant user,
  I want to add items to my day that are not tasks, such as work meetings,
  so that time for things outside my boards is blocked too.

  @ui
  @AC_US-14_AC1 @main @FOC-R41 @FLOW.04
  Scenario: US-14 AC1 (main)
    Given today's day view is open
    When Barry adds a quick item at 14:00 for 60 minutes
    Then the day view shows the quick item from 14:00 to 15:00
    And every board file is unchanged

  @ui
  @AC_US-14_AC2 @main @FOC-R41 @AD-22
  Scenario: US-14 AC2 (main)
    Given the clock reads 21 Dec 2026 23:59 and a quick item is on 21 Dec
    When the clock moves to 22 Dec 2026 00:00
    Then the quick item is gone from the day plan at the first refresh

  @ui
  @AC_US-14_AC3 @main @FOC-R41 @FOC-R44
  Scenario: US-14 AC3 (main)
    Given today's day view shows a quick item and a scheduled task
    When Barry looks at the quick item
    Then the quick item shows no tomato icon and cannot be armed

  @ui
  @AC_US-14_AC4 @main @FOC-R41 @AD-19
  Scenario: US-14 AC4 (main)
    Given today holds 50 quick items
    When Barry adds another quick item for today
    Then the refusal names the quick item limit
    And the day plan still holds 50 quick items

  @ui
  @AC_US-14_AC5 @corner @FOC-R41
  Scenario: US-14 AC5 (corner)
    Given the clock reads 21 Dec 2026 23:59 and a quick item is on 22 Dec
    When the clock moves to 22 Dec 2026 00:00
    Then the quick item stays on 22 Dec

  @ui
  @AC_US-14_AC6 @corner @FOC-R41 @AD-16
  Scenario: US-14 AC6 (corner)
    Given today's day view shows a quick item
    When the app restarts
    Then the quick item is still shown

  @ui @manual
  @AC_US-14_AC7 @corner @FOC-R31
  Scenario: US-14 AC7 (corner)
    Given today's day view shows a quick item
    When Barry switches the backend
    Then the quick item stays on the day

  @ui
  @AC_US-14_AC8 @corner @AD-19
  Scenario: US-14 AC8 (corner)
    Given today's day view is open
    When Barry adds a quick item with a title of 201 characters
    Then the refusal names the title field
    And nothing is added

  @ui
  @AC_US-14_AC9 @corner @I4
  Scenario: US-14 AC9 (corner)
    Given the write of the day plan fails
    When Barry adds a quick item
    Then the quick item is not shown as saved
    And the failed-save error with a retry shows

  @ui
  @AC_US-14_AC10 @main @FOC-R41 @V8
  Scenario: US-14 AC10 (main)
    Given today's day view shows a quick item
    When Barry chooses the remove menu item of the quick item
    Then the day view no longer shows the quick item
    And every board file is unchanged

  @ui
  @AC_US-14_AC11 @main @FOC-R41 @V8
  Scenario: US-14 AC11 (main)
    Given today's day view shows the quick item "Team mtg"
    When Barry changes its title to "Team meeting"
    Then the day view shows the quick item "Team meeting" in the same slot
    And every board file is unchanged

  @ui
  @AC_US-14_AC12 @corner @FOC-R41 @AD-19 @V8
  Scenario: US-14 AC12 (corner)
    Given today's day view shows a quick item
    When Barry changes its title to one of 201 characters
    Then the refusal names the title field
    And the quick item keeps its old title
