# The `@because` tags, re-checked against the hub (sl-ksvq) — 2026-11-18

`sl-uxa7` found that the record's count of 33 hub failures came from a hub
run pointed at the public demo API, and that nine of those "failures" pass
against the local backend (`2026-11-18-null-fields.md`, `../pin/README.md`
§ Correction). This record is the rest of the correction, in two steps
taken the same day: first every `@because` tag re-decided by a hub run of
the six doubtful specs against the local backend in the suite's default
(`spa`) mode with `API_BASE` local; then — on the Chair's question whether
there is a fairer test than giving up on the demo-only user — the WHOLE
suite run in the mode the suite defines for a pair like ours,
`fullstack`, which became the baseline the record is written around:
**73 passed, 1 failed, 49 skipped**.

## The rule, restated

A `@because=<spec>` on a scenario means the hub's formulation of that
behaviour fails against the local backend; the scenario states the
behaviour in SL's terms and runs as itself. A tag whose spec passes is
false and goes; a tag whose spec fails stays, with its recorded reason
re-read from the run, not carried. Spec names stay as `# hub:` comments
where a tag went, as provenance, not as a claim.

## The re-check run

The hub clone (`~/dev/conduit-realworld` @ ebbcdeb8) through
`../pin/playwright.hub.config.ts`, headless, `API_BASE=http://localhost:3000/api`,
the backend started by hand on a fresh EMPTY database (recipe A, no seed —
the hub's own mode makes its data through the API) and stopped by process
id; the Angular dev server started for the run and stopped the same way.
Six specs by title: the five whose tags the record keeps, and the
400-on-login one the earlier 24-failure list did not name.

| Hub spec | Against the local backend | First failure line, verbatim | Reason, as read |
| --- | --- | --- | --- |
| comments › should require login to post comment | failed (and on retry) | `Error: strict mode violation: locator('a[href="/login"]') resolved to 2 elements` | two "Sign in" links, the nav's and the article page's; the recorded reason holds |
| error-handling › should handle 400 on login with validation errors | PASSED | — | `error-handling.spec.ts:8` pins `API_BASE = 'https://api.realworld.show/api'` for its mocks, so the mocked 400 never engages; the local backend's real 401 satisfies the assertions (`.error-messages` visible, still on `/login`) |
| error-handling › should handle 400 on article creation | failed (and on retry) | `TimeoutError: page.fill: Timeout 5000ms exceeded. … waiting for locator('input[name="title"]')` | the same pinned address: the mocked `/user` never answers, the fake login never takes, `/editor` never opens; the mocked 400 is never provoked |
| social › should follow and unfollow a user | failed (and on retry) | `TimeoutError: page.waitForSelector: Timeout 10000ms exceeded. … waiting for locator('button:has-text("Follow")')` | `johndoe`, a user of the demo backend, not ours; the 11-18 reason holds |
| social › should view other user profile | failed (and on retry) | `… waiting for locator('h4') to be visible` | the same |
| social › should display followed users articles in feed | failed (and on retry) | `… waiting for locator('button:has-text("Follow")')` | the same |

1 passed, 5 failed, 85 s. Both `error-handling.spec.ts` (line 8) and
`user-fetch-errors.spec.ts` (line 9) pin the public address inside the
file; the other spec files read it from the environment
(`helpers/config.ts`). So the whole error-handling and user-fetch-errors
families — 15 + 5 of the hub's 24 failures, and the flaky registration spec
— cannot run against a local backend in this mode at all: their mocks
target a host the app never calls. That is a sharper reason than
"route interception" alone, and the README now says both.

## The fair baseline: the whole suite in `fullstack` mode

`helpers/config.ts` defines `TEST_MODE` = `spa` | `ssr` | `fullstack` as two
flags: `BROWSER_API` (the browser issues the API calls and holds the token,
so tests may mock traffic and inject tokens) and `EXTERNAL_API` (a known
API with seeded demo users, reachable by the runner). `spa` has both,
`fullstack` neither. Our pair is a frontend wired to its own backend, which
is `fullstack`. Every whole-suite run before this one — the 2026-09-10
run (`spa`, no `API_BASE`) and the 2026-11-18 rerun (`spa`, `API_BASE`
local; 98 / 24 / 1) — was `spa` mode, a mode that assumes the public demo
API; the second was a hybrid the suite does not define. So the pinned
address found above is true but downstream: the cause is the mode.

The run: `TEST_MODE=fullstack` (and `API_BASE` local, unused in that mode),
`--grep-invert @security`, headless, fresh empty database, backend by hand
(pid 92847) and the Angular dev server (pid 92874) started and stopped by
process id; both clones unchanged. 110 s.

| Family | Tests | Passed | Failed | Skipped — the suite's own gate |
| --- | --- | --- | --- | --- |
| articles | 10 | 9 | 0 | 1 (SPA-only: status handling via page.route) |
| auth | 8 | 7 | 0 | 1 (SPA-only: localStorage token) |
| comments | 9 | 7 | 1 | 1 (SPA-only: status handling) |
| error-handling | 31 | 0 | 0 | 31 (SPA-only: page.route mocking) |
| health | 4 | 3 | 0 | 1 (needs an external API) |
| navigation | 9 | 9 | 0 | 0 |
| null-fields | 11 | 11 | 0 | 0 |
| settings | 7 | 7 | 0 | 0 |
| social | 6 | 6 | 0 | 0 |
| url-navigation | 14 | 14 | 0 | 0 |
| user-fetch-errors | 14 | 0 | 0 | 14 (SPA-only: page.route + localStorage) |
| **total** | **123** | **73** | **1** | **49** |

The one failure, verbatim: `comments › should require login to post
comment` — `Error: expect(locator).toBeVisible() failed … Error: strict
mode violation: locator('a[href="/login"]') resolved to 2 elements: 1) <a
href="/login" class="nav-link" …> Sign in </a> … 2) <a href="/login">Sign
in</a> aka locator('app-article-page')…` — the same in every mode.

What changed against the `spa`-mode re-check above: the three social specs
PASS (they create their own users; `johndoe` is a `spa`-mode assumption);
the 400-on-article-creation and 400-on-login specs are SKIPPED by the
suite's own gate, not failed; comments fails as before.

## The tags, before and after

| Feature | Tag | Hub spec against the local backend | Decision |
| --- | --- | --- | --- |
| settings.feature | null-fields › setting image should display custom avatar on profile page | passes (11-18 rerun) | removed; `# hub:` comment |
| pagination.feature | navigation › should paginate articles | passes | removed |
| pagination.feature | url-navigation › pagination should update URL with page N (+ work with /tag/:tag) | passes | removed |
| pagination.feature | url-navigation › tag pagination shows correct articles per page | passes | removed |
| pagination.feature | url-navigation › should load correct page when navigating directly to page N | passes | removed |
| pagination.feature | url-navigation › page should reset when switching feeds | passes | removed |
| auth.feature | error-handling › should handle 400 on login with validation errors | `spa`+local: "passes" (its mock never engages; the real 401 satisfies it); `fullstack`: SKIPPED by design | removed; `# hub:` comment saying both |
| editor.feature | error-handling › should handle 400 on article creation | `spa`+local: fails (the editor never opens — mocks pinned to the public address); `fullstack`: SKIPPED by design | removed (a spec the suite skips for this mode is not a failure); `# hub:` comment |
| visitor.feature | comments › should require login to post comment | fails in every mode: strict-mode violation, two Sign in links | KEPT — the one `@because` in the project |
| social.feature ×3 | social › follow and unfollow; view other user profile; followed users' articles in feed | `spa`+local: fail (`johndoe`); `fullstack`: PASS | removed; the feature header and `# hub:` comments say so |

One `@because` tag remains (visitor.feature); eleven are gone (settings 1, pagination 5, auth 1, editor 1, social 3); no `@blocked`. The rule now (README): a tag whose spec passes, or is skipped by the suite's own design in `fullstack` mode, is false and goes.

## The README

The section "The 33 known gaps and where each one went" is now "What the
hub's suite fails here, and where each one went", around the `fullstack`
baseline (73 / 1 / 49) and how it was taken, one row per hub family with
passed / failed / skipped; the 98 / 24 / 1 run described as the hybrid it
was; one sentence each on `spa` against the public API and `ssr`, and why
not. § Seed size no longer says the
twelve extra articles exist to reach the hub's pagination gaps (they exist
for our own pagination scenarios; the hub's pagination specs make their
own articles and pass). § Results carries one true paragraph in place of
"Of the hub's 33 gaps, 13 are stated…" and the 11-18 correction note. The
tagging rule says what a `@because` means now, and that there are no
`@blocked` scenarios. `../pin/README.md`: the vendored suite's 89 / 33 / 1
is marked as taken on 2026-09-10 without `API_BASE` and not rerun.

## The project's own run after the change

Twice: once after the first round of tag changes (ShiftLefter main
c56d9f76, 71 s, 37 of 37), and again on the final state of this record,
after the `fullstack` round — ShiftLefter main a663c757 (sl-hvi0 part 1: a
browser close leaves no Chrome profile behind; Java 27.0.1.1), the jar
rebuilt from it; the Angular dev server started for the run and stopped by
process id; headless Chrome 157 through ChromeDriver 157.0.8103.78:

```
sl run --dry-run    37 scenario(s) bound successfully (dry run)    exit 0
sl run              37 scenario(s): 37 passed                      exit 0, 76 s
page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
failed: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · logins failed 0
```

No ChromeDriver before or after. Leftover Chrome profile directories
(`org.chromium.Chromium.scoped_dir.*`) in the per-user temp directory: 172
before the live run, 172 after — none new (the 172 predate this run; 0 in
`/tmp`). `.conduit-db/` holds the runs' and the re-check's database files
(gitignored).
