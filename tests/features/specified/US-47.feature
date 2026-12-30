# Generated from US-47.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-47 @P2
Feature: US-47 [Core] Keep a log without my task contents
  As a Quadrant user,
  I want a short log of technical events that never holds what my tasks say,
  so that I can see what happened while my task contents stay private.

  @NAT-15
  @AC_US-47_AC1 @main @FOC-R92 @FOC-R83 @I13 @AD-18
  Scenario: US-47 AC1 (main)
    Given a backend is set
    When I run `focus add "Private title" --source test`
    Then `focus log --json` lists as its newest event a `write` with `source` `cli:test`, the task id and the task hash
    And no file of the state folder's `log` folder holds "Private title"

  @NAT-15
  @AC_US-47_AC2 @main @FOC-R83 @FOC-R92 @I2
  Scenario: US-47 AC2 (main)
    Given the environment variable `FOCUS_SOURCE` is `nightly`
    When I run `focus done <id of X>`
    Then the newest event of `focus log --json` has `source` `cli:nightly`

  @NAT-15
  @AC_US-47_AC3 @corner @FOC-R83 @I2
  Scenario: US-47 AC3 (corner)
    Given a backend is set
    When I run `focus add "Buy milk" --source "bad name!"`
    Then the newest event has the same `source` as a write made without `--source`

  @NAT-15
  @AC_US-47_AC4 @main @FOC-R92 @AD-18 @I13
  Scenario: US-47 AC4 (main)
    Given `log/events.jsonl` holds 1,048,500 bytes and `log/events.1.jsonl` exists
    When I run `focus add "Buy milk"`, whose event is longer than 76 bytes
    Then the old `events.jsonl` is now `events.1.jsonl` and the earlier `events.1.jsonl` is gone
    And the new `events.jsonl` holds the event of this write

  @NAT-15
  @AC_US-47_AC5 @main @FOC-R92 @I13 @I2
  Scenario: US-47 AC5 (main)
    Given the `log` folder of the state folder cannot be written
    When I run `focus add "Buy milk"`
    Then the command exits 0 and the task is stored
    And `focus status --json` reports 1 failed event log append

  @NAT-15
  @AC_US-47_AC6 @corner @FOC-R92 @I2
  Scenario: US-47 AC6 (corner)
    Given the event log holds 10 events
    When I run `focus log --limit 2 --json`
    Then the JSON lists the 2 newest events, newest first

  @AC_US-47_AC7 @corner @FOC-R65 @FOC-R66 @STD-09
  Scenario: US-47 AC7 (corner)
    Given the shared contract suite and the CLI criteria have run on their test folders
    When the credential scan runs over `settings.json`, the event log and the backend files
    Then it finds no credential pattern

  @NAT-15
  @AC_US-47_AC8 @corner @FOC-R92 @FOC-R90 @I13
  Scenario: US-47 AC8 (corner)
    Given calendar access is refused
    When I run `focus day`
    Then the event log holds one `permissionRefused` event
    And that event holds no task text

  @NAT-15
  @AC_US-47_AC9 @corner @FOC-R92 @I13 @OWT-A09
  Scenario: US-47 AC9 (corner)
    Given a test KB folder and a KB write stand-in file with a path that holds a user name
    When I run `focus backend set kb <test KB folder> --write-command <that path>` and then `focus log --json`
    Then the log holds a `backendSwitched` event and a `commandPathSet` event that names the setting `kbWriteCommand`
    And no event and no log file holds the path text
