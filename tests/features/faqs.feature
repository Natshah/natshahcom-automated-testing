Feature: Frequently asked questions
  As a visitor with a question
  I want the questions listed with their answers folded
  So that I open only the answer I need

  Background:
    Given I am on "/faqs"

  Scenario: The questions are listed and their answers are folded
    Then "title" should have text "Frequently Asked Questions | Natshah"
    And I should see the page title "Frequently Asked Questions"
    And "text=How to communicate with you?" should be visible
    And "text=I was wondering if you do freelance work" should be visible
    And ".faq-answer" should have a count of 2
    And "text=varbase.slack.com" should not be visible

  Scenario: A question opens its answer
    When I click "How to communicate with you?"
    Then "text=varbase.slack.com" should be visible

  Scenario: Expand all opens every answer
    When I click "[expand all]"
    Then "text=varbase.slack.com" should be visible
    And ".faq-answer >> nth=1" should be visible
