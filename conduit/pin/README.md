# Conduit pair — pin, wiring, reset, seed (sl-hqf7)

The application this project runs against: one RealWorld/Conduit frontend +
backend pair that somebody else wrote, cloned and pinned beside this repo,
never forked. The SL project for it (glossary, intents, bindings, features,
`setup.clj`) is `../sl` in this directory; nothing in the clones is ours.

## The pin

| Half | Directory | Repo | Commit |
| --- | --- | --- | --- |
| frontend | `~/dev/conduit-angular` | realworld-apps/angular-realworld-example-app | `dd99ed2cf39c805d719f943c5d7061a5683d98a8` |
| backend | `~/dev/conduit-nitro` | realworld-apps/nitro-prisma-zod-realworld-example-app (cloned `--recurse-submodules`) | `c8c66858a436a6e07f445fffe2253a65ff6dcb58` |
| hub / spec | `~/dev/conduit-realworld` | realworld-apps/realworld (shared E2E suite, SELECTORS.md, Hurl files) | `ebbcdeb8d55b42a3a613c787560498b8ef10003f` |

The Angular clone also vendors the hub as a git submodule at `realworld/`
(pinned by the app at `ffbd690089f05193733b20ee4ee98087892f714e`, older
than the hub clone). Its own `playwright.config.ts` already extends
`realworld/specs/e2e/playwright.base.ts` with `baseURL:
http://localhost:4200` and a `webServer` running `npm run start` — so the
shared suite needs no config edit on our side.

## Running the pair

Backend (bun, SQLite via libsql, no docker). `make setup` is one-time:

```
cd ~/dev/conduit-nitro
make setup        # bun install, nitro prepare, prisma generate, db push
make run          # = JWT_SECRET=<dev secret from the Makefile> bun run dev
```

API at `http://localhost:3000/api`; database file `~/dev/conduit-nitro/dev.db`
(`DATABASE_URL` defaults to `file:./dev.db`). CORS is wide open for
`/api/**` in `nitro.config.ts`, so the frontend needs no proxy.

Frontend (bun, Angular dev server). `bun run setup` is one-time:

```
cd ~/dev/conduit-angular
bun run setup     # git submodule init/update + bun install
bun run start     # ng serve, http://localhost:4200
```

### Pointing the frontend at the local API

The API base URL is hardcoded — no env file, no `environments/` folder:

`~/dev/conduit-angular/src/app/core/interceptors/api.interceptor.ts:4`

```
-  const apiReq = req.clone({ url: `https://api.realworld.show/api${req.url}` });
+  const apiReq = req.clone({ url: `http://localhost:3000/api${req.url}` });
```

This edit is deliberately left UNCOMMITTED in the pinned clone (`git diff`
there shows exactly the hunk above; `git checkout -- src/app/core/interceptors/api.interceptor.ts`
undoes it). The dev server hot-reloads the change.

## Spec-suite and contract checks (our own runs)

Backend, official Hurl API suite (Chair, 2026-09-09): `make test-with-hurl`
— 13/13 files, 154 requests, 0 failed.

Frontend, the hub's shared Playwright E2E suite against the running pair
(2026-09-10; `--grep-invert @security`, the app's own `test:e2e` scope;
Playwright 1.60.0, chromium 1223 installed via `bunx playwright install chromium`):

```
cd ~/dev/conduit-angular && bunx playwright test --reporter=list --grep-invert @security
```

Vendored suite (`realworld/` submodule @ ffbd690), 2026-09-10, WITHOUT
`API_BASE` (not rerun): **89 passed, 33 failed, 1 flaky** (11.1 min). Failures by spec file: error-handling 16,
url-navigation 5, user-fetch-errors 5, null-fields 3, social 3, comments 1,
navigation 1. (Taken WITHOUT `API_BASE`: see the correction below.) The
error-handling / user-fetch-errors families are route-interception tests
(simulated 4xx/5xx/network failure). Until 2026-11-18 this paragraph read
those failures, and the pagination family's, as gaps in the Angular app's
handling of those cases. That reading is withdrawn: the run was in a mode
that does not fit a local pair, and its failures do not measure the app.
The `fullstack` run below is the baseline. Every happy-path spec (auth,
articles, comments, settings, xss) passed in this run.

Hub suite (`~/dev/conduit-realworld/specs/e2e` @ ebbcdeb8, 123 tests
without `@security`), **the fair baseline — `fullstack` mode**, 2026-11-18
(sl-ksvq): **73 passed, 1 failed, 49 skipped** (1.8 min), headless, against
the pinned pair on a fresh EMPTY database (recipe A below, no seed), the
backend and the Angular dev server started by hand and stopped by process
id, Playwright and chromium as above. The suite defines its modes in
`specs/e2e/helpers/config.ts` (`TEST_MODE` = `spa` | `ssr` | `fullstack`);
`fullstack` is the one written for an implementation that owns its whole
stack: nothing is assumed about a separately reachable API or seeded data,
cross-user specs create their own users, and the specs that mock API
traffic or inject tokens skip themselves. It runs from a config outside
both clones (`playwright.hub.config.ts` beside this note) with
`NODE_PATH=~/dev/conduit-angular/node_modules` so the hub's spec files
resolve `@playwright/test`:

```
# from this directory; the config finds the clones through CONDUIT_HUB_DIR and
# CONDUIT_ANGULAR_DIR, defaulting to the layout in § The pin
CONFIG="$PWD/playwright.hub.config.ts"
cd ~/dev/conduit-angular && TEST_MODE=fullstack NODE_PATH=$PWD/node_modules \
  bunx playwright test -c "$CONFIG" --grep-invert @security
