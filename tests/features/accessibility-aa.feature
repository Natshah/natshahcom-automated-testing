@a11y @wcag-aa
Feature: WCAG 2.2 AA on one page of each kind
  As a visitor who uses a keyboard, a screen reader, a zoomed screen or a phone
  I want every kind of page to pass WCAG 2.2 AA, in English and in Arabic
  So that I can use the whole site like anyone else

  The axe audit runs with the WCAG 2.2 AA tags: wcag2a, wcag2aa, wcag21a,
  wcag21aa and wcag22aa (target size 24 by 24 px among them). One page of
  each kind is checked here every day; the "Accessibility sweep" workflow
  checks every page of the sitemap, by hand.

  Scenario Outline: <page> passes WCAG 2.2 AA on a laptop
    Given I am on "<path>"
    Then the page should pass an accessibility audit at level "AA"

    Examples: English
      | page              | path                                                            |
      | The home page     | /                                                               |
      | The blog          | /blog                                                           |
      | A blog post       | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | The art           | /art                                                            |
      | An art post       | /art/adapt-different-situations-waves-surfers                   |
      | The episodes      | /episodes                                                       |
      | The FAQs          | /faqs                                                           |
      | The CV            | /curriculum-vitae                                               |
      | Contact           | /contact                                                        |
      | Privacy policy    | /privacy-policy                                                 |
      | A term            | /taxonomy/term/1                                                |

    Examples: Arabic, right to left
      | page              | path                                                            |
      | The home page     | /ar                                                             |
      | The blog          | /ar/blog                                                        |
      | A blog post       | /ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt |
      | The art           | /ar/art                                                         |
      | An art post       | /ar/art/altkyf-m-almwaqf-almkhtlft-mthl-mtsfhy-alamwaj          |
      | The episodes      | /ar/episodes                                                    |
      | The FAQs          | /ar/faqs                                                        |
      | The CV            | /ar/curriculum-vitae                                            |
      | Contact           | /ar/contact                                                     |

  @mobile
  Scenario Outline: <page> passes WCAG 2.2 AA on a phone
    Given I am on "<path>"
    Then the page should pass an accessibility audit at level "AA"

    Examples: English
      | page              | path                                                            |
      | The home page     | /                                                               |
      | The blog          | /blog                                                           |
      | A blog post       | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | An art post       | /art/adapt-different-situations-waves-surfers                   |
      | The FAQs          | /faqs                                                           |
      | The CV            | /curriculum-vitae                                               |
      | Contact           | /contact                                                        |

    Examples: Arabic, right to left
      | page              | path                                                            |
      | The home page     | /ar                                                             |
      | A blog post       | /ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt |
      | The CV            | /ar/curriculum-vitae                                            |

  Scenario Outline: An episode passes WCAG 2.2 AA around its video, <language>
    The video plays in the YouTube player, YouTube's own page inside the
    oEmbed frame of the site. The site cannot change that page, so the audit
    leaves the frame out, and checks on its own that the frame has a title.

    Given I am on "<path>"
    Then the page should pass an accessibility audit excluding "iframe.media-oembed-content"
    And the page should not violate the accessibility rule "frame-title"
    And "iframe.media-oembed-content" should have attribute "title" with value "<title>"

    Examples:
      | language | path                              | title          |
      | English  | /episodes/robot-push-box          | Robot Push Box |
      | Arabic   | /ar/episodes/sndwq-df-alrwbwt     | Robot Push Box |

  Scenario: The page that is not found passes WCAG 2.2 AA
    Given I am on "/this-page-does-not-exist"
    Then the page should pass an accessibility audit at level "AA"

  Scenario Outline: The contact form names the purpose of the visitor's own fields, <language> (1.3.5)
    Given I am on "<path>"
    Then "#edit-name" should have attribute "autocomplete" with value "name"
    And "#edit-email" should have attribute "autocomplete" with value "email"

    Examples:
      | language | path        |
      | English  | /contact    |
      | Arabic   | /ar/contact |

  Scenario Outline: A post's content passes WCAG 2.2 AA with its embedded frames named, <language>
    Given I am on "<path>"
    Then the page should pass an accessibility audit excluding "iframe[src*='slideshare.net']"
    And the page should not violate the accessibility rule "frame-title"
    And the page should not violate the accessibility rule "frame-focusable-content"

    Examples:
      | language   | path                                                         |
      | English    | /blog/how-use-neuroscience-work-part-2                       |
      | Indonesian | /id/blog/cara-menggunakan-ilmu-saraf-untuk-pekerjaan-bagian-2 |

  Scenario Outline: The video behind the title of the episodes is still within five seconds, <language> (2.2.2)
    Given I am on "<path>"
    Then ".vmh-background video" should have attribute "aria-hidden" with value "true"
    And the video ".vmh-background video" should be still within 6 seconds

    Examples:
      | language | path         |
      | English  | /episodes    |
      | Arabic   | /ar/episodes |

  Scenario Outline: <page> reflows at 320 px, 400 % zoom (1.4.10)
    Given I am on "<path>"
    Then the page should reflow at 320 pixels wide

    Examples:
      | page                   | path                                                           |
      | The home page          | /                                                              |
      | The blog               | /blog                                                          |
      | A blog post            | /blog/add-uxui-designer-responsibilities-checkpoints-checklists |
      | The episodes           | /episodes                                                      |
      | The CV                 | /curriculum-vitae                                              |
      | The Arabic episodes    | /ar/episodes                                                   |

  Scenario: An animated picture in a post stops within five seconds and plays again on request (1.1.1, 2.2.2)
    Given I am on "/blog/the-design-is-the-code"
    Then the page should pass an accessibility audit excluding "iframe.media-oembed-content"
    And the page should not violate the accessibility rule "frame-title"
    When I tab to ".natshah-gif-toggle" in 80 presses
    Then ".natshah-gif-toggle" should have text "Play the animation"
    When I press the key "Enter"
    Then ".natshah-gif-toggle" should have text "Pause the animation"
