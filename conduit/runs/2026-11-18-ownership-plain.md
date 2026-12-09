# Ownership, the plain story (sl-rwbb) — 2026-11-18

Correction, 2026-12-09 (sl-wa80x). "The two held are the known null-fields
blocks", and of their passing on Playwright, "Cause not established": the
cause was established later the same day. Those two scenarios had been held as
defects of the Conduit application, and they were not. Both were traced to
ShiftLefter: on the WebDriver backend `clears` fired no input event, so the
form saved the old value. The application was right
(`2026-11-18-null-fields.md`). The body below is as written.

The Alice-and-Bob feature of `2026-11-17-ownership-by-hand.md`, rewritten
the way the Chair expected it once the address-capture step existed
(sl-rl57, merged 2026-11-18): Alice publishes through the page and
captures the article's path from her browser, clicks Edit and captures the
editor's path, Bob opens each. `sl/features/ownership.feature`; the hook
`alices-article` (made the article through the API, handed both addresses
down under `:provides`) is gone, replaced by `restore-alices-articles`
(`sl/hooks.clj`), which hands the scenario nothing and only puts the feed
back. FRICTION.md F18 says which walls fell and which remain.

The pinned pair as in `2026-11-15-acceptance.md`; headless Chrome 157;
`../../shiftlefter-wt-otter/bin/sl`, the jar rebuilt at 12:29 from main
8159528e (sl-rl57 + sl-4hqr merged). The Angular dev server started by the
Chair; each run's setup reset and seeded the backend as always.

## What changed in the feature

- The object is ACTION, not fixture: `opens the browser to Editor`, the
  three fills, `clicks Editor.publish`, then at once
  `captures the page address path matching /(?<articleAddress>\/article\/.+)/`.
  The pattern matches only the destination (the editor's path has no
  `/article/`), so the capture waits for the single-page app to move the
  address rather than binding the page being left.
- The editor address is captured where Alice reaches it by affordance:
  `clicks Article.editLink`, then `/(?<editorAddress>\/editor\/.+)/`. It is
  never composed from a slug.
- Both depths, their labels and the depth-3 comment are the 11-17 text;
  the owner's twin at depth 2 (her title in the form, Publish shown) now
  sits where she captures the address, so it reads before Bob's depth 1.
- The hook knows no title, no address, no binding: its Before lists the
  slugs alice has (`GET /articles?author=alice`), its After lists them
  again and takes down, as alice, every one the Before did not see — pass
  or fail. The title is typed once and asserted in the same feature; no
  second file holds it.

## Dry run

`sl run --dry-run`, exit 0, 3 s: `37 scenario(s) bound successfully`; the
hooks preview names `restore-alices-articles` on the scenario; the two
`{name}` tokens the scenario consumes raised no plan issue with no
`:provides` anywhere — the producer is the capture step's named group. The
derived-denials plan is unchanged (6 allowed, 4 denials, 4 control checks;
`object level: NOT tested`).

## Live run — Etaoin (the config's backend)

`sl run`, exit 0, 78 s (Tower's GO 12:38; the port-3000 backend the Chair
had been looking at was stopped and replaced by the run's setup, as agreed):

```
37 scenario(s): 35 passed, 2 held (2 blocked)
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
failed: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · logins failed 0
```

`PASSED Alice owns the article she wrote; Bob is offered no way to edit it
through the page`. The two held are the known null-fields blocks. The
features after it (social, settings, pagination) index into the seeded
feed and passed, so the hook's After put the feed back. No ChromeDriver
before or after the run.

## Live run — Playwright (`:adapter :playwright`, an uncommitted one-liner)

The step's Playwright half is new (sl-rl57 fixed the adapter's stale
address on the way), so one pass on the other backend: `:adapter
:playwright` in `sl/shiftlefter.edn` and the four resolved Playwright jars
(playwright, driver, driver-bundle, gson 1.65.0/2.15.0) in `sl/lib/`, both
uncommitted and removed after. `sl run`, exit 1, 55 s:

```
37 scenario(s): 35 passed, 2 failed (2 XPASS)
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
failed: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · logins failed 0
```

`PASSED Alice owns the article she wrote; Bob is offered no way to edit it
through the page` — the captures, Bob's two navigations and both depths
read the same on both backends. The exit 1 is not this feature: the two
`@blocked=null-fields.spec.ts` scenarios ("Clearing the avatar URL restores
the default avatar", "Clearing the bio leaves nothing stale on the
profile") pass on Playwright, so the runner reports two blocked scenarios
that passed (XPASS); on Etaoin their block holds. Cause not established;
filed as sl-uxa7, not chased here. The matrix and every failed count are
unchanged. No ChromeDriver before or after.

## What the feature shows, and how deep

Unchanged from the 11-17 record: depth 1, the control on `{articleAddress}`
(Edit and Delete offered to the owner, neither to Bob — what the page
OFFERS); depth 2, `{editorAddress}` opened directly (her title in the form;
Bob sent Home, no Publish — the route admits any member, the component
sends a non-owner Home); depth 3 NOT written — Bob never reaches a form
holding her text, so no attempt was possible through the page. The
backend's own refusal (403 on PUT) is below the page and is not exercised
by this feature. That sentence is still the proxy point.
