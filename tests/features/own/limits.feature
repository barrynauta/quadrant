Feature: Field limits and capacity (own scenarios, Q2, AD-19)

  @Q2 @NAT-18
  Scenario Outline: a value at the limit is stored
    Given the fixture of the CLI examples
    When focus adds a task with <what> at <n>
    Then the command exits 0
    And the task reads back with the whole value

    Examples:
      | what        | n    |
      | title       | 200  |
      | description | 4000 |
      | notes       | 50   |
      | note length | 1000 |
      | links       | 20   |
      | subtasks    | 50   |
      | duration    | 1440 |
      | duration    | 1    |
      | link length    | 2048 |
      | subtask length | 200  |

  @Q2 @NAT-18 @negative
  Scenario Outline: a value beyond the limit is refused and nothing is written
    Given the fixture of the CLI examples
    When focus adds a task with <what> at <n>
    Then the command exits 4
    And the JSON error has the field value <field>
    And no board file changes

    Examples:
      | what        | n    | field       |
      | title       | 201  | title       |
      | title       | 0    | title       |
      | description | 4001 | description |
      | notes       | 51   | notes       |
      | note length | 1001 | notes       |
      | links       | 21   | links       |
      | subtasks    | 51   | subtasks    |
      | duration    | 1441 | duration    |
      | link length    | 2049 | links    |
      | subtask length | 201  | subtasks |

  @Q2 @negative @NAT-18
  Scenario: a plan length beyond one day is refused
    Given the fixture of the CLI examples
    When focus runs with the arguments plan 7f3k9x2m4q --at 10:00 --length 1441 --json
    Then the command exits 4
    And the JSON error has the field value length

  @Q2 @NAT-18 @negative
  Scenario: a task block of more than 16 KB is refused
    Given the fixture of the CLI examples
    When focus adds a task with block of notes at 20
    Then the command exits 4
    And no board file changes

  @Q2 @NAT-18
  Scenario Outline: a source label beyond 32 characters is stored as cli
    Given the fixture of the CLI examples
    Then a write with a source of <n> characters is logged as <source>

    Examples:
      | n  | source   |
      | 32 | cli:NAME |
      | 33 | cli:cli  |

  @Q2 @negative
  Scenario: an id start of three characters is refused
    Given task X is open on "Errands" for the short id check
    When focus show gets the first three characters of the id of X
    Then the command is refused as an id that is too short, and nothing is printed on stdout

  @Q4 @FOC-R75 @AD-16 @negative
  Scenario: a day file that cannot be written is kept and the failure is reported
    Given task X is planned from 14:00 to 14:30 and the state folder is read only
    When I run `focus plan <id of X> --at 15:00 --length 30`
    Then the command exits 5 and `day.json` is kept as it was

  @Q4 @FOC-R75 @AD-16 @negative
  Scenario: a settings file that cannot be written is kept and the failure is reported
    Given task X is planned from 14:00 to 14:30 and the state folder is read only
    When I run `focus boards hide Garden`
    Then the command exits 5 and `settings.json` is kept as it was

  @US-27
  Scenario: boards are listed in the order of boards.json, not by name
    Given the boards of `boards.json` are "Garden" and then "Errands"
    When I run `focus boards --json`
    Then the command exits 0
    And the JSON lists "Garden" and then "Errands"
