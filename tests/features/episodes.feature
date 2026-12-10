Feature: Episodes
  As a visitor who likes to watch and listen
  I want the episodes listed ten to a page
  So that I can pick one and play it

  Scenario: The Episodes page lists ten episodes to a page with a pager
    Given I am on "/episodes"
    Then "title" should have text "Episodes | Natshah"
    And I should see the page title "Episodes"
    And "#content h3.card-title a[href^='/episodes/']" should have a count of 10
    And "ul.pagination a[rel='next'][href='?page=1']" should be visible

  Scenario: An episode page shows its title and its story
    Given I am on "/episodes/robot-push-box"
    Then "title" should have text "Robot Push Box | Natshah"
    And I should see the page title "Robot Push Box"
    And "#content" should contain text "Cooperative transport by ants and robots"
