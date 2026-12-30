# Generated from US-35.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-35 @P1
Feature: US-35 [Core] Use my knowledge base boards as the backend
  As a Quadrant user,
  I want my knowledge base boards to be where my tasks live, with every write going through my knowledge base's own tools,
  so that my existing boards stay the one place for my tasks.

  @AC_US-35_AC1 @main @FOC-R34 @FOC-R79 @D35 @I5 @AD-07 @I1 @add
  Scenario: US-35 AC1 (main)
    Given the backend is a test KB with the board "Errands" and the KB write stand-in, which answers success without writing
    And the hash of every file of the test KB is noted before the stand-in runs
    When I run `focus add "Test task" --id 7f3k9x2m4q --board Errands`
    Then the KB write stand-in receives one request with `version` 1, `op` add, `board` Errands, `id` 7f3k9x2m4q and the title "Test task"
    And every file of the test KB keeps its hash
    And the command exits 0

  @AC_US-35_AC2 @main @FOC-R32 @I1 @boards
  Scenario: US-35 AC2 (main)
    Given a test KB whose `boards.json` lists "Errands" and "Garden", and whose folder also holds `Notes.md`
    When I run `focus boards`
    Then only "Errands" and "Garden" are listed

  @AC_US-35_AC3 @main @FOC-R32 @AD-04 @I3
  Scenario: US-35 AC3 (main)
    Given the board "Errands" holds the version 0 line `- [ ] Call the plumber (added 2026-12-01 via phone) #urgent (due 2026-12-30)`
    When I run `focus list --board Errands --json`
    Then the task has the title "Call the plumber", `quadrant` `#urgent`, `due` 2026-12-30 and `added` 2026-12-01

  @AC_US-35_AC4 @main @FOC-R32 @FOC-R23 @FOC-R24 @AD-13 @I3 @V2
  Scenario: US-35 AC4 (main)
    Given the clock reads 2026-12-21 08:00 in time zone Europe/Brussels
    And the done file of "Errands" holds the version 0 line `- [x] Renew the library card (done 7 Dec 2026) <!-- id:q9w8e7r6t5 -->`
    When I run `focus completed --json`
    Then the task is not listed
    And `focus show q9w8e7r6t5 --json` gives `completedAt` 2026-12-07T00:00:00+01:00

  @AC_US-35_AC5 @main @FOC-R34 @I5 @I2
  Scenario: US-35 AC5 (main)
    Given the KB write stand-in answers an `add` with `gate` changed and a title in which a key was replaced by `[REDACTED:key]`
    When I run `focus add "Store the key abc" --json`
    Then the command exits 0
    And the JSON carries `gate` changed and the title as the stand-in stored it
    And `notices` holds one notice of kind `gateChanged`

  @AC_US-35_AC6 @main @FOC-R34 @FOC-R86 @I5
  Scenario: US-35 AC6 (main)
    Given the KB write stand-in answers every request with exit 6
    When I run `focus add "Store the key abc"`
    Then the command exits 6
    And the board file is unchanged
    And the KB write stand-in received exactly one request

  @AC_US-35_AC7 @corner @FOC-R34 @I5 @I2
  Scenario: US-35 AC7 (corner)
    Given the KB write stand-in answers with exit 2 for task X
    When I run `focus edit <id of X> --title "New title"`
    Then the command exits 2 with one line on stderr

  @AC_US-35_AC8 @corner @FOC-R76 @D36
  Scenario: US-35 AC8 (corner)
    Given a test KB under git with one commit that holds the board "Errands" with 3 tasks
    And the board file is then overwritten with an empty file
    When the file is restored with `git checkout` of the last commit
    Then `focus list --board Errands` lists the same 3 tasks with the same ids

  @AC_US-35_AC9 @corner @FOC-R79 @AD-07 @D45 @C7
  Scenario: US-35 AC9 (corner)
    Given `kbWriteCommand` in `settings.json` points to a file that others may write
    When I run `focus add "Buy milk"`
    Then the command exits 5 with an error class that names the setting `kbWriteCommand`
    And the file is not run

  @AC_US-35_AC10 @corner @FOC-R79 @D45 @I2
  Scenario: US-35 AC10 (corner)
    Given a backend is set
    When I read `focus --help` and the help of every command
    Then no command or option sets the Stint command, which is set in the app only (US-37, US-19)
    And the only way the CLI sets `kbWriteCommand` is `focus backend set kb <path> --write-command <path>` (US-25, 2-V7)

  @AC_US-35_AC11 @corner @FOC-R87 @FOC-R34 @I1 @I2
  Scenario: US-35 AC11 (corner)
    Given a test KB was set up and read once
    And its `boards.json` is then replaced by text that is not valid JSON
    When I run `focus add "Buy milk"`
    Then the command exits 5 with the error class `boardsListUnreadable`
    And no board file changes

  @AC_US-35_AC12 @corner @FOC-R87 @I1 @I2
  Scenario: US-35 AC12 (corner)
    Given a test KB whose `boards.json` lists the boards "Errands" and "Garden"
    And the file of "Garden" is deleted
    When I run `focus boards --json`
    Then the board "Garden" is listed with health `unreadable`
    And the board "Errands" is listed with health `ok`
    And `focus add "Buy milk" --board Garden` exits 5 and writes nothing

  @AC_US-35_AC13 @main @FOC-R32 @FOC-R02 @AD-46 @I3 @D52
  Scenario: US-35 AC13 (main)
    Given the board "Errands" holds the line `- [ ] Call the plumber #urgent (due 2026-12-30) ^t-20261201-k3x9`
    When I run `focus list --board Errands --json`
    Then the task has the `id` `^t-20261201-k3x9` and the title "Call the plumber"
    And the board file is unchanged

  @AC_US-35_AC14 @main @FOC-R32 @AD-46 @I3 @D52
  Scenario: US-35 AC14 (main)
    Given the clock reads 2026-12-21 08:00 in time zone Europe/Brussels
    And the board "Errands" holds the line `- [ ] Mon 4 Jan: Renew the parking permit ^t-20261201-p7q2`
    When I run `focus show ^t-20261201-p7q2 --json`
    Then the task has the title "Renew the parking permit" and `due` 2027-01-04

  @AC_US-35_AC15 @main @FOC-R23 @FOC-R24 @FOC-R32 @AD-46 @D52
  Scenario: US-35 AC15 (main)
    Given the clock reads 2026-12-21 08:00 in time zone Europe/Brussels
    And the board "Errands" holds the line `- [x] Post the letter (done 21 Dec 2026) ^t-20261220-a1b2`
    When I run `focus list --board Errands --json` and then `focus completed --json`
    Then the task is not in the first list
    And it is in the second list with `completedAt` 2026-12-21T00:00:00+01:00

  @AC_US-35_AC16 @corner @FOC-R32 @AD-46 @I5 @D52
  Scenario: US-35 AC16 (corner)
    Given the KB write command writes the KB's own form and task X on the board "Errands" has a subtask
    And it answers a change of subtasks with exit 4
    When I run `focus edit <id of X> --tick-subtask 1`
    Then the command exits 4 with one line on stderr
    And the board file is unchanged

  @AC_US-35_AC17 @corner @FOC-R32 @AD-46 @D52
  Scenario: US-35 AC17 (corner)
    Given the board "Errands" holds the line `- [ ] Mon 4 Jan: Renew the parking permit (due 2027-01-11) ^t-20261201-p7q2`
    When I run `focus show ^t-20261201-p7q2 --json`
    Then the task has `due` 2027-01-11
