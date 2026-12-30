# Generated from US-43.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-43 @P1
Feature: US-43 [Core] Merge changes from other programs without losing any
  As a Quadrant user,
  I want my changes and those of other programs to be merged per task, with nothing lost and a clear notice when both changed the same task,
  so that no change is lost silently.

  @negative @NAT-15 @NAT-07 @NAT-06
  @AC_US-43_AC1 @main @FOC-R30 @D19 @AD-11 @I2
  Scenario: US-43 AC1 (main)
    Given task X has the hash H
    And another program changed the title of X in the board file to "Their title"
    When I run `focus edit <id of X> --title "My title" --expect H --json`
    Then the command exits 3
    And stderr holds one JSON error line that names X and carries its current `hash`
    And stdout is empty
    And the board file still holds "Their title"

  @NAT-15 @NAT-07 @NAT-06
  @AC_US-43_AC2 @main @FOC-R30 @AD-11 @I1 @update
  Scenario: US-43 AC2 (main)
    Given tasks X and Y are on the board "Errands" and X has the hash H
    And another program changed the title of Y in the board file
    When I run `focus edit <id of X> --title "My title" --expect H`
    Then the command exits 0
    And the board file holds the new title of X and the other program's title of Y

  @negative @NAT-15 @NAT-06
  @AC_US-43_AC3 @main @FOC-R30 @AD-11 @I13
  Scenario: US-43 AC3 (main)
    Given task X has the hash H
    And `focus edit <id of X> --title "Their title" --source nightly` changed X after H was read
    When I run `focus edit <id of X> --title "My title" --expect H`
    Then the command exits 3
    And the error names X and the writer `cli:nightly`

  @negative @NAT-15 @NAT-07 @NAT-06
  @AC_US-43_AC4 @corner @FOC-R30 @AD-11
  Scenario: US-43 AC4 (corner)
    Given task X has the hash H
    And a program that writes no event log changed the title of X in the board file
    When I run `focus edit <id of X> --title "My title" --expect H`
    Then the command exits 3
    And the error names the writer "another program"

  @NAT-15 @NAT-06
  @AC_US-43_AC5 @main @FOC-R86 @D45 @I1 @update
  Scenario: US-43 AC5 (main)
    Given `focus edit <id of X> --title "My title" --expect H` was stored but its answer was lost
    When I run `focus edit <id of X> --title "My title" --expect H` again
    Then the command exits 0
    And the board file is unchanged by the second run

  @NAT-15 @NAT-06
  @AC_US-43_AC6 @corner @FOC-R86 @D45 @I1
  Scenario: US-43 AC6 (corner)
    Given `focus edit <id of X> --add-note "Call first" --expect H` was stored but its answer was lost
    When I run `focus edit <id of X> --add-note "Call first" --expect H` again
    Then the command exits 0
    And X holds the note "Call first" once

  @NAT-15 @NAT-06
  @AC_US-43_AC7 @corner @FOC-R86 @D45 @I1 @move
  Scenario: US-43 AC7 (corner)
    Given `focus move <id of X> --board Garden --expect H` was stored but its answer was lost
    When I run `focus move <id of X> --board Garden --expect H` again
    Then the command exits 0
    And X is on "Garden" once

  @NAT-15 @NAT-06
  @AC_US-43_AC8 @corner @FOC-R86 @D45 @I1 @complete
  Scenario: US-43 AC8 (corner)
    Given `focus done <id of X> --expect H` was stored but its answer was lost
    When I run `focus done <id of X> --expect H` again
    Then the command exits 0
    And the done file holds X once

  @wip @NAT-15
  @AC_US-43_AC9 @corner @FOC-R75 @AD-08 @NAT-06
  Scenario: US-43 AC9 (corner)
    Given the backend is a test folder and the file writer seam stops the program after the temporary write and before the replace
    When I run `focus edit <id of X> --title "My title"`
    Then `Errands.md` is byte for byte the file from before the command

  @wip @NAT-15 @NAT-06
  @AC_US-43_AC10 @corner @FOC-R30 @AD-08
  Scenario: US-43 AC10 (corner)
    Given the backend is a test folder and the file writer seam changes the title of task Y in `Errands.md` once between the merge and the replace
    When I run `focus edit <id of X> --title "My title"`
    Then the command exits 0
    And `Errands.md` holds the new title of X and the changed title of Y

  @wip @negative @NAT-15 @NAT-06
  @AC_US-43_AC11 @corner @FOC-R86 @AD-08
  Scenario: US-43 AC11 (corner)
    Given the backend is a test folder and the file writer seam changes `Errands.md` between the merge and the replace on every try
    When I run `focus edit <id of X> --title "My title"`
    Then the command exits 5 after the first merge and 3 redone merges (4 in all)
    And the last change of the seam is the content of `Errands.md`

  @wip @NAT-07 @NAT-06
  @AC_US-43_AC12 @main @FOC-R29 @AD-10 @I1 @changes
  Scenario: US-43 AC12 (main)
    Given the core watches the test folder through the file events seam
    When another program rewrites `Errands.md`
    Then the store's change stream yields one board changed event for "Errands"
