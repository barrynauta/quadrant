Feature: Owner decisions after run 1b (own scenarios, patch round 2)

  # FD9 to FD21 of decisions.json (22 Dec 2026), closing R-001 to R-013.
  # FD20 is in after_run2.feature (no CLI tick); FD14 leaves US-38 AC7 out on the KB backend; FD15 and FD12 change
  # no behaviour of the build. FD21 is the existing patch round scenario on a repeated done.

  @FD9 @US-42 @US-50
  Scenario: a restored task that was done on today's plan starts again after unplan and plan
    Given task X was planned today from 10:00 to 11:00, completed and restored, and the clock reads 09:00
    Then the entry of X is still the done entry, unchanged
    When I run `focus plan <id of X> --at 14:00 --length 30`
    Then the entry of X is still the done entry, unchanged
    And I run `focus unplan <id of X>`
    And I run `focus plan <id of X> --at 10:00 --length 60`
    When I run `focus start <id of X>`
    Then the command exits 0
    And the entry of X shows `arm` armed

  @FD10 @US-51 @negative
  Scenario: status says Stint is not installed when the program is gone but an old status file remains
    Given the Stint program is not at its path and an old Stint status file says idle
    When I run `focus status`
    Then the command exits 0
    And stdout says Stint is not installed

  @FD11 @US-52
  Scenario: help for one command is the help of that command
    Given the backend is set
    When I run `focus help add`
    Then the command exits 0
    And stdout is the same as the output of `focus add --help`

  @FD12 @FD1
  Scenario: an option before the command name is a usage error
    Given the backend is set
    When I run `focus --json boards`
    Then the command exits 1
    And stdout is empty
    And stderr holds one line
    And no board file changes

  @FD13 @Q4 @AD-06 @negative
  Scenario: a task open on its board and done in the done file is repaired by a repeated done
    Given task X is open on "Errands" and a done copy of X is in the done file of "Errands"
    When I run `focus done <id of X>`
    Then the command exits 0
    And X is stored once in the board files and the done file
    And the one copy of X is in the done file of "Errands"

  @FD13 @Q4 @AD-06 @negative
  Scenario: reads of a task open and done at once show the done copy
    Given task X is open on "Errands" and a done copy of X is in the done file of "Errands"
    Then `focus list` does not show X as open and `focus completed` shows the done copy of X once

  @FD13 @Q4 @AD-06 @negative
  Scenario: a task open and done at once is repaired by the next write to its board
    Given task X is open on "Errands" and a done copy of X is in the done file of "Errands"
    When I run `focus add "Buy milk" --board Errands`
    Then the command exits 0
    And X is stored once in the board files and the done file
    And the one copy of X is in the done file of "Errands"

  @FD16 @Q4 @negative
  Scenario: a settings file that exists but cannot be read is never replaced
    Given `settings.json` cannot be read
    When I run `focus boards hide Garden`
    Then the command exits 5 with a message that names `settings.json`
    And `settings.json` is byte for byte as before once it can be read again

  @FD16 @Q4 @negative
  Scenario: a day file that exists but cannot be read is never replaced
    Given task X is planned today and `day.json` cannot be read
    When I run `focus plan <id of X> --at 14:00 --length 30`
    Then the command exits 5 with a message that names `day.json`
    And `day.json` is byte for byte as before once it can be read again

  @FD16 @Q4 @FOC-R87 @negative
  Scenario: a done file that exists but cannot be read is never replaced by done
    Given task X is open on "Errands" and the done file of "Errands" cannot be read
    When I run `focus done <id of X>`
    Then the command exits 5 with a message that names the done file of "Errands"
    And the done file of "Errands" is byte for byte as before once it can be read again
    And X is still open on "Errands"

  @FD17 @US-34
  Scenario: hiding a board that is already hidden changes nothing
    Given task X of the board "Garden" is planned today and "Garden" is hidden
    When I run `focus boards hide Garden`
    Then the command exits 0 and says the board already was so
    And `day.json` is byte for byte as before

  @FD18 @FD22 @Q4 @FOC-R75 @FOC-R30 @AD-06 @negative
  Scenario: move run again after an outside edit between its two writes loses nothing
    Given task X is on the board "Errands" and the KB write command stops `focus move` after it wrote the target
    And another program changes the title of X on "Errands" to "Task X edited outside"
    When I run `focus move <id of X> --board Garden`
    Then the command exits 0 or 3
    And the outside change of X is kept, on "Errands" when the command exits 3

  @FD18 @FD22 @Q4 @FOC-R75 @FOC-R30 @AD-06 @negative
  Scenario: done run again after an outside edit between its two writes loses nothing
    Given task X is on the board "Errands" and the KB write command stops `focus done` after it wrote the done file
    And another program changes the title of X on "Errands" to "Task X edited outside"
    When I run `focus done <id of X>`
    Then the command exits 0 or 3
    And the outside change of X is kept, on "Errands" when the command exits 3

  @FD19 @AD-24 @FOC-R97 @negative
  Scenario: an entry left in requested that Stint never saw is marked missed and never requested again
    Given task X is planned from 10:00 to 11:00, the clock reads 10:10, and the entry of X was left in `requested` while Stint shows no timer
    When I run `focus day --json`
    Then the entry of X shows `arm` missed
    And the Stint stand-in received no start request
