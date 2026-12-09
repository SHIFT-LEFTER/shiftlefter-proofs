Feature: Follow, profiles, and the personal feed
  The hub's three social specs (social.spec.ts: follow/unfollow, view other
  user profile, followed users' articles in feed) PASS against the local
  pair in the suite's fullstack mode (2026-11-18), where cross-user tests
  create their own users; they fail only in spa mode, which expects
  `johndoe`, a user of the demo service. These scenarios state the same
  behaviour in SL's terms on our own seed and record what the pinned pair
  does.

  # hub: social.spec.ts:should-follow-and-unfollow-a-user (passes, fullstack mode, 2026-11-18)
  Scenario: Following toggles the profile's button text
    # why: seed — bob already follows alice, so the button starts as Unfollow
    Given :member/bob logs in +
    When :member/bob opens the browser to '/profile/alice'
    Then :member/bob should see Profile.username with text 'alice'
    And :member/bob should see Profile.followButton matching /Unfollow alice/
    When :member/bob clicks Profile.followButton
    Then :member/bob waits for Profile.followButton to show 'Follow alice'
    When :member/bob clicks Profile.followButton
    Then :member/bob waits for Profile.followButton to show 'Unfollow alice'

  # hub: social.spec.ts:should-view-other-user-profile (passes, fullstack mode, 2026-11-18)
  Scenario: Another member's profile shows their articles, not the owner controls
    Given :member/mallory logs in +
    When :member/mallory opens the browser to Home
    And :member/mallory waits for Home.previews[3].title
    And :member/mallory clicks Home.previews[3].author
    Then :member/mallory should be on Profile
    And :member/mallory should be on '/profile/alice'
    And :member/mallory should see Profile.username with text 'alice'
    Then :member/mallory should see 2 Profile.previews elements
    And :member/mallory should see Profile.followButton
    And :member/mallory should not see Profile.editProfileSettings

  Scenario: The own profile is reached from the nav and offers settings
    Given :member/alice logs in +
    When :member/alice clicks Nav.profile
    Then :member/alice should be on Profile
    And :member/alice should be on '/profile/alice'
    And :member/alice should see Profile.editProfileSettings
    And :member/alice should not see Profile.followButton
    Then :member/alice should see 2 Profile.previews elements
    When :member/alice clicks Profile.favoritedTab
    Then :member/alice should be on Profile
    And :member/alice should be on '/profile/alice/favorites'
    And :member/alice should see Home.emptyFeedMessage

  # hub: social.spec.ts:should-display-followed-users-articles-in-feed (passes, fullstack mode, 2026-11-18)
  Scenario: Your Feed shows the articles of followed members only
    # why: seed — bob follows alice (2 articles) and nobody else; his own article must not appear
    Given :member/bob logs in +
    When :member/bob opens the browser to Home
    And :member/bob waits for Home.yourFeedTab
    And :member/bob clicks Home.yourFeedTab
    Then :member/bob should be on Home
    Then :member/bob should see 2 Home.previews elements
    And :member/bob should see Home.previews[1].author with text 'alice'
    And :member/bob should see Home.previews[2].author with text 'alice'
