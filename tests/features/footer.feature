Feature: Footer
  As a visitor at the bottom of any page
  I want the footer to say whose site it is
  So that I know who to credit

  Scenario: The footer shows the copyright and the note for people and AI
    Given I am on "/faqs"
    Then I see visible copyright, AI note
    And "footer #block-natshah-copyright" should contain text "Natshah.com . All rights reserved."
    And the link "/llms.txt" with the href "/llms.txt" within the element "footer" should exist
