# Generated from US-36.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-36 @P2
Feature: US-36 [Core] Use a plain folder of files as the backend
  As a Quadrant user,
  I want to keep my tasks as plain files in an iCloud Drive folder when I have no knowledge base,
  so that anyone can use the app with plain files.

  @wip @NAT-15
  @AC_US-36_AC1 @main @FOC-R33 @I1 @boards @AD-12
  Scenario: US-36 AC1 (main)
    Given the backend is a test folder with `Errands.md`, `Errands-done.md` and `Garden.md`
    When I run `focus boards`
    Then "Errands" and "Garden" are listed
    And no board is listed for `Errands-done.md`

  @wip @NAT-15 @NAT-09
  @AC_US-36_AC2 @main @FOC-R33 @FOC-R75 @AD-12 @I1 @complete
  Scenario: US-36 AC2 (main)
    Given the backend is a test folder and the clock reads 2026-12-21 10:00 in time zone Europe/Brussels
    And `Errands.md` holds the open task X
    When I run `focus done <id of X>`
    Then `Errands.md` no longer holds X
    And `Errands-done.md` ends with the line of X with state `x` and `(done 2026-12-21T10:00+01:00)`

  @wip @NAT-15
  @AC_US-36_AC3 @main @FOC-R88 @AD-14 @I1 @changes
  Scenario: US-36 AC3 (main)
    Given the backend is a test folder with `Errands.md`
    And the file events seam reports an unresolved conflict version of `Errands.md`
    When I run `focus boards`
    Then only the board "Errands" is listed
    And stderr holds one notice line that names the board "Errands" and the conflict copy
    And the event log holds one `conflictCopy` event
    And `Errands.md` is unchanged

  @wip @negative @NAT-15
  @AC_US-36_AC4 @main @FOC-R89 @AD-15 @I1 @read
  Scenario: US-36 AC4 (main)
    Given the backend is a test folder and the download seam reports `Errands.md` as not downloaded
    When I run `focus matrix Errands`
    Then the command exits 5 with the error class `notDownloaded`
    And no task list is printed as empty
    And the event log holds one `notDownloaded` event

  @wip @negative @NAT-15
  @AC_US-36_AC5 @main @FOC-R89 @AD-15
  Scenario: US-36 AC5 (main)
    Given the backend is a test folder and the download seam reports `Errands.md` as not downloaded
    When I run `focus add "Buy milk" --board Errands`
    Then the command exits 5
    And `Errands.md` is unchanged

  @wip @NAT-09
  @AC_US-36_AC6 @corner @FOC-R89 @AD-15 @STD-07
  Scenario: US-36 AC6 (corner)
    Given the download seam keeps `Errands.md` not downloaded
    And the core asked for the download at 10:00:00
    When the fake clock reaches 10:00:30
    Then the board "Errands" has the health `notAvailableOffline`

  @wip @NAT-15
  @AC_US-36_AC7 @corner @FOC-R88 @AD-14 @C8
  Scenario: US-36 AC7 (corner)
    Given the backend is a test folder with `Errands.md` and `Errands 2.md`, and no saved answer about `Errands 2.md`
    When I run `focus boards`
    Then both "Errands" and "Errands 2" are listed
    And stderr holds one line that says "Errands 2" may be a copy and is to be confirmed in the app

  @wip @NAT-15
  @AC_US-36_AC8 @corner @FOC-R88 @AD-14 @STD-03
  Scenario: US-36 AC8 (corner)
    Given the settings hold the answer that `Errands 2.md` is a copy
    When I run `focus boards`
    Then only "Errands" is listed

  @wip @NAT-15 @NAT-09
  @AC_US-36_AC9 @corner @FOC-R75 @AD-08
  Scenario: US-36 AC9 (corner)
    Given the backend is a test folder that holds `.Errands.quadrant-tmp`, written 2 minutes before the clock
    When I run `focus boards`
    Then no board is listed for the temporary file
    And the temporary file is removed

  @wip @NAT-15
  @AC_US-36_AC10 @corner @FOC-R75 @AD-08 @I1 @move
  Scenario: US-36 AC10 (corner)
    Given the backend is a test folder with `Errands.md` holding task X and `Garden.md`
    And the file writer seam stops the program after the write of `Garden.md`
    When I run `focus move <id of X> --board Garden`
    Then `Garden.md` holds X
    And `Errands.md` still holds X
    And a following `focus list --json` lists X once, on "Garden"

  @wip @NAT-15
  @AC_US-36_AC11 @corner @FOC-R33 @AD-12 @I3 @C15
  Scenario: US-36 AC11 (corner)
    Given the backend is a test folder, `Errands.md` holds task X under the heading `## This week`, and `Errands-done.md` is empty
    When I run `focus done <id of X>`
    Then `Errands-done.md` holds the line `## This week` followed by the line of X
