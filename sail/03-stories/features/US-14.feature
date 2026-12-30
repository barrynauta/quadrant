# Generated from US-14.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-14 @P2
Feature: US-14 [macOS] Add quick items to my day
  As a Quadrant user,
  I want to add items to my day that are not tasks, such as work meetings,
  so that time for things outside my boards is blocked too.

  @AC_US-14_AC1 @main @FOC-R41 @FLOW.04
  Scenario: US-14 AC1 (main)
    Given today's day view is open
    When Barry adds a quick item at 14:00 for 60 minutes
    Then the day view shows the quick item from 14:00 to 15:00
    And every board file is unchanged

  @AC_US-14_AC2 @main @FOC-R41 @AD-22
  Scenario: US-14 AC2 (main)
    Given the clock reads 21 Dec 2026 23:59 and a quick item is on 21 Dec
    When the clock moves to 22 Dec 2026 00:00
    Then the quick item is gone from the day plan at the first refresh

  @AC_US-14_AC3 @main @FOC-R41 @FOC-R44
  Scenario: US-14 AC3 (main)
    Given today's day view shows a quick item and a scheduled task
    When Barry clicks the tomato icon of the quick item
    Then the quick item shows the armed state

  @AC_US-14_AC4 @main @FOC-R41 @AD-19
  Scenario: US-14 AC4 (main)
    Given today holds 50 quick items
    When Barry adds another quick item for today
    Then the refusal names the quick item limit
    And the day plan still holds 50 quick items

  @AC_US-14_AC5 @corner @FOC-R41
  Scenario: US-14 AC5 (corner)
    Given the clock reads 21 Dec 2026 23:59 and a quick item is on 22 Dec
    When the clock moves to 22 Dec 2026 00:00
    Then the quick item stays on 22 Dec

  @AC_US-14_AC6 @corner @FOC-R41 @AD-16
  Scenario: US-14 AC6 (corner)
    Given today's day view shows a quick item
    When the app restarts
    Then the quick item is still shown

  @AC_US-14_AC7 @corner @FOC-R31
  Scenario: US-14 AC7 (corner)
    Given today's day view shows a quick item
    When Barry switches the backend
    Then the quick item stays on the day

  @AC_US-14_AC8 @corner @AD-19
  Scenario: US-14 AC8 (corner)
    Given today's day view is open
    When Barry adds a quick item with a title of 201 characters
    Then the refusal names the title field
    And nothing is added

  @AC_US-14_AC9 @corner @I4
  Scenario: US-14 AC9 (corner)
    Given the write of the day plan fails
    When Barry adds a quick item
    Then the quick item is not shown as saved
    And the failed-save error with a retry shows

  @AC_US-14_AC10 @main @FOC-R41 @V8
  Scenario: US-14 AC10 (main)
    Given today's day view shows a quick item
    When Barry chooses the remove menu item of the quick item
    Then the day view no longer shows the quick item
    And every board file is unchanged

  @AC_US-14_AC11 @main @FOC-R41 @V8
  Scenario: US-14 AC11 (main)
    Given today's day view shows the quick item "Team mtg"
    When Barry clicks it, changes its title to "Team meeting" and saves
    Then the day view shows the quick item "Team meeting" in the same slot
    And every board file is unchanged

  @AC_US-14_AC12 @corner @FOC-R41 @AD-19 @V8
  Scenario: US-14 AC12 (corner)
    Given today's day view shows a quick item
    When Barry changes its title to one of 201 characters
    Then the refusal names the title field
    And the quick item keeps its old title

  @AC_US-14_AC13 @main @FOC-R41 @D54
  Scenario: US-14 AC13 (main)
    Given today's day view is empty, the snap step is 15 minutes and the default block is 30 minutes
    When Barry clicks the empty timeline at 14:20
    Then the editor for a new quick item opens with the start 14:15 and the length 30 minutes

  @AC_US-14_AC14 @main @FOC-R41 @D54
  Scenario: US-14 AC14 (main)
    Given today's day view is empty
    When Barry drags over the timeline from 14:00 to 15:30
    Then the editor for a new quick item opens with the start 14:00 and the length 90 minutes

  @AC_US-14_AC15 @main @FOC-R41 @D54
  Scenario: US-14 AC15 (main)
    Given today's day view shows the quick item "Team meeting" from 14:00 to 15:00
    When Barry clicks it, types the notes "Bring the plan", sets the start to 14:30 and saves
    Then the day view shows it from 14:30 to 15:30
    And the notes show when Barry opens it again

  @AC_US-14_AC16 @corner @FOC-R41 @AD-19 @D54
  Scenario: US-14 AC16 (corner)
    Given the editor of a quick item is open
    When Barry saves notes that hold only spaces
    Then the quick item has no notes

  @AC_US-14_AC17 @corner @FOC-R41 @D54
  Scenario: US-14 AC17 (corner)
    Given the editor of a new quick item opened from the timeline
    When Barry cancels it
    Then nothing is added to the day
