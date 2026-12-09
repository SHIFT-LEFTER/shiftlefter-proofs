# Conduit baseline — the ShiftLefter project for the pinned RealWorld pair

A ShiftLefter project written against Conduit, the RealWorld application,
which we did not write. The pair is pinned at the commits recorded in
`pin/README.md` (Angular frontend dd99ed2, Nitro/Prisma backend c8c6685,
hub ebbcdeb8). The project runs on the released ShiftLefter 0.5.8 (§ Run).
The latest run, made on that release, is `runs/2026-12-09-release-0.5.8.md`
(§ Results on the released 0.5.8). Every earlier record under `runs/` stays
as it was made, on that day's development build of the framework.

An SL project over an app somebody else wrote, pinned at recorded
commits (`pin/README.md`). The denials layer's VERTICAL declarations — `sl/expectations.edn` and the
subject sessions in `subjects.edn` — landed 2026-11-03 (sl-49oy, stage 1.5
of derived denials) and were re-based 2026-11-13 on the DECLARED allowed
set (sl-xl0c: who is allowed where is the file's `:allowed` section; the
planner reads no scenario), then given the sitting's declaration changes
(sl-snuc: the session keyed by interface, a `:landmark` on each matrix
page, the member's proving pages Editor and Settings bracketing its
checks). `sl run --dry-run` prints the derived plan after the ordinary
one: 6 allowed checks, 4 denials, 2 element rows, every page at landmark
grade (`runs/2026-11-13-declarations.md`). Since sl-5ns1 (stage 2, slice
one) a live `sl run` EXECUTES that plan after the scenarios, inside the
`conduit` setup group before its `:stop`: a fresh anonymous browser and a
fresh browser logged in by alice's macro, 12 visits named by the settle
rule — `page denials demonstrated: 4 of 4; 0 vacuous`, exit 0; the Editor
guard removed turns the visitor's Editor check into an ESCALATION and the
run red; alice's password wrong makes the member UNPROVISIONED and the run
red (`runs/2026-11-14-executor-slice-one.md`, with the settle-time
measurement). Since sl-ilq3 (ruling S18) the two nav controls are keys
in `:allowed` rather than hand-written rows: the member gets two "shown"
checks on Editor, the visitor two refusal checks on Home, and an absence
counts only when the member's sighting corroborates it — `control denials
demonstrated: 2 of 2`, exit 0; one wrong locator turns the member's shown
check into a BROKEN ENTITLEMENT and the run red
(`runs/2026-11-14-controls-in-allowed.md`). Since sl-beaw (S23, S24) the
result is DATA: the `--edn` summary form of the `conduit` group carries the
`:matrix` record (14 checks, every verdict, `:run/scenario-exit-code`
beside the folded `:run/exit-code`), the JUnit file a `derived denials`
suite of 16 cases, the HTML report a section of two grids; `sl run
--skip-denials` runs the scenarios alone and says so on every surface
(`runs/2026-11-15-result-as-data.md`). The acceptance record of the whole
stage, on the code as merged, is `runs/2026-11-15-acceptance.md` (sl-c809):
the clean run on every surface, the seeded escalation, the application
stopped three ways, the skip flag — and the ruled claim sentences with
this project's numbers. Slice two (sl-tf6n) changed no declaration here
(Conduit has no unmeasured page and no greyed-out control) but relabelled
the block's last lines and gave the ratios the plan's denominators;
`runs/2026-11-15-slice-two.md` shows the new tail and answers whether any
shown control on Conduit is seen disabled (no: Publish is enabled on an
empty form). The tenant axis is deferred (sl-uu0z).

This repo is a sibling of the framework, not part of its shipped tree.

## Run

1. Fetch the released ShiftLefter 0.5.8 into `sl/`, once, from this
   directory (Java 21 or later):

   ```
   curl -fsSL https://raw.githubusercontent.com/SHIFT-LEFTER/shiftlefter/main/release/install.sh | bash -s -- --version 0.5.8 --no-write-agents
   ```

   The installer downloads the GitHub Release asset `shiftlefter-v0.5.8.zip`
   (sha256 `a555835eebef5bb029179427801ad0232a4e9eb1539921bade8ba85660a20fb1`,
   the digest GitHub shows for the asset) and lands the launcher `sl/sl`,
   the jar `sl/shiftlefter-v0.5.8.jar` (sha256
   `930627793a68a4a51994e15d6b233c98ab2dbf918eb0a319cb5e6da434f8c46c`) and
   an agent breadcrumb. None of the three is committed (`sl/.gitignore`);
   every reader fetches them. `sl/` already exists, so the installer
   scaffolds nothing. `--version 0.5.8` keeps the pin when later releases
   change the installer's default.

   The project drives Chrome through the Etaoin backend, which the jar
   bundles: Chrome and a matching ChromeDriver are all it needs, and
   nothing goes in `sl/lib/`. To run it on the Playwright backend instead,
   put the three Playwright jars the framework's `docs/INSTALL-TIERS.md`
   names (§ Using Playwright) in `sl/lib/` and set `:adapter :playwright`
   in `sl/shiftlefter.edn`.

2. Frontend, once per sitting (a human's terminal; the API-base edit in
   `pin/README.md` § Pointing the frontend must be in place):

   ```
   cd ~/dev/conduit-angular && bun run start
   ```

3. From this directory:

   ```
   sl/sl run --dry-run   # plan only; never touches the backend
   sl/sl run             # resets + seeds the backend, drives the pair
   ```

   `deps.edn` points the Clojure CLI at the same jar, so `clj -M:demo`
   runs the same release. Its `:dev` alias swaps in a ShiftLefter source
   checkout beside this repository, for working on the framework
   (`clj -M:dev:demo`); the committed default is always the release.

`sl/setup.clj` owns the backend: it kills whatever listens on :3000, points
`DATABASE_URL` at a fresh SQLite file under `.conduit-db/`, pushes the
schema, starts `bun run dev`, waits for an empty API, and seeds through the
public API: the pagination corpus first (§ Seed size), then the ruled
baseline `pin/seed.sh` (alice, bob, mallory; three articles;
three comments; one favorite; one follow). Overrides: `CONDUIT_NITRO_DIR`,
`CONDUIT_SEED`. Its progress lines go to the error stream, so `sl run
--edn > run.edn` is a clean data stream.

**Acceptance only — the kill knob.** A file `sl/.conduit-kill` holding the
word `frontend` or `backend` makes `:start` stop that process right after
the seed, so the derived-denials matrix runs against a dead application
(the dead-server acceptance, sl-c809). The file is local, gitignored and
never present in an ordinary run; `setup.clj` is inert without it. After a
`frontend` run, restart the dev server by hand.

## Seed size

3 users / 3 articles baseline + 12 pagination articles.

The pin (`pin/README.md`) seeds 3/3. Our pagination scenarios
(`pagination.feature`) need more than ten articles (the page size is ten,
home.component.html `[limit]="10"`), so on Chair's ruling of 2026-10-22
("we care about proving value of ShiftLefter more than anything
Conduit-shaped") `sl/setup.clj` seeds twelve more through the API before
it runs seed.sh. (Until 2026-11-18 this section said the twelve existed to
reach the hub's pagination gaps; the hub's pagination specs make their own
articles through the UI and pass against the local pair — § What the hub's
suite fails here. The seed is ours, for our scenarios.)

- Twelve, so the tag view `/tag/pagination` is two pages (10 + 2) and the
  global feed is fifteen (10 + 5).
- By a fourth account, `paginator`, who is NOT a subject: seed.sh registers
  the three subjects itself, and the corpus must exist before it runs.
- Before seed.sh, so the corpus is OLDER than the baseline. The feed sorts
  newest first, so the three seeded articles stay at `Feed.previews[1..3]`
  and every index in the other features holds unchanged. The visible
  consequence: page 1 of the global feed is always full, so the counts in
  `visitor.feature` and `editor.feature` read 10, not 3 or 4, and the proof
  of a publish or a delete is the title at `[1]`.
- One extra popular tag, `pagination` (four pills, not three).

Subjects, the owner relation and `pin/seed.sh` are untouched.

## Shape

- `sl/glossary/subjects.edn` — `:visitor`, `:member/{alice,bob,mallory}`;
  the article-owner relation in prose, carried by the seed; a `:session`
  per type, keyed by the interface instance (`{:web {:auth …}}`, sl-snuc):
  visitor anonymous, member = the alice login macro — the derived-denials
  engine's recipe, and the declaration of where each type exists.
- `sl/expectations.edn` — who is allowed where and what everyone else
  gets (sl-49oy, declared shape sl-xl0c): `:allowed`, one line per page
  with a door (Home `:any`; Login and Register the visitor; Editor and
  Settings the member); a fail-closed default (`:denied/redirect`, what a
  stranger gets at every guarded route); a second class for what Conduit
  actually does to a logged-in member at Login/Register
  (`:denied/cancelled` — the guard returns a boolean, Angular cancels the
  navigation, nothing renders), carried by two rows; and the two
  member-only header affordances absent for a visitor. Every other check
  is derived from those lines. Probed in a browser before it was declared;
  the file's header says what was seen.
- `sl/glossary/intents/` — Nav, Home (+Preview, Pages), Login, Register, Editor,
  Settings, Profile, Article (+Comments, Comment). Home and Profile own their
  card collections directly since sl-8c3l (the Feed and ProfilePosts splits of
  friction F11 are gone: an intent that owns a collection may bind its elements
  in any locator kind). The five matrix pages (Home, Login, Register,
  Editor, Settings) declare a `:landmark` (sl-snuc) — the element that,
  seen, means the browser is really there: the feed toggle, the three h1
  headings, the Publish button. Every region file's header states
  BOTH arrivals — the direct route (`:location`, from SELECTORS.md § Routes)
  and the nav affordance (an element on Nav or the referring region, from
  header.component.html) — as declared provenance, never read at run time.
  Every binding is a SELECTORS.md selector; text-anchored ones are XPath
  because WebDriver CSS has no `:has-text()`.
- `sl/macros/login.ini` — one fixed-text "logs in" macro per member.
- `sl/features/` — one file per region family, below.
- `pin/` — the pair's pin, wiring, reset and seed runbook (`README.md`), the
  API seed (`seed.sh`) and the hub-suite Playwright config.
- `FRICTION.md` — what the author had to figure out about SL to write this.

## What the hub's suite fails here, and where each one went

The hub's shared E2E suite (`~/dev/conduit-realworld/specs/e2e` @ ebbcdeb8,
123 tests without the `@security` set) defines three modes
(`helpers/config.ts`: `spa` | `ssr` | `fullstack`). Our pair is a frontend
and a backend wired to each other locally (the frontend's one-line patch),
and the mode written for that is **`fullstack`**: nothing is assumed about a
separately reachable API or seeded data, everything is driven through the
UI, cross-user specs create their own users, and the specs that mock API
traffic or inject tokens skip themselves. Run that way on 2026-11-18 —
headless, fresh empty database, `pin/README.md` § Spec-suite and contract checks has the
command and the list — the suite is:

**73 passed, 1 failed, 49 skipped.**

| Hub family | Tests | Passed | Failed | Skipped (the suite's own gate) | What this project does |
| --- | --- | --- | --- | --- | --- |
| articles | 10 | 9 | 0 | 1 — "SPA-only: client-side status handling via page.route()" | `article.feature`, `editor.feature` |
| auth | 8 | 7 | 0 | 1 — "SPA-only: localStorage token handling" | `auth.feature` (the 400-on-login real rejection; no tag) |
| comments | 9 | 7 | **1** | 1 — SPA-only status handling | `visitor.feature`, last scenario, **`@because=comments.spec.ts:should-require-login-to-post-comment`** — the one tag left: the hub's spec fails in every mode on a strict-mode violation (`a[href="/login"]` resolves to two Sign in links, the nav's and the article page's); the behaviour holds and the scenario passes |
| error-handling | 31 | 0 | 0 | 31 — "SPA-only: all tests use page.route() API mocking" | Not expressible: fault injection (FRICTION.md F7). `auth.feature` and `editor.feature` state the REAL 400s instead; no tag |
| health | 4 | 3 | 0 | 1 — "needs an external API: direct API endpoint check" | — |
| navigation | 9 | 9 | 0 | 0 | `pagination.feature` (one scenario, the hub's paginate spec as a `# hub:` comment) |
| null-fields | 11 | 11 | 0 | 0 | `settings.feature`, three plain scenarios (two were held here as app defects until 2026-11-18; that was ours — `runs/2026-11-18-null-fields.md`) |
| settings | 7 | 7 | 0 | 0 | `settings.feature` |
| social | 6 | 6 | 0 | 0 | `social.feature`, three plain scenarios on our seed (`# hub:` comments); the specs fail only in `spa` mode, which expects the demo service's `johndoe` |
| url-navigation | 14 | 14 | 0 | 0 | `pagination.feature`, four plain scenarios (one covers two hub specs that make the same click) |
| user-fetch-errors | 14 | 0 | 0 | 14 — "SPA-only: page.route() + localStorage" | Not expressible: fault injection (F7) |

