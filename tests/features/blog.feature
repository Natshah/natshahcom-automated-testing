Feature: Blog
  As a reader
  I want the blog to list the posts, newest first, twenty to a page
  So that I can read the latest and go back to older ones

  Scenario: The blog lists twenty posts to a page with a pager
    Given I am on "/blog"
    Then "title" should have text "Blog | Natshah"
    And I should see the page title "Blog"
    And ".view-varbase-blog .card" should have a count of 20
    And "ul.pagination a[rel='next'][href='?page=1']" should be visible

  Scenario: The second page of the blog lists older posts
    Given I am on "/blog?page=1"
    Then I should see the page title "Blog"
    And ".view-varbase-blog .card" should have a count of 20

  Scenario: A blog post shows its title, its text and its picture
    Given I am on "/blog/add-uxui-designer-responsibilities-checkpoints-checklists"
    Then "title" should have text "Add UX/UI designer responsibilities to Checkpoints in Checklists | Natshah"
    And I should see the page title "Add UX/UI designer responsibilities to Checkpoints in Checklists"
    And I should be on a "varbase_blog" page
    And "#content" should contain text "When an issue or a task needs any kind of help with UI/UX"
    And "#content" should contain text "UX/UI designer responsibilities"
