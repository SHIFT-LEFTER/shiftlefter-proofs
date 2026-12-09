# Run record — Conduit baseline with 34 fewer `waits for`, 2026-11-13 (sl-k22l)

Correction, 2026-12-09 (sl-wa80x). This record calls the two held scenarios
"the app's null-fields defects, reproduced" and says they are expected to
fail. They were not defects of the Conduit application. On 2026-11-18 both
were traced to ShiftLefter: on the WebDriver backend `clears` fired no input
event, so the form saved the old value. The application was right
(`2026-11-18-null-fields.md`). The body below is as written on 2026-11-13.

The acceptance run for sl-k22l in the shiftlefter repo: scoped lookups
(an element inside a collection instance, under an intent root, or on an
intent that owns a collection) now poll inside every verify and await frame
the way a plain element always did, so the `waits for` steps the baseline
author wrote to route around the fast-fail (FRICTION F12) can go wherever
they only guarded a verify. This record shows which went, which stayed and
why, and that the baseline still passes. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c`, Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`) |
| ShiftLefter | branch `task/k22l-scoped-lookups-retry` at `df0cdabc` (main `d7ee0ba4` + sl-k22l), jar built 2026-11-13 12:54 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl` |
| Backend / browser | WebDriver backend (Etaoin), ChromeDriver 156, headless Chrome 156 |
| Project | this directory at the sl-k22l commit: six feature files edited, nothing else |
| Skill | none |

## What changed in the features

Every `waits for` step was sorted by the step that FOLLOWS it. The rule:
a wait whose only job was to make the next VERIFY frame find its element
is redundant now (the verify polls on absence of any kind, scoped or
plain); a wait before an ACTION stays (actions never retry, so the wait is
the settled marker before the click); a wait before a NAVIGATION stays
(the settle-before-navigate marker); a `waits for … to show` that is the
scenario's own assertion stays.

| Category | Before | After | Note |
|---|---|---|---|
| removed — guarded a verify on a SCOPED ref | 19 | 0 | `Feed.previews[*]` / `[n]`, `Comments.posted[n]`, `ProfilePosts.previews[1]` — the sl-k22l case |
| removed — guarded a verify on a PLAIN ref | 15 | 0 | `Article.title`, `Profile.username`, `Profile.avatar`, `Editor.publish`, … — already polled before sl-k22l; belt-and-braces from the first authoring |
| kept — before an action on the same or a nearby ref | 27 | 27 | `waits for Feed.previews[3].title` → `clicks Feed.previews[3].readMore`; the login macro's `waits for Login.email` → `fills …` |
| kept — settle marker before a navigation | 6 | 6 | `waits for Profile.username` → `opens the browser to …` (settings.feature) |
| kept — `waits for … to show` as the assertion itself | 7 | 7 | `waits for Profile.followButton to show 'Unfollow alice'` and the like |
| **total `waits for`** | **74** | **40** | 34 removed, 46 % |

Per file, removed: article 7 · editor 7 · pagination 6 · social 6 ·
settings 4 · visitor 4. No other line changed.

## Command and result

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run
```

| What | 2026-10-22 baseline (74 waits) | this run (40 waits) |
|---|---|---|
| scenarios | 36: 34 passed, 2 held (2 blocked), exit 0 | 36: 34 passed, 2 held (2 blocked), exit 0 |
| wall time (setup reset + seed + 36 scenarios) | not recorded | 63 s |
| the two held | the app's null-fields defects, reproduced | the same two, failing at the same steps (avatar `src` keeps the logo; the bio keeps its text) |

Results directory: `sl/results/20261113T185450Z` (not committed; the
`.gitignore` there excludes results).

The two held scenarios are `@blocked=null-fields.spec.ts` and are expected
to fail; they still fail on the same observation, now after a 3 s poll on a
typed frame (`should see Profile.avatar with attribute …`, `should see
Profile.bio matching …`) whose `waits for Profile.avatar` /
`waits for Profile.username` guard was among the removed.
