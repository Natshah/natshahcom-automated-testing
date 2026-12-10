@ai-readable @api
Feature: /llms.txt for AI tools
  As an AI tool reading the site
  I want a /llms.txt built from the site name, the slogan and the main and footer menus
  So that I find the main pages of the site without crawling every page

  Fast 404 answers every *.txt address before Drupal routes it, except
  /llms.txt: every other .txt address still gets Fast 404's answer.

  Background:
    Given the API base URL is "/"

  Scenario: /llms.txt is Markdown with the site name, the slogan and the main and footer menus
    When I send a GET request to "/llms.txt"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should contain "# Natshah"
    And the API response should contain "> Employing Smart AI Collaboration"
    And the API response should contain "## Main navigation"
    And the API response should contain "[Blog](https://natshah.com/blog)"
    And the API response should contain "## Footer"

  Scenario: /llms.txt tells AI tools how to read the Markdown of a page
    When I send a GET request to "/llms.txt"
    Then the API response code should be 200
    And the API response should contain "Every page has a Markdown version"
    And the API response should contain "Accept: text/markdown"
    And the response header "x-robots-tag" should contain "noindex"

  Scenario: /llms.txt links the pages by their addresses, never by a node number
    When I send a GET request to "/llms.txt"
    Then the API response code should be 200
    And the API response should not contain "/node/"

  Scenario: Only /llms.txt is let through: other .txt addresses still get the Fast 404 answer
    When I send a GET request to "/llms.txt"
    Then the API response code should be 200
    When I send a GET request to "/no-such-file.txt"
    Then the API response code should be 404
