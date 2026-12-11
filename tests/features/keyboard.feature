@a11y @wcag-aa
Feature: The site with a keyboard
  As a visitor who uses a keyboard and no mouse
  I want to reach every link and control with the Tab key and see where I am
  So that I can use the site without a pointer

  The steps that press Tab are the suite's own (tests/step-definitions):
  WCAG 2.4.7 Focus Visible and 2.4.11 Focus Not Obscured (Minimum).

  Scenario: The skip link is the first stop and moves the focus to the main content
    Given I am on "/faqs"
    When I press the key "Tab"
    Then the focused element should match "a.skip-link"
    And the focused element should show a focus indicator
    When I press the key "Enter"
    Then the focused element should match "#main-content"

  Scenario: The skip link reads in Arabic on the Arabic pages
    Given I am on "/ar"
    When I press the key "Tab"
    Then the focused element should match "a.skip-link"
    And the focused element should be labeled "تجاوز إلى المحتوى الرئيسي"

  @mobile
  Scenario: The Menu button opens the main menu from the keyboard
    Given I am on "/faqs"
    When I tab to "button.navbar-toggler"
    Then the focused element should show a focus indicator
    And "button.navbar-toggler" should have attribute "aria-expanded" with value "false"
    When I press the key "Enter"
    Then "button.navbar-toggler" should have attribute "aria-expanded" with value "true"
    And "#block-natshah-main-menu a[href='/blog']" should be visible
    When I tab to "#block-natshah-main-menu a[href='/blog']"
    Then the focused element should show a focus indicator

  Scenario: The badge of the daily run is reached with the keyboard and shows its focus
    Given I am on "/faqs"
    When I tab to "footer .ci-badge a" in 80 presses
    Then the focused element should show a focus indicator

  Scenario: A question of the FAQs says whether its answer is open (4.1.2)
    Given I am on "/faqs"
    Then ".faq-dt-hide-answer a >> nth=0" should have attribute "aria-expanded" with value "false"
    When I tab to ".faq-dt-hide-answer a"
    Then the focused element should show a focus indicator
    When I press the key "Enter"
    Then ".faq-dt-hide-answer a >> nth=0" should have attribute "aria-expanded" with value "true"
    And ".faq-dd-hide-answer >> nth=0" should be visible
    When I press the key "Enter"
    Then ".faq-dt-hide-answer a >> nth=0" should have attribute "aria-expanded" with value "false"

  Scenario Outline: Every stop of the Tab key on <page> shows the focus, <width>
    Given I am on "<path>"
    Then every element I reach with the Tab key should show a focus indicator

    Examples: On a laptop
      | page          | path                                                            | width  |
      | the home page | /                                                               | laptop |
      | a blog post   | /blog/add-uxui-designer-responsibilities-checkpoints-checklists | laptop |
      | the FAQs      | /faqs                                                           | laptop |
      | Contact       | /contact                                                        | laptop |
      | the Arabic home page | /ar                                                      | laptop |

    @mobile
    Examples: On a phone
      | page          | path                                                            | width  |
      | the home page | /                                                               | phone  |
      | the FAQs      | /faqs                                                           | phone  |
