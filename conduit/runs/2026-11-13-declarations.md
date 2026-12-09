# Run record — Conduit derived-denials PLAN with the declaration changes, 2026-11-13 (sl-snuc)

The acceptance dry run for sl-snuc in the shiftlefter repo: the declaration
changes from the stage 2 sitting's chunk 2 (rulings S6, S9, S10, S11 in
`notes/derived-denials-stage2-sitting-2026-11-13.md`) — the subject session
keyed by interface, the costume as a layer, a `:landmark` on each page, the
proving pages and the check order. Nothing executed a check; this record
shows what the plan view prints on a real project after the change, against
the sl-xl0c record of the same project (`2026-11-13-declared-allowed.md`).
Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c`, Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`) — not running; a dry run reads nothing from it |
| ShiftLefter | branch `task/snuc-declarations` on main `822244aa` (sl-xl0c merged) + sl-snuc, jar built 2026-11-13 23:08 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl` |
| Project | this directory at the sl-snuc commit: `subjects.edn` sessions keyed `:web`; a `:landmark` on the five matrix intents; `expectations.edn` unchanged since sl-xl0c |
| Skill | none |

## The declarations

Sessions, keyed by the one interface instance the config declares (`:web`):

```clojure
:visitor {:session {:web {:auth :none}}}
:member  {:session {:web {:auth {:macro ":member/alice logs in"}}}}
```

Landmarks, one line per matrix page, each with the binding it names
(every binding is a SELECTORS.md selector; the three headings and the
button are text-anchored XPath because WebDriver CSS has no `:has-text()`):

| Page | `:landmark` | Binding (`:web`) | Why this element |
|---|---|---|---|
| Home | `:feedToggle` | `.feed-toggle` (css) | rendered in both nav states; the banner is visitor-only, so it could not say "really on Home" for a member |
| Login | `:heading` | `//h1[normalize-space(.)='Sign in']` (xpath) | the form page's title |
| Register | `:heading` | `//h1[normalize-space(.)='Sign up']` (xpath) | the form page's title |
| Editor | `:publish` | `//button[normalize-space(.)='Publish Article']` (xpath) | a visitor never sees it (requireAuth sends a visitor to Login), so Editor PROVES a member |
| Settings | `:heading` | `//h1[normalize-space(.)='Your Settings']` (xpath) | same guard, same proof |

`expectations.edn` did not change: who is allowed where was already
declared (sl-xl0c).

## Command and result

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run --dry-run
```

Exit 0; 36 scenarios bound. The derived-denials block, verbatim:

```
derived denials (plan — nothing runs):
  bounds:
    regions with no door: Comments, Nav, Pages
    components (no door by design): Comment, Page, Preview
    pages with a door that :allowed never mentions (UNMEASURED): none
    pages recognized by address only (cannot prove; add :landmark to the intent): none
    regions whose only door is parametric (no instance, no checks): Article, Profile
    subjects unprovisionable: none
    user types with a login but no proving page (denials will be vacuous): none
    web UI route guards and element presence probed; the API is not
    object level: NOT tested
    circumstance: none declared
  sessions (type · instance · login):
    visitor   web       anonymous
    member    web       macro
  matrix (page · recognition · allowed · denied):
    Home         landmark      allowed any (visitor, member)
    Login        landmark      allowed visitor                    denied member :denied/cancelled
    Register     landmark      allowed visitor                    denied member :denied/cancelled
    Editor       landmark      allowed member                     denied visitor :denied/redirect
    Settings     landmark      allowed member                     denied visitor :denied/redirect
  checks (page/element · subject · door · expected), in session order:
    Home             visitor  direct /             :allowed
    Login            visitor  direct /login        :allowed
    Register         visitor  direct /register     :allowed
    Editor           visitor  direct /editor       :denied/redirect
    Settings         visitor  direct /settings     :denied/redirect
    Nav.newArticle   visitor  presence             :denied/absent
    Nav.settings     visitor  presence             :denied/absent
    Editor           member   direct /editor       :allowed  [proves first]
    Login            member   direct /login        :denied/cancelled
    Register         member   direct /register     :denied/cancelled
    Home             member   direct /             :allowed
    Settings         member   direct /settings     :allowed  [proves last]
  summary: allowed checks 6 · denial checks 4 · element checks 2 · exception rows 4 · unmeasured 0 · no-instance 2 · unprovisionable 0 · address-only pages 0 · types without proof 0
```

No warning. 35 lines, 2,314 characters (sl-xl0c: 30 lines, 1,949).

## What changed against the sl-xl0c record

| | sl-xl0c (2026-11-13 15:54) | sl-snuc (2026-11-13 23:08) |
|---|---|---|
| Session declaration | `:session {:auth …}` (flat) | `:session {:web {:auth …}}` (keyed by instance) |
| Sessions in the view | not shown | a table, always printed: visitor web anonymous · member web macro |
| Recognition | address only, unnamed | every matrix page `landmark`; address-only pages 0 |
| Member's proving pages | — | Editor and Settings (visitor denied there, landmark grade) |
| Check order | page-major, file order | session-major; the member's bracket Editor [proves first] → Login, Register denials → Home → Settings [proves last] |
| Types without proof | — | 0 |
| Counts | 6 · 4 · 2 · exception rows 4 | unchanged |
| Warnings | 0 | 0 |

The visitor's checks are in file order (an anonymous type needs no proof).
The member has two proving pages, so the bracket closes on Settings and no
page is revisited.

## What this does not show

Nothing ran. Whether `.feed-toggle` is visible on a cold `/` load before
the feed request returns, whether the h1 renders before the form, and
whether the Publish button is in the DOM while Angular disables it (the
macro's `should see Login.submit enabled` wait says the button exists
disabled first) are the executor's questions (sl-nmrc). The landmark
test in stage 2 is visibility, not enabledness.
