# Generated from US-50.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-50 @P2
Feature: US-50 [Core] Plan a task on my day and take it off again
  As a Quadrant user,
  I want to put a task on a day at a free time and take it off again, while it stays on its board,
  so that my planning can change without touching my tasks.

  @NAT-15 @NAT-09
  @AC_US-50_AC1 @main @FOC-R40 @FOC-R59 @FOC-R43 @I2 @I4
  Scenario: US-50 AC1 (main)
    Given the clock reads 2026-12-21 09:05
    And today holds an entry from 09:15 to 09:45
    And task X has no duration and the default block is 30 minutes
    When I run `focus plan <id of X>`
    Then `focus day` lists X from 09:45 to 10:15

  @NAT-15 @NAT-09
  @AC_US-50_AC2 @main @FOC-R40 @FOC-R59 @I2
  Scenario: US-50 AC2 (main)
    Given the clock reads 2026-12-21 09:05 and task X is not on the day
    When I run `focus plan <id of X> --at 14:00 --length 45`
    Then `focus day` lists X from 14:00 to 14:45

  @NAT-15 @NAT-09
  @AC_US-50_AC3 @main @FOC-R59 @I2
  Scenario: US-50 AC3 (main)
    Given the clock reads 2026-12-21 09:05
    When I run `focus plan <id of X> --date 2026-12-23 --at 10:00`
    Then `focus day --date 2026-12-23` lists X from 10:00
    And `focus day` does not list X

  @NAT-15
  @AC_US-50_AC4 @main @FOC-R96 @FOC-R59 @I2
  Scenario: US-50 AC4 (main)
    Given task X is on today's day plan and the hash of its board file is noted
    When I run `focus unplan <id of X>`
    Then the command exits 0
    And `focus day` does not list X
    And the board file has the same hash as before

  @NAT-15
  @AC_US-50_AC5 @main @FOC-R96 @I2
  Scenario: US-50 AC5 (main)
    Given task X is not on today's day plan
    When I run `focus unplan <id of X>`
    Then the command exits 0
    And stderr holds one line
    And `day.json` is unchanged

  @NAT-15
  @AC_US-50_AC6 @main @FOC-R40 @S7
  Scenario: US-50 AC6 (main)
    Given task X is on today's day plan from 10:00 to 10:30
    When I run `focus plan <id of X> --at 11:00`
    Then `focus day` lists X once, from 11:00 to 11:30

  @NAT-15 @NAT-09
  @AC_US-50_AC7 @main @FOC-R40 @I4
  Scenario: US-50 AC7 (main)
    Given task X is on today's day plan from 10:00 to 10:30 and the clock reads 10:40
    When I run `focus done <id of X>`
    Then `focus day --json` still lists the entry of X, marked done, with the title X had at completion

  @NAT-15 @NAT-09
  @AC_US-50_AC8 @corner @FOC-R40 @FOC-R37 @AD-34
  Scenario: US-50 AC8 (corner)
    Given the clock reads 2026-12-21 09:05, calendar inclusion is on, and the CLI may read the calendar
    And the calendar source holds an event from 09:15 to 09:45
    When I run `focus plan <id of X>`
    Then `focus day` lists X from 09:45

  @NAT-15 @NAT-09
  @AC_US-50_AC9 @corner @FOC-R40 @AD-22 @STD-07
  Scenario: US-50 AC9 (corner)
    Given the time zone is Europe/Brussels and the clock reads 2027-03-27 20:00
    When I run `focus plan <id of X> --date 2027-03-28 --at 02:30`
    Then `focus day --date 2027-03-28` lists X from 03:00

  @NAT-15 @NAT-09
  @AC_US-50_AC10 @corner @FOC-R40 @AD-22 @STD-07
  Scenario: US-50 AC10 (corner)
    Given task X is on the day of 2026-12-21 from 10:00 to 10:30 in time zone Europe/Brussels
    And the time zone of the Mac is changed to Europe/London
    When I run `focus day`
    Then X is listed from 10:00 to 10:30

  @NAT-15 @NAT-09
  @AC_US-50_AC11 @corner @FOC-R41 @AD-22 @STD-07
  Scenario: US-50 AC11 (corner)
    Given `day.json` holds the quick item "Lunch" on 2026-12-21
    And the clock reads 2026-12-22 00:01
    When I run `focus day --date 2026-12-21`
    Then "Lunch" is not listed
    And `day.json` no longer holds "Lunch"

  @NAT-15
  @AC_US-50_AC12 @corner @FOC-R43 @D6 @I2
  Scenario: US-50 AC12 (corner)
    Given today holds task Y from 09:00 to 10:00
    When I run `focus plan <id of X> --at 09:30`
    Then the command exits 0
    And `focus day` lists both X and Y

  @NAT-15
  @AC_US-50_AC13 @corner @FOC-R98 @FOC-R59 @I2
  Scenario: US-50 AC13 (corner)
    Given the board "Garden" is hidden and holds task X
    When I run `focus plan <id of X> --at 10:00`
    Then the command exits 0
    And `focus day` lists X with the board name "Garden"

  @negative @NAT-15 @FD1
  @AC_US-50_AC14 @corner @FOC-R59 @I2
  Scenario: US-50 AC14 (corner)
    Given a backend is set
    When I run `focus plan <id of X> --at 25:00`
    Then the command exits 1
    And `day.json` is unchanged

  @negative @NAT-15 @FD1
  @AC_US-50_AC15 @corner @FOC-R59 @I2
  Scenario: US-50 AC15 (corner)
    Given no task has the id zzzz9999zz
    When I run `focus plan zzzz9999zz`
    Then the command exits 2

  @NAT-15
  @AC_US-50_AC16 @corner @FOC-R96 @FOC-R59 @I2
  Scenario: US-50 AC16 (corner)
    Given task X is on the day of 2026-12-22 from 10:00 to 10:30 and on today's day from 14:00 to 14:30
    When I run `focus unplan <id of X> --date 2026-12-22`
    Then the command exits 0
    And `focus day --date 2026-12-22` no longer lists X and `focus day` still lists X from 14:00

  @NAT-15 @NAT-09
  @AC_US-50_AC17 @corner @FOC-R40 @AD-22 @I2 @C53
  Scenario: US-50 AC17 (corner)
    Given the clock reads 2026-12-21 23:50 and today holds no entry
    When I run `focus plan <id of X>`
    Then the command exits 0
    And `focus day --json` shows the entry of X on 2026-12-21 starting at 23:45
