Feature: Data integrity, unreadable files, stops and half done states (own scenarios, patch round)

  # Findings 1 to 3 of the design review of run 1, written as behaviour the specs require.
  # Tags name the requirement, quality target or decision that fixes the behaviour.

  @Q4 @FOC-R75 @FOC-R30 @AD-06 @W1 @NAT-06 @negative @FD18 @FD22
  Scenario: an outside edit of the source board between the two writes of move is not lost
    Given task X is on the board "Errands" and the KB write command stops `focus move` after it wrote the target
    And another program changes the title of X on "Errands" to "Task X edited outside"
    When I run `focus move <id of X> --board Garden`
    Then the outside change of X is not lost
    And X is stored once in the board files and the done file

  @Q4 @FOC-R75 @FOC-R30 @AD-06 @AD-12 @W1 @NAT-06 @negative @FD18 @FD22
  Scenario: an outside edit of the source board between the two writes of done is not lost
    Given task X is on the board "Errands" and the KB write command stops `focus done` after it wrote the done file
    And another program changes the title of X on "Errands" to "Task X edited outside"
    When I run `focus done <id of X>`
    Then the outside change of X is not lost
    And X is stored once in the board files and the done file

  @Q4 @FOC-R93 @NAT-16 @negative
  Scenario: a settings file that cannot be parsed is set aside, never overwritten
    Given `settings.json` holds text that is not JSON
    When I run `focus status`
    Then the command exits 0
    And the old `settings.json` is kept as `settings.bad-<timestamp>.json` with its bytes

  @Q4 @FOC-R87 @I3 @negative
  Scenario: a done file that is not valid UTF-8 is never listed as empty
    Given the done file of "Errands" holds bytes that are not valid UTF-8 and task X is open on "Errands"
    When I run `focus completed --json`
    Then the command exits 5 with the error class `unreadable`
    And the done file of "Errands" is byte for byte as before

  @Q4 @FOC-R87 @I3 @negative
  Scenario: a done file that is not valid UTF-8 is never overwritten by done
    Given the done file of "Errands" holds bytes that are not valid UTF-8 and task X is open on "Errands"
    When I run `focus done <id of X>`
    Then the command exits 5
    And the done file of "Errands" is byte for byte as before
    And X is still open on "Errands"

  @FOC-R85 @FOC-R49 @AD-24 @negative
  Scenario: a retried stop never stops a timer that is not Quadrant's own
    Given the Stint stand-in runs the timer Quadrant started for task X and fails the first stop request, then accepts
    And I run `focus done <id of X>`
    And another app has started its own timer after the timer of X ended
    When I run `focus status --json`
    Then the Stint stand-in received exactly one stop request in all
    And `focus status --json` still shows the timer of the other app, running and without a task

  @FOC-R85 @FOC-R83 @FOC-R40 @FD21
  Scenario: done on a task that is already done still stops its timer and marks its entry
    Given task X runs a timer that Quadrant started, and another program has marked X done on its board
    When I run `focus done <id of X>`
    Then the command exits 0 and says the task was already completed
    And the timer of X no longer shows and the entry of X is marked done with no `arm` state

  @FOC-R93 @AD-24 @AD-28 @FD19
  Scenario: an entry left in requested is resolved when Stint runs the timer of that task
    Given task X is planned from 10:00 to 11:00, the clock reads 10:10, and the entry of X was left in `requested` while Stint runs the timer of X
    When I run `focus day --json`
    Then the entry of X shows `arm` running
