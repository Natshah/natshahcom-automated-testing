Feature: Contact
  As a visitor who wants to write to the author
  I want to read his email address
  So that I can write from my own mail app

  The contact page and its form were removed on 2026-12-11 (a form page is
  never cached, so it always reached the host). The end of the content of
  the CV and FAQs pages, in every language, shows only the address, as text:
  no label, no heading, no link; not the footer, and no other page.
  /contact sends the visitor to the home page.

  Scenario Outline: The end of <page> shows only the address, as text
    Given I am on "<path>"
    Then "#block-natshah-contact-email .contact-email" should contain text "rajab@natshah.com"
    And "#block-natshah-contact-email a, #block-natshah-contact-email h2" should have a count of 0
    And "footer .contact-email" should have a count of 0
    And "#block-natshah-contact-email a[href^='mailto:'], footer a[href^='mailto:']" should have a count of 0

    Examples:
      | page               | path                 |
      | the CV             | /curriculum-vitae    |
      | the CV in Arabic   | /ar/curriculum-vitae |
      | the FAQs           | /faqs                |
      | the FAQs in Arabic | /ar/faqs             |

  Scenario: Other pages do not show the address
    Given I am on "/blog"
    Then ".contact-email" should have a count of 0

  Scenario: /contact sends the visitor to the home page
    Given I am on "/contact"
    Then the url should match "^https?://[^/]+/$"
