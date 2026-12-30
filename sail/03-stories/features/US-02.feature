# Generated from US-02.md by gherkin.py. Do not edit: change the story and run gherkin.py again.
@US-02 @P3
Feature: US-02 [macOS] Weather and photo of the day on the home view
  As a Quadrant user,
  I want to see today's weather and a photo of the day on my home view,
  so that the home view does not feel empty.

  @AC_US-02_AC1 @main @FOC-R11 @I9
  Scenario: US-02 AC1 (main)
    Given the clock reads 21 Dec 2026 10:00 and the weather seam answers with current conditions and today's forecast for Brussels
    When Barry opens the home view
    Then the weather tile shows the current conditions and today's forecast

  @AC_US-02_AC2 @main @FOC-R11 @FOC-R81 @AD-32 @AD-44
  Scenario: US-02 AC2 (main)
    Given the weather place is Brussels
    When the app asks for the weather
    Then the network seam records one request, to the Open-Meteo forecast host only, over HTTPS
    And the request carries the latitude and longitude rounded to one decimal and no other personal data

  @AC_US-02_AC3 @main @FOC-R11 @FOC-R78
  Scenario: US-02 AC3 (main)
    Given the last weather was fetched at 09:30 and the clock reads 10:00
    And the network seam fails
    When the app refreshes the weather
    Then the weather tile shows the last weather with its time 09:30

  @AC_US-02_AC4 @main @FOC-R11 @FOC-R78
  Scenario: US-02 AC4 (main)
    Given no weather was ever fetched and the network seam fails
    When Barry opens the home view
    Then the weather tile is hidden
    And the rest of the home view shows as usual

  @AC_US-02_AC5 @main @FOC-R12 @AD-33
  Scenario: US-02 AC5 (main)
    Given the photo source is Apple Photos and the picked album holds three photos
    And the clock reads 21 Dec 2026 10:00
    When Barry opens the home view
    Then the home view shows the album photo at the position given by the days since 1 Jan 2000 modulo 3, in creation date order

  @AC_US-02_AC6 @main @FOC-R12 @AD-33
  Scenario: US-02 AC6 (main)
    Given the home view shows the photo of 21 Dec 2026 at 10:00
    When the app restarts at 15:00 the same day
    Then the home view shows the same photo

  @AC_US-02_AC7 @main @FOC-R12 @AD-21
  Scenario: US-02 AC7 (main)
    Given the clock reads 21 Dec 2026 23:59 and the home view shows the album photo of that day
    When the clock moves to 22 Dec 2026 00:00
    Then the home view shows the album photo of 22 Dec

  @AC_US-02_AC8 @main @FOC-R90
  Scenario: US-02 AC8 (main)
    Given photo access is refused and the photo source is Apple Photos
    When Barry opens the home view
    Then no photo is shown
    And the rest of the home view shows as usual

  @AC_US-02_AC9 @main @FOC-R90 @FOC-R12 @I10
  Scenario: US-02 AC9 (main)
    Given photo access is refused and the photo source is Wikimedia
    And the photo seam answers with the Wikimedia picture of the day
    When Barry opens the home view
    Then the home view shows the Wikimedia picture of the day

  @AC_US-02_AC10 @main @FOC-R12 @FOC-R78
  Scenario: US-02 AC10 (main)
    Given the photo source is Wikimedia and the photo of 20 Dec is kept
    And the network seam fails on 21 Dec
    When the clock moves to 21 Dec 2026 00:00
    Then the home view keeps showing the photo of 20 Dec

  @AC_US-02_AC11 @corner @FOC-R12 @FOC-R78
  Scenario: US-02 AC11 (corner)
    Given the photo source is Wikimedia, no photo was ever kept, and the network seam fails
    And an Apple Photos album is picked
    When Barry opens the home view
    Then the home view shows the album photo of the day

  @AC_US-02_AC12 @corner @FOC-R12 @FOC-R90
  Scenario: US-02 AC12 (corner)
    Given the photo source is Apple Photos and no album is picked
    When Barry opens the home view
    Then no photo is shown and the rest of the home view shows as usual

  @AC_US-02_AC13 @corner @AD-32
  Scenario: US-02 AC13 (corner)
    Given the last weather was fetched at 10:00
    When the clock moves to 10:30
    Then the app sends one new weather request

  @AC_US-02_AC14 @corner @AD-32 @AD-21
  Scenario: US-02 AC14 (corner)
    Given the last weather was fetched at 09:00 and the Mac sleeps until 11:00
    When the Mac wakes
    Then the app sends one weather request at once

  @AC_US-02_AC15 @corner @FOC-R78 @AD-44 @I9
  Scenario: US-02 AC15 (corner)
    Given the last weather was fetched at 09:30
    And the weather seam answers with a body of 300 KB
    When the app refreshes the weather at 10:00
    Then the answer counts as unavailable
    And the weather tile shows the last weather with its time 09:30

  @AC_US-02_AC16 @corner @FOC-R78 @AD-44 @I10
  Scenario: US-02 AC16 (corner)
    Given the photo source is Wikimedia
    And the Wikimedia answer names an image on a host other than `upload.wikimedia.org`
    When the app fetches the picture of the day
    Then the answer counts as unavailable and no request goes to that host

  @AC_US-02_AC17 @corner @FOC-R12
  Scenario: US-02 AC17 (corner)
    Given the clock reads 21 Dec 2026 23:30 in Brussels and the home view shows the album photo of 21 Dec
    When the time zone of the Mac changes to one where the local date is 22 Dec
    Then the home view shows the album photo of 22 Dec

  @AC_US-02_AC18 @main @FOC-R12 @FOC-R81 @I10 @AD-44 @D58
  Scenario: US-02 AC18 (main)
    Given the photo source is NASA and the network seam answers with the picture of today
    When Barry opens the home view
    Then the home view shows that picture with the credit `home.photo.nasa`
    And the request carries only the date

  @AC_US-02_AC19 @main @FOC-R12 @FOC-R78 @D58
  Scenario: US-02 AC19 (main)
    Given the photo source is NASA, and NASA has a picture for yesterday but none for today yet
    When Barry opens the home view
    Then the home view shows the picture of yesterday

  @AC_US-02_AC20 @main @FOC-R12 @FOC-R81 @D58
  Scenario: US-02 AC20 (main)
    Given the photo source is set to no photo
    When Barry opens the home view
    Then no photo and no credit show, and the rest of the home view shows as usual
    And no request for a picture is sent

  @AC_US-02_AC21 @corner @FOC-R78 @AD-44 @I10 @D58
  Scenario: US-02 AC21 (corner)
    Given the photo source is NASA
    And the answer names an image on a host other than `assets.science.nasa.gov`
    When the app fetches the picture of the day
    Then the answer counts as unavailable and no request goes to that host

  @AC_US-02_AC22 @corner @FOC-R11 @FOC-R82 @D53
  Scenario: US-02 AC22 (corner)
    Given the weather seam answers with rain, and later with a clear sky
    When the home view shows each of them
    Then the weather card shows the symbol and the colours of that kind of weather
    And its words name the weather, so it does not depend on the colour
