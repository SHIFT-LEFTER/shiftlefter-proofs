# Ownership by hand on Conduit (sl-nmmz) — 2026-11-17

Correction, 2026-12-09 (sl-wa80x). "The two held are the known null-fields
blocks": on this date those two scenarios were held as defects of the Conduit
application. They were not. On 2026-11-18 both were traced to ShiftLefter: on
the WebDriver backend `clears` fired no input event, so the form saved the old
value. The application was right (`2026-11-18-null-fields.md`). The body below
is as written on 2026-11-17.

One hand-written Alice-and-Bob feature over one object,
`sl/features/ownership.feature`, with the object made by the
`alices-article` hook (`sl/hooks.clj`). Ruling U1 on sl-uu0z, part 2: what
a contract would generate, written by hand so the strain shows. The strain
log is on the bead; FRICTION.md F18 has the one wall that mattered.

The pinned pair as in `2026-11-15-acceptance.md`; headless Chrome 157, the
Etaoin backend; `../../shiftlefter-wt-otter/bin/sl` (0.5.7 jar of 11-16 —
this bead changes no framework code). The Angular dev server started by
the Chair; the run's setup reset and seeded the backend as always.

## What Conduit does, read before the run

- `/editor/:slug` is guarded only by `requireAuth` (app.routes.ts:43–56):
  being logged in is enough to enter the route.
- The editor component paints the blank form, fetches the article and the
  current user, and when the usernames differ navigates to `/`
  (editor.component.ts:48–56). A non-owner never sees the owner's text.
- The Edit/Delete controls are shown on `canModify` = current user is the
  author (article.component.ts:82).
- Slugs are `slugify(title)` plus eight random hex characters
  (articles/index.post.ts:13): the address cannot be typed into a feature.
- Below the page, PUT and DELETE on another member's article answer 403
  (`[slug]/index.put.ts:31`, `index.delete.ts:26`). NOT exercised here.

## Dry run

`sl run --dry-run`, exit 0, 2 s: `37 scenario(s) bound successfully` (36 +
this one); the hooks preview names the hook on the scenario —

```
hooks:
  Alice owns the article she wrote; Bob is offered no way to edit it through the page: alices-article
```

— and the two `{name}` tokens the scenario consumes raised no plan issue,
because the hook declares them under `:provides`. The derived-denials plan
is unchanged (6 allowed, 4 denials, 4 control checks).

## Live run

`sl run`, exit 0, 78 s:

```
37 scenario(s): 35 passed, 2 held (2 blocked)
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
failed: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · logins failed 0
```

`PASSED Alice owns the article she wrote; Bob is offered no way to edit it
through the page`. The two held are the known null-fields blocks. The
features that run after this one (social, settings, pagination) index into
the seeded feed and passed, so the hook's After put the feed back as
designed. No ChromeDriver outlived the run.

## What the feature shows, and how deep

| depth | Alice | Bob | proxy for |
| --- | --- | --- | --- |
| 1 — the control on `{articleAddress}` | Edit Article and Delete Article shown | neither shown | what the page OFFERS each member |
| 2 — `{editorAddress}` opened directly | the form holds her title | sent to Home; no Publish button | the route admits any member; the component sends a non-owner Home |
| 3 — "her text is unchanged" | — | — | NOT written: Bob never reaches a form holding her text, so no attempt was possible through the page |

The backend's own refusal (403 on PUT) is below the page and is not
exercised by this feature. That sentence is the proxy point.
