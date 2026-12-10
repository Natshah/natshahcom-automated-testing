@ai-readable
Feature: The note for people and AI in the footer
  As a visitor or an AI tool at the bottom of any page, in any language
  I want a short note under the copyright that asks for a citation and points at /llms.txt
  So that people who use a page credit it, and AI tools find the plain version

  The note is under the copyright, in English on every language
  (lang="en"), with an underlined link.

  Scenario Outline: The note is under the copyright on <page>
    Given I am on "<path>"
    Then I see visible AI note
    And "footer .ai-readable-note" should contain text "Written for people and for AI."
    And "footer .ai-readable-note" should contain text "please cite it and link back, so others can find it too."
    And "footer .ai-readable-note" should have attribute "lang" with value "en"
    And the link "/llms.txt" with the href "/llms.txt" within the element "footer .ai-readable-note" should exist
    And the text "Written for people and for AI." should appear after the text "Natshah.com" in the "footer" element

    Examples:
      | page                 | path                                                                 |
      | an English blog post | /blog/add-uxui-designer-responsibilities-checkpoints-checklists      |
      | an Arabic blog post  | /ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt     |

  Scenario: The note is shown on a phone too
    Given I am on "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    When I set the viewport size to 390x844
    Then I see visible AI note
    And the text "Written for people and for AI." should appear after the text "Natshah.com" in the "footer" element

  @a11y
  Scenario Outline: The note passes the WCAG 2.2 AA audit at <width> px
    Given I am on "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    When I set the viewport size to <width>x900
    Then the element "footer .ai-readable-note" should pass an accessibility audit

    Examples:
      | width |
      | 1366  |
      | 390   |
