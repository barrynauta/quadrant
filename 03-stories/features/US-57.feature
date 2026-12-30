# Generated from US-57.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-57 @P3
Feature: US-57 [macOS] See what waits on me outside my boards
  As a Quadrant user,
  I want to see on Home what others wait for me to do, without it being on a board,
  so that I do not forget it and do not keep it in two places.

  @AC_US-57_AC1 @main @FOC-R101 @FLOW.03 @I14 @D59
  Scenario: US-57 AC1 (main)
    Given the waiting-on-me list holds an item since 22 Dec and an item since 20 Dec
    When Barry opens the home view
    Then the card "Waiting on me" shows 2 items above the tasks
    And the item of 20 Dec comes first, each with its source and since when it waits

  @AC_US-57_AC2 @main @FOC-R101 @D59
  Scenario: US-57 AC2 (main)
    Given the waiting-on-me list holds 7 items
    When Barry opens the home view
    Then the card shows 5 items and a line for the 2 others
    And a click on that line shows all 7

  @AC_US-57_AC3 @main @FOC-R101 @I14 @D59
  Scenario: US-57 AC3 (main)
    Given an item has a web address and another item has the path of a file
    When Barry clicks each of them
    Then the web address opens in the browser
    And the file is shown in Finder and not opened

  @AC_US-57_AC4 @main @FOC-R101 @D59 @needs_US-26
  Scenario: US-57 AC4 (main)
    Given the card shows the item "Answer the review"
    When Barry clicks "Task" on that item
    Then the capture box opens with the title "Answer the review"
    And nothing is saved before Barry saves it

  @AC_US-57_AC5 @main @FOC-R101 @I14 @I4 @D59
  Scenario: US-57 AC5 (main)
    Given the clock reads 21 Dec 2026 10:00 and the card shows an item
    When Barry clicks "Done" on that item
    Then the item leaves the card and an undo shows for 8 seconds
    And the waiting-on-me list is unchanged

  @AC_US-57_AC6 @main @FOC-R101 @D59
  Scenario: US-57 AC6 (main)
    Given Barry clicked "Done" on an item 5 seconds ago
    When Barry clicks the undo
    Then the item is on the card again

  @AC_US-57_AC7 @main @FOC-R101 @I14 @D59
  Scenario: US-57 AC7 (main)
    Given Barry clicked "Done" on an item on 21 Dec 2026 at 10:00
    When the clock moves to 22 Dec 2026 10:01 and the item is still in the list
    Then the item is on the card again

  @AC_US-57_AC8 @corner @FOC-R101 @I14 @D59
  Scenario: US-57 AC8 (corner)
    Given the source "GitHub" was last checked 2 hours ago
    When Barry opens the home view
    Then the card says that "GitHub" was not checked since that time

  @AC_US-57_AC9 @corner @FOC-R101 @I14 @D59
  Scenario: US-57 AC9 (corner)
    Given the file of the waiting-on-me list holds text that is not JSON
    When Barry opens the home view
    Then the card says that the list cannot be read
    And the rest of the home view shows as usual

  @AC_US-57_AC10 @corner @FOC-R101 @D59
  Scenario: US-57 AC10 (corner)
    Given the waiting-on-me list holds no items and its sources were checked in the last hour
    When Barry opens the home view
    Then no card shows

  @AC_US-57_AC11 @corner @FOC-R101 @FOC-R63 @D59
  Scenario: US-57 AC11 (corner)
    Given no waiting-on-me list is set
    When Barry opens the home view
    Then no card shows and no file is read for it

  @AC_US-57_AC12 @corner @FOC-R101 @I4 @D59
  Scenario: US-57 AC12 (corner)
    Given the write of the ticked-off items fails
    When Barry clicks "Done" on an item
    Then the item is on the card again with the line `waiting.notKept`
