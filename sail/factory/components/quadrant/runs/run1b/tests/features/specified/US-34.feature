# Generated from US-34.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-34 @P2
Feature: US-34 [Core] Choose which boards Quadrant shows
  As a Quadrant user,
  I want to choose which of my boards the app shows, with every board shown unless I untick it,
  so that the app shows only the boards that matter for my focus.

  @NAT-15 @FD6
  @AC_US-34_AC1 @main @FOC-R98 @AD-17 @I2
  Scenario: US-34 AC1 (main)
    Given the backend is a test KB with the boards "Errands", "Garden" and "Books" and no board choice saved
    When I run `focus boards`
    Then all three boards are listed and none is marked `hidden`

  @NAT-15 @FD6
  @AC_US-34_AC2 @main @FOC-R98 @FOC-R58 @I2
  Scenario: US-34 AC2 (main)
    Given the board "Garden" is shown and the hash of its file is noted
    When I run `focus boards hide Garden`
    Then the command exits 0
    And `focus boards` marks "Garden" as `hidden`
    And the file of "Garden" has the same hash as before

  @NAT-15 @FD6
  @AC_US-34_AC3 @main @FOC-R98 @I2
  Scenario: US-34 AC3 (main)
    Given the board "Garden" is hidden
    When I run `focus boards show Garden`
    Then the command exits 0
    And `focus boards` lists "Garden" without the `hidden` mark

  @NAT-15 @FD6
  @AC_US-34_AC4 @main @FOC-R98 @I2 @C3
  Scenario: US-34 AC4 (main)
    Given the board "Garden" is hidden and holds an urgent task
    When I run `focus home --json`
    Then the list holds no task of "Garden"

  @NAT-15 @FD6
  @AC_US-34_AC5 @main @FOC-R98 @FOC-R58 @I2
  Scenario: US-34 AC5 (main)
    Given the board "Garden" is hidden
    When I run `focus add "Prune the roses" --board Garden`
    Then the command exits 0
    And the task is stored on "Garden"

  @NAT-15 @FD6
  @AC_US-34_AC6 @corner @FOC-R98 @AD-17
  Scenario: US-34 AC6 (corner)
    Given the hidden set of the KB backend holds "Garden"
    And a new board "Kitchen" is added to `boards.json`
    When I run `focus boards`
    Then "Kitchen" is listed without the `hidden` mark

  @wip @NAT-15 @FD6
  @AC_US-34_AC7 @corner @FOC-R98 @AD-17 @I2
  Scenario: US-34 AC7 (corner)
    Given the backend is the test KB with "Garden" hidden
    And I run `focus backend set folder <test folder>`
    When I run `focus backend set kb <test KB folder>`
    Then `focus boards` still marks "Garden" as `hidden`

  @NAT-15 @FD6
  @AC_US-34_AC8 @corner @FOC-R98 @FOC-R85
  Scenario: US-34 AC8 (corner)
    Given task A of the board "Garden" was on today's day plan, and `focus boards hide Garden` took it off
    When I run `focus boards show Garden`
    Then `focus day` does not list A

  @negative @NAT-15 @FD1 @FD6
  @AC_US-34_AC9 @corner @FOC-R98 @I2
  Scenario: US-34 AC9 (corner)
    Given the backend has no board "Nosuch"
    When I run `focus boards hide Nosuch`
    Then the command exits 2
    And `settings.json` is unchanged

  @negative @NAT-15 @FD1 @FD6
  @AC_US-34_AC10 @corner @FOC-R98 @I2 @C6
  Scenario: US-34 AC10 (corner)
    Given every board of the backend is hidden
    When I run `focus add "Buy milk"`
    Then the command exits 4 with an error that says no board is shown and `--board` names one
    And no board file changes
