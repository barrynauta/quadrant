# Generated from US-33.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-33 @P2
Feature: US-33 [macOS] Stop a timer or disarm a task in the app
  As a Quadrant user,
  I want to stop the running timer or disarm an armed task from the app,
  so that I stay in charge when my plans change.

  @ui
  @AC_US-33_AC1 @main @FOC-R91 @FLOW.05
  Scenario: US-33 AC1 (main)
    Given a timer runs for a task on the day from 10:00 to 11:00
    When Barry presses stop
    Then the Stint stand-in receives one stop request
    And the task stays on the day, unarmed, and its state is unchanged

  @ui
  @AC_US-33_AC2 @main @FOC-R91
  Scenario: US-33 AC2 (main)
    Given the clock reads 09:00 and a task is armed for 10:00 to 11:00
    When Barry disarms the task
    Then the task shows as unarmed
    And at 10:00 no start request is sent

  @ui
  @AC_US-33_AC3 @main @FOC-R91 @FOC-R49
  Scenario: US-33 AC3 (main)
    Given a timer started by another app runs
    When Barry presses stop in Quadrant
    Then the Stint stand-in receives one stop request

  @ui
  @AC_US-33_AC4 @main @FOC-R91
  Scenario: US-33 AC4 (main)
    Given a timer runs for a planned task
    When Barry looks for a pause control in Quadrant
    Then Quadrant offers no pause control

  @ui
  @AC_US-33_AC5 @main @FOC-R91 @FOC-R95
  Scenario: US-33 AC5 (main)
    Given the Stint stand-in fails a stop request
    When Barry presses stop
    Then the failed-request notice shows
    And the task shows as running until Stint's status shows no timer

  @ui
  @AC_US-33_AC6 @corner @FOC-R91 @FOC-R47
  Scenario: US-33 AC6 (corner)
    Given task B waits while another timer runs
    When Barry disarms task B
    Then task B shows as unarmed
    And no start request is sent for task B when the other timer ends

  @ui
  @AC_US-33_AC7 @corner @FOC-R44 @FOC-R45
  Scenario: US-33 AC7 (corner)
    Given the clock reads 10:20, and Barry stopped the timer of a task on the day from 10:00 to 11:00
    When Barry clicks the tomato icon of the task again
    Then the Stint stand-in receives one start request at once with focus until 10:55 and a break until 11:00

  @ui
  @AC_US-33_AC8 @corner @FOC-R97
  Scenario: US-33 AC8 (corner)
    Given Stint is not installed
    When Barry presses stop
    Then the failed-request notice names what failed
    And the Stint-missing notice shows
