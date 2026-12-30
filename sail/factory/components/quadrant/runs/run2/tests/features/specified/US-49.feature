# Generated from US-49.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-49 @P2
Feature: US-49 [macOS] Problems that need me stay until I deal with them
  As a Quadrant user,
  I want problems that need me to stay visible until I deal with them,
  so that a problem never goes unseen.

  @ui
  @AC_US-49_AC1 @main @FOC-R95 @FOC-R86
  Scenario: US-49 AC1 (main)
    Given a write failed and its notice shows
    When Barry closes the popover and opens it again
    Then the notice is still there
    And the menu bar icon shows the waiting-notice mark until the retry succeeds

  @ui @wip
  @AC_US-49_AC2 @main @FOC-R88 @AD-14 @FLOW.08
  Scenario: US-49 AC2 (main)
    Given the folder backend holds board A
    When iCloud Drive makes a conflict copy of board A
    Then the conflict-copy notice names board A and the copy
    And the copy is not merged and is not listed as a board

  @ui
  @AC_US-49_AC3 @main @FOC-R95 @FOC-R45
  Scenario: US-49 AC3 (main)
    Given a missed armed slot gave its notice
    When the app restarts
    Then the missed-slot notice is still there

  @ui
  @AC_US-49_AC4 @main @FOC-R95 @FOC-R97
  Scenario: US-49 AC4 (main)
    Given a request to Stint failed and its notice shows
    When the next request to Stint succeeds
    Then the failed-request notice stays until Barry dismisses it

  @ui
  @AC_US-49_AC5 @main @FOC-R95 @FOC-R97
  Scenario: US-49 AC5 (main)
    Given the Stint-missing notice shows
    When Stint is installed and its status can be read
    Then the Stint-missing notice goes away

  @ui
  @AC_US-49_AC6 @main @FOC-R95 @FOC-R82
  Scenario: US-49 AC6 (main)
    Given two notices wait
    When VoiceOver reads the menu bar icon
    Then VoiceOver reads that two notices wait

  @ui @manual
  @AC_US-49_AC7 @main @FOC-R95
  Scenario: US-49 AC7 (main)
    Given a conflict-copy notice shows
    When Barry dismisses it
    Then the notice is gone
    And the menu bar icon shows no waiting-notice mark when no other notice waits

  @ui @wip
  @AC_US-49_AC8 @corner @FOC-R88
  Scenario: US-49 AC8 (corner)
    Given the conflict-copy notice for board A shows
    When the conflict copy is removed from the folder
    Then the notice goes away

  @ui
  @AC_US-49_AC9 @corner @FOC-R86
  Scenario: US-49 AC9 (corner)
    Given a failed write waits with its retry
    When Barry quits the app
    Then the app warns before quitting that an unsaved change will be lost

  @ui @manual
  @AC_US-49_AC10 @corner @FOC-R95 @D36
  Scenario: US-49 AC10 (corner)
    Given an armed slot is missed
    When Quadrant sends its system notification
    Then the notification plays no sound and is sent once

  @ui @wip
  @AC_US-49_AC11 @main @FOC-R88 @AD-14 @needs_US-36
  Scenario: US-49 AC11 (main)
    Given the folder backend holds `Errands.md` and `Errands 2.md`, and no answer about `Errands 2.md` is kept
    When the app reads the boards
    Then the app shows one question that names the board "Errands" and the file `Errands 2.md`

  @ui @manual
  @AC_US-49_AC12 @main @FOC-R88 @AD-14 @needs_US-36
  Scenario: US-49 AC12 (main)
    Given the app asks whether `Errands 2.md` is a board or a copy
    When Barry answers that it is a copy
    Then "Errands 2" is not listed as a board
    And the conflict-copy notice shows for the board "Errands"

  @ui @manual
  @AC_US-49_AC13 @corner @FOC-R88 @AD-14 @needs_US-36
  Scenario: US-49 AC13 (corner)
    Given the app asks whether `Errands 2.md` is a board or a copy
    When Barry answers that it is a board
    Then "Errands 2" is listed as a board

  @ui @manual
  @AC_US-49_AC14 @corner @FOC-R88 @AD-14 @STD-03 @needs_US-36
  Scenario: US-49 AC14 (corner)
    Given Barry answered that `Errands 2.md` is a board
    When the app restarts and reads the boards again
    Then no question about `Errands 2.md` is shown
    And the settings hold the answer

  @ui
  @AC_US-49_AC15 @corner @FOC-R95 @FOC-R30
  Scenario: US-49 AC15 (corner)
    Given the outside-change notice names a task
    When the boards are refreshed twice without any action from Barry
    Then the outside-change notice still shows, as Barry has not seen it
