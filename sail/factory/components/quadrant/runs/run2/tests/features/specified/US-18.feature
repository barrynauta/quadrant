# Generated from US-18.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-18 @P2
Feature: US-18 [macOS] See the running timer in Quadrant
  As a Quadrant user,
  I want to see how much time is left and whether I am in focus or on a break, in the app and in the menu bar,
  so that I know where I am without opening the timer app.

  @ui
  @AC_US-18_AC1 @main @FOC-R50 @FOC-R91 @I6
  Scenario: US-18 AC1 (main)
    Given the Stint stand-in status shows a planned task in focus, ending in 12 minutes
    When Barry opens the day view
    Then the day view shows 12 minutes left and the focus state as text
    And the menu bar shows the running timer with 12 minutes left
    And Quadrant draws no tomato

  @ui
  @AC_US-18_AC2 @main @FOC-R50
  Scenario: US-18 AC2 (main)
    Given the Stint stand-in status shows the break of a planned task, ending in 4 minutes
    When Barry opens the day view
    Then the day view shows 4 minutes left and the break state as text

  @ui
  @AC_US-18_AC3 @main @FOC-R50 @FOC-R82
  Scenario: US-18 AC3 (main)
    Given the Stint stand-in status shows a timer in focus with 12 minutes left
    When VoiceOver reads the timer in the day view
    Then VoiceOver reads the time left and the focus state

  @ui
  @AC_US-18_AC4 @main @FOC-R49 @FOC-R91
  Scenario: US-18 AC4 (main)
    Given another app paused the running timer
    When Barry opens the day view
    Then the timer shows as paused
    And Quadrant sends no resume request

  @ui
  @AC_US-18_AC5 @main @FOC-R49
  Scenario: US-18 AC5 (main)
    Given the Stint stand-in status shows a timer started by another app
    When Barry opens the app
    Then the app shows it as a timer without a task

  @ui
  @AC_US-18_AC6 @main @FOC-R49 @FOC-R57
  Scenario: US-18 AC6 (main)
    Given `focus start` from the terminal started the timer of task T
    When Barry opens the day view
    Then the timer shows with task T

  @ui
  @AC_US-18_AC7 @main @FOC-R97 @FOC-R79
  Scenario: US-18 AC7 (main)
    Given Stint is not installed
    When Barry opens the day view
    Then the Stint-missing line shows where the timer would be
    And the rest of the day view works

  @ui
  @AC_US-18_AC8 @corner @FOC-R97
  Scenario: US-18 AC8 (corner)
    Given the Stint status file cannot be read
    When the app reads the timer status
    Then the failed-request notice names what failed

  @ui @manual
  @AC_US-18_AC9 @corner @FOC-R71
  Scenario: US-18 AC9 (corner)
    Given the Stint status shows a timer that ends at 10:30:00 and the Mac sleeps from 10:00
    When the Mac wakes at 10:20:00
    Then the app shows 10 minutes left, right within 1 second

  @ui
  @AC_US-18_AC10 @corner @AD-24
  Scenario: US-18 AC10 (corner)
    Given the app shows a running timer that ends at 10:30:00
    When Stint's status shows no timer from 10:30:00
    Then by 10:30:02 the app no longer shows a running timer

  @ui @FD4
  @AC_US-18_AC11 @corner @AD-24
  Scenario: US-18 AC11 (corner)
    Given the Stint status says running with an end of 10:30:00 and the clock reads 10:30:06
    When the app reads the status
    Then the app shows no running timer
