# Generated from US-32.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-32 @P2
Feature: US-32 [Core] End a timer when its task is completed or leaves my day
  As a Quadrant user,
  I want an armed or running timer to end when its task is completed, taken off my day or no longer shown,
  so that no timer runs for a task that is gone.

  @NAT-15
  @AC_US-32_AC1 @main @FOC-R85 @FOC-R28 @AD-26 @I2
  Scenario: US-32 AC1 (main)
    Given the Stint stand-in plays contract v2 and runs a timer with `ref` equal to the id of task A
    And A is on today's day plan
    When I run `focus done <id of A> --json`
    Then the command exits 0
    And the Stint stand-in receives one stop request
    And `effects` lists the stopped timer

  @NAT-15
  @AC_US-32_AC2 @main @FOC-R85 @I2
  Scenario: US-32 AC2 (main)
    Given task A is armed on today's day plan and no timer runs
    When I run `focus done <id of A> --json`
    Then `effects` lists the entry of A as disarmed
    And the Stint stand-in receives no request

  @NAT-15
  @AC_US-32_AC3 @main @FOC-R85 @FOC-R49 @AD-26
  Scenario: US-32 AC3 (main)
    Given a classic Pomodoro without a task runs in the Stint stand-in
    And task A is on today's day plan
    When I run `focus done <id of A>`
    Then the Stint stand-in receives no stop request

  @NAT-15
  @AC_US-32_AC4 @main @FOC-R96 @FOC-R85 @I2
  Scenario: US-32 AC4 (main)
    Given the Stint stand-in runs the timer Quadrant started for task A
    When I run `focus unplan <id of A>`
    Then the Stint stand-in receives one stop request
    And the plain output lists the stopped timer and the removed entry, one line each
    And the board file of A is unchanged

  @NAT-15
  @AC_US-32_AC5 @main @FOC-R98 @FOC-R31 @I2
  Scenario: US-32 AC5 (main)
    Given task A of the board "Garden" is armed on today's day plan
    When I run `focus boards hide Garden --json`
    Then `effects` lists the entry of A as disarmed and removed from the day
    And `focus day` no longer lists A

  @NAT-15
  @AC_US-32_AC6 @main @FOC-R98 @FOC-R85 @I2
  Scenario: US-32 AC6 (main)
    Given the board "Books" is hidden
    And the Stint stand-in runs the timer Quadrant started for task A of the shown board "Errands"
    When I run `focus move <id of A> --board Books`
    Then the Stint stand-in receives one stop request
    And `focus day` no longer lists A

  @NAT-15
  @AC_US-32_AC7 @corner @FOC-R85 @FOC-R49
  Scenario: US-32 AC7 (corner)
    Given the Stint stand-in plays contract v2 and runs a timer with `ref` equal to the id of task B
    And task A is on today's day plan
    When I run `focus done <id of A>`
    Then the Stint stand-in receives no stop request

  @NAT-15
  @AC_US-32_AC8 @corner @FOC-R85 @AD-26
  Scenario: US-32 AC8 (corner)
    Given the Stint stand-in plays contract v1 and runs a timer with `from` quadrant and `started` equal to the link record of task A in `day.json`
    When I run `focus done <id of A>`
    Then the Stint stand-in receives one stop request

  @NAT-15
  @AC_US-32_AC9 @corner @FOC-R85 @FOC-R97 @C5
  Scenario: US-32 AC9 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task A and fails every stop request
    When I run `focus done <id of A> --json`
    Then the command exits 0 and A is done
    And `notices` holds one notice of kind `stintRequestFailed` that names A
    And `focus day --json` shows the entry of A marked done with no `arm` state
    And `focus status --json` shows the timer with `taskId` null, a timer without a task

  @NAT-15
  @AC_US-32_AC10 @corner @FOC-R85 @FOC-R97 @AD-24
  Scenario: US-32 AC10 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task A and fails the first stop request, then accepts
    When I run `focus done <id of A>` and then `focus status --json`, and the Stint status is read once more
    Then the Stint stand-in receives one more stop request after that status read and no further one
    And the timer then no longer shows

  @NAT-15
  @AC_US-32_AC11 @corner @FOC-R85 @FOC-R91 @AD-28 @I2
  Scenario: US-32 AC11 (corner)
    Given task A is armed from 10:00 to 10:30 and the Stint stand-in delays its answer to the start request by 2 seconds, so the entry of A shows `arm` requested
    When I run `focus disarm <id of A>` during the delay
    Then the entry of A shows `arm` unarmed
    And after the Stint stand-in accepts, it receives one stop request
    And `focus status --json` shows no timer

  @NAT-15
  @AC_US-32_AC12 @corner @FOC-R85 @AD-28 @I2
  Scenario: US-32 AC12 (corner)
    Given task A is armed from 10:00 to 10:30 and the Stint stand-in delays its answer to the start request by 2 seconds, so the entry of A shows `arm` requested
    When I run `focus done <id of A>` during the delay
    Then A is done and the entry of A is marked done with no `arm` state
    And after the Stint stand-in accepts, it receives one stop request

  @NAT-07 @app
  @AC_US-32_AC13 @corner @FOC-R85 @FOC-R29 @AD-10
  Scenario: US-32 AC13 (corner)
    Given the Stint stand-in runs the timer Quadrant started for task A, which is on today's day plan
    And another program moves A to the done file of its board
    When the core reloads the board
    Then the Stint stand-in receives one stop request
    And the entry of A shows no `arm` state
