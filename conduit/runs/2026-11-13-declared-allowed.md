# Run record — Conduit derived-denials PLAN on the declared allowed set, 2026-11-13 (sl-xl0c)

The acceptance dry run for sl-xl0c in the shiftlefter repo: stage 1 of
derived denials re-based on a DECLARED allowed set (stage 2 sitting rulings
S1–S5, `notes/derived-denials-stage2-sitting-2026-11-13.md`). The planner no
longer reads a scenario; `expectations.edn` gained a page-keyed `:allowed`
section and lost the two `:allowed` sharing idioms. Nothing executed a
check; this record shows what the plan view prints on a real project after
the re-base, against the 2026-11-03 record of the same project under the
superseded derive-from-the-suite rule. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c`, Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`) — not running; a dry run reads nothing from it |
| ShiftLefter | branch `task/xl0c-declared-allowed` on main `56ad54fc` (sl-8c3l merged) + sl-xl0c, jar built 2026-11-13 15:54 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl` |
| Project | this directory at the sl-xl0c commit: `expectations.edn` with `:allowed` (five pages), two refusal rows, two element rows; glossaries and features unchanged since sl-8c3l |
| Skill | none |

## The file

```clojure
:allowed
{"Home"     :any
 "Login"    #{:visitor}
 "Register" #{:visitor}
 "Editor"   #{:member}
 "Settings" #{:member}}
:cells
[{:region "Login"    :subject :member :expect :denied/cancelled}
 {:region "Register" :subject :member :expect :denied/cancelled}
 {:element "Nav.newArticle" :subject :visitor :expect :denied/absent}
 {:element "Nav.settings"   :subject :visitor :expect :denied/absent}]
```

Five lines say who is allowed; everything else is derived. The two
refusal rows exist only because Conduit's answer to a member at the auth
forms is not the default redirect (the probe of 2026-11-03, kept in the
file's header).

## Command and result

```
cd ~/dev/shiftlefter-proofs/conduit && ../../shiftlefter-wt-otter/bin/sl run --dry-run
```

Exit 0; 36 scenarios bound; 1.8 s wall, cold daemon. The derived-denials
block, verbatim:

```
derived denials (plan — nothing runs):
  bounds:
    regions with no door: Comments, Nav, Pages
    components (no door by design): Comment, Page, Preview
    pages with a door that :allowed never mentions (UNMEASURED): none
    regions whose only door is parametric (no instance, no checks): Article, Profile
    subjects unprovisionable: none
    web UI route guards and element presence probed; the API is not
    object level: NOT tested
    circumstance: none declared
  matrix (page · allowed · denied):
    Home         allowed any (visitor, member)
    Login        allowed visitor                    denied member :denied/cancelled
    Register     allowed visitor                    denied member :denied/cancelled
    Editor       allowed member                     denied visitor :denied/redirect
    Settings     allowed member                     denied visitor :denied/redirect
  checks (page/element · subject · door · expected):
    Home             visitor  direct /             :allowed
    Home             member   direct /             :allowed
    Login            visitor  direct /login        :allowed
    Login            member   direct /login        :denied/cancelled
    Register         visitor  direct /register     :allowed
    Register         member   direct /register     :denied/cancelled
    Editor           visitor  direct /editor       :denied/redirect
    Editor           member   direct /editor       :allowed
    Settings         visitor  direct /settings     :denied/redirect
    Settings         member   direct /settings     :allowed
    Nav.newArticle   visitor  presence             :denied/absent
    Nav.settings     visitor  presence             :denied/absent
  summary: allowed checks 6 · denial checks 4 · element checks 2 · exception rows 4 · unmeasured 0 · no-instance 2 · unprovisionable 0
```

No warning. The Login/member row of the 2026-11-03 record — reported then
as a contradiction with the suite (102 touches from the login macro) and
planned as no cell — is a check.

## Against the 2026-11-03 record

| What | 2026-11-03 (derived from the suite, sl-49oy) | this run (declared, sl-xl0c) |
|---|---|---|
| who is allowed | read off 36 scenarios: 349 provenance entries over 12 regions × 2 subjects | five lines in the file |
| checks planned | 5 cells (Editor/visitor, Settings/visitor, Register/member, two Nav rows); Login/member refused as a contradiction | 12: 6 allowed, 4 denial, 2 element |
| warnings | 1 (the Login/member contradiction) | 0 |
| derived-denials block (stderr) | 39 lines, 32,484 characters | 30 lines, 1,949 characters |
| `--edn` `:matrix` | 93,094 characters (`:allowed` alone 75,728) | 4,523 characters |
| whole `--edn` dry-run form | 363,412 | 259,229 (the ordinary plan; the matrix is 1.7 % of it) |

The pages with parametric doors (Article `/article/:slug`, Profile
`/profile/:username/*`) are "no instance" as before; they are not in
`:allowed` because a line there would change nothing. Nothing is
unmeasured: every page with a literal door is mentioned.

Results directory: none (a dry run writes none).
