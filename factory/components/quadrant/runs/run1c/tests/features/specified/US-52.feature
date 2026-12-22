# Generated from US-52.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-52 @P1
Feature: US-52 [CLI] Rely on the terminal commands from scripts and agents
  As a script or agent that uses the terminal commands,
  I want commands that never ask questions and that answer with stable fields and a clear exit code,
  so that Claude Code, scripts and a nightly script can use the same path as the user.

  @negative @NAT-15 @FD1
  @AC_US-52_AC1 @main @FOC-R83 @FOC-R60 @I2 @AD-38
  Scenario: US-52 AC1 (main)
    Given no task has the id zzzz9999zz
    When I run `focus show zzzz9999zz --json`
    Then the command exits 2
    And stderr holds one line `{"schema":1,"error":{"class":...,"message":...,"taskId":...}}` that parses as JSON
    And stdout is empty

  @negative @NAT-15 @FD1
  @AC_US-52_AC2 @main @FOC-R83 @I2
  Scenario: US-52 AC2 (main)
    Given tasks with the ids 7f3k9x2m4q and 7f3kaa2m4q exist
    When I run `focus show 7f3k`
    Then the command exits 2
    And stderr lists both matching ids

  @AC_US-52_AC3 @main @FOC-R83 @NAT-15 @I2
  Scenario: US-52 AC3 (main)
    Given a backend is set
    When I run each command of I2 with `--help`
    Then each exits 0 and prints its usage on stdout

  @NAT-15
  @AC_US-52_AC4 @main @FOC-R83 @I2
  Scenario: US-52 AC4 (main)
    Given a backend is set
    When I run `focus --version`
    Then the command exits 0 and prints the version

  @AC_US-52_AC5 @main @FOC-R83 @NAT-15 @I2
  Scenario: US-52 AC5 (main)
    Given no terminal is attached and stdin is closed
    When I run every command of I2 with valid arguments and no `--description -`
    Then each command ends without reading stdin and without a question

  @NAT-15
  @AC_US-52_AC6 @main @FOC-R83 @I2
  Scenario: US-52 AC6 (main)
    Given stdout is not a terminal
    When I run `focus matrix Errands`
    Then the output holds no escape sequence

  @NAT-15
  @AC_US-52_AC7 @corner @FOC-R83 @I2
  Scenario: US-52 AC7 (corner)
    Given stdout is a terminal and the environment variable `NO_COLOR` is set
    When I run `focus matrix Errands`
    Then the output holds no escape sequence

  @NAT-15
  @AC_US-52_AC8 @corner @FOC-R83 @I2
  Scenario: US-52 AC8 (corner)
    Given stdout is a terminal
    When I run `focus matrix Errands --no-color`
    Then the output holds no escape sequence

  @negative @NAT-15 @FD1
  @AC_US-52_AC9 @main @FOC-R83 @I2
  Scenario: US-52 AC9 (main)
    Given a backend is set
    When I run `focus list --bogus`
    Then the command exits 1 with one line on stderr
    And stdout is empty

  @NAT-15
  @AC_US-52_AC10 @main @FOC-R83 @FOC-R60 @I2
  Scenario: US-52 AC10 (main)
    Given a backend is set
    When I run `focus list --json`
    Then stdout is one JSON object with `schema` 1 and `hiddenCount`
    And every task object holds exactly the fields `id`, `title`, `description`, `due`, `durationMinutes`, `quadrant`, `state`, `added`, `completedAt`, `board`, `notes`, `links`, `subtasks` and `hash`
    And dates are `YYYY-MM-DD` and `completedAt` is ISO 8601 with offset

  @NAT-15
  @AC_US-52_AC11 @main @FOC-R83 @I2
  Scenario: US-52 AC11 (main)
    Given a backend is set
    When I run `focus add "Buy milk" --json`
    Then the JSON carries `gate`, `notices` and `effects`

  @NAT-15 @NAT-09
  @AC_US-52_AC12 @main @FOC-R83 @FOC-R28 @I2
  Scenario: US-52 AC12 (main)
    Given task X is open and the clock reads 2026-12-21 10:00
    When I run `focus done <id of X>` twice, the second time at 10:05
    Then both runs exit 0
    And `completedAt` is 2026-12-21T10:00:00+01:00

  @load
  @AC_US-52_AC13 @main @FOC-R73 @AD-43 @I2
  Scenario: US-52 AC13 (main)
    Given the performance fixture of ARCHITECTURE section 7 with the KB write stand-in, on the reference machine of that section
    When I run each writing command of I2 20 times, on the success path (not the Stint no-answer path)
    Then the 95th percentile of each command is under 500 ms

  @NAT-15
  @AC_US-52_AC14 @corner @FOC-R83 @FOC-R92 @I2 @C13
  Scenario: US-52 AC14 (corner)
    Given task X exists
    When I run `focus edit <id of X> --title "New" --json`
    Then the newest event of `focus log --json` has `source` `cli:cli`, the default label of C13
