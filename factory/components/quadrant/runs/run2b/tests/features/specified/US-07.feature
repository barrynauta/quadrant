# Generated from US-07.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-07 @P2
Feature: US-07 [macOS] Drag a task to another quadrant
  As a Quadrant user,
  I want to move a task to another quadrant by dragging it, or with a menu item,
  so that I can prioritise by hand.

  @ui
  @AC_US-07_AC1 @main @FOC-R17 @FLOW.03
  Scenario: US-07 AC1 (main)
    Given board A holds a task in the low quadrant
    When Barry drags the task to the urgent quadrant
    Then the task shows in the urgent quadrant with the saving state
    And after the save the task's line in the board file carries `#urgent`

  @ui
  @AC_US-07_AC2 @main @FOC-R17 @FOC-R82
  Scenario: US-07 AC2 (main)
    Given board A holds a task in the low quadrant
    When Barry chooses urgent in the move menu item of the task
    Then the task shows in the urgent quadrant
    And after the save the task's line in the board file carries `#urgent`

  @ui
  @AC_US-07_AC3 @main @FOC-R86
  Scenario: US-07 AC3 (main)
    Given the KB write stand-in fails every write
    When Barry drags a task from low to urgent
    Then the task is not shown as saved
    And the failed-save error with a retry shows
    And the board file still carries `#low` on that task

  @ui
  @AC_US-07_AC4 @main @FOC-R30
  Scenario: US-07 AC4 (main)
    Given another program changed a task after the app read it
    When Barry drags that task to another quadrant
    Then the outside change stays in the board file and the new quadrant is not written
    And the outside-change notice names the task and the writer

  @ui
  @AC_US-07_AC5 @corner @FOC-R17 @FOC-R07
  Scenario: US-07 AC5 (corner)
    Given a task with the key `#someday` shows in the unsorted strip
    When Barry drags the task to the important quadrant
    Then after the save the task's line carries `#important` and no longer `#someday`

  @ui
  @AC_US-07_AC6 @corner @FOC-R17
  Scenario: US-07 AC6 (corner)
    Given board A holds a task in the urgent quadrant
    When Barry drops the task back on the urgent quadrant
    Then nothing is written to the board file
    And the task does not show the saving state

  @ui
  @AC_US-07_AC7 @corner @FOC-R07 @FOC-R17
  Scenario: US-07 AC7 (corner)
    Given the quadrant with key `#low` is renamed "someday" in settings
    When Barry drags a task to the quadrant labelled "someday"
    Then after the save the task's line carries `#low`

  @ui
  @AC_US-07_AC8 @main @FOC-R17 @C52
  Scenario: US-07 AC8 (main)
    Given board A holds a task in the urgent quadrant
    When Barry drags the task to the unsorted strip
    Then the task shows in the unsorted strip with the saving state
    And after the save the task's line in the board file carries no quadrant key

  @ui
  @AC_US-07_AC9 @corner @FOC-R17 @FOC-R82 @C52
  Scenario: US-07 AC9 (corner)
    Given board A holds a task in the low quadrant
    When Barry chooses unsorted in the move menu item of the task
    Then the task shows in the unsorted strip
    And after the save the task's line in the board file no longer carries `#low`
