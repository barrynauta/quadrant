# Generated from US-41.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-41 @P1
Feature: US-41 [Core] Boards and quadrants come from configuration
  As a Quadrant user,
  I want boards and quadrants to come from my storage and my settings, never from the program itself,
  so that the app works for other people's boards too.

  @NAT-15
  @AC_US-41_AC1 @main @FOC-R05 @D15 @I1 @boards
  Scenario: US-41 AC1 (main)
    Given a test KB whose `boards.json` lists the invented boards "Kitchen", "Bikes" and "Choir", in that order
    When I run `focus boards --json`
    Then the list holds exactly "Kitchen", "Bikes" and "Choir", in that order

  @NAT-15
  @AC_US-41_AC2 @main @FOC-R06 @D5 @STD-03
  Scenario: US-41 AC2 (main)
    Given `settings.json` holds no quadrant setting
    And the board "Kitchen" holds tasks with the keys `#urgent`, `#important`, `#followup`, `#low` and one task without a key
    When I run `focus matrix Kitchen`
    Then the output shows the quadrants by their default labels Urgent, Important, Follow-up and Low, then the unsorted part, each with its task

  @NAT-15
  @AC_US-41_AC3 @main @FOC-R06 @FOC-R07
  Scenario: US-41 AC3 (main)
    Given the configured quadrants are urgent, important, follow-up and low
    And the board "Kitchen" holds a task with the key `#someday` and the hash of the file is noted
    When I run `focus matrix Kitchen`
    Then the task is listed under unsorted
    And the file of "Kitchen" has the same hash as before

  @NAT-15
  @AC_US-41_AC4 @corner @FOC-R07 @FOC-R87
  Scenario: US-41 AC4 (corner)
    Given the board "Kitchen" holds task S with the key `#someday`, which is not configured, and task T
    When I run `focus edit <id of T> --title "Fix the tap"`
    Then the line of S is unchanged and still carries `#someday`

  @NAT-15
  @AC_US-41_AC5 @main @FOC-R07 @AD-40 @STD-03
  Scenario: US-41 AC5 (main)
    Given the quadrant with the key `#important` has the label "Key work" in `settings.json`, and the hash of every board file is noted
    When I run `focus matrix Kitchen`
    Then the tasks with the key `#important` are listed under "Key work"
    And every board file has the same hash as before

  @wip @NAT-15
  @AC_US-41_AC6 @main @FOC-R07 @AD-40
  Scenario: US-41 AC6 (main)
    Given the configured quadrants are urgent, important, follow-up and low
    When a quadrant with the label "Waiting on" is added through the core settings
    Then its key is `#waiting-on`
    And `focus move <id> --quadrant waiting-on` then stores `#waiting-on` on the task line

  @wip
  @AC_US-41_AC7 @corner @FOC-R07 @AD-40
  Scenario: US-41 AC7 (corner)
    Given a quadrant with the key `#waiting-on` exists
    When another quadrant with the label "Waiting on" is added through the core settings
    Then its key is `#waiting-on-2`

  @wip
  @AC_US-41_AC8 @corner @FOC-R07 @AD-40
  Scenario: US-41 AC8 (corner)
    Given the configured quadrants are urgent, important, follow-up and low
    When a quadrant with the label "Q&A 2027" is added through the core settings
    Then its key is `#qa-2027`

  @wip
  @AC_US-41_AC9 @corner @FOC-R07 @STD-03
  Scenario: US-41 AC9 (corner)
    Given 6 quadrants are configured
    When a seventh quadrant is added through the core settings
    Then the change is refused with an error that names the quadrants setting
    And `settings.json` is unchanged

  @wip
  @AC_US-41_AC10 @corner @FOC-R07 @STD-03
  Scenario: US-41 AC10 (corner)
    Given only the quadrant urgent is shown on home
    When urgent is taken off home through the core settings
    Then the change is refused with an error that names the home setting
    And `settings.json` is unchanged

  @NAT-15
  @AC_US-41_AC11 @corner @FOC-R06 @I3
  Scenario: US-41 AC11 (corner)
    Given task X has the line `- [ ] Fix the gate #low #urgent <!-- id:7f3k9x2m4q -->`
    When I run `focus due 7f3k9x2m4q 2027-01-05 --json`
    Then the JSON task has `quadrant` `#urgent`
    And the line of X still holds `#low` in its place

  @NAT-15
  @AC_US-41_AC12 @corner @FOC-R06 @FOC-R07 @D5 @V9
  Scenario: US-41 AC12 (corner)
    Given settings.json holds the quadrants of the Eisenhower preset and the hash of every board file is noted
    When I run `focus matrix --json`
    Then it lists the labels "Do first", "Schedule", "Delegate" and "Eliminate", in that order
    And every board file keeps its hash
