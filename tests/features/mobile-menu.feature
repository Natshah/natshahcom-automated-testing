@mobile
Feature: Main menu on a phone
  As a visitor on a phone
  I want the main menu behind a Menu button
  So that the page has room for its content until I need the menu

  Background:
    Given I am on "/faqs"

  Scenario: The Menu button opens the main menu
    Then I see visible menu button
    And "#block-natshah-main-menu a[href='/blog']" should not be visible
    And "button.navbar-toggler" should have attribute "aria-expanded" with value "false"
    When I click on menu button
    Then "#block-natshah-main-menu a[href='/blog']" should be visible
    And "button.navbar-toggler" should have attribute "aria-expanded" with value "true"

  Scenario: A link of the open menu opens its page
    When I click on menu button
    And I click on the element "#block-natshah-main-menu a[href='/blog']"
    Then I should see the page title "Blog"
    And the path should be "/blog"
