# Generated from US-44.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-44 @P1
Feature: US-44 [Core] Never show a failed save as saved
  As a Quadrant user,
  I want a save that fails to show as failed, with my change kept until I retry or discard it,
  so that I never believe a change is stored when it is not.

  @AC_US-44_AC1 @main @FOC-R86 @FOC-R34 @I5 @I2
  Scenario: US-44 AC1 (main)
    Given the KB write stand-in answers every request with exit 5
    When I run `focus add "Buy milk" --id 7f3k9x2m4q --json`
    Then the command exits 5
    And stderr holds one JSON error line with `schema` 1 and an error class
    And stdout is empty
    And the board file is unchanged

  @AC_US-44_AC2 @main @FOC-R86 @AD-05 @I2
  Scenario: US-44 AC2 (main)
    Given an earlier `focus add "Buy milk" --id 7f3k9x2m4q` failed with exit 5
    And the KB write stand-in now answers normally
    When I run `focus add "Buy milk" --id 7f3k9x2m4q`
    Then the command exits 0
    And the board holds one task with the id 7f3k9x2m4q

  @AC_US-44_AC3 @main @FOC-R86 @D45 @I5
  Scenario: US-44 AC3 (main)
    Given the time limit for the KB write command is 1 second in `settings.json`
    And the KB write stand-in waits 3 seconds and then writes the board
    When I run `focus add "Buy milk"`
    Then the command exits 5 with the error class `timedOut`
    And 5 seconds later the board file is unchanged and no process of the stand-in runs

  @AC_US-44_AC4 @main @FOC-R86 @AD-09 @I5
  Scenario: US-44 AC4 (main)
    Given the KB write stand-in answers with exit 5 class `busy`
    When I run `focus edit <id of X> --title "New"`
    Then the command exits 5 with the error class `busy` and the message "board busy, try again"

  @AC_US-44_AC5 @main @FOC-R86 @D45 @I2
  Scenario: US-44 AC5 (main)
    Given `settings.json` holds no `kbWriteCommand` and the backend is a test KB
    When I run `focus add "Buy milk"`
    Then the command exits 5 with the error class `commandMissing`
    And the message names the setting `kbWriteCommand`

  @AC_US-44_AC6 @main @FOC-R86 @FOC-R34 @I5
  Scenario: US-44 AC6 (main)
    Given the KB write stand-in answers with exit 6
    When I run `focus add "Store the key abc" --json`
    Then the command exits 6 with the error class `quarantined`
    And the board file is unchanged

  @AC_US-44_AC7 @corner @FOC-R86 @AD-08
  Scenario: US-44 AC7 (corner)
    Given the backend is a test folder and the file writer seam fails every write as a full disk
    When I run `focus add "Buy milk"`
    Then the command exits 5
    And `Errands.md` is unchanged and no temporary file is left

  @AC_US-44_AC8 @corner @FOC-R86 @I3 @I2
  Scenario: US-44 AC8 (corner)
    Given the board "Errands" starts with `<!-- quadrant-board-format: 2 -->`
    When I run `focus add "Buy milk" --board Errands`
    Then the command exits 5 with the error class `newerVersion`
    And the board file is unchanged

  @AC_US-44_AC9 @corner @FOC-R86 @I2
  Scenario: US-44 AC9 (corner)
    Given the board "Errands" starts with `<!-- quadrant-board-format: 2 -->`
    When I run `focus list --board Errands`
    Then the command exits 0 and lists its tasks

  @AC_US-44_AC10 @corner @FOC-R86 @FOC-R92 @I13
  Scenario: US-44 AC10 (corner)
    Given the KB write stand-in fails with exit 5 and prints "private words" on stderr
    When I run `focus add "Buy milk"`
    Then the event log holds one `writeFailed` event with an error class
    And neither the event log nor the stderr of `focus` holds "private words"

  @AC_US-44_AC11 @main @FOC-R86 @FOC-R95 @AD-39
  Scenario: US-44 AC11 (main)
    Given in the app, a date change of a task failed and the failed-save error offers retry and discard
    When Barry chooses discard
    Then the view shows the stored date of the task
    And the failed-save notice and the menu bar mark go away
    And the board file is unchanged
