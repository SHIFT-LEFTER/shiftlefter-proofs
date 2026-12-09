# Run record — Conduit derived denials, controls as keys in `:allowed`, 2026-11-14 (sl-ilq3)

Correction, 2026-12-09 (sl-0i7j). "2 held (blocked, as before)" in run 1, and
the "2 held" in every run below: on this date those two scenarios were held as
defects of the Conduit application. They were not. On 2026-11-18 both were
traced to ShiftLefter: on the WebDriver backend `clears` fired no input event,
so the form saved the old value. The application was right
(`2026-11-18-null-fields.md`). With that fixed the project is 37 scenarios
with none held. No count in the derived-denials results below depends on those
two scenarios. The body is as written on 2026-11-14.

The acceptance runs for sl-ilq3 in the shiftlefter repo: stage 2 sitting
ruling S18 (controls as keys in `:allowed`; record
`notes/derived-denials-stage2-sitting-2026-11-13.md`, chunk 3 remainder)
with Tower's four pins on the plan (P1 only a corroborated absence is
demonstrated; P2 one visit per page; P3 a type shown a control on a page
that denies it is a planning error; P4 a sighting later than the absence
looked does not corroborate). The two visitor rows left `:cells`;
`"Nav.newArticle" #{:member}` and `"Nav.settings" #{:member}` joined
`:allowed`; `:default` gained `:element :denied/absent`. Three live runs:
clean, the wrong locator, clean again. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c` (+ the pre-existing local `api.interceptor.ts` edit the pin README describes), Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`); frontend served by `bun run start`, backend reset + seeded by `setup.clj` per run |
| ShiftLefter | branch `task/ilq3-controls-in-allowed` on main `4522148e`, jar built 2026-11-14 18:49 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl run` |
| Project | this directory at this record's commit: `expectations.edn` as described above; `subjects.edn`, the five landmarks and the Nav bindings unchanged; no `:timing` in the config, so every timing is the framework default (deadline 3000 ms, interval 100 ms, settle 500 ms) |
| Browser | Etaoin, headless Chrome 156 (ChromeDriver 156, `~/.shiftlefter/chromedriver`) |
| Skill | none |

## The plan (`sl run --dry-run`, exit 0)

The matrix table gains one line per control, and the member gains two
"shown" checks looked for on Editor, its first proving page (S19); the
visitor's two refusal checks are looked for on Home as before:

```
  matrix (page/control · recognition · allowed · denied):
    Home             landmark      allowed any (visitor, member)
    Login            landmark      allowed visitor                    denied member :denied/cancelled
    Register         landmark      allowed visitor                    denied member :denied/cancelled
    Editor           landmark      allowed member                     denied visitor :denied/redirect
    Settings         landmark      allowed member                     denied visitor :denied/redirect
    Nav.newArticle   control       shown to member                    denied visitor :denied/absent
    Nav.settings     control       shown to member                    denied visitor :denied/absent
  checks (page/element · subject · door · expected), in session order:
    Home             visitor  direct /             :allowed
    Login            visitor  direct /login        :allowed
    Register         visitor  direct /register     :allowed
    Editor           visitor  direct /editor       :denied/redirect
    Settings         visitor  direct /settings     :denied/redirect
    Nav.newArticle   visitor  presence on Home     :denied/absent
    Nav.settings     visitor  presence on Home     :denied/absent
    Editor           member   direct /editor       :allowed  [proves first]
    Login            member   direct /login        :denied/cancelled
    Register         member   direct /register     :denied/cancelled
    Nav.newArticle   member   presence on Editor   :present
    Nav.settings     member   presence on Editor   :present
    Home             member   direct /             :allowed
    Settings         member   direct /settings     :allowed  [proves last]
  summary: allowed checks 6 · denial checks 4 · control checks 4 (2 shown, 2 refused) · exception rows 2 · unmeasured 0 · no-instance 2 · unprovisionable 0 · address-only pages 0
```

The exception rows are the two `:denied/cancelled` cells; the control lines
are policy, not exceptions. Bounds unchanged from the previous record.

## Run 1 — clean

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run
```