So the hub, run the way it defines for a pair like ours, fails ONE spec
here, for a locator strictness of its own; 49 of its tests do not apply to
this mode by its own design, 45 of them fault-injection the suite can only
do by mocking a browser-side API (and that ShiftLefter has no step for).

**The earlier figures, and what they were.** Until 2026-11-18 this section
counted 33 failures, from a `spa`-mode run pointed at the public demo API
(2026-09-10): users and articles made on a service the page did not talk
to. The 2026-11-18 rerun that gave **98 / 24 / 1** was `spa` mode with
`API_BASE` set to the local backend — a hybrid the suite does not define:
the two fault-mocking files pin the public address inside the file, so
their mocks never engaged (15 + 5 of those 24), and the cross-user specs
looked for `johndoe` on a backend that never had him (3); the comments
strictness was the 24th. The hybrid's 24 were the suite's own assumptions
meeting the wrong mode, not the app's gaps. `pin/README.md` § Spec-suite and contract checks
keeps both runs, dated and named for what they were.

**The two other honest ways to run the hub, and why we do not.** In `spa`
mode against the PUBLIC demo API (its default) the suite tests the demo
service's data and faults, not our pinned pair — requests leave this
machine. In `ssr` mode the suite expects a server that talks to the API on
the browser's behalf, which this Angular app is not. `fullstack` is the
mode written for a pair that owns its whole stack; that is what we have.

