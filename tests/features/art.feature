Feature: Art
  As a visitor who likes pictures and short sayings
  I want the art posts on one page, each opening with its picture
  So that I can look through them

  Scenario: The Art page lists the art posts with their pictures
    Given I am on "/art"
    Then "title" should have text "Art | Natshah"
    And I should see the page title "Art"
    And the link "Adapt to Different Situations, as Waves Surfers" with the href "/art/adapt-different-situations-waves-surfers" within the element "#content" should exist

  Scenario: An art post shows its picture and its saying
    Given I am on "/art/adapt-different-situations-waves-surfers"
    Then I should see the page title "Adapt to Different Situations, as Waves Surfers"
    And I should be on a "post" page
    And I should see an image with the "Adapt to different situations, as waves surfers" alt text
    And the images in "#content" should be loaded
    And "#content" should contain text "So keep surfing with your achievement facing all coming waves of challenges."
