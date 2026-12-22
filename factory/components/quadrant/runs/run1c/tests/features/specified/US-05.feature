# Generated from US-05.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-05 @P1
Feature: US-05 [Core] Order tasks by date and mark overdue ones
  As a Quadrant user,
  I want my tasks ordered by date, with the late ones clearly marked,
  so that what is late stands out.

  @NAT-15 @NAT-09
  @AC_US-05_AC1 @main @FOC-R15 @FLOW.03 @I2
  Scenario: US-05 AC1 (main)
    Given the clock reads 2026-12-21 10:00 in time zone Europe/Brussels
    And the test board "Errands" holds, in this file order, open tasks A due 2026-12-24, B without a date and C due 2026-12-22, all with the key `#important`
    When I run `focus matrix Errands`
    Then the quadrant important lists C, A and B in that order
    And the command exits 0

  @NAT-15
  @AC_US-05_AC2 @main @FOC-R15 @FOC-R09 @I2
  Scenario: US-05 AC2 (main)
    Given the test board "Errands" holds, in this file order, open tasks E and D, both due 2026-12-23, then undated tasks G and F, all in one quadrant
    When I run `focus matrix Errands --json`
    Then the tasks of that quadrant come in the order E, D, G, F

  @NAT-15
  @AC_US-05_AC3 @main @FOC-R09 @FLOW.03 @I2
  Scenario: US-05 AC3 (main)
    Given `boards.json` of the test KB lists the board "Garden" before the board "Errands"
    And each board holds one open task due 2026-12-23 with the key `#urgent`, a quadrant shown on home
    When I run `focus home`
    Then the task of "Garden" is listed before the task of "Errands"

  @NAT-15 @NAT-09
  @AC_US-05_AC4 @main @FOC-R15 @FOC-R82 @FOC-R71 @STD-07
  Scenario: US-05 AC4 (main)
    Given the clock reads 2026-12-21 09:00 in time zone Europe/Brussels
    And the open task "Pay the invoice" is due 2026-12-18
    When I run `focus matrix Errands`
    Then the line of "Pay the invoice" carries the text marker `overdue 3d`

  @NAT-15 @NAT-09
  @AC_US-05_AC5 @corner @FOC-R71 @AD-21 @STD-07
  Scenario: US-05 AC5 (corner)
    Given the clock reads 2026-12-21 23:59 in time zone Europe/Brussels
    And the open task "Pay the invoice" is due 2026-12-21
    When I run `focus matrix Errands`
    Then the line of "Pay the invoice" carries no overdue marker

  @NAT-15 @NAT-09
  @AC_US-05_AC6 @corner @FOC-R71 @AD-21 @STD-07
  Scenario: US-05 AC6 (corner)
    Given the clock reads 2026-12-22 00:00 in time zone Europe/Brussels
    And the open task "Pay the invoice" is due 2026-12-21
    When I run `focus matrix Errands`
    Then the line of "Pay the invoice" carries the marker `overdue 1d`

  @NAT-15 @NAT-09
  @AC_US-05_AC7 @corner @FOC-R09 @AD-21 @STD-07
  Scenario: US-05 AC7 (corner)
    Given the clock reads 2026-12-22 00:30 in time zone Europe/Brussels
    And the open task "Pay the invoice" is due 2026-12-21
    And the time zone of the Mac is changed to America/New_York, where the local time is 2026-12-21 18:30
    When I run `focus matrix Errands`
    Then the line of "Pay the invoice" carries no overdue marker

  @NAT-15 @NAT-09
  @AC_US-05_AC8 @corner @FOC-R82 @FOC-R15 @I2
  Scenario: US-05 AC8 (corner)
    Given the open task "Pay the invoice" is due three days before the clock's date
    And stdout is not a terminal
    When I run `focus matrix Errands`
    Then the output holds no escape sequence
    And the line of "Pay the invoice" still carries the marker `overdue 3d`

  @NAT-15 @NAT-09
  @AC_US-05_AC9 @corner @FOC-R15 @FOC-R03
  Scenario: US-05 AC9 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds an in-progress task X due 2026-12-24 and before it in the file an open task Y due 2026-12-23, in one quadrant
    When I run `focus matrix Errands`
    Then Y is listed before X
    And X carries the marker `[~]`
