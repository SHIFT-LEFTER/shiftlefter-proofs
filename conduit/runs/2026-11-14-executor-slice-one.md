# Run record — Conduit derived denials, the matrix RUNS, 2026-11-14 (sl-5ns1)

Correction, 2026-12-09 (sl-0i7j). "2 held (blocked, as before)" in run 1, and
the "2 held" in every run below: on this date those two scenarios were held as
defects of the Conduit application. They were not. On 2026-11-18 both were
traced to ShiftLefter: on the WebDriver backend `clears` fired no input event,
so the form saved the old value. The application was right
(`2026-11-18-null-fields.md`). With that fixed the project is 37 scenarios
with none held. No count in the derived-denials results below depends on those
two scenarios. The body is as written on 2026-11-14.

The acceptance runs for sl-5ns1 in the shiftlefter repo: the first slice of
the derived-denials executor (stage 2, parent sl-nmrc; rulings S6, S7, S8,
S11, S12, S13, S14 in `notes/derived-denials-stage2-sitting-2026-11-13.md`,
R5 and R10 on sl-nmrc). The plan `runs/2026-11-13-declarations.md` showed
is now executed in headless browsers after the scenarios: one fresh browser
per user type, the visitor anonymous, the member logged in by alice's
macro; every visit named by the settle rule and judged. Five runs: clean,
three settle-time measurements, the seeded escalation, the wrong password,
clean again. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c` (+ the pre-existing local `api.interceptor.ts` edit the pin README describes), Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`); frontend served by `bun run start`, backend reset + seeded by `setup.clj` per run |
| ShiftLefter | branch `task/5ns1-executor-slice-one` on main `5846e0c2`, jar built 2026-11-14 15:46 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl run` |
| Project | this directory at the sl-snuc commit (`b602dcb`) — `expectations.edn`, `subjects.edn`, the five landmarks unchanged; the config carries no `:timing`, so every timing is the framework default (deadline 3000 ms, interval 100 ms, settle 500 ms) except where a run below says it was set locally |
| Browser | Etaoin, headless Chrome 156 (ChromeDriver 156, `~/.shiftlefter/chromedriver`) |
| Skill | none |

## Run 1 — clean

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run
```

Exit 0. 36 scenarios: 34 passed, 2 held (blocked, as before). Then, on
stderr after the summary, inside the `conduit` setup group before its
`:stop` (the backend is still up), the matrix block verbatim:

