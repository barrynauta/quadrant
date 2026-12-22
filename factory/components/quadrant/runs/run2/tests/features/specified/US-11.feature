# Generated from US-11.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-11 @P1
Feature: US-11 [macOS] See outside changes at once
  As a Quadrant user,
  I want the app to show the changes other programs make to my tasks, without any action from me,
  so that it always shows what Claude Code, the terminal and my other tools wrote.

  @ui
  @AC_US-11_AC1 @main @FOC-R29 @FOC-R70 @FLOW.08
  Scenario: US-11 AC1 (main)
    Given the app shows the matrix of board A
    When `focus add` adds a task to board A from the terminal
    Then the task appears in the matrix within 2 seconds of the file landing

  @ui @manual
  @AC_US-11_AC2 @main @FOC-R29 @AD-10
  Scenario: US-11 AC2 (main)
    Given the watch seam is off, the poll interval is 60 seconds and the last poll ran at 10:00:00
    And another program changed board A at 10:00:10
    When the clock moves to 10:01:00
    Then the matrix shows the change

  @ui @manual
  @AC_US-11_AC3 @main @FOC-R29
  Scenario: US-11 AC3 (main)
    Given the watch seam is off and the next poll is not due
    And another program changed board A
    When Barry chooses the manual refresh
    Then the matrix shows the change

  @ui @manual
  @AC_US-11_AC4 @main @FOC-R70 @AD-43
  Scenario: US-11 AC4 (main)
    Given the full fixture is loaded and the app runs
    When a script writes a board file 20 times
    Then the 95th percentile from the file landing to the view updated is under 2 seconds

  @ui
  @AC_US-11_AC5 @main @FOC-R30 @FOC-R82
  Scenario: US-11 AC5 (main)
    Given the event log names `cli:nightly` as the writer of a change to task T
    When the app picks up that change while a save of Barry's change to task T waits
    Then the outside change wins
    And the outside-change notice names task T and the writer `cli:nightly`
    And VoiceOver reads the notice

  @ui
  @AC_US-11_AC6 @main @FOC-R30
  Scenario: US-11 AC6 (main)
    Given another program changed task T and the event log holds no entry for that change
    When the app picks up the change while a save of Barry's change to task T waits
    Then the outside-change notice names task T and the unknown-writer text

  @ui @manual
  @AC_US-11_AC7 @corner @FOC-R92 @AD-10
  Scenario: US-11 AC7 (corner)
    Given the watch seam fails while the app runs
    When the app falls back to the poll
    Then the event log holds a `watcherFellBackToPolling` event

  @ui
  @AC_US-11_AC8 @corner @FOC-R95 @FOC-R30
  Scenario: US-11 AC8 (corner)
    Given Barry is typing in the item view of task T
    When another program changes task U on the same board
    Then the matrix shows the change to task U
    And Barry's typed text for task T is kept

  @ui
  @AC_US-11_AC9 @corner @FOC-R70 @AD-10
  Scenario: US-11 AC9 (corner)
    Given another program writes board A three times within 0.2 seconds
    When the app picks up the changes
    Then the matrix shows the content of the last write

  @ui
  @AC_US-11_AC10 @corner @FOC-R87
  Scenario: US-11 AC10 (corner)
    Given another program writes a task line to board A that cannot be read
    When the app picks up the change
    Then board A shows the unreadable-line warning
    And the other tasks of board A are shown

  @ui @manual
  @AC_US-11_AC11 @corner @FOC-R29 @AD-21
  Scenario: US-11 AC11 (corner)
    Given the Mac sleeps and another program changes board A meanwhile
    When the Mac wakes
    Then the matrix shows the change no later than the next poll
