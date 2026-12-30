# Generated from US-23.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-23 @P3
Feature: US-23 [macOS] Glance at a desktop widget
  As a Quadrant user,
  I want a desktop widget that shows my focus, my next items or my most important tasks, and opens the app at a task,
  so that I can glance without opening the app.

  @ui @wip
  @AC_US-23_AC1 @main @FOC-R55 @S8 @AD-35
  Scenario: US-23 AC1 (main)
    Given the widget snapshot holds three urgent tasks of shown boards
    When Barry looks at the large widget
    Then the large widget lists the three tasks

  @ui @wip
  @AC_US-23_AC2 @main @FOC-R55 @S8
  Scenario: US-23 AC2 (main)
    Given the widget snapshot holds the focus task T and a timer in focus with 12 minutes left
    When Barry looks at the small widget
    Then the small widget shows task T, the focus state and the time left as a system timer text

  @ui @wip
  @AC_US-23_AC3 @main @FOC-R55 @S8
  Scenario: US-23 AC3 (main)
    Given the widget snapshot holds the next three day items
    When Barry looks at the medium widget
    Then the medium widget shows those three items

  @ui @wip
  @AC_US-23_AC4 @main @FOC-R55 @I8 @S8 @FLOW.10
  Scenario: US-23 AC4 (main)
    Given the large widget lists task T
    When Barry taps task T
    Then the app opens at task T
    And nothing is written to any board file or the app state

  @ui @wip
  @AC_US-23_AC5 @main @FOC-R55 @AD-36 @S8
  Scenario: US-23 AC5 (main)
    Given the widget shows a task whose id no board holds any more
    When Barry taps the task
    Then the app opens the home view

  @ui @wip
  @AC_US-23_AC6 @main @FOC-R55 @S8
  Scenario: US-23 AC6 (main)
    Given there is no widget snapshot
    When Barry looks at the widget
    Then the widget shows the no-data text

  @ui @wip
  @AC_US-23_AC7 @corner @FOC-R55 @FOC-R20 @S8
  Scenario: US-23 AC7 (corner)
    Given the saved horizon is next month and the quick switch in the app shows every task
    And a task is due 60 days from today
    When the snapshot is written
    Then the large widget does not list that task

  @ui @wip
  @AC_US-23_AC8 @corner @FOC-R55 @FOC-R98 @S8
  Scenario: US-23 AC8 (corner)
    Given board B is unticked and holds an urgent task
    When the snapshot is written
    Then no widget lists the task of board B

  @ui @wip
  @AC_US-23_AC9 @corner @AD-35 @S8
  Scenario: US-23 AC9 (corner)
    Given the clock reads 12:00 and the snapshot was written at 10:30
    When Barry looks at the widget
    Then the widget shows the snapshot with the updated-at text naming 10:30

  @ui @wip
  @AC_US-23_AC10 @corner @AD-35 @S8
  Scenario: US-23 AC10 (corner)
    Given the clock reads 22 Dec 00:30 and the snapshot was written on 21 Dec at 23:00
    When Barry looks at the widget
    Then the widget shows the no-data text

  @ui @wip
  @AC_US-23_AC11 @corner @AD-36 @S8
  Scenario: US-23 AC11 (corner)
    Given the app is running
    When the link `quadrant://task/../x` is opened
    Then the app opens the home view and writes nothing

  @ui @wip
  @AC_US-23_AC12 @corner @FOC-R02 @S8
  Scenario: US-23 AC12 (corner)
    Given the snapshot holds a task without an id
    When Barry looks at the large widget
    Then the task is listed without a link
    And the widget writes no id

  @ui @wip
  @AC_US-23_AC13 @corner @FOC-R55 @FOC-R82 @S8
  Scenario: US-23 AC13 (corner)
    Given VoiceOver is on and the widget snapshot holds the focus task T and a timer in focus with 12 minutes left
    When VoiceOver reads the small widget, once in light and once in dark
    Then VoiceOver reads task T, the focus state and the time left each time