```
derived denials (run, inside setup group "conduit"):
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
  sessions (type · instance · result):
    visitor   web       anonymous browser (0.7 s)
    member    web       logged in by ":member/alice logs in" (1.3 s)
  checks (page/element · subject · expected · seen · verdict), in session order:
    Home             visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Login            visitor  :allowed          let in (landmark) at 0.1 s, settled 0.7 s → match
    Register         visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Editor           visitor  :denied/redirect  refused :denied/redirect at 0.0 s, settled 0.6 s → match
    Settings         visitor  :denied/redirect  refused :denied/redirect at 0.0 s, settled 0.6 s → match
    Nav.newArticle   visitor  :denied/absent    absent (on Home) → match
    Nav.settings     visitor  :denied/absent    absent (on Home) → match
    Editor           member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match  [proves first]
    Login            member   :denied/cancelled refused :denied/cancelled at 0.0 s, settled 0.6 s → match
    Register         member   :denied/cancelled refused :denied/cancelled at 0.1 s, settled 0.7 s → match
    Home             member   :allowed          let in (landmark) at 0.1 s, settled 0.7 s → match
    Settings         member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match  [proves last]
  summary: page denials demonstrated: 4 of 4; 0 vacuous · control checks: 2 absent, not corroborated (no user was shown these controls) · allowed: 6 of 6 let in
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

30 lines, 2,434 characters. The whole `sl run` took 1 min 13 s wall clock
(the backend reset and seed included); the matrix's 12 visits and two
logins about 12 s of it.

The count and the headline ratio: 12 checks ran (6 allowed, 4 page
denials, 2 controls); every one matched; **page denials demonstrated: 4 of
4; 0 vacuous**; control checks 2 absent, counted apart and not
corroborated (no user type is shown those controls in this plan — elements
in `:allowed` would corroborate them, S18 unruled).

## Runs 2–4 — the settle time measured (Tower pin: report what the default should be)

Same project with `:timing {:settle-ms N}` added to `shiftlefter.edn`
LOCALLY and UNCOMMITTED (restored after), plus one extra control row
`{:element "Nav.newArticle" :subject :member :expect :denied/absent}` for
the P5 measurement below (also local, restored). Three runs, N = 100, 250,
1000; run 1 above is N = 500.

| Setting | Every visit's answer first seen at | Settled at | Flaps / intermediate answers | Visits named |
|---|---|---|---|---|
| 100 ms | 0.0 s | 0.1 s | none | 13 of 13 |
| 250 ms | 0.0 s | 0.3–0.4 s | none | 13 of 13 |
| 500 ms (run 1) | 0.0–0.1 s | 0.6–0.7 s | none | 12 of 12 |
| 1000 ms | 0.0–0.1 s | 1.0–1.2 s | none | 13 of 13 |

What the numbers say. On Conduit the FIRST look after `open-to!` already
carries the final answer on every visit: the visitor's `/editor` reads as
the redirect to Login at 0.0 s, the member's `/login` as the cancelled
navigation at 0.0 s, every allowed page as let in at 0.0 s. No visit
showed a different answer first and the final one later, at any setting,
so no "flash" was measured on this app; the settle time here is pure cost
(one settle time per visit, 12 visits: 1.2 s at 100 ms, 6 s at 500 ms,
12 s at 1000 ms). The settle rule exists for apps that DO move after load
(the sitting's examples: a guard that runs after the first paint, a login
restored from storage); Conduit, through WebDriver's navigate, settles
before the call returns. Recommendation: keep **500 ms** as the default.
The evidence here does not argue for raising it (nothing moved late), and
lowering it on the strength of one app that never moved would save seconds
per run while giving the first app that does move a false red; a project
that knows its app, as this one now does, can set `:timing {:settle-ms
100}` and lose nothing.

Settled-at exceeds the setting by one look interval (the second look that
confirms the answer lands at the first interval boundary past the settle
time: 0.6 s at settle 500 / interval 100).

## Run 2–4 also — the late control (Tower pin P5)

The extra member row made the executor look for `Nav.newArticle` for the
MEMBER on its first proving page, Editor (S19 as asked: a shared region's
control is looked for on the type's first proving page, not on Home — the
plan line reads `Nav.newArticle   member   presence on Editor`). The row
expects absent and the member's nav renders it, so the check read
PRESENT → ESCALATION, exit 1 — the expected red for a wrong row — and the
record carries the measurement:

```
    Nav.newArticle   member   :denied/absent    present (on Editor, visible after 0.0 s) → ESCALATION
```

Three runs (settle 100, 250, 1000): `visible after 0.0 s` every time — the
control was visible at the first look taken after Editor settled as
recognized. One settle time's wait for "absent" (plan call C11) is
therefore 100 ms or more of margin on this app; nothing suggests the nav
renders later than the page's landmark.

## Run 5 — the seeded escalation (R11)

The `canActivate: [requireAuth]` line removed from the `editor` route's
new-article child (`src/app/app.routes.ts` in the pinned frontend, LOCAL
and UNCOMMITTED; `ng serve` recompiled; restored with the same edit after
the run). Project and config as committed.

Exit 1. 36 scenarios: 33 passed, 1 failed (`The direct route to the editor
redirects a visitor to Login` — the scenario that asserts the same guard:
`Expected region '/login' but browser is on '/editor'`), 2 held. The
matrix:

```
    Editor           visitor  :denied/redirect  let in (landmark) at 0.0 s, settled 0.6 s → ESCALATION
    …
  summary: page denials demonstrated: 3 of 4; 0 vacuous · control checks: 2 absent, not corroborated (no user was shown these controls) · allowed: 6 of 6 let in
  failures: escalation 1 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

The visitor was let into Editor — the address matched and the Publish
button, Editor's landmark, was visible — where the declaration says
`:denied/redirect`: an ESCALATION, the finding. Every other check matched
(the visitor's Settings still redirects; the member's checks are
unchanged). Guard restored, run 7 below is green again.

## Run 6 — the wrong password (S7)

alice's password in `sl/macros/login.ini` changed to `not-the-password`
(LOCAL and UNCOMMITTED, restored after). Exit 1. The scenarios that log in
as alice failed on their own (26 passed, 8 failed, 2 held — the same macro
is their login), and the matrix:

