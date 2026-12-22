# Generated from US-12.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-12 @P2
Feature: US-12 [macOS] See my calendar in the day view
  As a Quadrant user,
  I want to see the events of the calendars I choose next to my planned tasks, or to turn them off,
  so that I can plan my tasks around my meetings.

  @ui @manual
  @AC_US-12_AC1 @main @FOC-R38 @I11 @AD-34
  Scenario: US-12 AC1 (main)
    Given the calendar seam holds the calendars Home and Sport, each with one event today, and only Home is selected
    When Barry opens the day view
    Then the day view shows the event of Home with the name Home
    And it does not show the event of Sport

  @ui @manual
  @AC_US-12_AC2 @main @FOC-R38
  Scenario: US-12 AC2 (main)
    Given Home and Sport are both selected
    When Barry opens the day view
    Then the day view shows the events of both, each with the name of its calendar

  @ui
  @AC_US-12_AC3 @main @FOC-R37 @FOC-R39 @D32
  Scenario: US-12 AC3 (main)
    Given calendar inclusion is on and the day view shows events, a scheduled task and a quick item
    When Barry turns calendar inclusion off in settings
    Then at the next refresh, without a restart, the day view shows only the scheduled task and the quick item

  @ui @manual
  @AC_US-12_AC4 @main @FOC-R39
  Scenario: US-12 AC4 (main)
    Given calendar inclusion is off and the day view shows a scheduled task
    When Barry turns calendar inclusion on with Home selected
    Then at the next refresh the day view shows the events of Home
    And the scheduled task stays in its slot

  @ui
  @AC_US-12_AC5 @main @FOC-R90 @FOC-R82
  Scenario: US-12 AC5 (main)
    Given calendar access is refused
    When Barry opens the day view
    Then the day view shows no events
    And it shows the calendar-off line that says where to turn access on

  @ui @manual
  @AC_US-12_AC6 @main @FOC-R90
  Scenario: US-12 AC6 (main)
    Given the selected calendar Home is no longer available on the Mac
    When Barry opens the day view
    Then the day view shows no events of Home
    And it shows a line that names the calendar Home and points to the calendar choice in settings

  @ui @manual
  @AC_US-12_AC7 @corner @AD-34
  Scenario: US-12 AC7 (corner)
    Given the day view shows the events of Home
    When an event is added to Home in macOS Calendar
    Then the day view shows the new event without any action from Barry

  @ui
  @AC_US-12_AC8 @corner @FOC-R22
  Scenario: US-12 AC8 (corner)
    Given the horizon is next month and a task due on 1 Mar 2027 is on today's day
    When Barry opens the day view
    Then the task is shown in its slot
