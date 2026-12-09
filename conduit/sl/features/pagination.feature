Feature: Pagination
  The page size is ten (home.component.html, [limit]="10"). The ruled seed
  has three articles, so setup.clj seeds a pagination corpus BEFORE it
  (Chair ruling 2026-10-22; README § Seed size): twelve articles tagged
  `pagination` by a fourth account, `paginator`, who is not a subject.
  Older than the baseline, they sort AFTER it — the global feed is 15
  articles (page 1 = the three seeded + Pagination article 12..06, page 2
  = 05..01) and the tag view is 12 (page 1 = 12..03, page 2 = 02, 01).
  Nothing here logs in: the feed is public. The hub's six pagination specs
  (navigation.spec.ts ×1, url-navigation.spec.ts ×5) PASS against the local
  pair in the suite's fullstack mode (2026-11-18, README § What the hub's
  suite fails here); they were read as gaps until then only because the hub
  had been run in spa mode, pointed at the public demo API. These scenarios state the same pagination in SL's terms
  on our own seed; the comments name the hub spec each corresponds to.

  # hub: navigation.spec.ts:should-paginate-articles (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: A tag view with twelve articles shows ten on its first page
    When :visitor opens the browser to '/tag/pagination'
    Then :visitor should see 2 Pages.items elements
    And :visitor should see Home.activePage with text '1'
    And :visitor should see Home.previews[1].title with text 'Pagination article 12'
    And :visitor should see Home.previews[10].title with text 'Pagination article 03'

  # hub: url-navigation.spec.ts:pagination-should-update-URL-with-page-N (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: Clicking page 2 of a tag view puts ?page=2 in the URL and marks page 2 active
    # hub also: url-navigation.spec.ts › pagination should work with /tag/:tag (the same click, the same URL)
    When :visitor opens the browser to '/tag/pagination'
    And :visitor waits for 10 Home.previews
    And :visitor clicks Home.page2
    Then :visitor should be on exactly '/tag/pagination?page=2'
    And :visitor waits for Home.activePage to show '2'

  # hub: url-navigation.spec.ts:tag-pagination-shows-correct-articles-per-page (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: The tag view's second page holds the remainder
    When :visitor opens the browser to '/tag/pagination'
    And :visitor waits for 10 Home.previews
    And :visitor clicks Home.page2
    Then :visitor should see Home.previews[1].title with text 'Pagination article 02'
    And :visitor should see Home.previews[2].title with text 'Pagination article 01'
    And :visitor should be on exactly '/tag/pagination?page=2'

  # hub: url-navigation.spec.ts:should-load-correct-page-when-navigating-directly-to-page-N (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: Arriving directly at ?page=2 lands on page 2
    When :visitor opens the browser to '/tag/pagination?page=2'
    Then :visitor should see Home.activePage with text '2'
    And :visitor should see Home.previews[1].title with text 'Pagination article 02'
    And :visitor should be on exactly '/tag/pagination?page=2'

  # hub: url-navigation.spec.ts:page-should-reset-when-switching-feeds (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: Switching to the global feed from page 2 of a tag resets to page 1
    When :visitor opens the browser to '/tag/pagination?page=2'
    And :visitor waits for 2 Home.previews
    And :visitor clicks Home.globalFeedTab
    Then :visitor should be on exactly '/'
    And :visitor should see Home.activePage with text '1'
    And :visitor should see Home.previews[1].title with text 'Bob''s first post'

  Scenario: The global feed paginates at ten and keeps the seeded articles on page 1
    # why: not a hub gap — the seed-size declaration (README § Seed size), measured
    When :visitor opens the browser to Home
    Then :visitor should see 2 Pages.items elements
    And :visitor should see Home.previews[3].title with text 'How to train your dragon'
    And :visitor should see Home.previews[4].title with text 'Pagination article 12'
    When :visitor clicks Home.page2
    Then :visitor should be on exactly '/?page=2'
    And :visitor should see Home.activePage with text '2'
    And :visitor should see Home.previews[1].title with text 'Pagination article 05'
    And :visitor should see Home.previews[5].title with text 'Pagination article 01'
