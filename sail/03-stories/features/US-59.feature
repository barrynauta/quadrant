# Generated from US-59.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-59 @P2
Feature: US-59 [CLI] Add and delete a board in the terminal
  As a Quadrant user,
  I want to add and delete a board with `focus`,
  so that scripts and I can keep the boards in order from the terminal.

  @AC_US-59_AC1 @main @FOC-R102 @FOC-R58 @FLOW.09 @I2 @AD-49 @D60
  Scenario: US-59 AC1 (main)
    Given the folder backend holds the boards "Work" and "Personal"
    When I run `focus boards add Music --json`
    Then the command exits 0 and the JSON `board` has the title "Music", `hidden` false and `health` ok
    And the folder holds an empty `Music.md`

  @AC_US-59_AC2 @main @FOC-R102 @FOC-R58 @AD-49 @D60
  Scenario: US-59 AC2 (main)
    Given the folder backend holds the boards "Work" and "Music", and "Music" holds no open task
    When I run `focus boards delete Music`
    Then the command exits 0
    And `focus boards` lists only "Work"
    And the file `Music.md` is in a folder under `_archive`

  @AC_US-59_AC3 @main @FOC-R102 @I2 @D60
  Scenario: US-59 AC3 (main)
    Given the board "Work" holds one open task and one task in progress
    When I run `focus boards delete Work`
    Then the command exits 4 and the line on stderr says that 2 open to-dos are left
    And no file is changed

  @AC_US-59_AC4 @main @FOC-R102 @I5 @D60
  Scenario: US-59 AC4 (main)
    Given the KB backend is active with the KB write stand-in
    When I run `focus boards add Music`
    Then the KB write stand-in receives one request with `version` 1, `op` addBoard and the title "Music"
    And Quadrant itself writes no file of the KB

  @AC_US-59_AC5 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-59 AC5 (corner)
    Given the board "Work" exists
    When I run `focus boards add work --json`
    Then the command exits 4 with the error class `invalid` and the field `title`
    And no file is added

  @AC_US-59_AC6 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-59 AC6 (corner)
    Given the folder backend is active
    When I run `focus boards add "a/b"`
    Then the command exits 4 and no file is added

  @AC_US-59_AC7 @corner @FOC-R102 @I2 @D60
  Scenario: US-59 AC7 (corner)
    Given no board has the title "Nosuch"
    When I run `focus boards delete Nosuch`
    Then the command exits 2 with one line on stderr

  @AC_US-59_AC8 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-59 AC8 (corner)
    Given "Work" is the only board and holds no open task
    When I run `focus boards delete Work`
    Then the command exits 4 and the board stays

  @AC_US-59_AC9 @corner @FOC-R102 @AD-49 @D60
  Scenario: US-59 AC9 (corner)
    Given the board "Music" holds no open task, and its done file holds one task
    When I run `focus boards delete Music`
    Then the board file and the done file are both in the same folder under `_archive`
