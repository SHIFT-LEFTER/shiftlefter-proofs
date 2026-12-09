# Run record — Conduit derived denials, the result as data, 2026-11-15 (sl-beaw)

Correction, 2026-12-09 (sl-0i7j). "2 held (2 blocked)" in the console block, and
the "2 held" in every run below: on this date those two scenarios were held as
defects of the Conduit application. They were not. On 2026-11-18 both were
traced to ShiftLefter: on the WebDriver backend `clears` fired no input event,
so the form saved the old value. The application was right
(`2026-11-18-null-fields.md`). With that fixed the project is 37 scenarios
with none held. No count in the derived-denials results below depends on those
two scenarios. The body is as written on 2026-11-15.

The acceptance runs for sl-beaw in the shiftlefter repo: stage 2 sitting
rulings S23 (the data file is the record; the console, HTML and JUnit are
views of it) and S24 (a `derived denials` JUnit suite), the Chair's
addition (a reference for every key and value), sl-nmrc item 7 (the skip
filter), with Tower's six pins. Nothing in this project changed: the same
`expectations.edn`, glossaries and setup as the previous record. Four runs
on the branch jar — a dry run, a full run with the three outputs, a console
run (compared with main's), a `--skip-denials` run — plus main's own console
run beforehand for the before/after. Facts only.

## Provenance

| Axis | Value |
|---|---|
| Target app | RealWorld / Conduit pinned pair: Angular frontend `dd99ed2c` (+ the pre-existing local `api.interceptor.ts` edit the pin README describes), Nitro/Prisma backend `c8c66858`, hub `ebbcdeb8` (`../pin/README.md`); frontend served by `bun run start`, backend reset + seeded by `setup.clj` per run |
| ShiftLefter | branch `task/beaw-matrix-result-as-data` on main `d86899bc`, jar built 2026-11-15 15:58 in the otter worktree, run via `../../shiftlefter-wt-otter/bin/sl run …`; the "before" block from a jar of `d86899bc` itself (same worktree, before any change), 15:30 |
| Project | this directory at this record's commit, unchanged from `2026-11-14-controls-in-allowed.md` |
| Browser | Etaoin, headless Chrome 156 (ChromeDriver 156, `~/.shiftlefter/chromedriver`) |
| Skill | none |

## Before and after: the console block (pin P5)

`sl run` on main's code, then on the branch, same frontend, same seed
procedure. The two blocks from `derived denials (run, inside setup group
"conduit"):` to the failures line differ in ONE line, the member's login
time (1.2 s before, 1.1 s after). Every other line is byte-identical: the
bounds, the sessions table, fourteen check lines, the headline
`page denials demonstrated: 4 of 4; 0 vacuous · control denials
demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2`,
the failures line. What is new above the block, on the branch only:

```
derived denials: running the matrix (14 checks, 2 sessions)…

36 scenario(s): 34 passed, 2 held (2 blocked)

derived denials (run, inside setup group "conduit"):
```

The notice is printed before the matrix opens a browser; the ordinary
summary now prints after the matrix (the record must exist before the
scope's run-end), so the pause after the last scenario is explained.

## The dry run (`sl run --dry-run --edn`, exit 0)

The one summary form carries `:matrix` with `:status :planned`, `:group
"conduit"` (the group it would run inside), the bounds, the timing the run
would use (`{:deadline-ms 3000 :interval-ms 100 :settle-ms 500}`), the two
sessions `:planned`, five page lines and two control lines, and 14 checks
without `:seen` or `:verdict`. Spec-valid. No `:run/scenario-exit-code`
(nothing ran).

## Run 1 — `sl run --edn --junit-xml … --html …` (exit 0)

34 passed, 2 held, as before. The stream's one summary form:

```
:run/exit-code 0 · :run/scenario-exit-code 0 · :run/status :passed
:matrix {:status :ran :group "conduit" …}   ← spec-valid
  :sessions  visitor :provisioned {:kind :anonymous :ms 703}
             member  :provisioned {:kind :macro :recipe ":member/alice logs in" :ms 1164 :instance :web}
  :checks    14, every :verdict :match
  :result    {:page-denials {:of 4 :demonstrated 4 :vacuous 0}
              :control-denials {:of 2 :demonstrated 2 :not-corroborated 0 :present 0 :not-reached 0 :vacuous 0}
              :controls-shown {:of 2 :shown 2} :allowed {:of 6 :let-in 6}
              :failures {:escalation 0 :broken-entitlement 0 :class-mismatch 0 :unclassified 0 :unobserved 0}
              :unprovisioned 0 :unprovisionable 0 :aborted 0 :exit-code 0}
```

One check, verbatim (the visitor's refusal of `Nav.newArticle`):

```clojure
{:check :refusal :control "Nav.newArticle" :on-page "Home"
 :subject :visitor :interface :web
 :expected :denied/absent :expected-from :element-default :expected-at 34
 :seen {:outcome :named :answer :absent :on-page "Home"
        :grade :landmark :first-seen-ms 0 :settled-ms 583 :page-settled-ms 583
        :looked-for-ms 519 :window-ms 500 :visible-after-ms nil :looks 6
        :first-url "http://localhost:4200/" :last-url "http://localhost:4200/"}
 :verdict :match :corroborated {:by [:member]}}
```

The JUnit file (`derived denials` suite, after the eleven feature suites):

```
<testsuite name="derived denials" tests="16" failures="0" errors="0" skipped="0" time="8.230" …>
  properties: denials.status=ran · denials.group=conduit ·
    denials.bounds.regions-no-door="Comments, Nav, Pages" ·
    denials.bounds.components-no-door="Comment, Page, Preview" ·
    denials.bounds.unmeasured=none · denials.bounds.no-allowed-type=none ·
    denials.bounds.address-only=none ·
    denials.bounds.underivable-no-instance="Article, Profile" ·
    denials.bounds.unprovisionable=none · denials.bounds.interface=… ·
    denials.bounds.object="object level: NOT tested" ·
    denials.bounds.circumstance="none declared" ·
    denials.timing.web.{settle-ms=500, deadline-ms=3000, interval-ms=100}
  testcases: login · visitor (0.703) · login · member (1.164) ·
    Home · visitor · Login · visitor · Register · visitor · Editor · visitor ·
    Settings · visitor · Nav.newArticle · visitor · Nav.settings · visitor ·
    Editor · member · Login · member · Register · member ·
    Nav.newArticle · member · Nav.settings · member · Home · member ·
    Settings · member — every one a pass, classname "derived denials"
```

The HTML report's "Derived denials" section, rendered headless at 1280 px
(`2026-11-15-result-as-data-html.png` beside this file): the status badge
and the group, the headline, the bounds list first, the two sessions, the
pages grid (five rows × visitor, member) and the controls grid (two rows),
each cell's WORD what was seen (`let in`, `refused · redirect`, `refused ·
cancelled`, `shown`, `absent (corroborated by member)`) and its COLOUR
whether that was expected — all green here — over the expected answer, the
failures line. Nothing interactive. (Re-taken after the Chair's rework 2
from the same run's island data through the new renderer.)

## Run 2 — `sl run` (exit 0)

The console run compared above. 34 passed, 2 held.

## Run 3 — `sl run --skip-denials --edn --junit-xml …` (exit 0)

34 passed, 2 held; no matrix browser opened. stderr: `derived denials:
matrix skipped by filter (--skip-denials)` in the block's place, no running
notice. The summary form: `:matrix {:status :skipped :group "conduit"
:reason :filter :text "matrix skipped by filter (--skip-denials)"}`, no
`:run/scenario-exit-code` (no fold happened). The JUnit file: `<testsuite
name="derived denials" tests="1" failures="0" errors="0" skipped="1">` with
`denials.status=skipped`, `denials.reason=filter`, and one
`<skipped message="matrix skipped by filter (--skip-denials)"/>`.

## A thing the acceptance surfaced (not fixed here)

`sl/setup.clj` prints its three progress lines (`[conduit setup] reset ->
…`, `pagination corpus …`, `seed complete`) with `println`, i.e. to
STDOUT — so under `--edn` they precede the summary form in the stream. A
reader that `edn/read`s the stream from the top trips on them; one that
reads the forms carrying `:run/exit-code` after filtering lines that start
with `{` is fine. The framework's own stdout is clean (the run-test suite
proves the stream parses on the fake app). The project's fix is one word
(`binding [*out* *err*]` around the prints, or a logger); it is this
project's, not the framework's, and is left for the Chair's call.

## What the record shows

| Claim | Where |
|---|---|
| The console block is unchanged in words (pin P5) | Before/after above |
| THE RECORD rides the `--edn` summary form of the group that ran the matrix, spec-valid, with `:run/scenario-exit-code` beside the fold | Run 1 |
| The dry run carries the same shape, `:planned` | The dry run |
| The JUnit file has the `derived denials` suite: a case per session and per check, the bounds as properties | Run 1 |
| The HTML report renders the section from the record: bounds first, pages and controls apart | the PNG |
| `--skip-denials` skips the matrix and every surface says so | Run 3 |
