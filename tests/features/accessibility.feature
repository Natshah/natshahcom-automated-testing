@a11y
Feature: Accessibility of the main pages
  As a visitor who uses a keyboard, a screen reader or a zoomed screen
  I want the main pages to follow WCAG 2.2 AA
  So that I can use the site like anyone else

  Scenario Outline: <page> has a language, landmarks, a skip link and named controls
    Given I am on "<path>"
    Then the page should declare a language
    And the page should have a main landmark
    And the page should have a navigation landmark
    And the page should have a skip link
    And every button should have an accessible name
    And every form field should have an accessible label
    And user zoom should be allowed
    And the page should pass the accessibility rules "button-name, label, html-has-lang, document-title, bypass, aria-valid-attr, aria-allowed-attr, duplicate-id-aria, list, listitem, meta-viewport"

    Examples:
      | page                  | path                                                            |
      | Home                  | /                                                               |
      | Blog                  | /blog                                                           |
      | A blog post           | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | FAQs                  | /faqs                                                           |
      | Contact               | /contact                                                        |

  Scenario: The Arabic home page has a language, landmarks and named controls, right to left
    The skip link reads in Arabic here. The skip-link step of webship-js
    knows the English words only ("skip", "main content"), so this page
    relies on the axe bypass rule, which reads any language.

    Given I am on "/ar"
    Then the page language should be "ar"
    And "html" should have attribute "dir" with value "rtl"
    And the page should have a main landmark
    And the page should have a navigation landmark
    And every button should have an accessible name
    And every form field should have an accessible label
    And user zoom should be allowed
    And the page should pass the accessibility rules "button-name, label, html-has-lang, document-title, bypass, aria-valid-attr, aria-allowed-attr, duplicate-id-aria, list, listitem, meta-viewport"

  Scenario Outline: Every link of <page> has an accessible name
    The skip link points at the main region, an element with
    id="main-content" and tabindex="-1", not at an empty link that a screen
    reader reads as a link with no name (NATSHAH-7).

    Given I am on "<path>"
    Then every link should have an accessible name
    And the page should pass the accessibility rules "link-name"

    Examples:
      | page | path  |
      | Home | /     |
      | FAQs | /faqs |

  Scenario Outline: <page> passes the WCAG 2.2 AA audit of axe
    The menu links are dark enough on white for WCAG AA (NATSHAH-8), and the
    target of the skip link is the main region (NATSHAH-7).

    Given I am on "<path>"
    Then the page should pass an accessibility audit at level "AA"

    Examples:
      | page                  | path                                                            |
      | Home                  | /                                                               |
      | A blog post           | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | FAQs                  | /faqs                                                           |
      | Contact               | /contact                                                        |
