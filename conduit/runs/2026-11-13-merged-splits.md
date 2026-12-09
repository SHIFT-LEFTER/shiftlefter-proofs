# Run record — Conduit baseline with the Feed/ProfilePosts splits merged back, 2026-11-13 (sl-8c3l)

Correction, 2026-12-09 (sl-wa80x). This record calls the two held scenarios
"the app's null-fields defects". They were not defects of the Conduit
application. On 2026-11-18 both were traced to ShiftLefter: on the WebDriver
backend `clears` fired no input event, so the form saved the old value. The
application was right (`2026-11-18-null-fields.md`). The body below is as
written on 2026-11-13.

The acceptance run for sl-8c3l in the shiftlefter repo: an intent that owns a
collection may now bind its elements in any locator kind (the boundary is a
set of elements, not a CSS selector), so the two intents the baseline author
split off to route around the CSS-only rule (friction F11) are folded back
into the regions they belong to, and the count frames count what the address
matches (friction F13), so no `[*]` is needed on a count. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c`, Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`) |
| ShiftLefter | branch `task/8c3l-boundary-set` on main `680f9f64` (sl-k22l merged) + sl-8c3l, jar built 2026-11-13 13:45 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl` |
| Backend / browser | WebDriver backend (Etaoin), ChromeDriver 156, headless Chrome 156 |
| Project | this directory at the sl-8c3l commit: Home and Profile own `:previews`; `feed.edn` and `profile_posts.edn` deleted; five feature files edited |
| Skill | none |

## What changed in the project

| Change | Count | Note |
|---|---|---|
| `Feed.previews` → `Home.previews` | 43 references | Home keeps its text-anchored XPath tabs beside the CSS card collection |
| `ProfilePosts.previews` → `Profile.previews` | 2 references | Profile keeps its XPath follow / edit controls beside the collection |
| `should see N X[*] elements` → `should see N X elements` | 15 steps | the count frame counts what the address matches (F13) |
| `waits for N X[*]` → `waits for N X` | 3 steps | the await-count frame likewise |
| intent files deleted | 2 | `feed.edn`, `profile_posts.edn` |

No step was added or removed; the 40 `waits for` of the k22l run are the
same 40.

## Command and result

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run --dry-run
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run
```

| What | 2026-11-13 k22l run (split intents) | this run (merged) |
|---|---|---|
| dry run | 36 bound, exit 0 | 36 bound, exit 0; the derived-denials bounds no longer list Feed and ProfilePosts among "regions with no door" (now: Comments, Nav, Pages) |
| `sl run` | 36: 34 passed, 2 held (2 blocked), exit 0, 63 s | 36: 34 passed, 2 held (2 blocked), exit 0, 62 s |
| the two held | the app's null-fields defects | the same two, same observations |

Results directory: `sl/results/20261113T194646Z` (not committed).

What this run exercises that the previous one did not: every `Home.*` and
`Profile.*` element reference — including the XPath-bound tabs and buttons —
now resolves through the pruned query with a non-empty boundary set (the
intent owns a collection), on the WebDriver backend, inside the real app.
Before sl-8c3l every one of those references was a run-time
`:intent/element-binding-not-css`.
