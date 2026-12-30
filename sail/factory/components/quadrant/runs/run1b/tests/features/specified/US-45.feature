# Generated from US-45.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-45 @P1
Feature: US-45 [Core] Keep what the app does not understand
  As a Quadrant user,
  I want lines and files the app cannot read to stay untouched and to show as a warning,
  so that nothing in my boards is ever dropped.

  @NAT-15
  @AC_US-45_AC1 @main @FOC-R87 @NAT-16 @AD-04 @I3
  Scenario: US-45 AC1 (main)
    Given the board "Errands" holds the heading `## This week`, a blank line, the prose line `Remember the bins.`, the line `- [?] odd line` and task X
    When I run `focus edit <id of X> --title "New title"`
    Then the heading, the blank line, the prose line and the `- [?]` line are byte for byte as before, in the same place

  @NAT-15
  @AC_US-45_AC2 @main @FOC-R87 @I3 @I2
  Scenario: US-45 AC2 (main)
    Given the board "Errands" holds the line `- [?] odd line` as its line 4
    When I run `focus matrix Errands`
    Then the command exits 0
    And stderr holds one warning line that names the board "Errands" and line 4

  @NAT-15
  @AC_US-45_AC3 @main @FOC-R87 @NAT-16 @I3
  Scenario: US-45 AC3 (main)
    Given task X has the line `- [ ] Fix the gate #low (prio 2) (due 2026-12-30) <!-- id:7f3k9x2m4q -->`
    When I run `focus due 7f3k9x2m4q 2027-01-05`
    Then the line of X is `- [ ] Fix the gate #low (prio 2) (due 2027-01-05) <!-- id:7f3k9x2m4q -->`

  @NAT-15
  @AC_US-45_AC4 @main @FOC-R87 @I3
  Scenario: US-45 AC4 (main)
    Given task X has the child lines `  estimate: 3h` and `  note: ask Bob` in that order
    When I run `focus edit <id of X> --add-note "call first"`
    Then the child lines of X are `  estimate: 3h`, `  note: ask Bob` and `  note: call first`, in that order

  @NAT-15
  @AC_US-45_AC5 @main @FOC-R87 @AD-20 @I3 @I2
  Scenario: US-45 AC5 (main)
    Given the file of the board "Errands" starts with a byte order mark and the hash of the file is noted
    When I run `focus boards --json`
    Then "Errands" is listed with the health `unreadable`
    And the file has the same hash as before

  @negative @NAT-15
  @AC_US-45_AC6 @main @FOC-R87 @I1
  Scenario: US-45 AC6 (main)
    Given the file of the board "Errands" starts with a byte order mark
    When I run `focus add "Buy milk" --board Errands`
    Then the command exits 5 with the error class `unreadable`
    And the file is unchanged

  @NAT-15
  @AC_US-45_AC7 @corner @FOC-R87 @I3
  Scenario: US-45 AC7 (corner)
    Given the file of the board "Errands" holds bytes that are not valid UTF-8
    When I run `focus boards --json`
    Then "Errands" is listed with the health `unreadable`

  @NAT-15
  @AC_US-45_AC8 @corner @FOC-R87 @NAT-16 @I3
  Scenario: US-45 AC8 (corner)
    Given the file of the board "Errands" has CRLF line ends and no final newline
    When I run `focus edit <id of X> --title "New title"`
    Then every line other than the line of X is byte for byte as before, with CRLF ends
    And the file still has no final newline

  @NAT-15
  @AC_US-45_AC9 @corner @FOC-R87 @AD-20
  Scenario: US-45 AC9 (corner)
    Given the file of the board "Errands" is 21 MB
    When I run `focus boards --json`
    Then "Errands" is listed with the health `unreadable`

  @NAT-15
  @AC_US-45_AC10 @corner @FOC-R77 @AD-20
  Scenario: US-45 AC10 (corner)
    Given the board "Errands" holds 501 tasks
    When I run `focus matrix Errands`
    Then the command exits 0 and lists every task
    And stderr holds one warning line about the capacity of "Errands"

  @NAT-15
  @AC_US-45_AC11 @corner @FOC-R77 @AD-20
  Scenario: US-45 AC11 (corner)
    Given the backend holds 11 boards
    When I run `focus boards`
    Then the command exits 0 and lists all 11
    And stderr holds one warning line about the number of boards

  @NAT-15
  @AC_US-45_AC12 @corner @FOC-R77 @AD-20
  Scenario: US-45 AC12 (corner)
    Given the done file of "Errands" holds 20,001 tasks
    When I run `focus completed`
    Then the command exits 0
    And stderr holds one warning line about the done file of "Errands"

  @NAT-15
  @AC_US-45_AC13 @corner @FOC-R32 @AD-04 @NAT-16
  Scenario: US-45 AC13 (corner)
    Given the board "Errands" holds version 0 lines for tasks X and Y
    When I run `focus edit <id of X> --title "New title"`
    Then the line of X follows the version 1 grammar of I3
    And the line of Y is byte for byte as before

  @NAT-15
  @AC_US-45_AC14 @corner @FOC-R87 @I3
  Scenario: US-45 AC14 (corner)
    Given the board "Errands" starts with `<!-- quadrant-board-format: 1 -->`
    When I run `focus add "Buy milk" --board Errands`
    Then the first line is still `<!-- quadrant-board-format: 1 -->`
