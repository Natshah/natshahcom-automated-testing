Feature: Home page
  As a visitor of natshah.com
  I want the home page to say whose site it is and what is new
  So that I know where to go next

  Scenario: The home page names the site and shows the latest blog posts
    Given I am on the homepage
    Then "title" should have text "Natshah | Employing Smart AI Collaboration Under Different Content Management Systems (CMS)"
    And I should be on the front page
    And I see visible latest posts
    And "#views-bootstrap-varbase-blog-homepage-blog-block a[href^='/blog/']" should be visible

  Scenario: The pictures of the latest blog posts load
    Given I am on the homepage
    Then the images in "latest posts" should be loaded

  Scenario: A post of the latest blog posts opens from its title
    Given I am on the homepage
    When I click on the element "#views-bootstrap-varbase-blog-homepage-blog-block a[href^='/blog/']"
    Then the url should match "/blog/[a-z0-9-]+$"
    And I should be on a "varbase_blog" page
