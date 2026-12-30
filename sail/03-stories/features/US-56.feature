# Generated from US-56.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-56 @P2
Feature: US-56 [macOS] A bell on the items of my day
  As a Quadrant user,
  I want to be told when an item on my day starts and ends,
  so that I do not miss a meeting or run over.

  @AC_US-56_AC1 @main @FOC-R100 @FLOW.04 @D57
  Scenario: US-56 AC1 (main)
    Given today's day view shows a calendar event, a quick item and a task that is not done
    When Barry looks at the day view
    Then the quick item and the task show a bell that is off
    And the calendar event shows no bell

  @AC_US-56_AC2 @main @FOC-R100 @FOC-R51 @AD-47 @D57
  Scenario: US-56 AC2 (main)
    Given the clock reads 09:59 and the bell of the quick item "Team meeting" from 10:00 to 10:30 is on
    When the clock moves to 10:00
    Then one notification with sound says that "Team meeting" starts

  @AC_US-56_AC3 @main @FOC-R100 @AD-47 @D57
  Scenario: US-56 AC3 (main)
    Given the clock reads 10:29 and the bell of the quick item "Team meeting" from 10:00 to 10:30 is on
    When the clock moves to 10:30
    Then one notification with sound says that "Team meeting" ends

  @AC_US-56_AC4 @main @FOC-R100 @I4 @D57
  Scenario: US-56 AC4 (main)
    Given the bell of a task is on
    When the app restarts
    Then the bell of the task is still on

  @AC_US-56_AC5 @corner @FOC-R100 @AD-47 @D57
  Scenario: US-56 AC5 (corner)
    Given the bell of an item from 10:00 to 11:00 is on and the Mac sleeps from 09:50
    When the Mac wakes at 10:20
    Then no notification is sent for the start
    And one notification is sent at 11:00

  @AC_US-56_AC6 @corner @FOC-R100 @AD-47 @D57
  Scenario: US-56 AC6 (corner)
    Given the bell of an item from 10:00 to 10:30 is on
    When Barry moves the item to 11:00 before it starts
    Then nothing rings at 10:00
    And one notification is sent at 11:00

  @AC_US-56_AC7 @corner @FOC-R100 @D57
  Scenario: US-56 AC7 (corner)
    Given the bell of a task from 10:00 to 10:30 is on
    When Barry completes the task at 10:10
    Then no notification is sent at 10:30

  @AC_US-56_AC8 @corner @FOC-R100 @FOC-R95 @D57
  Scenario: US-56 AC8 (corner)
    Given macOS does not allow notifications for Quadrant
    When Barry turns a bell on
    Then the sticky notice `notice.notificationsOff` shows once

  @AC_US-56_AC9 @corner @FOC-R100 @FOC-R82 @D57
  Scenario: US-56 AC9 (corner)
    Given an item with the bell on
    When VoiceOver reads the bell
    Then it says that the bell is on and names the item
