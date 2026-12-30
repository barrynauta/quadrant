# Generated from US-46.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-46 @P1
Feature: US-46 [Core] Share my day plan and settings safely between app and terminal
  As a Quadrant user,
  I want the app and the terminal to share one day plan and one set of settings without damaging them,
  so that what I plan in one shows in the other.

  @NAT-15 @NAT-09
  @AC_US-46_AC1 @main @FOC-R57 @FOC-R93 @I4 @AD-16
  Scenario: US-46 AC1 (main)
    Given the clock reads 2026-12-21 08:00 and task X is not on the day
    When I run `focus plan <id of X> --at 10:00`
    Then `day.json` holds one entry of kind task for X on 2026-12-21 with `startMinute` 600
    And a second process that reads `day.json` shows X at 10:00

  @NAT-15 @NAT-06
  @AC_US-46_AC2 @main @FOC-R93 @AD-16 @I4
  Scenario: US-46 AC2 (main)
    Given a test helper process holds `state.lock`, writes `pollInterval` 120 to `settings.json` and is released by the test 1 second later
    When I run `focus boards hide Garden` while the helper holds the lock
    Then the command exits 0 after the lock is free
    And `settings.json` holds `pollInterval` 120 and "Garden" in the hidden boards

  @NAT-15
  @AC_US-46_AC3 @main @FOC-R93 @AD-16 @I4
  Scenario: US-46 AC3 (main)
    Given `day.json` holds text that is not JSON
    When I run `focus day`
    Then the command exits 0 and shows an empty day
    And the file is renamed to `day.bad-<timestamp>.json`
    And stderr holds one notice line that the day plan was reset
    And the event log holds one `stateReset` event

  @negative @NAT-15
  @AC_US-46_AC4 @main @FOC-R93 @I4 @I2
  Scenario: US-46 AC4 (main)
    Given `settings.json` has `schema` 2
    When I run `focus boards hide Garden`
    Then the command exits 5 with the error class `newerVersion`
    And `settings.json` is unchanged

  @NAT-15
  @AC_US-46_AC5 @corner @FOC-R93 @I4
  Scenario: US-46 AC5 (corner)
    Given `settings.json` has `schema` 2 and a backend set
    When I run `focus boards`
    Then the command exits 0

  @negative @NAT-15 @NAT-06
  @AC_US-46_AC6 @main @FOC-R93 @D45 @I4
  Scenario: US-46 AC6 (main)
    Given a test helper process holds `state.lock` until the test releases it after the check
    When I run `focus plan <id of X> --at 10:00`
    Then the command exits 5 between 2.0 and 3.0 seconds after the start (a tolerance of 1 second for a loaded machine), with the error class `busy`
    And `day.json` is unchanged

  @NAT-15
  @AC_US-46_AC7 @corner @FOC-R93 @AD-19 @I4
  Scenario: US-46 AC7 (corner)
    Given the state folder holds 5 files `day.bad-<timestamp>.json`
    And `day.json` holds text that is not JSON
    When I run `focus day`
    Then the state folder holds 5 `.bad-` files for `day.json`, the oldest one removed

  @NAT-15
  @AC_US-46_AC8 @corner @FOC-R93 @NAT-16 @I4
  Scenario: US-46 AC8 (corner)
    Given `settings.json` holds the unknown field `futureOption` with the value 7
    When I run `focus boards hide Garden`
    Then `settings.json` still holds `futureOption` 7

  @negative @NAT-15 @NAT-06
  @AC_US-46_AC9 @corner @FOC-R93 @AD-16
  Scenario: US-46 AC9 (corner)
    Given the file writer seam fails the rename of `day.json`
    When I run `focus plan <id of X> --at 10:00`
    Then the command exits 5
    And `day.json` is byte for byte as before

  @NAT-15
  @AC_US-46_AC10 @corner @FOC-R93 @AD-16
  Scenario: US-46 AC10 (corner)
    Given no state folder exists
    When I run `focus backend set kb <test KB folder>`
    Then `settings.json` exists with `schema` 1, the backend `kb` and that folder

  @NAT-15 @NAT-06
  @AC_US-46_AC11 @corner @FOC-R93 @AD-16
  Scenario: US-46 AC11 (corner)
    Given `day.json` holds an entry for task X at 10:00
    And a test helper process adds an entry for task Y at 11:00 and releases the lock while `focus plan` waits for it
    When I run `focus plan <id of Z> --at 12:00`
    Then `day.json` holds the entries of X, Y and Z
