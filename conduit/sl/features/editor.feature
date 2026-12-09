Feature: Writing, editing and deleting an article
  The Editor region through both of its doors, then the owner's full
  lifecycle over one article. Every scenario that publishes also deletes
  what it published, so the seeded corpus (and the feed indices every other
  feature relies on) survives the run.

  Background:
    Given :member/alice logs in +

  Scenario: The nav affordance opens the editor
    When :member/alice clicks Nav.newArticle
    Then :member/alice should be on Editor
    And :member/alice should see Editor.title
    And :member/alice should see Editor.publish

  Scenario: The direct route opens the editor for a member
    When :member/alice opens the browser to Editor
    Then :member/alice should be on Editor
    And :member/alice should see Editor.body

  Scenario: Publishing an article lands on its page, and the owner can delete it again
    When :member/alice opens the browser to Editor
    And :member/alice waits for Editor.title
    And :member/alice fills Editor.title with 'Feeding schedules'
    And :member/alice fills Editor.description with 'Three meals, no snacks'
    And :member/alice fills Editor.body with 'Dragons eat at dawn, noon and dusk.'
    And :member/alice clicks Editor.publish
    Then :member/alice should see Article.title with text 'Feeding schedules'
    And :member/alice should see Article.body with text 'Dragons eat at dawn, noon and dusk.'
    And :member/alice should see Article.author with text 'alice'
    And :member/alice should see Article.editLink
    And :member/alice should see Article.deleteButton
    When :member/alice opens the browser to Home
    Then :member/alice should see 10 Home.previews elements
    # the page is full either way (pagination.feature); the proof of the publish is the title at [1]
    And :member/alice should see Home.previews[1].title with text 'Feeding schedules'
    When :member/alice clicks Home.previews[1].readMore
    And :member/alice waits for Article.deleteButton
    And :member/alice clicks Article.deleteButton
    Then :member/alice should be on Home
    Then :member/alice should see 10 Home.previews elements
    And :member/alice should see Home.previews[1].title with text 'Bob''s first post'

  # hub: error-handling.spec.ts:should-handle-400-on-article-creation — skipped by the suite's own design
  # in fullstack mode ("SPA-only: all tests use page.route() API mocking", 2026-11-18); in spa mode against
  # our pair it fails only because its mocks are pinned to the public API's address.
  Scenario: Publishing without a title is refused with a visible error
    # why: the REAL validation answer from the pinned backend, stated as itself — the hub never provokes a real 400
    When :member/alice opens the browser to Editor
    And :member/alice waits for Editor.title
    And :member/alice fills Editor.description with 'No title here'
    And :member/alice fills Editor.body with 'Body without a title.'
    And :member/alice clicks Editor.publish
    Then :member/alice should be on Editor
    And :member/alice waits for Editor.errorMessages to show 'title'

  Scenario: The owner edits an article through the Edit Article affordance
    When :member/alice opens the browser to Home
    Then :member/alice should see Home.previews[2].title with text 'Dragons on a budget'
    When :member/alice clicks Home.previews[2].readMore
    And :member/alice waits for Article.editLink
    And :member/alice clicks Article.editLink
    Then :member/alice should see Editor.title with value 'Dragons on a budget'
    When :member/alice clears Editor.description
    And :member/alice fills Editor.description with 'Second-hand scales, first-hand joy'
    And :member/alice clicks Editor.publish
    Then :member/alice should see Article.title with text 'Dragons on a budget'
    When :member/alice opens the browser to Home
    Then :member/alice should see Home.previews[2].description with text 'Second-hand scales, first-hand joy'
