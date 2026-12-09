Feature: Settings and what the profile shows afterwards
  A member changes her avatar and her bio and the profile shows the result,
  including when she empties a field: the default avatar comes back and no
  old bio is left. mallory is the subject because the seed gives her no
  image and no bio. These fields persist across scenarios (F14), so every
  scenario sets what it needs first. `fills` replaces what a field holds
  (the old note here that it appends was true before ShiftLefter 0.5.8,
  friction F15); the `clears` before each `fills` is kept, harmlessly.

  The two "Clearing …" scenarios were held as defects of this app
  (`@blocked=null-fields.spec.ts`, "REPRODUCED") from 2026-10-22 to
  2026-11-18. They were not: ShiftLefter's `clears` on the WebDriver
  backend emptied the field without the `input` event the Angular form
  listens for, so the form saved the old value (friction F19;
  runs/2026-11-18-null-fields.md). With that fixed they pass on both
  backends, and the hub's own null-fields specs pass against this pair.

  Background:
    Given :member/mallory logs in +

  Scenario: The nav affordance and the direct route both open Settings
    When :member/mallory clicks Nav.settings
    Then :member/mallory should be on Settings
    And :member/mallory should see Settings.heading
    When :member/mallory opens the browser to Settings
    Then :member/mallory should see Settings.update

  Scenario: A new bio shows on the profile
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.bio
    And :member/mallory clears Settings.bio
    And :member/mallory fills Settings.bio with 'Professional contrarian'
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to '/profile/mallory'
    Then :member/mallory should see Profile.bio with text 'Professional contrarian'

  # hub: null-fields.spec.ts:setting-image-should-display-custom-avatar-on-profile-page (passes against the local pair in the hub's fullstack mode (2026-11-18))
  Scenario: A custom avatar URL shows on the profile
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.image
    And :member/mallory clears Settings.image
    And :member/mallory fills Settings.image with 'http://localhost:4200/assets/conduit-logo.svg'
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to '/profile/mallory'
    Then :member/mallory should see Profile.avatar with attribute 'src' equal to 'http://localhost:4200/assets/conduit-logo.svg'

  Scenario: Clearing the avatar URL restores the default avatar
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.image
    And :member/mallory clears Settings.image
    And :member/mallory fills Settings.image with 'http://localhost:4200/assets/conduit-logo.svg'
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.image
    And :member/mallory clears Settings.image
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to '/profile/mallory'
    Then :member/mallory should see Profile.avatar with attribute 'src' equal to '/assets/default-avatar.svg'

  Scenario: Clearing the bio leaves nothing stale on the profile
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.bio
    And :member/mallory clears Settings.bio
    And :member/mallory fills Settings.bio with 'Temporary bio'
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to Settings
    And :member/mallory waits for Settings.bio
    And :member/mallory clears Settings.bio
    And :member/mallory clicks Settings.update
    And :member/mallory waits for Profile.username
    When :member/mallory opens the browser to '/profile/mallory'
    Then :member/mallory should see Profile.bio matching /^\s*$/
