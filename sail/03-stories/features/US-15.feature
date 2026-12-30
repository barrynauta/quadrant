# Generated from US-15.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-15 @P2
Feature: US-15 [macOS] Move and resize items on my day
  As a Quadrant user,
  I want to move items on my day to another time, change their length, and see when they overlap,
  so that my plan follows the day as it changes.

  @AC_US-15_AC1 @main @FOC-R42 @FLOW.04
  Scenario: US-15 AC1 (main)
    Given a 30 minute task is on the day from 10:00 to 10:30 and the snap step is 15 minutes
    When Barry drops the task at 11:07
    Then the task runs from 11:00 to 11:30

  @AC_US-15_AC2 @main @FOC-R42 @FOC-R40
  Scenario: US-15 AC2 (main)
    Given a 30 minute task with a stored duration of 30 minutes is on the day from 10:00 to 10:30
    When Barry drags its end to 10:52
    Then the task runs from 10:00 to 10:45
    And the stored duration in the board file is still 30 minutes

  @AC_US-15_AC3 @main @FOC-R42
  Scenario: US-15 AC3 (main)
    Given a task is on the day from 10:00 to 10:45 and the minimum length is 15 minutes
    When Barry drags its end up to 10:05
    Then the task runs from 10:00 to 10:15

  @AC_US-15_AC4 @main @FOC-R42
  Scenario: US-15 AC4 (main)
    Given the clock reads 09:05 and a task has a duration of 20 minutes
    When Barry chooses send-to-my-day on the task
    Then the day view shows the task from 09:15 to 09:35

  @AC_US-15_AC5 @main @FOC-R42 @FOC-R82
  Scenario: US-15 AC5 (main)
    Given a task is on the day from 10:00 to 10:30
    When Barry moves the task to 11:00 with the move menu item
    Then the task runs from 11:00 to 11:30

  @AC_US-15_AC6 @main @FOC-R42 @FOC-R82
  Scenario: US-15 AC6 (main)
    Given a task is on the day from 10:00 to 10:30
    When Barry sets 45 minutes with the resize menu item
    Then the task runs from 10:00 to 10:45
    And the stored duration is unchanged

  @AC_US-15_AC7 @main @FOC-R43 @D6
  Scenario: US-15 AC7 (main)
    Given task A is on the day from 10:00 to 10:30 and task B from 10:45 to 11:15
    When Barry drags task B to start at 10:15
    Then both tasks show `icon.overlap` and the `color.overlap` edge
    And no prompt shows and neither task moves by itself

  @AC_US-15_AC8 @corner @FOC-R43
  Scenario: US-15 AC8 (corner)
    Given task A is on the day from 10:00 to 10:30
    When Barry places task B from 10:30 to 11:00
    Then neither task shows the overlap marker

  @AC_US-15_AC9 @corner @FOC-R82 @FOC-R43
  Scenario: US-15 AC9 (corner)
    Given two items on the day overlap
    When VoiceOver reads one of them
    Then VoiceOver reads the overlap marker

  @AC_US-15_AC10 @corner @FOC-R42 @FOC-R63
  Scenario: US-15 AC10 (corner)
    Given the snap step is set to 30 minutes and a task is on the day from 10:00 to 10:30
    When Barry drops the task at 11:20
    Then the task runs from 11:30 to 12:00

  @AC_US-15_AC11 @corner @FOC-R48 @D23
  Scenario: US-15 AC11 (corner)
    Given the clock reads 09:00 and an armed task is on the day from 10:00 to 11:00
    When Barry drags the task to 14:00
    Then the task is still armed, for 14:00 to 15:00

  @AC_US-15_AC12 @corner @AD-22
  Scenario: US-15 AC12 (corner)
    Given a task is on the day of 21 Dec from 23:00 to 23:30
    When Barry drags its end to 00:30
    Then the entry stays on 21 Dec and the day view of 21 Dec shows it cut at midnight

  @AC_US-15_AC13 @corner @FOC-R42 @I4
  Scenario: US-15 AC13 (corner)
    Given a task is on the day from 10:00 to 10:30 and the write of the day plan fails
    When Barry drags the task to 11:00
    Then the task goes back to 10:00 to 10:30
    And the failed-save error with a retry shows

  @AC_US-15_AC14 @main @FOC-R43 @FOC-R38 @C54
  Scenario: US-15 AC14 (main)
    Given calendar inclusion is on and an event of Home runs from 10:00 to 11:00
    When Barry places a task from 10:30 to 11:00
    Then the task shows `icon.overlap` and the `color.overlap` edge
    And the event shows `icon.overlap` too

  @AC_US-15_AC15 @main @FOC-R42 @FOC-R95 @D54
  Scenario: US-15 AC15 (main)
    Given the day view shows 21 Dec with the task "Pay the invoice"
    When Barry moves the task to 22 Dec with the move menu item
    Then the task is on 22 Dec and not on 21 Dec
    And the passing notice `notice.movedToDay` names "Pay the invoice" and 22 Dec

  @AC_US-15_AC16 @corner @FOC-R42 @D54
  Scenario: US-15 AC16 (corner)
    Given the day view shows a task from 10:00 to 10:30
    When Barry moves the task to 11:00 on the same day
    Then no notice shows
