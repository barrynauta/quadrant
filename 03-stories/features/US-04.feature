# Generated from US-04.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-04 @P1
Feature: US-04 [macOS] Prioritise each board in a matrix
  As a Quadrant user,
  I want to see each board as a matrix of my quadrants and choose which board I look at,
  so that I can prioritise per board.

  @AC_US-04_AC1 @main @FOC-R06 @FOC-R07 @FOC-R14 @D5
  Scenario: US-04 AC1 (main)
    Given the default quadrants are set
    And board A holds a task in each of urgent, important, follow-up and low, one task without a key and one task with the key `#someday`
    When Barry opens the matrix of board A
    Then the matrix shows the four quadrants urgent, important, follow-up and low and the unsorted strip
    And the task without a key and the task with `#someday` are in the unsorted strip

  @AC_US-04_AC2 @main @FOC-R07 @FOC-R86
  Scenario: US-04 AC2 (main)
    Given board A shows a task with the key `#someday` in the unsorted strip
    When Barry changes the date of that task in place
    Then the board file still holds `#someday` on that task's line

  @AC_US-04_AC3 @main @FOC-R14 @FOC-R98
  Scenario: US-04 AC3 (main)
    Given the backend holds boards A, B and C, and board C is unticked
    When Barry opens the board choice of the matrix
    Then "All boards" with the number of their tasks, board A and board B are offered and board C is not

  @AC_US-04_AC4 @main @FOC-R15
  Scenario: US-04 AC4 (main)
    Given the clock reads 21 Dec 2026 10:00
    And the urgent quadrant of board A holds, in file order, tasks due on 24 Dec, on no date, on 22 Dec, on no date and on 22 Dec
    When Barry opens the matrix of board A
    Then the urgent quadrant lists the two tasks of 22 Dec in file order, then 24 Dec, then the two tasks without a date in file order

  @AC_US-04_AC5 @main @FOC-R03
  Scenario: US-04 AC5 (main)
    Given board A holds an important task in progress
    When Barry opens the matrix of board A
    Then the task shows the in-progress marker in the important quadrant

  @AC_US-04_AC6 @main @FOC-R07 @FOC-R63
  Scenario: US-04 AC6 (main)
    Given six quadrants are configured
    When Barry opens the matrix of board A
    Then the matrix shows six quadrants and the unsorted strip

  @AC_US-04_AC7 @main @FOC-R18 @FOC-R19 @D39 @needs_US-28 @needs_US-48
  Scenario: US-04 AC7 (main)
    Given the clock reads 21 Dec 2026 10:00 and the horizon is next month
    And board A holds tasks due on 20 Jan 2027, on 21 Jan 2027, on 1 Dec 2026 and on no date
    When Barry opens the matrix of board A
    Then the tasks due on 20 Jan, on 1 Dec and on no date are shown
    And the task due on 21 Jan is hidden and counted in the hidden-count line

  @AC_US-04_AC8 @main @FOC-R69 @AD-43
  Scenario: US-04 AC8 (main)
    Given the full fixture is loaded and board A holds 500 tasks
    When board A is opened and sorted 20 times
    Then the 95th percentile of the open and sort time is under 200 ms

  @AC_US-04_AC9 @corner @FOC-R07
  Scenario: US-04 AC9 (corner)
    Given one quadrant is configured
    When Barry opens the matrix of board A
    Then the matrix shows that one quadrant and the unsorted strip

  @AC_US-04_AC10 @corner @FOC-R87
  Scenario: US-04 AC10 (corner)
    Given board A holds one task line that cannot be read among readable ones
    When Barry opens the matrix of board A
    Then the readable tasks are shown
    And board A shows the unreadable-line warning

  @AC_US-04_AC11 @corner @FOC-R87
  Scenario: US-04 AC11 (corner)
    Given the file of board B cannot be read
    When Barry opens the matrix of board B
    Then board B shows the unreadable-board error
    And no action that writes to board B is offered

  @AC_US-04_AC12 @corner @FOC-R77 @AD-20
  Scenario: US-04 AC12 (corner)
    Given board A holds 501 tasks
    When Barry opens the matrix of board A
    Then the capacity warning shows
    And all 501 tasks can be read in the matrix

  @AC_US-04_AC13 @corner @FOC-R89 @AD-15 @needs_US-36
  Scenario: US-04 AC13 (corner)
    Given the folder backend is active and the file of board A is not yet downloaded
    When Barry opens the matrix of board A
    Then board A shows the downloading state and is not shown as empty
    And no write goes to the file of board A

  @AC_US-04_AC14 @corner @FOC-R89 @AD-15 @needs_US-36
  Scenario: US-04 AC14 (corner)
    Given the matrix of board A shows the downloading state since 10:00:00 and the file stays not downloaded
    When the clock moves to 10:00:30
    Then board A shows the not-available-offline state with a retry

  @AC_US-04_AC15 @corner @FOC-R89 @AD-15 @needs_US-36
  Scenario: US-04 AC15 (corner)
    Given the matrix of board A shows the not-available-offline state with a retry
    When Barry chooses the retry
    Then the download of the file of board A starts and board A shows the downloading state
    And when the file arrives, the matrix shows the tasks of board A

  @AC_US-04_AC16 @main @FOC-R14 @FOC-R98 @D53
  Scenario: US-04 AC16 (main)
    Given the backend holds the shown boards A and B, each with one urgent task, and the unticked board C with one urgent task
    When Barry opens the matrix for the first time after the launch
    Then the board choice shows "All boards"
    And the urgent quadrant lists the task of board A and the task of board B, each with its board name, and not the task of board C

  @AC_US-04_AC17 @main @FOC-R14 @FOC-R52 @D53
  Scenario: US-04 AC17 (main)
    Given four quadrants are configured
    When Barry opens the matrix in the popover
    Then the four quadrants show in two columns and two rows

  @AC_US-04_AC18 @corner @FOC-R14 @D53
  Scenario: US-04 AC18 (corner)
    Given the urgent quadrant holds more tasks than fit and the important quadrant holds one task
    When Barry scrolls in the urgent quadrant
    Then the other quadrants stay where they are

  @AC_US-04_AC19 @corner @FOC-R82 @D53
  Scenario: US-04 AC19 (corner)
    Given the four default quadrants show
    When Barry looks at a quadrant
    Then its name shows next to its colour, and VoiceOver reads the name
