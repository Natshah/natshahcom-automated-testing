@a11y @aaa
Feature: WCAG 2.2 AAA, a report that does not fail the run
  As the owner of the site
  I want to see how far each kind of page goes past AA, toward AAA
  So that the AAA work shows its progress without failing the daily run

  `npm test` leaves these scenarios out (`not @aaa`). `npm run test:aaa`
  runs them, and the daily workflow runs them in a job of their own that may
  fail without failing the run. The gate is WCAG 2.2 AA
  (accessibility-aa.feature and keyboard.feature).

  The AAA audit of webship-js uses the tags wcag2a, wcag2aa, wcag2aaa,
  wcag21a, wcag21aaa and wcag22aaa: enhanced contrast (7:1), for example.

  Scenario Outline: <page> toward WCAG 2.2 AAA, <language>
    Given I am on "<path>"
    Then the page should pass an accessibility audit at level "AAA"

    Examples:
      | page          | language | path                                                            |
      | The home page | English  | /                                                               |
      | The home page | Arabic   | /ar                                                             |
      | A blog post   | English  | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | An art post   | English  | /art/adapt-different-situations-waves-surfers                   |
      | The FAQs      | English  | /faqs                                                           |
      | The CV        | English  | /curriculum-vitae                                               |
      | Contact       | English  | /contact                                                        |

  Scenario Outline: Every target on <page> is 44 by 44 pixels (2.5.5, AAA)
    Given I am on "<path>"
    Then every interactive target should be at least 44 by 44 pixels

    Examples:
      | page          | path   |
      | The home page | /      |
      | The FAQs      | /faqs  |
