# Generated from US-10.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-10 @P2
Feature: US-10 [macOS] Hand a task to Claude Code
  As a Quadrant user,
  I want to send a task to Claude Code with one button and read what is sent before I confirm it,
  so that Claude Code can work on it while I stay in control.

  @ui @manual
  @AC_US-10_AC1 @main @FOC-R27 @I7 @AD-30 @FLOW.07
  Scenario: US-10 AC1 (main)
    Given the Warp, marker and pasteboard seams are faked, and the marker appears 3 seconds after the launch
    When Barry presses the send-to-Claude-Code button of a task
    Then the launch configuration is written without any task text
    And 2 seconds after the marker one paste of the cleaned text is sent to Warp
    And no Return is sent

  @ui @manual
  @AC_US-10_AC2 @main @FOC-R27 @FOC-R28 @I7
  Scenario: US-10 AC2 (main)
    Given a task has a title, a description, a date, a board, a quadrant, notes, links, subtasks and an id
    When Barry presses the send-to-Claude-Code button
    Then the pasted text starts with the instruction lines, then the data block between two lines with the handoff token
    And the data block holds the title, description, date, board, quadrant, notes, links, subtasks and id
    And the instruction asks Claude Code to ask Barry for confirmation and only then to run `focus done <id> --source claude-code`

  @ui @manual
  @AC_US-10_AC3 @main @FOC-R27
  Scenario: US-10 AC3 (main)
    Given the marker seam writes the marker only 10 seconds after the launch
    When Barry presses the send-to-Claude-Code button
    Then the button shows the busy state right after the press
    And a second press while the handoff waits for the marker opens no second launch configuration

  @ui @manual
  @AC_US-10_AC4 @main @FOC-R27 @I7
  Scenario: US-10 AC4 (main)
    Given the marker seam never writes the marker
    When Barry presses the send-to-Claude-Code button
    Then after 15 seconds the handoff error shows the text `handoff.error.noStart`
    And nothing is pasted
    And the cleaned text is on the pasteboard of this Mac only

  @ui @manual
  @AC_US-10_AC5 @main @FOC-R27 @I7
  Scenario: US-10 AC5 (main)
    Given a task whose cleaned text is longer than 8,000 characters
    When Barry presses the send-to-Claude-Code button
    Then the handoff error shows the text `handoff.error.length`
    And nothing is pasted
    And the cleaned text is on the pasteboard of this Mac only

  @ui @manual
  @AC_US-10_AC6 @main @FOC-R27
  Scenario: US-10 AC6 (main)
    Given the paste seam reports that macOS refuses the permission to paste
    When Barry presses the send-to-Claude-Code button
    Then the handoff error shows the text `handoff.error.permission`
    And nothing is pasted and the cleaned text is on the pasteboard of this Mac only

  @ui @manual
  @AC_US-10_AC7 @main @FOC-R27 @D45 @I7
  Scenario: US-10 AC7 (main)
    Given the marker appears but another app is in front at the moment of the paste
    When Barry presses the send-to-Claude-Code button
    Then nothing is pasted
    And the handoff error shows the text `handoff.error.notFront` and the cleaned text is on the pasteboard of this Mac only

  @ui @manual
  @AC_US-10_AC8 @main @FOC-R81 @I7
  Scenario: US-10 AC8 (main)
    Given the handoff error put the cleaned text on the pasteboard at 10:00:00
    When the clock moves to 10:02:00
    Then the pasteboard no longer holds the cleaned text

  @ui
  @AC_US-10_AC9 @main @FOC-R29 @FLOW.07
  Scenario: US-10 AC9 (main)
    Given the matrix shows a task that was handed to Claude Code
    When `focus done <id> --source claude-code` completes the task from the terminal
    Then the task leaves the matrix within 2 seconds

  @ui @manual
  @AC_US-10_AC10 @corner @FOC-R81 @I7
  Scenario: US-10 AC10 (corner)
    Given the handoff error put the cleaned text on the pasteboard at 10:00:00, and Barry copied other text at 10:01:00
    When the clock moves to 10:02:00
    Then the pasteboard still holds Barry's other text

  @ui @manual
  @AC_US-10_AC11 @corner @FOC-R27 @I7
  Scenario: US-10 AC11 (corner)
    Given a task title holds an escape sequence, a zero-width character, a tag character, U+2028, CR and CRLF
    And its description holds a line that starts with `---`
    When Barry presses the send-to-Claude-Code button
    Then the pasted text holds none of these characters and only LF line breaks
    And the description line starts with a space before `---`

  @ui @manual
  @AC_US-10_AC12 @corner @I7
  Scenario: US-10 AC12 (corner)
    Given the state folder path holds a space and a quote
    When Barry presses the send-to-Claude-Code button
    Then the command line of the launch configuration, parsed as the shell receives it, gives the marker path as one word

  @ui @manual
  @AC_US-10_AC13 @corner @I7
  Scenario: US-10 AC13 (corner)
    Given a handoff ended, once with a paste and once with an error
    When each handoff ends
    Then the ready marker and the launch configuration file are deleted

  @ui
  @AC_US-10_AC14 @corner @FOC-R02
  Scenario: US-10 AC14 (corner)
    Given a task has no id yet
    When Barry opens the task
    Then the send-to-Claude-Code button is not offered

  @ui @manual
  @AC_US-10_AC15 @corner @FOC-R27 @AD-19 @AD-30 @I7
  Scenario: US-10 AC15 (corner)
    Given a task whose cleaned text is exactly 8,000 characters
    When Barry presses the send-to-Claude-Code button and the marker appears
    Then the text is pasted without Enter
    And no handoff error shows
