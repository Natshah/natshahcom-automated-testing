Feature: Page titles and metatags
  As a visitor who shares a link, and as a search engine
  I want each page to carry its own title, address and Open Graph tags
  So that a search result and a shared link say what the page is and where it is

  Scenario Outline: <page> gives its own address as og:url and as the canonical URL
    Given I am on "<path>"
    Then the "og:url" meta tag should be "https://natshah.com<path>"
    And the page should have the canonical URL "<path>"
    And the "og:title" meta tag should not be ""
    And the "og:site_name" meta tag should be "Natshah"

    Examples:
      | page            | path                                                                 |
      | A blog post     | /blog/add-uxui-designer-responsibilities-checkpoints-checklists      |
      | An Arabic post  | /ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt     |
      | An art post     | /art/adapt-different-situations-waves-surfers                        |
      | The FAQs        | /faqs                                                                |
      | The CV          | /curriculum-vitae                                                    |

  Scenario: The home page gives the site's address as og:url
    Given I am on the homepage
    Then the "og:url" meta tag should be "https://natshah.com/"
    And the "og:type" meta tag should be "website"
    And the "og:image" meta tag should contain "https://natshah.com/"

  Scenario: A blog post is an article with a description
    Given I am on "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    Then the "og:type" meta tag should be "article"
    And the "description" meta tag should contain "When an issue or a task needs any kind of help with UI/UX"
    And the "og:description" meta tag should contain "When an issue or a task needs any kind of help with UI/UX"
    And the "twitter:card" meta tag should be "summary_large_image"
