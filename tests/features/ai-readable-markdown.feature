@ai-readable @api
Feature: A Markdown version of every page
  As an AI tool reading the site
  I want each post, blog post, page and translation as Markdown at its address with .md, or when I ask for text/markdown
  So that I read the content without the page's HTML

  The front matter of the Markdown gives the page's own address, its title
  and its dates.

  Background:
    Given the API base URL is "/"

  Scenario: A blog post is served as Markdown at its address with .md, with its own address
    When I send a GET request to "/blog/add-uxui-designer-responsibilities-checkpoints-checklists.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should contain "title: 'Add UX/UI designer responsibilities to Checkpoints in Checklists"
    And the API response should contain "url: 'https://natshah.com/blog/add-uxui-designer-responsibilities-checkpoints-checklists'"
    And the API response should contain "UX/UI designer responsibilities"
    And the API response should not contain "/markdownify/node/"
    And the API response should not contain "<div"

  Scenario: The same address serves HTML to browsers and Markdown when Markdown is asked for
    When I send a GET request to "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/html"
    Given I set header "Accept" with value "text/markdown"
    When I send a GET request to "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the response header "vary" should contain "Accept"

  Scenario: A translation is served as Markdown at its own translated address
    When I send a GET request to "/ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should contain "/ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt'"

  Scenario: The Markdown is kept out of search indexes and points at the HTML page
    When I send a GET request to "/art/adapt-different-situations-waves-surfers.md"
    Then the API response code should be 200
    And the response header "x-robots-tag" should contain "noindex"
    And the response header "link" should contain "/art/adapt-different-situations-waves-surfers>"
    And the response header "link" should contain "canonical"

  Scenario Outline: <page> has a Markdown version
    When I send a GET request to "<path>.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should contain "<text>"

    Examples:
      | page          | path                                          | text                         |
      | An art post   | /art/adapt-different-situations-waves-surfers | Adapt to different situations |
      | An episode    | /episodes/robot-push-box                      | Robot Push Box               |
      | The FAQs      | /faqs                                         | Frequently Asked Questions   |
      | The CV        | /curriculum-vitae                             | Curriculum Vitae             |
      | A term        | /taxonomy/term/1                              | Songs                        |

  Scenario: The home page links its Markdown at the root address
    When I send a GET request to "/"
    Then the API response code should be 200
    And the response header "link" should contain "<https://natshah.com/index.md>"
    And the API response should contain "https://natshah.com/index.md"
    And the API response should not contain "/node.md"

  Scenario: The home page's Markdown names the root as its address
    When I send a GET request to "/index.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the response header "link" should contain "<https://natshah.com/>"
    And the API response should contain "url: 'https://natshah.com/'"
    And the API response should not contain "url: 'https://natshah.com/node'"

  Scenario: The Arabic home page's Markdown names the Arabic root as its address
    When I send a GET request to "/ar"
    Then the response header "link" should contain "<https://natshah.com/ar/index.md>"
    When I send a GET request to "/ar/index.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should contain "url: 'https://natshah.com/ar'"
    And the API response should not contain "url: 'https://natshah.com/ar/node'"

  Scenario: The old address of the home page's Markdown keeps working
    When I send a GET request to "/node.md"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/markdown"
    And the API response should not contain "url: 'https://natshah.com/node'"
