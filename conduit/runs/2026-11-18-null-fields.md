# The null-fields "defects" were ours (sl-uxa7) — 2026-11-18

Note, 2026-12-09 (sl-wa80x): the section of `../pin/README.md` that this record cites as
"§ Compliance" is now headed "Spec-suite and contract checks". The body below is as written.

Two scenarios in `sl/features/settings.feature` ("Clearing the avatar URL
restores the default avatar", "Clearing the bio leaves nothing stale on the
profile") were held from 2026-10-22 as defects of the Conduit app:
`@blocked=null-fields.spec.ts`, "REPRODUCED on the pinned pair". On
2026-11-18 a Playwright pass over this project (sl-rwbb,
`2026-11-18-ownership-plain.md`) found both PASSING on the other backend.
This record is what was measured to find out why, and the runs after the
fix. The short answer: the app was right all along.

The pinned pair as in `../pin/README.md`; headless Chrome 157 with
ChromeDriver 157.0.8103.78; Playwright 1.65.0 with its bundled Chromium;
ShiftLefter run from source. The Angular dev server was already running;
each `sl run` reset, seeded, started and stopped the backend as always.

## Two readings, and a third question

1. `clears` behaves differently on the two backends, and the "defect" is an
   artifact of ours.
2. The two backends READ the result differently (an image address resolved
   or as written; an empty paragraph), and the scenario's last step passes
   on one and fails on the other.
3. Whichever it is: the hub's own null-fields specs were on record as
   failing against this pair. Why?

## Measurement 1 — the mechanics, on a throwaway page

A page with a prefilled input and textarea that log their events, an image
with a relative address, and empty paragraphs; driven through ShiftLefter's
browser protocol on both backends (ShiftLefter main 097921f1, before the
fix).

| Measured | WebDriver | Playwright |
| --- | --- | --- |
| events on a prefilled input after `clear!` | focus, change, blur | focus, keydown, beforeinput, input, keyup |
| events on a prefilled textarea after `clear!` | focus, change, blur | focus, keydown, beforeinput, input, keyup |
| the field's value after `clear!` | empty | empty |
| `src` of `<img src="/assets/default-avatar.svg">` | `/assets/default-avatar.svg` | `/assets/default-avatar.svg` |
| text of an empty, a whitespace-only, a newline-only paragraph | "" for all three | "" for all three |

WebDriver's Element Clear empties the field and fires `change` but no
`input`. Every read is the same on both backends. So reading 2 has nothing
to stand on, and reading 1 has a mechanism: the Settings form is an Angular
reactive form (`formControlName="image"`, `formControlName="bio"`), which
updates its model on `input`.

## Measurement 2 — what the server stored

The settings feature on each backend, before the fix. During each run the
API was asked four times a second what it held for mallory
(`GET /api/profiles/mallory`), so the stored value is known apart from what
any page showed. Two probe scenarios were added for the run only (never
committed): the same two flows with the field emptied by a real key press
(`clears`, `fills … with 'x'`, `presses Backspace`).

| Scenario | Backend | Stored after clear and save | Last step |
| --- | --- | --- | --- |
| Clearing the avatar URL (`clears`) | WebDriver | image still the logo address | HELD: `src` was the logo address |
| Clearing the avatar URL (`clears`) | Playwright | image null | passed (a blocked scenario that passed) |
| Clearing the bio (`clears`) | WebDriver | bio still `Temporary bio` | HELD: text did not match `/^\s*$/` |
| Clearing the bio (`clears`) | Playwright | bio null | passed (the same) |
| probe: avatar emptied by a key press | WebDriver | image null | PASSED |
| probe: bio emptied by a key press | WebDriver | bio null | PASSED |
| both probes | Playwright | null | PASSED |

Runs: WebDriver exit 0, 39 scenarios, 37 passed, 2 held (blocked);
Playwright exit 1, 37 passed, 2 failed as blocked scenarios that passed.
The denials matrix was skipped in these two (`--skip-denials`).

On WebDriver the server never received the empty value; with a real key
press it did, and then the same last step, on the same backend, passed.
Reading 1 holds; reading 2 is ruled out for both scenarios.

## Measurement 3 — the hub's own specs

The hub's helpers take the API address from the environment and default to
the PUBLIC demo API (`specs/e2e/helpers/config.ts`:
`process.env.API_BASE || 'https://api.realworld.show/api'`). In the suite's
default mode the null-fields specs set their data up through the API and
then log in through the page. Our recorded run had no `API_BASE`: the user
was made on the public service and looked for on the local backend.

The three specs alone, backend started by hand on a fresh empty database:

| Hub spec (`null-fields.spec.ts`) | Through the API, `API_BASE=http://localhost:3000/api` | Through the form, `TEST_MODE=fullstack` |
| --- | --- | --- |
| setting image should display custom avatar on profile page | passed | passed |
| clearing image to empty string should restore default avatar | passed | passed |
| setting then clearing bio should not show stale data | passed | passed |

The arrangement that failed was not rerun: it sends registrations to a
service that is not ours. Its cause is read from the helper code and
confirmed by these passes.

The whole hub suite, rerun with `API_BASE` set: **98 passed, 24 failed, 1
flaky** of 123 (was 90 passed, 33 failed). Nine recorded failures pass:
null-fields ×3, navigation › should paginate articles, url-navigation
pagination ×5. Details, the 24 by name, and why the three social specs
still fail (they expect a user who exists only on the demo backend) are in
`../pin/README.md` § Compliance.

## The fix, and the runs after it

ShiftLefter 0.5.8 (sl-uxa7, main efdc5502): on the WebDriver backend
`clears`, and the emptying `fills` does first, use real key presses on a
text field (select all, then Backspace), so the page hears `input`.

The whole plan, both backends, denials matrix included, with the two
scenarios as plain scenarios (no `@blocked`), ShiftLefter main c7e2cf3d:

| | WebDriver (the config's backend) | Playwright (`:adapter :playwright`, an uncommitted line, put back) |
| --- | --- | --- |
| exit | 0 | 0 |
| scenarios | 37: 37 passed | 37: 37 passed |
| Clearing the avatar URL restores the default avatar | PASSED | PASSED |
| Clearing the bio leaves nothing stale on the profile | PASSED | PASSED |
| stored after the avatar clear and save | image null | image null |
| stored after the bio clear and save | bio null | bio null |

Both runs, the derived-denials block:

```
summary: page denials demonstrated: 4 of 4; 0 vacuous · control denials demonstrated: 2 of 2 · allowed: 6 of 6 let in; controls shown: 2 of 2
failed: escalation 0 · broken entitlement 0 · class mismatch 0 · unclassified 0 · logins failed 0
```

`object level: NOT tested`, as in every record here. No ChromeDriver and no
backend left running after either run.

## What changed in this repository

- `sl/features/settings.feature`: the two scenarios lose `@blocked` and
  their "REPRODUCED" comments; the header says what happened.
- `README.md`: the null-fields row for those two, and a dated correction.
- `pin/README.md`: the hub command with `API_BASE`, the new tally, and a
  correction of the old one.
- `FRICTION.md`: F15 marked no longer true; F19 added.

## What is NOT corrected here

- Seven `@because` tags cite hub specs that pass once the hub is pointed at
  the local backend (settings.feature: custom avatar; pagination.feature:
  five tags; and the navigation one among them). The tags and their rows in
  the README's gap table still present those specs as hub failures. Left as
  they are by decision; the README says so under its results paragraph.
- The README's heading and prose still count "33 known gaps".
- The vendored copy of the hub suite (`realworld/` in the Angular clone) was
  measured the same way as the old tally and has not been rerun.
- The three social specs' failure is read from the spec's own comments and
  its error, not investigated further.
