Feature: every main view can be read and used with a screen reader

  @ui @a11y @NAT-13 @US-20
  Scenario Outline: no unlabelled control in the <view>
    Given the app shows invented data in the <view>
    Then every control of the app has a name a screen reader can read

    Examples:
      | view                       |
      | home view                  |
      | matrix                     |
      | day view                   |
      | item view                  |
      | done view                  |
      | settings window, General   |
      | settings window, Boards    |
      | settings window, Quadrants |
      | settings window, Home      |
      | settings window, Day and focus |
      | settings window, Capture   |
      | capture box                |
      | first-run screen           |

  @ui @manual @a11y
  Scenario: text size, light and dark mode and colour-only states
    Given a person looks at every view with larger text, in light and dark and in grayscale
    Then every state can be told apart
