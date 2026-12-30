# Generated from US-25.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-25 @P1
Feature: US-25 [Core] Use one storage backend, chosen in settings
  As a Quadrant user,
  I want to keep my tasks in one storage place that I choose, and to switch to another without mixing them,
  so that anyone can use the app, with or without my knowledge base.

  @negative @NAT-15 @FD1
  @AC_US-25_AC1 @main @FOC-R35 @I2 @AD-38
  Scenario: US-25 AC1 (main)
    Given no backend is set in `settings.json`
    When I run `focus boards`
    Then the command exits 8
    And stderr holds one line that says to set the backend with `focus backend set`
    And stdout is empty

  @NAT-15
  @AC_US-25_AC2 @main @FOC-R35 @FOC-R58 @I2
  Scenario: US-25 AC2 (main)
    Given no backend is set
    And a test KB folder holds `boards.json` with the boards "Errands" and "Garden"
    When I run `focus backend set kb <test KB folder>`
    Then the command exits 0
    And `focus backend --json` shows the backend `kb` and that folder
    And `focus boards` lists "Errands" and "Garden"

  @negative @NAT-15 @FD1
  @AC_US-25_AC3 @main @FOC-R35 @I2 @C2
  Scenario: US-25 AC3 (main)
    Given a test folder that holds no `boards.json`
    When I run `focus backend set kb <test folder>`
    Then the command exits 4 with an error that names `boards.json`
    And `settings.json` is unchanged

  @wip @NAT-15
  @AC_US-25_AC4 @main @FOC-R31 @FOC-R58 @FLOW.11 @I1 @boards
  Scenario: US-25 AC4 (main)
    Given the backend is the test KB with the boards "Errands" and "Garden"
    And a test folder holds the board files `Books.md` and `Books-done.md`
    When I run `focus backend set folder <test folder>`
    Then the command exits 0
    And `focus boards` lists only "Books"

  @wip @NAT-15 @NAT-09
  @AC_US-25_AC5 @main @FOC-R31 @FOC-R85 @FLOW.11 @I2 @I4 @needs_US-50 @needs_US-54
  Scenario: US-25 AC5 (main)
    Given the backend is the test KB and the clock reads 2026-12-21 09:00
    And today holds the armed entry of KB task X from 10:00 to 10:30 and the quick item "Lunch" from 12:00 to 12:30
    When I run `focus backend set folder <test folder> --json`
    Then the command exits 0
    And `effects` lists the entry of X as disarmed and removed from the day
    And `focus day` lists "Lunch" and not X

  @wip @NAT-15
  @AC_US-25_AC6 @main @FOC-R31 @FOC-R85 @I2 @I6 @needs_US-54
  Scenario: US-25 AC6 (main)
    Given the backend is the test KB and the Stint stand-in runs the timer that Quadrant started for KB task X
    When I run `focus backend set folder <test folder>`
    Then the Stint stand-in receives one stop request
    And the plain output lists the stopped timer as one effect line

  @wip @NAT-15
  @AC_US-25_AC7 @corner @FOC-R31 @D34
  Scenario: US-25 AC7 (corner)
    Given the backend is the test KB, and the hash of every KB file is noted
    When I run `focus backend set folder <test folder>`
    Then every KB file has the same hash as before
    And the test folder holds no new file

  @wip
  @AC_US-25_AC8 @main @FOC-R36 @FOC-R80 @AD-03 @STD-05
  Scenario: US-25 AC8 (main)
    Given the shared contract suite of ARCHITECTURE 5.1
    When it runs against the KB backend with the KB write stand-in and against the folder backend, each on a temporary folder
    Then every case passes for both backends

  @negative @NAT-15 @FD1
  @AC_US-25_AC9 @corner @FOC-R35 @I2
  Scenario: US-25 AC9 (corner)
    Given no backend is set
    When I run `focus add "Buy milk" --json`
    Then the command exits 8
    And stderr holds one JSON error line with the class `notConfigured`
    And stdout is empty

  @wip @negative @NAT-15
  @AC_US-25_AC10 @corner @FOC-R35 @FLOW.01 @I1 @I2
  Scenario: US-25 AC10 (corner)
    Given the backend is the folder backend on a test folder
    And the test folder has since been removed
    When I run `focus boards`
    Then the command exits 5 with the error class `folderGone`
    And `settings.json` is unchanged

  @NAT-15
  @AC_US-25_AC11 @main @FOC-R35 @FOC-R58 @FOC-R79 @I2
  Scenario: US-25 AC11 (main)
    Given no backend is set and a test KB folder holds `boards.json` with the board "Errands"
    And the KB write stand-in is an executable owned by the test user that others cannot write
    When I run `focus backend set kb <test KB folder> --write-command <path of the KB write stand-in>`
    Then the command exits 0
    And `settings.json` holds that path as `kbWriteCommand`
    And `focus add "Buy milk" --board Errands` then exits 0 and the KB write stand-in received the write

  @negative @NAT-15
  @AC_US-25_AC12 @corner @FOC-R35 @FOC-R79 @I2 @C7
  Scenario: US-25 AC12 (corner)
    Given no backend is set and a test KB folder holds `boards.json`
    And the file given as write command may be written by others
    When I run `focus backend set kb <test KB folder> --write-command <that file>`
    Then the command exits 5 with the error class `commandMissing` that names the setting `kbWriteCommand` and says the path is not trusted
    And `settings.json` holds no backend and no `kbWriteCommand`
    And the file is not run