Tagging rule: `@because=<spec>` on a scenario means the hub's formulation
of that behaviour fails against the local pair in `fullstack` mode, as of
the dated run above; the scenario states the behaviour in SL's terms and
runs as itself — whether it passes is what the run measures. A tag whose
spec passes, or is skipped by the suite's own design, is false and goes;
where one went, a `# hub:` comment keeps the spec's name as provenance. A
scenario that proved red on the pinned pair would become `@blocked=<spec>`
— HELD, exit 0, and the day the app changes it goes XPASS and the run
exits 1 until the tag is removed: the X4 change-event signal, for free.
Today: one `@because` (visitor.feature), no `@blocked`.

## Results on the released 0.5.8

2026-12-09, the pinned pair, ShiftLefter 0.5.8 from the GitHub Release
(jar sha256 `930627793a68a4a51994e15d6b233c98ab2dbf918eb0a319cb5e6da434f8c46c`),
run from this directory with `sl/sl run` (§ Run):

```
37 scenario(s) bound successfully (dry run)                 exit 0
Etaoin, headless Chrome 158:  37 scenario(s): 37 passed      exit 0
Playwright 1.65.0:            37 scenario(s): 37 passed      exit 0
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
```

The same matrix on both backends. With the editor's route guard removed
from the frontend (locally, then restored) the run catches it: Editor for
a visitor is an ESCALATION, 3 of 4, exit 1. With the frontend stopped
after the seed, every check is UNOBSERVED and nothing is counted as a
denial, exit 4. With only the backend stopped, the visitor's two denials,
which the frontend enforces, are still demonstrated; the member's login
fails, exit 4 (one scenario's cleanup hook needs the API). The skip flag
runs the 37 scenarios alone. Record: `runs/2026-12-09-release-0.5.8.md`,
with every number against the earlier records.

## Results, 2026-10-22 (pinned pair, Etaoin, headless Chrome 154)

Run from this directory in this repo with `../../shiftlefter/bin/sl`
(`sl --version` 0.5.7, the dev tree's jar), after the move:

```
36 scenario(s) bound successfully (dry run)                 exit 0
36 scenario(s): 34 passed, 2 held (2 blocked)               exit 0
```

That run's reading of the hub ("33 gaps, 13 stated here, 2 reproduced as
app defects and held") was corrected on 2026-11-18: the two "defects" were
ours (`runs/2026-11-18-null-fields.md`), and the 33 came from a hub run in
the wrong mode — run in the mode written for a pair like ours the hub
fails one spec here (§ What the hub's suite fails here;
`runs/2026-11-18-because-tags.md`).

**Run after the correction, 2026-11-18** (pinned pair, Etaoin, headless
Chrome 157; `sl --version` 0.5.8-dev from the dev tree's jar at main
a663c757, on the final state of this record):

```
37 scenario(s) bound successfully (dry run)                 exit 0
37 scenario(s): 37 passed                                   exit 0, 76 s
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
```

One `@because` scenario remains (visitor.feature, the comments strictness),
passing in SL's formulation; no `@blocked` scenario. Record:
`runs/2026-11-18-because-tags.md`.

Earlier the same day, on the ruled 3/3 seed alone: `32 scenario(s): 28
passed, 4 held (2 skip, 2 blocked)` — the four held were the two blocked
plus two `@skip` pagination placeholders, retired by § Seed size.
