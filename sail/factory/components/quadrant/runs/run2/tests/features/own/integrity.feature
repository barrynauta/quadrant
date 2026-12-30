Feature: Outside writers, concurrency, offline and time (own scenarios)

  @Q4 @NAT-06 @Q1
  Scenario: five concurrent writers end in success or busy and nothing is lost
    Given the fixture of the CLI examples
    When five focus add commands run at the same time
    Then each ends with 0 or busy within 3 seconds
    And every task reported as added is on the board once

  @Q4 @NAT-06
  Scenario: concurrent day plan writes keep every entry
    Given the fixture of the CLI examples
    When four focus plan commands run at the same time
    Then each ends with 0 or busy within 3 seconds
    And every planned task reported as planned is on the day

  @NAT-07
  Scenario: a sync service replaces a board file between two commands
    Given the fixture of the CLI examples
    When another program replaces the Errands board with one that holds one new task
    Then focus list shows the new content only

  @NAT-07 @NAT-18
  Scenario: a half written board file is read without loss and without a crash
    Given the fixture of the CLI examples
    When another program leaves half a task line at the end of the Errands board
    Then focus matrix Errands answers and the half line stays byte for byte

  @NAT-07 @NAT-18 @negative
  Scenario: a conflict copy next to a KB board is never a board
    Given the fixture of the CLI examples
    When another program writes "Errands 2.md" and "Errands (conflicted copy).md" next to the boards
    Then focus boards lists only the boards of boards.json

  @NAT-16
  Scenario: a day plan of a newer schema is read only
    Given the fixture of the CLI examples
    And the day plan file has schema 2
    When focus runs with the arguments plan 7f3k9x2m4q --at 10:00 --json
    Then the command exits 5
    And the JSON error has the class newerVersion
    And `day.json` is unchanged

  @NAT-16
  Scenario: unknown fields of day.json are kept
    Given the fixture of the CLI examples
    Then an unknown field in day.json survives the next plan

  @NAT-07 @negative
  Scenario: the KB write command reports a conflict after the board changed
    Given the fixture of the CLI examples
    When the KB write stand-in answers exit 3 and focus edits a task with its current hash
    Then the command exits 3
    And the KB write stand-in received exactly one request
    And no board file changes

  @NAT-08 @Q9
  Scenario: the commands work with the network denied
    Given the fixture of the CLI examples
    Then list, add, done, plan and day succeed with the network denied

  @NAT-09 @Q8
  Scenario Outline: the restore window counts absolute time across a time zone change
    Given the clock reads 2026-12-21 10:00 in time zone Europe/Brussels
    And the fixture of the CLI examples
    When focus runs with the arguments done 7f3k9x2m4q
    And <hours> hours pass and the time zone of the Mac is changed to <zone>
    And focus runs with the arguments restore 7f3k9x2m4q
    Then the command exits <code>

    # Auckland reads 35 h later on the wall clock, Honolulu only 14 h later.
    Examples:
      | hours | zone             | code |
      | 23    | Pacific/Auckland | 0    |
      | 25    | Pacific/Honolulu | 4    |

  @NAT-09 @Q8
  Scenario: time left is right across the autumn clock change
    Given the clock reads 2026-10-25 01:50 in time zone Europe/Brussels
    Then focus status shows 7800 seconds left for a timer that ends at 03:00+01:00

  @NAT-18
  Scenario: a hostile Stint message is cleaned before it is shown
    Given the fixture of the CLI examples
    Then a refusal message with escape codes, line breaks and 300 characters is shown on one clean line of at most 200 characters

  @NAT-18
  Scenario Outline: titles that look like options reach Stint as one argument
    Given the fixture of the CLI examples
    Then a task titled "<title>" starts with the title as one argument

    Examples:
      | title  |
      | -x     |
      | --help |

  @FD4 @Q8 @NAT-09
  Scenario Outline: a running status counts as ended only more than 5 seconds past its end
    Given the fixture of the CLI examples
    Then focus day shows a Quadrant timer whose end passed <seconds> seconds ago as <arm>

    Examples:
      | seconds | arm     |
      | 5       | running |
      | 6       | ended   |

  @FD3 @C4 @NAT-09 @negative
  Scenario: with Stint v1 a start after the focus end asks nothing and the entry is missed
    Given the fixture of the CLI examples
    Then a focus start at 10:57 in the slot 10:00 to 11:00 with Stint v1 sends no request and the entry is missed

  @FOC-R47
  Scenario: an armed entry moved into the current time waits while another timer runs
    Given the fixture of the CLI examples
    Then an armed entry moved to now with focus plan waits and no start request is sent
