Feature: Register, sign in, sign out
  The two auth doors and the way out. The database is reset and seeded by
  setup.clj before every run, so a fresh registration never collides.

  Scenario: A new visitor registers and becomes a member
    When :visitor opens the browser to Register
    And :visitor waits for Register.username
    And :visitor fills Register.username with 'carol'
    And :visitor fills Register.email with 'carol@example.com'
    And :visitor fills Register.password with 'conduit-pass1'
    And :visitor should see Register.submit enabled
    And :visitor clicks Register.submit
    Then :visitor should be on Home
    And :visitor should see Nav.newArticle
    And :visitor should see Nav.profile with text 'carol'

  Scenario: A seeded member signs in and sees the member nav
    When :member/alice opens the browser to Login
    And :member/alice waits for Login.email
    And :member/alice fills Login.email with 'alice@example.com'
    And :member/alice fills Login.password with 'conduit-pass1'
    And :member/alice should see Login.submit enabled
    And :member/alice clicks Login.submit
    Then :member/alice should be on Home
    And :member/alice should see Nav.newArticle
    And :member/alice should see Nav.settings
    And :member/alice should see Nav.profile with text 'alice'
    And :member/alice should see Home.yourFeedTab

  # hub: error-handling.spec.ts:should-handle-400-on-login-with-validation-errors — skipped by the suite's own
  # design in fullstack mode ("SPA-only", 2026-11-18); in spa mode against our pair it "passes" only because
  # its mock is pinned to the public API's address and the local backend's REAL 401 satisfies its assertions.
  Scenario: A wrong password is refused with a visible error
    # why: the REAL rejection from the pinned backend, stated as itself
    When :member/alice opens the browser to Login
    And :member/alice waits for Login.email
    And :member/alice fills Login.email with 'alice@example.com'
    And :member/alice fills Login.password with 'not-the-password'
    And :member/alice should see Login.submit enabled
    And :member/alice clicks Login.submit
    Then :member/alice should be on Login
    And :member/alice waits for Login.errorMessages to show 'credentials invalid'

  Scenario: Signing out from Settings returns the session to visitor
    When :member/alice logs in +
    And :member/alice clicks Nav.settings
    Then :member/alice should be on Settings
    When :member/alice waits for Settings.logout
    And :member/alice clicks Settings.logout
    Then :member/alice should be on Home
    And :member/alice should see Nav.signIn
    And :member/alice should not see Nav.settings