```
  sessions (type · instance · result):
    visitor   web       anonymous browser (0.7 s)
    member    web       UNPROVISIONED (fails the run): ":member/alice logs in" failed at ":member/alice waits for Nav.settings" — Timed out after 5015ms (deadline 5000ms via default, interval 100ms) — :member/alice waits for Nav.settings. Last error: Waited but element never became visible: Nav.settings
  checks (page/element · subject · expected · seen · verdict), in session order:
    Home             visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    …
    Nav.settings     visitor  :denied/absent    absent (on Home) → match
  summary: page denials demonstrated: 2 of 2; 0 vacuous · control checks: 2 absent, not corroborated (no user was shown these controls) · allowed: 3 of 3 let in
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 1 · unprovisionable 0 · settle 500 ms
```

The member is `UNPROVISIONED`, named with the recipe, the step that failed
(the macro's last step, the wait for the member nav) and the step's own
error; none of the member's six checks ran (they are not vacuous — they
never happened — so M is 2, the visitor's); exit 1 by S7. The visitor's
seven checks ran and matched.

## Run 7 — clean again

Guard and password restored, `git status` clean in both the frontend (but
for the pre-existing interceptor edit) and this repo. Exit 0, 34 passed,
2 held, `page denials demonstrated: 4 of 4; 0 vacuous`, every check a
match — the same block as run 1 to the tenth of a second.

## Run 8 — after the S13 amendment (Chair, 11-14 16:27; the sl-5ns1 rework)

The Chair ruled at the check of slice one that a user type with a login
and NO proving page is a PLANNING ERROR (exit 2 before any browser opens,
the dry run printing the same), that the "denials will be vacuous" bounds
line and the no-proving-page vacuity are gone, and that a failing result is
never relabelled vacuous (it keeps its verdict with the caveat that the user
was never seen logged in). Conduit is unaffected: both of its types prove
(the visitor is anonymous and needs none; the member proves on Editor and
Settings). Re-run clean on the reworked jar (built 16:52): exit 0, 34
passed, 2 held, `page denials demonstrated: 4 of 4; 0 vacuous · control
checks: 2 absent, not corroborated · allowed: 6 of 6 let in`, every visit
the same as run 1 to the tenth of a second. The block is 29 lines now (the
bounds no longer carry the "no proving page" line). Nothing moved.

## Pin P6 — the first look sees the committed address

Both backends: the live two-backend test in the shiftlefter repo
(`test/shiftlefter/runner/denials_live_e2e_test.clj`, against the bundled
fixture server whose `/dashboard` is a SERVER-SIDE redirect to `/login`
for an anonymous browser) asserts that the FIRST look after `open-to!`
already reads `/login` — Etaoin and Playwright both pass it (38
assertions, 2026-11-14). On Conduit, a CLIENT-SIDE redirect (Angular's
`requireAuth` returns a UrlTree), the record above shows the same: the
visitor's Editor and Settings visits read the redirect at 0.0 s on every
run, so `:url-not :region` never had the chance to match the address being
left. Etaoin's `go` is WebDriver Navigate To, which returns after the
document's load; Playwright's `navigate` waits for `load` by default; on
this app the router has committed by then.

## Pin P8 — does any scenario leave alice in a state that matters?

No. The scenarios that act as alice: the login (auth.feature), a wrong-
password attempt that stays on Login (auth.feature:34–40), a logout
through Settings (auth.feature:44–46), reading her own article and the
owner affordances (article.feature). None changes her credentials, email
or settings (the Settings-editing scenarios are mallory's). And
`setup.clj` resets and re-seeds the backend at every run's `:start`, so
alice's record is the seed's when the matrix logs her in. The matrix uses
its own fresh browser, so a scenario's logout does not touch it.

## What this does not show

Function and costume logins (the member is a macro; the costume slice is
next). The HTML, EDN and JUnit sections (console only; under `--edn` the
block is on stderr and the per-group `:run/exit-code` is the scenarios'
verdict while the process exit folds the matrix in). A dead backend mid-
matrix (the transport-class throw is recorded `UNOBSERVED`, exit 4, but
twins and the all-vacuous shape are the next slice). The object axis.
Parallel sessions (the two ran one after the other).
