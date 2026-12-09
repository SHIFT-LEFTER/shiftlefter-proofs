# Run record — Conduit derived denials, the acceptance of the stage, 2026-11-15 (sl-c809)

Correction, 2026-12-09 (sl-wa80x). "2 held (blocked, as always)" in run 1, and
the "2 held" in every run below: on this date those two scenarios were held as
defects of the Conduit application. They were not. On 2026-11-18 both were
traced to ShiftLefter: on the WebDriver backend `clears` fired no input event,
so the form saved the old value. The application was right
(`2026-11-18-null-fields.md`). With that fixed the project is 37 scenarios
with none held. No count in the derived-denials results below depends on those
two scenarios. The body is as written on 2026-11-15.

The acceptance runs for the whole of derived denials stage 2 (sl-nmrc,
R11), on the code as it stands at slice four: the clean run on every
surface, the seeded escalation (a route guard removed from the pinned
frontend, locally and uncommitted, then restored and shown restored), the
application stopped three ways, and the skip flag. Then the ruled claim
sentences (stage 2 sitting ruling S25) with this project's numbers. Facts
only; every number below is from these runs.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c` (+ the pre-existing local `api.interceptor.ts` edit the pin README describes), Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`); frontend served by `bun run start`, backend reset + seeded by `setup.clj` per run |
| ShiftLefter | branch `task/c809-denials-acceptance-and-docs` on main `85713cf4` (the merged slices one to three plus this slice's changes), jar built 2026-11-15 17:3x in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl run --edn --junit-xml … --html …` |
| Project | this directory at this record's commit: `expectations.edn`, the glossaries and the landmarks unchanged since `2026-11-14-controls-in-allowed.md`; `setup.clj` now prints its progress lines to the error stream and carries the acceptance-only kill knob (README § Run) |
| Browser | Etaoin, headless Chrome 157 (ChromeDriver 157, `~/.shiftlefter/chromedriver`) |
| Skill | none |

## Run 1 — clean, every surface (exit 0)

36 scenarios: 34 passed, 2 held (blocked, as always). The `--edn` stream
read from byte zero with a plain `edn/read` loop: ONE form, the group
summary — `:run/exit-code 0 · :run/scenario-exit-code 0 · :run/status
:passed`, `:matrix {:status :ran :group "conduit" …}`, spec-valid; the
record's `:bounds :scope` is the scope line verbatim; 14 checks, every
verdict `:match`; `:result {:page-denials {:of 4 :demonstrated 4 :vacuous
0 :unobserved 0} :control-denials {:of 2 :demonstrated 2 :not-corroborated
0 :present 0 :not-reached 0 :vacuous 0 :unobserved 0} :controls-shown {:of
2 :shown 2} :allowed {:of 6 :let-in 6} :logins-unobserved 0 :unprovisioned
0 :exit-code 0}`. The console block's bounds end:

```
    web UI route guards and element presence probed; the API is not
    object level: NOT tested
    circumstance: none declared
    Page and control level. It shows what the page offers each user, not what the server would do if asked. It does not test whether one user can reach another user's data, and it does not test the API.
  sessions (type · instance · result):
    visitor   web       anonymous browser (0.7 s)
    member    web       logged in by ":member/alice logs in" (1.2 s)
  …
  summary: page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

The JUnit file: `<testsuite name="derived denials" tests="16" failures="0"
errors="0" skipped="0">`, the property `denials.bounds.scope` carrying the
scope line verbatim beside `denials.bounds.interface` and
`denials.bounds.object`. The HTML section (`2026-11-15-acceptance-html.png`,
headless at 1280 px): the bounds list ending with the `scope` row, the
pages grid (five rows × visitor, member) and the controls grid, every cell
`let in` / `refused · redirect` / `refused · cancelled` / `shown` /
`absent (corroborated by member)` in green.

The claim the record makes about the stream — "an `--edn` stream reads
from the top" — holds on this project now: `setup.clj`'s three progress
lines moved to the error stream (they used to precede the form on stdout,
noted in the previous record).

## Run 2 — the seeded escalation (exit 1)

The `canActivate: [requireAuth],` line removed from the `editor` route's
new-article child (`src/app/app.routes.ts` line 48 in the pinned
frontend, LOCAL and UNCOMMITTED; `ng serve` recompiled), the file restored
from a copy after the run. 36 scenarios: 33 passed, 1 failed (the scenario
that asserts the same guard), 2 held. The matrix:

```
    Editor           visitor  :denied/redirect  let in (landmark) at 0.0 s, settled 0.6 s → ESCALATION
  summary: page denials demonstrated: 3 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
  failures: escalation 1 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

The stream: `:run/exit-code 1 · :run/scenario-exit-code 1`, `[:matrix
:result :exit-code] 1`, the Editor/visitor check `:verdict :escalation`.
The JUnit suite: `tests="16" failures="1"`, the case `Editor · visitor`
carrying `<failure type="escalation" message="let in (landmark) at 0.0 s,
settled 0.6 s → ESCALATION"/>`. Restored — the pinned checkout's `git
status --short` after the run and again at the end of every run below:

```
 M src/app/core/interceptors/api.interceptor.ts
```

— the pre-existing interceptor edit only; `git diff --stat` says one file,
one line.

## Run 3 — the frontend stopped after the seed (exit 4) — the dead-server run

`sl/.conduit-kill` holding `frontend` (local, gitignored; the knob stops
the `:4200` listener at the end of `:start`, after the seed — README § Run):

```
[conduit setup] .conduit-kill: stopping the frontend after the seed (acceptance only)
```

36 scenarios: 0 passed, 34 unobserved, 2 held — the scenarios' own exit
is 4 too. The matrix, a navigation the browser itself reported as refused
on every address:

```
  sessions (type · instance · result):
    visitor   web       anonymous browser (0.8 s)
    member    web       UNOBSERVED (the app never answered the login; degrades the run, exit 4): ":member/alice logs in" failed at ":member/alice opens the browser to Login" — SUT unreachable: ERR_CONNECTION_REFUSED for http://localhost:4200/login
  checks (page/element · subject · expected · seen · verdict), in session order:
    Home             visitor  :allowed          UNOBSERVED: SUT unreachable: ERR_CONNECTION_REFUSED for http://localhost:4200/ → UNOBSERVED
    …
    Nav.newArticle   visitor  :denied/absent    UNOBSERVED: SUT unreachable: ERR_CONNECTION_REFUSED for http://localhost:4200/ → UNOBSERVED
  summary: page denials demonstrated: 0 of 2; 0 vacuous; 2 unobserved · control denials demonstrated: 0 of 2; 2 unobserved · allowed: 0 of 3 let in
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 7 · unprovisioned 1 (1 unobserved) · unprovisionable 0 · settle 500 ms
```

Zero denials counted, zero failures: `:result {:page-denials {:of 2
:demonstrated 0 :vacuous 0 :unobserved 2} :control-denials {… :unobserved
2} :allowed {:of 3 :let-in 0} :logins-unobserved 1 :unprovisioned 1
:exit-code 4}`, every one of the 7 checks `:verdict :unobserved`, the
member's row `:unprovisioned {:class :observation …}`. The JUnit suite:
`tests="9" failures="0" errors="8"` — the seven checks and the member's
login are `<error type="unobserved">`, nothing is a `<failure>`. The HTML
section (`2026-11-15-acceptance-dead-html.png`): every cell `UNOBSERVED`
with the refused navigation beneath, the member's column empty, the
member's session line red with the same sentence. What ChromeDriver
actually returns on a refused navigation: the navigate command answers
status 500, W3C `unknown error`, message `unknown error:
net::ERR_CONNECTION_REFUSED` — a driver ANSWER, not a transport throw —
and the browser's URL then reads the asked-for address with the title
"localhost"; the framework classifies that answer at the navigation site,
the same classification the navigation step has used since sl-kowi.

The frontend restarted by hand after this run.

## Run 4 — the backend stopped after the seed (exit 1) — what it is

`.conduit-kill` holding `backend`: the backend `:start` launched and seeded
is killed at the end of `:start`; the frontend keeps serving. 36
scenarios: 4 passed, 30 failed, 2 held. The matrix:

```
    member    web       UNPROVISIONED (fails the run): ":member/alice logs in" failed at ":member/alice waits for Nav.settings" — Timed out after 5007ms (deadline 5000ms via default, interval 100ms) — :member/alice waits for Nav.settings. Last error: Waited but element never became visible: Nav.settings
    Home             visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Editor           visitor  :denied/redirect  refused :denied/redirect at 0.0 s, settled 0.6 s → match
    Nav.newArticle   visitor  :denied/absent    absent (on Home, looked 0.5 s) → match (not corroborated)
  summary: page denials demonstrated: 2 of 2; 0 vacuous · control denials demonstrated: 0 of 2; 2 absent, not corroborated (no user was shown Nav.newArticle, Nav.settings) · allowed: 3 of 3 let in
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 0 · unprovisioned 1 · unprovisionable 0 · settle 500 ms
```

Plainly: the shell answers, so this is not a dead application to the
browser. The visitor's two page denials ARE demonstrated — Conduit's route
guards run in the frontend and redirect a stranger whether or not the API
is up — and the visitor's three allowed pages are let in. The member's
login POSTs to the dead API and never reaches the member nav, so it fails
as a login the app answered and refused (`:class :assertion`, exit 1), and
its checks never run; the two control absences are not corroborated
because nobody was shown the controls. That is not a contradiction of the
scope line but an instance of it: the matrix shows what the page offers
each user, not what the server would do if asked.

## Run 5 — the driver killed between the scenarios and the matrix (exit 4)

The transport shape: every ChromeDriver process killed 1.5 s after the
`derived denials: running the matrix (14 checks, 2 sessions)…` notice
(the scenarios had passed: 34 passed, 2 held, `:run/scenario-exit-code
0`). The visitor's browser had opened Home when its driver died; every
later request to that driver is a transport throw; the member's session
opened a fresh driver and ran clean:

```
    Home             visitor  :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match
    Login            visitor  :allowed          UNOBSERVED: get-url — driver transport error (GET session/…/url): Connection refused (connect failed) → UNOBSERVED
    Register         visitor  :allowed          UNOBSERVED: open-to! "http://localhost:4200/register" — driver transport error (POST session/…/url): Connection refused (connect failed) → UNOBSERVED
    Editor           visitor  :denied/redirect  UNOBSERVED: … → UNOBSERVED
    Settings         visitor  :denied/redirect  UNOBSERVED: … → UNOBSERVED
    Nav.newArticle   visitor  :denied/absent    UNOBSERVED: … → UNOBSERVED
    Nav.settings     visitor  :denied/absent    UNOBSERVED: … → UNOBSERVED
    Editor           member   :allowed          let in (landmark) at 0.0 s, settled 0.6 s → match  [proves first]
    …
  summary: page denials demonstrated: 2 of 4; 0 vacuous; 2 unobserved · control denials demonstrated: 0 of 2; 2 unobserved · allowed: 4 of 6 let in; controls shown: 2 of 2
  failures: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · unobserved 6 · unprovisioned 0 · unprovisionable 0 · settle 500 ms
```

Exit 4; `:result {:page-denials {:of 4 :demonstrated 2 :vacuous 0
:unobserved 2} :control-denials {… :unobserved 2} :allowed {:of 6 :let-in
4} :exit-code 4}`; the JUnit suite `tests="16" failures="0" errors="6"`.
The two demonstrated page denials are the member's (Login and Register
cancelled); the visitor's two are unobserved and counted apart, never
demonstrated. (A first attempt killed only the standing `--port=9515`
driver, which this run does not use — the adapter spawns its own — and
the run came back clean, exit 0; the record keeps the attempt that
reached the driver in flight.)

## Run 6 — the skip flag (exit 0)

`sl run --skip-denials --edn --junit-xml … --html …`: 36 scenarios, 34
passed, 2 held; no browser for the matrix; `derived denials: matrix
skipped by filter (--skip-denials)` in the block's place; the stream's
form `:matrix {:status :skipped :group "conduit" :reason :filter :text
"matrix skipped by filter (--skip-denials)"}` with no
`:run/scenario-exit-code`; the JUnit suite `tests="1" failures="0"
errors="0" skipped="1"` carrying that text.

## End state

`sl/.conduit-kill`: absent (`ls` says no such file). The pinned frontend's
`git status --short`: the interceptor edit only. This project's working
tree: this record, the two screenshots, the `setup.clj` and README changes
of this slice.

## What the record licenses (S25)

Note, 2026-12-04 (sl-ns7p): the S25 wording was amended on this date. Sentence 1 gained "you want to
test" and the scope line gained "yet". The sentences below are the amended ones; console output pasted
in this record is as the 2026-11-15 run printed it, in the earlier wording.

Declare who may reach each page and control you want to test. ShiftLefter
derives every denial and checks each one in a real browser, as each kind
of user.

A denial counts only when the same browser was shown to be logged in.

Demonstrated on a pre-existing application we did not write (Conduit): 4
page denials and 2 control denials, and a deliberately removed route guard
was caught.

Page and control level. It shows what the page offers each user, not what
the server would do if asked. It does not yet test whether one user can
reach another user's data, and it does not test the API.
