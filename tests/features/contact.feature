Feature: Contact
  As a visitor who wants to write to the author
  I want a contact form
  So that I can reach him

  This suite never sends the form: it checks the fields, and what the
  browser says of a value before anything would be sent.

  Background:
    Given I am on "/contact"

  Scenario: The contact form asks for a name, an email address, a subject and a message
    Then "title" should have text "Contact Me | Natshah"
    And I should see the page title "Contact Me"
    And I see visible contact form
    And the field "Your Name" should be required
    And the field "Your Email" should be required
    And the field "Subject" should be required
    And the field "Message" should be required
    And the "Send message" button should be visible

  Scenario: The browser checks the email address before anything is sent
    Then the field "Your Email" should fail the browser's validation
    When I fill in "Your Email" with "not an email address"
    Then the field "Your Email" should fail the browser's validation
    When I fill in "Your Email" with "visitor@example.com"
    Then the field "Your Email" should pass the browser's validation
