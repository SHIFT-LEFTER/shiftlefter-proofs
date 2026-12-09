Feature: Reading an article: owner, other member, comments, favorites
  The article-owner relation, exercised by contrast in one scenario with two
  sessions, then the comment and favorite flows from the non-owner's seat.
  Feed index 3 is alice's "How to train your dragon" (newest first).

  Scenario: The owner sees the edit and delete controls; another member does not
    # why: the article-owner relation (subjects.edn) — alice owns "How to train your dragon", bob does not
    Given :member/alice logs in +
    And :member/bob logs in +
    When :member/alice opens the browser to Home
    And :member/alice waits for Home.previews[3].title
    And :member/alice clicks Home.previews[3].readMore
    Then :member/alice should be on Article
    And :member/alice should see Article.title with text 'How to train your dragon'
    And :member/alice should see Article.editLink
    And :member/alice should see Article.deleteButton
    And :member/alice should not see Article.followButton
    When :member/bob opens the browser to Home
    And :member/bob waits for Home.previews[3].title
    And :member/bob clicks Home.previews[3].readMore
    Then :member/bob should be on Article
    And :member/bob should see Article.title with text 'How to train your dragon'
    And :member/bob should not see Article.editLink
    And :member/bob should not see Article.deleteButton
    And :member/bob should see Article.followButton
    And :member/bob should see Article.favoriteButton

  Scenario: The seeded comments show with their authors
    Given :member/bob logs in +
    When :member/bob opens the browser to Home
    And :member/bob waits for Home.previews[3].title
    And :member/bob clicks Home.previews[3].readMore
    Then :member/bob should see 2 Comments.posted elements
    And :member/bob should see Comments.posted[1].author with text 'bob'
    And :member/bob should see Comments.posted[1].body with text 'Great advice, thanks!'
    And :member/bob should see Comments.posted[2].author with text 'mallory'

  Scenario: A member posts a comment and can delete only their own
    # why: the delete control (.mod-options) appears on the commenter's own cards only
    Given :member/bob logs in +
    When :member/bob opens the browser to Home
    And :member/bob waits for Home.previews[3].title
    And :member/bob clicks Home.previews[3].readMore
    Then :member/bob should see 1 Comments.deletable elements
    When :member/bob fills Article.commentBody with 'Second thoughts: still great.'
    And :member/bob clicks Article.postComment
    Then :member/bob should see 3 Comments.posted elements
    And :member/bob should see 2 Comments.deletable elements
    When :member/bob clicks Comments.deletable[2].delete
    Then :member/bob should see 2 Comments.posted elements
    And :member/bob should see 1 Comments.deletable elements

  Scenario: Favoriting toggles the button and its count
    # why: seed — bob already favorited the dragon article, so it starts as Unfavorite (1)
    Given :member/bob logs in +
    When :member/bob opens the browser to Home
    And :member/bob waits for Home.previews[3].title
    And :member/bob clicks Home.previews[3].readMore
    Then :member/bob should see Article.favoriteButton matching /Unfavorite Article \(1\)/
    When :member/bob clicks Article.favoriteButton
    Then :member/bob waits for Article.favoriteButton to show 'Favorite Article (0)'
    When :member/bob clicks Article.favoriteButton
    Then :member/bob waits for Article.favoriteButton to show 'Unfavorite Article (1)'
