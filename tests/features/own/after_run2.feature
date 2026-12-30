Feature: Run 2: the app's scheduler and owner decisions FD19 and FD20 (own scenarios)

  @app @FD19 @FD20 @AD-24 @AD-28 @FOC-R47 @FOC-R97 @NAT-09 @negative
  Scenario: an entry left in requested does not block the next armed entry
    Given task X was left in `requested` for 10:00 to 11:00 while Stint shows no timer, and task B is armed from 10:30 to 11:00
    When the app runs while the clock reaches 10:30
    Then the Stint stand-in receives a start request for B
    And `focus day --json` shows the entry of X with `arm` missed
    And the Stint stand-in receives no start request for X
    And `focus day --json` shows the entry of B with `arm` running