```

| Family | Tests | Passed | Failed | Skipped |
| --- | --- | --- | --- | --- |
| articles | 10 | 9 | 0 | 1 |
| auth | 8 | 7 | 0 | 1 |
| comments | 9 | 7 | 1 | 1 |
| error-handling | 31 | 0 | 0 | 31 |
| health | 4 | 3 | 0 | 1 |
| navigation | 9 | 9 | 0 | 0 |
| null-fields | 11 | 11 | 0 | 0 |
| settings | 7 | 7 | 0 | 0 |
| social | 6 | 6 | 0 | 0 |
| url-navigation | 14 | 14 | 0 | 0 |
| user-fetch-errors | 14 | 0 | 0 | 14 |

The one failure, comments › should require login to post comment:
`Error: strict mode violation: locator('a[href="/login"]') resolved to 2
elements` — the nav's Sign in and the article page's. Every skip is the
suite's own gate for this mode: "SPA-only: all tests use page.route() API
mocking" (error-handling, whole), "SPA-only: page.route() + localStorage"
(user-fetch-errors, whole), one SPA-only case each in articles, auth and
comments, and health's "needs an external API". Record:
`../runs/2026-11-18-because-tags.md`.

**The hybrid run, 2026-11-18 (sl-uxa7): 98 passed, 24 failed, 1 flaky**
(7.2 min). That run was `spa` mode (the default) with `API_BASE` pointing
at the LOCAL backend — a combination the suite does not define: `spa`
assumes the public demo API. Its 24 failures were the mode meeting our
pair, not the app's gaps: `error-handling.spec.ts` (line 8) and
`user-fetch-errors.spec.ts` (line 9) pin `API_BASE =
'https://api.realworld.show/api'` inside the file for their `page.route`
mocks, so against a local backend the mocks never engaged (15 + 5 of the
24; and the flaky "400 on registration", and the "400 on login" that
passed only because the local backend's real 401 satisfied its
assertions); the three social specs looked for `johndoe`, a user of the
demo service, on a backend that never had him; the comments strictness was
the 24th. Kept here as the dated record of what that run was, not as a
measure of the app. In `spa` mode `API_BASE` is not optional (without it,
users and articles are created on the public service — requests leave
this machine — while the page talks to the local backend); in `fullstack`
mode the suite does not use it.

The hybrid run's 24 failing specs, by name: comments › should require login to post
comment (strict-mode locator: two "Sign in" links); error-handling ×15
(400 on article creation; 401 on settings / comment; 403 on update
article, delete another user's comment, follow-when-blocked; 500 on
settings; network-failure messages on settings, login, register, create
article, update article, add comment, favorite, follow); social ×3
(follow/unfollow, view other user profile, followed users' articles in
feed); user-fetch-errors ×5 (5XX / timeout / network failure / malformed
JSON on `/api/user` at app init, unavailable-mode browsing). The flaky one:
error-handling › should handle 400 on registration with validation errors
(failed once, passed on retry).

In that hybrid the three social specs fail for a reason of the suite's own:
in `spa` mode they use `johndoe`, a user who "exists with articles on the
demo backend" (the spec's comment) and not on ours; the failure is a
ten-second wait for a Follow button on a profile that is not there. In
`fullstack` mode they create their own users and pass. Not a gap in the
app.

### Correction: the earlier tallies (90 / 33, and 98 / 24 / 1)

This note said until 2026-11-18 that the hub suite failed **33** specs here
("the SAME 33 specs, so the gaps are the app's and deterministic"). That
run (2026-09-10) was `spa` mode WITHOUT `API_BASE`; the 2026-11-18 rerun
that replaced it (98 / 24 / 1) was `spa` mode WITH `API_BASE` local, the
hybrid described above. Neither was the suite's mode for a pair like ours;
the fair baseline is the `fullstack` run above (73 / 1 / 49). Nine of its 33 failures were
that and nothing else, and pass in the rerun above: null-fields ×3 (custom
avatar on profile, clearing image restores default avatar, clearing bio
shows no stale data), navigation › should paginate articles, and
url-navigation pagination ×5. The pagination six were read at the time as
"needs more than ten articles"; the specs make their own articles through
the API, and had been making them on the public service. The vendored
suite's figure above (89 passed, 33 failed, 1 flaky; 2026-09-10) was taken
the same way — WITHOUT `API_BASE` — and has NOT been rerun (sl-ksvq,
2026-11-18: marked, not rerun; the hub clone's rerun above, 98 / 24 / 1, is
the figure `../README.md` cites). Records: `../runs/2026-11-18-null-fields.md`,
`../runs/2026-11-18-because-tags.md`.

## Reset (wipe the app to empty)

The app has no reset endpoint. The database is one SQLite file whose
location is `DATABASE_URL` (`prisma.config.ts`; default `file:./dev.db`),
so a reset is "start against an empty file". Two equivalent recipes:

**A. Fresh file, no deletion** (what the 2026-09-10 proof ran; the file
can live anywhere, so the clone stays clean):

```
cd ~/dev/conduit-nitro
make running-processes-clean            # or Ctrl-C the `make run` terminal
export DATABASE_URL=file:/abs/path/conduit-fresh.db   # any new path
bun run db:push                         # creates the empty schema there
make run                                # env passes through to nitro dev
```

**B. In place** (the pinned default `dev.db`, gitignored by the app):

```
cd ~/dev/conduit-nitro
make running-processes-clean
rm dev.db && bun run db:push            # or: bun x prisma db push --force-reset
make run
```

Both are a human's to run: the file delete and Prisma's `--force-reset`
each refuse to run unattended from an agent session (harness classifier
and Prisma's own AI-consent gate respectively), which is how recipe A was
found.

Verify empty: `curl -s http://localhost:3000/api/tags` → `{"tags":[]}`,
`/api/articles` → `articlesCount: 0`, and a login for a previously
registered user returns HTTP 401.

## Seed (API-driven fixture)

`pin/seed.sh [API_BASE]` — three users (alice, bob, mallory;
password `conduit-pass1`), three articles (two by alice, one by bob),
three cross-owned comments, one favorite, one follow, all through the
public API with curl + jq. `../sl/setup.clj`'s `:start` runs it after its own
reset (and, since 2026-10-22, after a twelve-article pagination corpus —
`../README.md` § Seed size); by hand, run it
after a reset (re-running on a seeded db fails the registrations with 422).
Proven 2026-09-10 against recipe A's fresh database: 3 articles, tags
`["dragons","training","intro"]`, bob's profile view of alice says
`following: true`. Note the backend's slugs keep the title's case and
append a hash (`How-to-train-your-dragon-7e5c5b7e`) — the script prints
them; never assume the slug from the title.
