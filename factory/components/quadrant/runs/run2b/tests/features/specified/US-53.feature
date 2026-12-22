# Generated from US-53.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-53 @P2
Feature: US-53 [CLI] Use the time horizon in the terminal
  As a Quadrant user,
  I want to limit the terminal lists to a time horizon when I ask for it, and to see everything when I do not,
  so that scripts always see every task and I can still narrow my list.

  @NAT-15 @NAT-09
  @AC_US-53_AC1 @main @FOC-R62 @FLOW.09 @I2
  Scenario: US-53 AC1 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2026-12-24 and 2026-12-31
    When I run `focus list --within week`
    Then the task due 2026-12-24 is listed and the task due 2026-12-31 is not
    And the last line is `1 later task hidden`

  @NAT-15 @NAT-09
  @AC_US-53_AC2 @main @FOC-R62 @FOC-R83 @I2
  Scenario: US-53 AC2 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2026-12-24 and 2030-01-01
    When I run `focus list --json`
    Then both tasks are listed
    And `hiddenCount` is 0

  @NAT-15 @NAT-09
  @AC_US-53_AC3 @corner @FOC-R62 @I2
  Scenario: US-53 AC3 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2026-12-24 and 2030-01-01
    When I run `focus list`
    Then both tasks are listed
    And no line reports hidden tasks

  @NAT-15 @NAT-09
  @AC_US-53_AC4 @main @FOC-R62 @I2
  Scenario: US-53 AC4 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2026-12-24 and 2026-12-31
    When I run `focus list --within week --json`
    Then the JSON lists the task due 2026-12-24 and has `hiddenCount` 1

  @negative @NAT-15 @FD1
  @AC_US-53_AC5 @main @FOC-R22 @FOC-R62 @I2
  Scenario: US-53 AC5 (main)
    Given a backend is set
    When I run `focus day --within week`
    Then the command exits 1 with one line on stderr
    And stdout is empty

  @negative @NAT-15 @FD1
  @AC_US-53_AC6 @main @FOC-R22 @FOC-R62 @I2
  Scenario: US-53 AC6 (main)
    Given a backend is set
    When I run `focus completed --within week`
    Then the command exits 1 with one line on stderr

  @NAT-15 @NAT-09
  @AC_US-53_AC7 @corner @FOC-R62 @I2
  Scenario: US-53 AC7 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks with the key `#urgent`, a quadrant shown on home, due 2026-12-31 and 2027-01-01
    When I run `focus home --within 10d`
    Then the task due 2026-12-31 is listed and the task due 2027-01-01 is not

  @negative @NAT-15 @FD1
  @AC_US-53_AC8 @corner @FOC-R62 @I2
  Scenario: US-53 AC8 (corner)
    Given a backend is set
    When I run `focus list --within 0d`
    Then the command exits 1

  @negative @NAT-15 @FD1
  @AC_US-53_AC9 @corner @FOC-R62 @I2
  Scenario: US-53 AC9 (corner)
    Given a backend is set
    When I run `focus list --within 3651d`
    Then the command exits 1

  @NAT-15
  @AC_US-53_AC10 @corner @FOC-R62 @I2
  Scenario: US-53 AC10 (corner)
    Given a backend is set
    When I run `focus list --within 3650d`
    Then the command exits 0

  @NAT-15 @NAT-09
  @AC_US-53_AC11 @corner @FOC-R19 @FOC-R62 @I2
  Scenario: US-53 AC11 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds an open task due 2026-11-30 and an open task without a date
    When I run `focus matrix Errands --within week`
    Then both tasks are listed
    And no line reports hidden tasks
