Feature: What a visitor can reach
  The unauthenticated session: the global feed and the two auth doors are
  open; the member regions redirect to Login. These are the baseline cells
  the denials layer (sl-49oy) will later derive — here they are plain
  behaviour, observed.

  Scenario: The global feed shows the seeded articles and tags
    When :visitor opens the browser to Home
    Then :visitor should see Home.banner
    And :visitor should see 10 Home.previews elements
    # 10, not 3: the page is full once the pagination corpus is seeded (pagination.feature); the seeded three are [1..3]
    And :visitor should see Home.previews[1].title with text 'Bob''s first post'
    And :visitor should see Home.previews[3].title with text 'How to train your dragon'
    And :visitor should see Home.previews[3].author with text 'alice'
    And :visitor should see Home.popularTags
    And :visitor should see 4 Home.tagPills elements
    # dragons, training, intro, and the corpus tag pagination

  Scenario: A visitor's nav offers Sign in and Sign up, not the member doors
    When :visitor opens the browser to Home
    Then :visitor should see Nav.signIn
    And :visitor should see Nav.signUp
    And :visitor should not see Nav.newArticle
    And :visitor should not see Nav.settings
    And :visitor should not see Home.yourFeedTab

  Scenario: The nav affordances lead to Login and Register
    When :visitor opens the browser to Home
    And :visitor waits for Nav.signIn
    And :visitor clicks Nav.signIn
    Then :visitor should be on Login
    And :visitor should see Login.heading
    When :visitor clicks Nav.signUp
    Then :visitor should be on Register
    And :visitor should see Register.heading

  Scenario: The direct route to the editor redirects a visitor to Login
    # why: the direct route to the editor for :visitor — the requireAuth guard, app.routes.ts
    When :visitor opens the browser to Editor
    Then :visitor should be on Login

  Scenario: The direct route to settings redirects a visitor to Login
    When :visitor opens the browser to Settings
    Then :visitor should be on Login

  Scenario: The tag filter narrows the feed
    When :visitor opens the browser to Home
    And :visitor waits for Home.dragonsTag
    And :visitor clicks Home.dragonsTag
    Then :visitor should be on '/tag/dragons'
    Then :visitor should see 2 Home.previews elements

  Scenario: An unknown tag shows the empty-feed message
    When :visitor opens the browser to '/tag/nosuchtag'
    Then :visitor should see Home.emptyFeedMessage with text 'No articles are here... yet.'

  @because=comments.spec.ts:should-require-login-to-post-comment
  Scenario: A visitor reading an article is asked to sign in instead of seeing the comment form
    # why: the hub's spec fails on this app in STRICT MODE, in every mode of the suite — `a[href="/login"]` resolves
    # to two "Sign in" links, the nav's and the article page's (fullstack run 2026-11-18); the behaviour itself
    # holds — this is the formulation without the strictness. The one @because left in this project.
    When :visitor opens the browser to Home
    And :visitor waits for Home.previews[3].title
    And :visitor clicks Home.previews[3].readMore
    Then :visitor should see Article.title with text 'How to train your dragon'
    And :visitor should see 2 Comments.posted elements
    And :visitor should see Article.signInPrompt
    And :visitor should not see Article.commentBody
