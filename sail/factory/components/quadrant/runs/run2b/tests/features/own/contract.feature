Feature: CLI contract corners (own scenarios)
  Behaviour that COMMANDS.md, ARCHITECTURE I2 to I5 and the decisions fix beyond the criteria.

  @FD1 @negative @NAT-15 @NAT-18
  Scenario Outline: the order of the checks (FD1) with no backend set
    Given no backend is set
    When focus runs with the arguments <args>
    Then the command exits <code>
    And stdout is empty
    And stderr holds one line
    And nothing was written

    Examples:
      | args                          | code |
      | add "Buy milk" --id ABC       | 1    |
      | list --bogus                  | 1    |
      | list --within 0d              | 1    |
      | list                          | 8    |
      | show zzzz9999zz               | 8    |
      | done zzzz9999zz               | 8    |
      | plan zzzz9999zz               | 8    |

  @FD1 @NAT-15
  Scenario Outline: help and version win over every other check
    Given no backend is set
    When focus runs with the arguments <args>
    Then the command exits 0
    And stderr is empty
    And stdout holds the help or the version
    And nothing was written

    Examples:
      | args                       |
      | add --id ABC --help        |
      | list --bogus -h            |
      | --version                  |
      |                            |

  @FD1 @negative
  Scenario Outline: the order of the checks (FD1) with a backend
    Given the fixture of the CLI examples
    When focus runs with the arguments <args>
    Then the command exits <code>
    And the JSON error has the class <class>
    And no board file changes

    Examples:
      | args                                                  | code | class         |
      | add TITLE201 --board Nosuch --json                    | 2    | boardNotFound |
      | edit zzzz9999zz --duration 0 --json                   | 2    | notFound      |
      | move zzzz9999zz --board Nosuch --json                 | 2    | notFound      |
      | edit 7f3k9x2m4q --duration 0 --expect ZEROS --json    | 4    | invalid       |

  @FD1 @negative
  Scenario: the title is reported before the other fields (FD1 step 6)
    Given the fixture of the CLI examples
    When focus runs with the arguments add TITLE201 --quadrant someday --json
    Then the command exits 4
    And the JSON error has the field value title
    And no board file changes

  @FD1 @negative
  Scenario Outline: a read failure is reported before an unknown id (FD1 steps 4 and 5)
    Given the fixture of the CLI examples
    And boards.json does not parse
    When focus runs with the arguments <args>
    Then the command exits 5
    And the JSON error has the class boardsListUnreadable
    And no board file changes

    Examples:
      | args                     |
      | show zzzz9999zz --json   |
      | done zzzz9999zz --json   |

  @FD1 @negative
  Scenario Outline: a conflict is reported before a write failure (FD1 step 7)
    Given the fixture of the CLI examples
    And the KB write stand-in answers exit <exit> with class <class>
    When focus runs with the arguments edit 7f3k9x2m4q --title Mine --expect ZEROS --json
    Then the command exits 3
    And the JSON error has the class conflict
    And no board file changes

    Examples:
      | exit | class       |
      | 5    | busy        |
      | 6    | quarantined |

  @NAT-15 @negative
  Scenario Outline: usage errors exit 1 with one line, not the parser's default
    Given the fixture of the CLI examples
    When focus runs with the arguments <args>
    Then the command exits 1
    And stdout is empty
    And stderr holds one line
    And no board file changes

    Examples:
      | args                                              |
      | frobnicate                                        |
      | show                                              |
      | add                                               |
      | edit 7f3k9x2m4q                                   |
      | edit 7f3k9x2m4q --due today --clear-due           |
      | edit 7f3k9x2m4q --duration 45 --clear-duration    |
      | move 7f3k9x2m4q                                   |
      | move 7f3k9x2m4q --board Garden --quadrant low     |
      | due 7f3k9x2m4q 2026-13-01                         |
      | due 7f3k9x2m4q next-week                          |
      | state 7f3k9x2m4q finished                         |
      | list --limit abc                                  |
      | day --date 2026-02-30                             |
      | backend set disk /tmp                             |
      | backend set folder /tmp --write-command /bin/echo |

  @FD1 @NAT-15 @negative
  Scenario: the usage error with --json is one JSON error line
    Given the fixture of the CLI examples
    When focus runs with the arguments list --bogus --json
    Then the command exits 1
    And stdout is empty
    And the JSON error has the class usage

  @NAT-15 @negative
  Scenario: --description - with a terminal on stdin is a usage error
    Given the fixture of the CLI examples
    When focus add reads the description while stdin is a terminal
    Then the command exits 1
    And stderr holds one line
    And no board file changes

  @NAT-18 @negative
  Scenario: the extra fields of the JSON error line (U61)
    Given the fixture of the CLI examples
    When focus runs with the arguments show zzzz9999zz --json
    Then the command exits 2
    When focus runs with the arguments matrix Nosuch --json
    Then the command exits 2
    And the JSON error has the class boardNotFound
    And the JSON error carries the field board
    When focus runs with the arguments edit 7f3k9x2m4q --duration 1441 --json
    Then the command exits 4
    And the JSON error has the field value duration

  @negative
  Scenario: two board titles that match are ambiguous
    Given two boards whose titles differ only by case
    When focus runs with the arguments matrix errands --json
    Then the command exits 2
    And the JSON error has the class ambiguousBoard
    And the JSON error carries the field matches

  @negative
  Scenario: backend set on a folder that does not exist
    Given the fixture of the CLI examples
    When focus runs with the arguments backend set kb /no/such/folder --json
    Then the command exits 2
    And the JSON error has the class notFound
    And `settings.json` is unchanged

  @NAT-15
  Scenario: plain output of the writes matches the texts of the contract
    Given the fixture of the CLI examples
    Then each write of the example prints the text of texts.json

  @NAT-15
  Scenario: focus show prints every field, subtasks numbered
    Given the fixture of the CLI examples
    When focus runs with the arguments show 7f3k9x2m4q
    Then the command exits 0
    And the plain task view holds the title, the ids, the quadrant label with its key and the numbered subtasks

  @NAT-15
  Scenario: commands that work without a backend
    Given no backend is set
    Then backend, status and log exit 0 and report no backend

  @NAT-15
  Scenario: the JSON shapes of the day, the boards and the status
    Given the fixture of the CLI examples
    Then the JSON of boards, matrix, home, completed, day and status holds the documented fields
