# Generated from US-54.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-54 @P2
Feature: US-54 [CLI] See my day and control the timer in the terminal
  As a Quadrant user,
  I want to see my day as a list and to start, stop or check the focus timer from the terminal,
  so that I can plan and focus without switching to the app.

  @NAT-15
  @AC_US-54_AC1 @main @FOC-R61 @FOC-R59 @AD-34 @I11 @I2
  Scenario: US-54 AC1 (main)
    Given the CLI may read the calendar and the calendar source holds the event "Dentist" from 09:00 to 09:30 today
    And today holds task X from 10:00 to 10:30 and the quick item "Lunch" from 12:00 to 12:30
    When I run `focus day`
    Then the output lists "Dentist", X and "Lunch" in time order, one block per line, with start and end times

  @NAT-15 @FD15
  @AC_US-54_AC2 @main @FOC-R61 @AD-34 @I2
  Scenario: US-54 AC2 (main)
    Given macOS has not yet determined calendar access for the CLI
    When I run `focus day`
    Then the command exits 0 and lists the scheduled tasks and quick items
    And one line says "open Quadrant to allow the calendar"
    And the calendar source received no access request

  @NAT-15 @FD15
  @AC_US-54_AC3 @corner @FOC-R61 @AD-34
  Scenario: US-54 AC3 (corner)
    Given macOS has refused calendar access for the CLI
    When I run `focus day`
    Then the command exits 0
    And one line says "open Quadrant to allow the calendar"

  @NAT-15 @NAT-09
  @AC_US-54_AC4 @main @FOC-R59 @FOC-R45 @I6 @AD-28
  Scenario: US-54 AC4 (main)
    Given the Stint stand-in has no timer running
    And the clock reads 2026-12-21 10:05 and task X is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the command exits 0
    And the Stint stand-in receives one start request for X
    And `focus day --json` shows the entry of X with `arm` running

  @NAT-15 @NAT-09
  @AC_US-54_AC5 @main @FOC-R59 @AD-28
  Scenario: US-54 AC5 (main)
    Given the clock reads 2026-12-21 08:00 and task X is on today's day plan from 10:00 to 10:30
    When I run `focus start <id of X>`
    Then the command exits 0
    And the Stint stand-in receives no request
    And `focus day --json` shows the entry of X with `arm` armed

  @negative @NAT-15 @FD1
  @AC_US-54_AC6 @main @FOC-R59 @I2
  Scenario: US-54 AC6 (main)
    Given task X is not on today's day plan
    When I run `focus start <id of X>`
    Then the command exits 4 with a message that says to plan it first

  @NAT-15
  @AC_US-54_AC7 @main @FOC-R91 @I6 @I2
  Scenario: US-54 AC7 (main)
    Given the Stint stand-in runs the timer Quadrant started for task X
    When I run `focus stop`
    Then the command exits 0
    And the Stint stand-in receives one stop request
    And `focus day --json` shows the entry of X with `arm` unarmed

  @NAT-15
  @AC_US-54_AC8 @main @FOC-R91 @I2
  Scenario: US-54 AC8 (main)
    Given no timer runs in the Stint stand-in
    When I run `focus stop`
    Then the command exits 0
    And stderr holds one line
    And the Stint stand-in receives no request

  @NAT-15
  @AC_US-54_AC9 @main @FOC-R91 @I2
  Scenario: US-54 AC9 (main)
    Given task X is armed on today's day plan
    When I run `focus disarm <id of X>`
    Then the command exits 0
    And `focus day --json` shows the entry of X with `arm` unarmed

  @NAT-15
  @AC_US-54_AC10 @corner @FOC-R91 @I2
  Scenario: US-54 AC10 (corner)
    Given task X is on today's day plan and not armed
    When I run `focus disarm <id of X>`
    Then the command exits 0
    And stderr holds one line

  @NAT-15 @NAT-09
  @AC_US-54_AC11 @main @FOC-R59 @FOC-R49 @FOC-R92 @I2
  Scenario: US-54 AC11 (main)
    Given the app is closed and the Stint stand-in status shows a focus phase that ends at 10:25, with the clock at 10:05
    When I run `focus status --json`
    Then the JSON shows the timer in the focus phase with 20 minutes left
    And it shows the backend and its folder, watching or polling, the last 5 events, the count of failed event log appends, and the app and CLI versions

  @NAT-15
  @AC_US-54_AC12 @corner @FOC-R91 @I2
  Scenario: US-54 AC12 (corner)
    Given the Stint stand-in runs a timer started by another app
    When I run `focus stop`
    Then the Stint stand-in receives one stop request

  @NAT-15 @NAT-09
  @AC_US-54_AC13 @corner @FOC-R98 @FOC-R59 @I2
  Scenario: US-54 AC13 (corner)
    Given the board "Garden" is hidden, its task X is on today's day plan from 10:00 to 10:30, and the clock reads 10:05
    When I run `focus start <id of X>`
    Then the command exits 0 and the Stint stand-in receives one start request for X

  @AC_US-54_AC14 @corner @FOC-R91 @I6
  Scenario: US-54 AC14 (corner)
    Given task X is running in the Stint stand-in
    When I run every command of I2 that acts on the timer
    Then the Stint stand-in never receives `pause` or `resume`
