@desktop
Feature: Main menu on a desktop
  As a visitor on a desktop
  I want the main menu in the header of every page
  So that every section of the site is one click away

  Background:
    Given I am on "/faqs"

  Scenario: The main menu lists the sections of the site, each at its own address
    Then I see visible main menu
    And I don't see menu button
    And the link "Blog" with the href "/blog" within the element "#block-natshah-main-menu" should exist
    And the link "Art" with the href "/art" within the element "#block-natshah-main-menu" should exist
    And the link "Episodes" with the href "/episodes" within the element "#block-natshah-main-menu" should exist
    And the link "FAQs" with the href "/faqs" within the element "#block-natshah-main-menu" should exist
    And the link "CV" with the href "/curriculum-vitae" within the element "#block-natshah-main-menu" should exist
    And the link "Contact" with the href "/contact" within the element "#block-natshah-main-menu" should exist

  Scenario Outline: The "<link>" link of the main menu opens its page
    When I click on the element "#block-natshah-main-menu a[href='<path>']"
    Then I should see the page title "<heading>"
    And the path should be "<path>"

    Examples:
      | link     | heading                    | path              |
      | Blog     | Blog                       | /blog             |
      | Art      | Art                        | /art              |
      | Episodes | Episodes                   | /episodes         |
      | CV       | Curriculum Vitae           | /curriculum-vitae |
      | Contact  | Contact Me                 | /contact          |
