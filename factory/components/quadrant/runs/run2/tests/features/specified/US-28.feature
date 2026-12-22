# Generated from US-28.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-28 @P2
Feature: US-28 [Core] Hide tasks due beyond a time horizon
  As a Quadrant user,
  I want to hide tasks that are due beyond a time horizon I choose,
  so that the board shows only what is relevant now.

  @NAT-15 @NAT-09
  @AC_US-28_AC1 @main @FOC-R18 @FOC-R62 @STD-07
  Scenario: US-28 AC1 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2027-01-20 and 2027-01-21
    When I run `focus matrix Errands --within month`
    Then the task due 2027-01-20 is listed
    And the task due 2027-01-21 is not listed
    And the last line is `1 later task hidden`

  @NAT-15 @NAT-09
  @AC_US-28_AC2 @main @FOC-R18 @STD-07
  Scenario: US-28 AC2 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2026-12-28 and 2026-12-29
    When I run `focus matrix Errands --within week`
    Then the task due 2026-12-28 is listed and the task due 2026-12-29 is not

  @NAT-15 @NAT-09
  @AC_US-28_AC3 @main @FOC-R18 @STD-07
  Scenario: US-28 AC3 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2027-03-21 and 2027-03-22
    When I run `focus matrix Errands --within 3months`
    Then the task due 2027-03-21 is listed and the task due 2027-03-22 is not

  @NAT-15 @NAT-09
  @AC_US-28_AC4 @main @FOC-R19 @FOC-R18
  Scenario: US-28 AC4 (main)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds an open task due 2026-12-01, an open task without a date and an open task due 2027-06-01
    When I run `focus matrix Errands --within week --json`
    Then the overdue task and the task without a date are listed
    And `hiddenCount` is 1

  @NAT-15 @NAT-09
  @AC_US-28_AC5 @main @FOC-R21 @AD-21 @STD-07
  Scenario: US-28 AC5 (main)
    Given the board "Errands" holds an open task due 2027-01-21
    And the clock reads 2026-12-22 00:00 in time zone Europe/Brussels
    When I run `focus matrix Errands --within month`
    Then the task due 2027-01-21 is listed

  @NAT-15 @NAT-09
  @AC_US-28_AC6 @corner @FOC-R21 @AD-21 @STD-07
  Scenario: US-28 AC6 (corner)
    Given the board "Errands" holds an open task due 2027-01-21
    And the clock reads 2026-12-21 23:59 in time zone Europe/Brussels
    When I run `focus matrix Errands --within month`
    Then the task due 2027-01-21 is not listed

  @NAT-15 @NAT-09
  @AC_US-28_AC7 @main @FOC-R22 @FLOW.04 @I2
  Scenario: US-28 AC7 (main)
    Given the clock reads 2026-12-21 08:00
    And the task "Renew the passport", due 2027-06-01, is on today's day plan from 10:00 to 10:30
    And the saved horizon setting is next month
    When I run `focus day`
    Then "Renew the passport" is listed from 10:00 to 10:30

  @NAT-15 @NAT-09
  @AC_US-28_AC8 @main @FOC-R22 @I2
  Scenario: US-28 AC8 (main)
    Given the clock reads 2026-12-21 10:00
    And the task "Renew the passport", due 2027-06-01, was completed at 2026-12-21 09:00
    When I run `focus completed`
    Then "Renew the passport" is listed

  @NAT-15 @NAT-09
  @AC_US-28_AC9 @corner @FOC-R18 @FOC-R03
  Scenario: US-28 AC9 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds an in-progress task due 2027-02-15
    When I run `focus matrix Errands --within month --json`
    Then the task is not listed
    And `hiddenCount` is 1

  @NAT-15 @NAT-09
  @AC_US-28_AC10 @corner @FOC-R18 @FOC-R62
  Scenario: US-28 AC10 (corner)
    Given the clock reads 2026-12-21 10:00
    And the board "Errands" holds open tasks due 2027-06-01 and 2030-01-01
    When I run `focus matrix Errands --within all --json`
    Then both tasks are listed
    And `hiddenCount` is 0
