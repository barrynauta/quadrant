# Generated from US-17.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-17 @P2
Feature: US-17 [macOS] Arm a task so focus starts at its time
  As a Quadrant user,
  I want to arm a task on my day with one click, so its focus timer starts by itself when its time comes,
  so that focus starts without a separate step.

  @ui
  @AC_US-17_AC1 @main @FOC-R44 @AD-28
  Scenario: US-17 AC1 (main)
    Given the clock reads 09:00 and a task is on the day from 10:00 to 11:00
    When Barry clicks the tomato icon of the task
    Then the task shows the armed state
    And no request is sent to the Stint stand-in yet

  @ui
  @AC_US-17_AC2 @main @FOC-R45 @FOC-R46 @I6 @FLOW.05
  Scenario: US-17 AC2 (main)
    Given the clock reads 09:59 and an armed task is on the day from 10:00 to 11:00
    And the Stint stand-in plays contract v2
    When the clock moves to 10:00
    Then the Stint stand-in receives one start request with focus until 10:55 and a break until 11:00, for that task

  @ui
  @AC_US-17_AC3 @main @FOC-R44
  Scenario: US-17 AC3 (main)
    Given today's day view shows a calendar event, a quick item and a scheduled task
    When Barry opens the day view
    Then only the scheduled task shows a tomato icon

  @ui
  @AC_US-17_AC4 @main @FOC-R46 @D10
  Scenario: US-17 AC4 (main)
    Given the clock reads 09:59 and an armed task is on the day from 10:00 to 10:15
    And the Stint stand-in plays contract v2
    When the clock moves to 10:00
    Then the start request has focus until 10:15 and no break

  @ui
  @AC_US-17_AC5 @main @FOC-R46 @D10
  Scenario: US-17 AC5 (main)
    Given the clock reads 09:59 and an armed task is on the day from 10:00 to 10:20
    And the Stint stand-in plays contract v2
    When the clock moves to 10:00
    Then the start request has focus until 10:15 and a break until 10:20

  @ui @manual
  @AC_US-17_AC6 @main @FOC-R45 @AD-23
  Scenario: US-17 AC6 (main)
    Given an armed task is on the day from 10:00 to 11:00 and the Mac sleeps from 09:50
    And the Stint stand-in plays contract v2
    When the Mac wakes at 10:20
    Then the Stint stand-in receives one start request at once with focus until 10:55 and a break until 11:00

  @ui @manual
  @AC_US-17_AC7 @main @FOC-R45 @FOC-R95
  Scenario: US-17 AC7 (main)
    Given an armed task is on the day from 10:00 to 11:00 and the Mac sleeps from 09:50
    When the Mac wakes at 11:05
    Then no request is sent to the Stint stand-in
    And the task shows as missed with the missed-slot notice
    And one quiet system notification is sent

  @ui
  @AC_US-17_AC8 @main @FOC-R45
  Scenario: US-17 AC8 (main)
    Given the clock reads 10:10 and a task is on the day from 10:00 to 11:00
    And the Stint stand-in plays contract v2
    When Barry clicks the tomato icon of the task
    Then the Stint stand-in receives one start request at once with focus until 10:55 and a break until 11:00

  @ui
  @AC_US-17_AC9 @main @FOC-R47 @D7
  Scenario: US-17 AC9 (main)
    Given task A runs its timer for 10:00 to 11:00 and task B is armed for 10:30 to 11:30
    And the Stint stand-in refuses a second start because a timer is active
    When the clock moves to 10:30
    Then task B shows the waiting state
    And no notice shows

  @ui
  @AC_US-17_AC10 @main @FOC-R47 @D7
  Scenario: US-17 AC10 (main)
    Given task B waits for its slot of 10:30 to 11:30 while the timer of task A runs
    And the Stint stand-in plays contract v2
    When Stint's status shows no running timer at 11:00
    Then the Stint stand-in receives one start request for task B with focus until 11:25 and a break until 11:30

  @ui
  @AC_US-17_AC11 @main @FOC-R47
  Scenario: US-17 AC11 (main)
    Given task B waits for its slot of 10:30 to 11:00 while another timer runs until 11:30
    When the clock moves to 11:00
    Then task B shows as missed

  @ui
  @AC_US-17_AC12 @main @FOC-R47 @FOC-R13
  Scenario: US-17 AC12 (main)
    Given a classic Pomodoro runs and a task is armed for 10:00 to 11:00
    When the clock moves to 10:00
    Then the Pomodoro keeps running
    And the task shows the waiting state

  @ui @manual
  @AC_US-17_AC13 @main @FOC-R97 @FOC-R95
  Scenario: US-17 AC13 (main)
    Given Stint is not installed and a task is armed for 10:00 to 11:00
    When the clock moves to 10:00
    Then the task shows as missed
    And the failed-request notice names what failed and the task
    And the Stint-missing notice shows
    And one quiet system notification is sent

  @ui
  @AC_US-17_AC14 @main @FOC-R45 @AD-28
  Scenario: US-17 AC14 (main)
    Given a task is armed for 10:00 to 11:00 and Quadrant is not running at 10:00
    When Barry launches Quadrant at 11:10
    Then the task shows as missed and no request is sent

  @ui
  @AC_US-17_AC15 @corner @FOC-R47 @FOC-R49
  Scenario: US-17 AC15 (corner)
    Given another app paused a running timer and a task is armed for 10:00 to 10:30
    When the clock moves to 10:30
    Then the task shows as missed
    And Quadrant sent no start, no stop and no resume request

  @ui
  @AC_US-17_AC16 @corner @FOC-R47
  Scenario: US-17 AC16 (corner)
    Given task A was armed before task B and both slots begin at 10:00
    When the clock moves to 10:00
    Then the start request is for task A
    And task B shows the waiting state

  @ui @manual
  @AC_US-17_AC17 @corner @FOC-R45 @AD-23 @C4
  Scenario: US-17 AC17 (corner)
    Given an armed task is on the day from 10:00 to 11:00 and the Mac sleeps from 09:50
    And the Stint stand-in plays contract v2
    When the Mac wakes at 10:57
    Then the Stint stand-in receives one request that runs only the break, until 11:00

  @ui
  @AC_US-17_AC18 @corner @AD-24 @FOC-R97
  Scenario: US-17 AC18 (corner)
    Given the Stint stand-in does not answer a start within 3 seconds
    And its status then shows a timer for the task's id
    When the slot of the armed task begins
    Then the task shows the running state and no notice shows

  @ui @manual
  @AC_US-17_AC19 @corner @FOC-R51
  Scenario: US-17 AC19 (corner)
    Given an armed task is on the day from 10:00 to 11:00
    When the timer starts at 10:00
    Then Quadrant sends no system notification for the start

  @ui
  @AC_US-17_AC20 @corner @FOC-R46 @FOC-R63
  Scenario: US-17 AC20 (corner)
    Given the short-task threshold is 30 minutes and an armed task is on the day from 10:00 to 10:25
    And the Stint stand-in plays contract v2
    When the clock moves to 10:00
    Then the start request has focus until 10:25 and no break

  @ui @manual
  @AC_US-17_AC21 @corner @AD-22
  Scenario: US-17 AC21 (corner)
    Given the clock reads 09:00 in Brussels and a task is armed for 10:00 to 11:00
    When the time zone of the Mac changes to London
    Then the task stays armed for 10:00 to 11:00 London time

  @ui
  @AC_US-17_AC22 @corner @FOC-R45 @AD-28 @FLOW.05
  Scenario: US-17 AC22 (corner)
    Given a task is armed for 10:00 to 11:00 and Quadrant is not running at 10:00
    And the Stint stand-in plays contract v2
    When Barry launches Quadrant at 10:20
    Then the Stint stand-in receives one start request at once, with focus until 10:55 and a break until 11:00

  @ui @manual
  @AC_US-17_AC23 @corner @FOC-R45 @AD-23 @C4 @I6
  Scenario: US-17 AC23 (corner)
    Given the Stint stand-in plays contract v1
    And an armed task is on the day from 10:00 to 11:00 and the Mac sleeps from 09:50
    When the Mac wakes at 10:57
    Then no request is sent to the Stint stand-in
    And the entry shows `arm` missed
