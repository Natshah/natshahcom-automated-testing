Feature: robots.txt and sitemap.xml
  As the owner of the site
  I want robots.txt to slow down the AI crawlers and sitemap.xml to answer
  So that search engines find the pages and crawlers do not overload the host

  Background:
    Given the API base URL is "/"

  Scenario: robots.txt is plain text for every crawler
    When I send a GET request to "/robots.txt"
    Then the API response code should be 200
    And the response header "content-type" should contain "text/plain"
    And the API response should contain "User-agent: *"
    And the API response should contain "Disallow: /core/"

  Scenario: robots.txt slows down the AI crawlers
    The AI crawlers fetched every page in the 76 languages and overloaded
    the shared host in November 2026; robots.txt asks each of them to wait
    30 seconds between two requests.

    When I send a GET request to "/robots.txt"
    Then the API response code should be 200
    And the API response should contain "User-agent: GPTBot"
    And the API response should contain "User-agent: ClaudeBot"
    And the API response should contain "User-agent: PerplexityBot"
    And the API response should contain "Crawl-delay: 30"

  Scenario: sitemap.xml answers with XML
    The sitemap lists every page in the 76 languages: over 100 MB. It is
    asked with HEAD, so its headers come back without its body.

    When I send a HEAD request to "/sitemap.xml"
    Then the API response code should be 200
    And the response header "content-type" should contain "application/xml"