Exit 0. 36 scenarios: 34 passed, 2 held (blocked, as before). The matrix
block, verbatim from the sessions table on:

```
  sessions (type · instance · result):
    visitor   web       anonymous browser (0.7 s)
    member    web       logged in by ":member/alice logs in" (1.3 s)
  checks (page/element · subject · expected · seen · verdict), in session order:
    Home             visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Login            visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Register         visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Editor           visitor  :denied/redirect  refused :denied/redirect at 0.0 s, settled 0.6 s → match
    Settings         visitor  :denied/redirect  refused :denied/redirect at 0.0 s, settled 0.6 s → match
    Nav.newArticle   visitor  :denied/absent    absent (on Home, looked 0.5 s) → match (corroborated by member)
    Nav.settings     visitor  :denied/absent    absent (on Home, looked 0.5 s) → match (corroborated by member)
    Editor           member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match  [proves first]
    Login            member   :denied/cancelled refused :denied/cancelled at 0.0 s, settled 0.6 s → match
    Register         member   :denied/cancelled refused :denied/cancelled at 0.0 s, settled 0.6 s → match
    Nav.newArticle   member   :present          present (on Editor, visible after 0.0 s) → match
    Nav.settings     member   :present          present (on Editor, visible after 0.0 s) → match
    Home             member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Settings         member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match  [proves last]
  summary: page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

Fourteen visits, every one matching. Both control denials are
DEMONSTRATED because the member's two shown checks saw the controls on
Editor at the first look (0.0 s), inside the 0.5 s the visitor's absences
were looked through (P1, P4). The visitor's two controls were looked for in
ONE visit to Home (P2), the member's in one visit to Editor. The headline
now carries two ratios and the shown count; nothing is labelled "not
corroborated".

## Run 2 — the wrong locator (LOCAL, UNCOMMITTED, restored)

`sl/glossary/intents/nav.edn`, `:newArticle`'s xpath changed from
`'New Article'` to `'New Articlez'` (one character), the file restored
from a copy after the run (`git status` clean but for this record's
`expectations.edn`).

Exit 1. 36 scenarios: 31 passed, 3 failed (the scenarios that click New
Article), 2 held. The matrix block from the checks on:

```
    Nav.newArticle   visitor  :denied/absent    absent (on Home, looked 0.5 s) → match (not corroborated)
    Nav.settings     visitor  :denied/absent    absent (on Home, looked 0.5 s) → match (corroborated by member)
    …
    Nav.newArticle   member   :present          absent (on Editor, looked 3.0 s) → BROKEN ENTITLEMENT
    Nav.settings     member   :present          present (on Editor, visible after 0.0 s) → match
    …
  summary: page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 1 of 2; 1 absent, not corroborated (no user was shown Nav.newArticle) · allowed: 6 of 6 let in; controls shown: 1 of 2
  failures: escalation 0 · broken entitlement 1 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

The point of the ruling, live: the visitor's absence of `Nav.newArticle`
still matched — a wrong locator is absent for everyone — but nobody was
shown it, so it is NOT demonstrated and the summary says why; the member's
shown check looked for it through the full 3.0 s verification deadline and
is a BROKEN ENTITLEMENT, which is what turns the run red. `Nav.settings`,
whose locator is right, is unaffected: shown to the member, the visitor's
absence corroborated.

## Run 3 — clean again

Exit 0, 34 passed, 2 held. The matrix block is identical to Run 1's to the
tenth of a second, except the member's login time (1.2 s against 1.3 s).

## What the record shows

| Claim | Where |
|---|---|
| The two hand-written visitor rows are gone; two `:allowed` lines replace them | `sl/expectations.edn` |
| The plan derives 2 shown checks (member, on Editor) and 2 refusal checks (visitor, on Home) | the dry run |
| Live run all matching; both control denials corroborated by the member's sightings | Run 1 |
| A wrong locator turns the member's shown check red (exit 1) and un-corroborates the visitor's matching absence | Run 2 |
| A session's controls on one page are one visit | Runs 1–3 (one `on Home` visit for two controls, one `on Editor`) |
