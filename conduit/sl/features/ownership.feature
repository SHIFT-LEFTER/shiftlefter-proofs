Feature: Ownership: Alice's article, and what the page offers Bob
  Two members of the same type in one scenario, one object between them.
  Alice publishes the article THROUGH THE PAGE, as editor.feature does, and
  its addresses are captured from her browser and handed to Bob as
  {articleAddress} and {editorAddress} (captures the page address path,
  sl-rl57). A hook (sl/hooks.clj) removes whatever Alice published once
  the scenario ends, pass or fail, and hands the scenario nothing. Every
  check here is a PROXY for ownership — what the page offers each member,
  probed as deep as the page lets us — and each is labelled with how deep
  it goes. The backend's own refusal of a non-owner's edit (a 403 on PUT
  /articles/:slug) sits below the page and is NOT exercised by this
  feature. Written by hand today; the shape a contract would generate
  (sl-nmmz, ruling U1 on sl-uu0z; the plain story, sl-rwbb).

  @hook=restore-alices-articles
  Scenario: Alice owns the article she wrote; Bob is offered no way to edit it through the page
    Given :member/alice logs in +
    And :member/bob logs in +
    # Alice publishes through the page; the address is born in her browser
    # and captured from it — nothing is made for her below the page.
    When :member/alice opens the browser to Editor
    And :member/alice waits for Editor.title
    And :member/alice fills Editor.title with 'Alice owns this'
    And :member/alice fills Editor.description with 'Only its author may edit this article'
    And :member/alice fills Editor.body with 'Alice wrote this through the page.'
    And :member/alice clicks Editor.publish
    And :member/alice captures the page address path matching /(?<articleAddress>\/article\/.+)/
    # Depth 1 — the control. A proxy: the page OFFERS the owner an Edit
    # Article link and offers Bob none (canModify: current user is the
    # author). It says nothing about what the server would do if asked.
    Then :member/alice should see Article.title with text 'Alice owns this'
    And :member/alice should see Article.author with text 'alice'
    And :member/alice should see Article.editLink
    And :member/alice should see Article.deleteButton
    When :member/alice clicks Article.editLink
    And :member/alice captures the page address path matching /(?<editorAddress>\/editor\/.+)/
    Then :member/alice should see Editor.title with value 'Alice owns this'
    And :member/alice should see Editor.publish
    When :member/bob opens the browser to {articleAddress}
    Then :member/bob should see Article.title with text 'Alice owns this'
    And :member/bob should not see Article.editLink
    And :member/bob should not see Article.deleteButton
    # Depth 2 — the editor address. A proxy one level deeper: the route
    # admits any member (requireAuth), then the editor component, once it
    # knows whose article it is, lets the owner in (her title in the form,
    # above) and sends anyone else Home (editor.component.ts: non-author →
    # navigate to '/').
    When :member/bob opens the browser to {editorAddress}
    Then :member/bob should be on Home
    And :member/bob should not see Editor.publish
    # Depth 3 — "Alice's text is unchanged" — NOT written. Bob never reaches
    # a form holding Alice's text: the page sends him Home before he can
    # type, so no attempt was possible through the page and there is
    # nothing to check unchanged. Whether the server would refuse an edit
    # he never got to make is not this feature's question.
