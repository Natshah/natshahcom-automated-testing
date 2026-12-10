Feature: Footer
  As a visitor at the bottom of any page
  I want the footer to say whose site it is
  So that I know who to credit

  Scenario: The footer shows the copyright and the note for people and AI
    Given I am on "/faqs"
    Then I see visible copyright, AI note
    And "footer #block-natshah-copyright" should contain text "Natshah.com . All rights reserved."
    And the link "/llms.txt" with the href "/llms.txt" within the element "footer" should exist

  Scenario Outline: The footer shows the badge of the daily automated testing, <language>
    The badge is a link to the Actions page of this suite around its GitHub
    Actions badge, in English on every page (NATSHAH-10).

    Given I am on "<path>"
    Then "footer .ci-badge a" should have attribute "href" with value "https://github.com/Natshah/natshahcom-automated-testing/actions"
    And "footer .ci-badge img" should have attribute "alt" with value "<name>"
    And "footer .ci-badge" should have attribute "lang" with value "en"
    And every link should have an accessible name
    And "footer .ci-badge img" should have attribute "src" with value "https://github.com/Natshah/natshahcom-automated-testing/actions/workflows/github-actions.yml/badge.svg"

    Examples:
      | language | path  | name                                                                   |
      | English  | /faqs | Daily Automated Functional Acceptance Testing: the latest runs on GitHub |
      | Arabic   | /ar   | Daily Automated Functional Acceptance Testing: the latest runs on GitHub |
