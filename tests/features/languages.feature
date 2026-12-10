Feature: Languages
  As a visitor who reads another language
  I want every page in my language, right to left where my language is
  So that I read the site as easily as an English reader

  The site speaks 76 languages. The language switcher at the top of each
  page opens the same page in the chosen language.

  Scenario: The language switcher lists the 76 languages of the site
    Given I am on "/faqs"
    Then I see visible language switcher
    And "#block-languagedropdownswitcher option" should have a count of 76
    And the option "العربية" should exist within the select element "#block-languagedropdownswitcher select"
    And the option "Deutsch" should exist within the select element "#block-languagedropdownswitcher select"

  Scenario: Choosing a language opens the same post in that language
    Given I am on "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    When I select "de" from "edit-lang-dropdown-select"
    Then the url should match "/de/blog/uxui-designer-verantwortlichkeiten-zu-den-checkpoints-checklisten-hinzufuegen$"
    And the page language should be "de"
    And I should see the page title "UX/UI-Designer-Verantwortlichkeiten zu den Checkpoints in Checklisten hinzufügen"

  Scenario: The Arabic site reads right to left, with the menu in Arabic
    Given I am on "/ar"
    Then the page language should be "ar"
    And "html" should have attribute "dir" with value "rtl"
    And the link "المدونة" with the href "/ar/blog" within the element "#block-natshah-main-menu" should exist
    And the link "اتصل بنا" with the href "/ar/contact" within the element "#block-natshah-main-menu" should exist

  Scenario: An Arabic post reads right to left, in Arabic
    Given I am on "/ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt"
    Then the page language should be "ar"
    And "html" should have attribute "dir" with value "rtl"
    And the url should match "/ar/blog/adf-mswwlyat-msmm-uxui-aly-nqat-althqq-fy-qwaym-almrajt$"

  Scenario Outline: The <language> site is in <language>, <direction>
    Given I am on "/<code>"
    Then the page language should be "<code>"
    And "html" should have attribute "dir" with value "<dir>"
    And "#block-languagedropdownswitcher select" should have value "<code>"

    Examples:
      | language           | code    | dir | direction     |
      | Spanish            | es      | ltr | left to right |
      | French             | fr      | ltr | left to right |
      | Simplified Chinese | zh-hans | ltr | left to right |
      | Japanese           | ja      | ltr | left to right |
      | Hebrew             | he      | rtl | right to left |
      | Persian            | fa      | rtl | right to left |
