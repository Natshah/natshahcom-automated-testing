Feature: Curriculum Vitae
  As a visitor who wants to know the author
  I want his CV on one page with its sections
  So that I read his work, qualifications and skills

  Scenario: The CV has its sections
    Given I am on "/curriculum-vitae"
    Then "title" should have text "Curriculum Vitae | Natshah"
    And I should see the page title "Curriculum Vitae"
    And "#content h2 >> text='Rajab Natshah'" should be visible
    And "text=Technical Product Lead" should be visible
    And "text='Qualifications'" should be visible
    And "text='Research Papers'" should be visible
    And "text='Skills'" should be visible
    And "text='Courses'" should be visible

  Scenario: The research paper of the CV is a PDF on the site
    Given I am on "/curriculum-vitae"
    Then "#content a[href$='.pdf']" should have a count of 1
