# Friction log — authoring the Conduit SL project (sl-gvo7)

Everything the author had to figure out about ShiftLefter to write this
project, in the order it came up. Input to the skill corpus (sl-4966 /
sl-yv6). Written as the work happened, not reconstructed afterwards.
Each entry: what I needed, where the answer was (or was not), what I did.

## F1 — Where does a project live, and what ships?

Needed: a home for a project that must never reach the shipped tree.
Found: `scripts/release-staging/public-top-level-allowlist.txt` is a
positive allowlist and `examples` is on it. Nothing in the agent docs
says "examples/ is public"; an agent authoring a private project inside
the framework repo has no doc telling it which directories ship.
Did: asked for a ruling (lab/ vs notes/). Ruled 2026-10-22: neither — a
sibling repo, shiftlefter-proofs, with the pin runbook moved alongside.

## F2 — There is no relation between subjects

Needed: "alice owns this article; bob does not" as a declared fact.
Found: `glossary/subjects.edn` carries `:desc` and `:instances` only
(`examples.md` § subjects). No relation, no per-instance data, no link
from a subject instance to seeded state.
Did: wrote the relation in prose on the subject entry and let the seed
carry it (seed.sh registers alice/bob/mallory and assigns the articles);
scenarios exercise it by contrast (alice sees Edit Article, bob does not).

## F3 — Arrivals are two different declarations

Needed: "both arrival kinds declared" for a region.
Found: the direct route is an intent `:location {:web {:path "/x"}}`
(loader spec, `grammar.md` § Location slots); the nav affordance is just
an element binding on whichever intent owns the link. Nothing ties the two
together or names them "arrivals"; nothing checks that a region has both.
Did: declared both and wrote an `;; arrivals:` header line per intent with
the provenance (SELECTORS.md § Routes; header.component.html). Convention,
not schema.

## F4 — `:location` paths are literal; parametric routes have no spelling

Needed: `/article/:slug` and `/profile/:username` as regions.
Found: `:location/path` is a string starting with "/" (loader.clj);
region matching compares normalized paths (url_match.clj) — see entry
for what that means for a parametric route.
Did: closed by sl-ltlf. Article declares `/article/:slug` and Profile
`/profile/:username/*` (the bare profile and its `/favorites` tab are one
region: the splat takes zero or more segments); `should be on Article` /
`should be on Profile` now sit beside the literal `'/profile/alice'`
assertions that say WHICH profile. Navigation to either stays by
affordance — `opens the browser to Article` is a planning error naming
the intent file, since nothing in a step fills the slug (the capture-fed
spelling waits for the data plane, F6). A fixture can assemble the URL
programmatically (`intent.resolve/resolve-location-with-params`, values
inserted verbatim, no percent-encoding). Editor keeps `/editor` as its
region on purpose: "on Editor" means the blank form.

## F5 — Logged-in state has no shortcut

Needed: `:member/alice` scenarios to start authenticated.
Found: hooks run BEFORE capability provisioning (`hooks.md` § Execution
order), so a hook cannot touch the browser or set a token in it; costumes
are not documented in the agent docs as an authoring mechanism; setup.clj
is run-level. The only path is UI login steps.
Did: a Background with a fixed-text macro per instance
(`:member/alice logs in +`); the macro registry is fixed text, so one
macro per user (`examples.md` § Macro registry says so honestly).

## F6 — Seeded state cannot reach a step

Needed: the slug of alice's seeded article in a step (slugs carry a hash
suffix; `/article/How-to-train-your-dragon-7e5c5b7e`).
Found: `:start` returns `{:adapter-registry :stop}` only; no channel from
setup.clj to the scenario data plane. A hook `:before` can `:provides`
bindings, so setup.clj would have to write a file for a hook to read.
Did: reached articles through the affordance (click the preview) rather
than plumb slugs; noted the gap.

## F7 — Fault injection is not expressible

Needed: scenarios around the 33 hub specs then on record as failing
against the pair (a count withdrawn on 2026-11-18; see the paragraph
below).
Found: 20 of the 33 simulate server/network failure with Playwright route
interception. SL has no fault-injection step, hook or adapter option; a
scenario cannot say "when the API returns 500".
Did: scenarios for the 7 expressible ones (@blocked), @skip for the 6
pagination ones (seed size), coverage table for the 20.

Reworded 2026-12-09: this entry used to call the 33 "gaps", as if they were
the application's. They were not. The count came from a run of the hub's
suite pointed at the public demo API; in the mode the suite defines for a
pair like ours it fails one spec here, for a locator of its own
(`runs/2026-11-18-because-tags.md`, `runs/2026-11-18-null-fields.md`). The
friction stands: the suite's fault-injection tests cannot be written in SL.

## F8 — `localhost` means different things to curl and to the JVM

Needed: setup.clj to check that the Angular dev server answers.
Found: curl said 200; the JVM's HttpURLConnection said "Connection
refused". `lsof` settled it: `ng serve` and `nitro dev` bind `[::1]` ONLY;
the JVM resolves `localhost` to 127.0.0.1 first and stops there; curl
falls back to the other family silently. The first fix (probe 127.0.0.1)
was the story backwards and failed the same way.
The framework's own setup-error line was GOOD here — it printed the thrown
message verbatim, named the group, and said what it does and does not
clean up — so each miss was located in one read.
Did: setup.clj probes `[::1]`, `127.0.0.1`, `localhost` in turn and takes
the first that answers, for both ports. The browser's :base-url stays
`localhost:4200` (Chrome falls back like curl).

## F9 — A setup.clj compile error loses its cause

Needed: why setup.clj failed to load.
Found: the runner prints "Failed to load setup.clj: Syntax error compiling
. at (…:122:7)" and nothing else; the actual cause ("Unable to resolve
classname: ProcessHandle" — a `java.lang` class the script needs to
fully qualify) was one `.getCause` away and had to be dug out with a
load-file on the test classpath. Candidate bead: print the cause chain.
Did: qualified the class; moved on.

## F10 — Environment variables do not reach setup.clj under the warm daemon

Needed: `CONDUIT_SEED=/path sl run` to override a path in setup.clj.
Found: the override never arrived. `bin/sl` runs through the per-project
warm daemon, a JVM that keeps the environment it was started with; the
client's environment is not forwarded. Nothing in the setup.clj docs says
so, and the failure reads like a typo in the variable name.
Did: setup.clj resolves its paths from `*file*` (its own location at load
time) instead of cwd or env; env stays as a documented override for cold
(`sl run --no-daemon` / `SL_NO_DAEMON=1`, which bin/sl does document)
runs only. Candidate bead: forward the client env to the daemon per
dispatch, or print a one-line notice when the daemon serves a run whose
client env differs.

## F11 — An intent that owns a collection may bind nothing in XPath

Needed: text-anchored controls (Edit Article, Your Feed, Follow <name>)
on the same intents that own the card/comment collections.
Found at RUN time, not at load or dry-run: `:intent/element-binding-not-css`
— "must use a CSS :web binding because 'Home' declares nested collections
(nearest-enclosing-instance pruning needs CSS)". The agent docs mention
the CSS rule for boundaries (locators.md), not that it spreads to every
element of the intent. Dry-run bound all 31 scenarios green.
Did: split each region into an elements intent (Home, Profile, Article —
XPath allowed) and a sibling collection intent (Feed, ProfilePosts,
Comments). Addresses read fine (`Feed.previews[3].readMore`), but the
split is driven by an engine constraint, not by the domain. Candidate
bead: lint this at load time so dry-run catches it.

## F12 — Nothing waits unless you say so, and the SPA paints late

Needed: click a feed card right after opening Home; fill the editor right
after opening it; read a profile right after navigating to it.
Found: only `waits for …` and the bare `should see X` (visible frame) poll.
Mutations never retry (authoring.md says so — the rule is right), but
neither do the `with text`, `with value`, `with attribute` and `matching`
observations when the element is ABSENT: they throw element-not-found
at once. Conduit's feed also renders a "Loading articles..." `<div
class="article-preview">` first, so an early count reads 1 and an early
`[3]` reads out of range. Together these produced 14 of the first run's 22
failures.
Did: an explicit `waits for <content element>` after every navigation or
route-changing click, before the first act or typed observation; the
collection selectors exclude the placeholder (`.article-preview:has(
.preview-link)`). The login macro waits for the form and for the enabled
submit (Angular disables it until valid; a click on a disabled button is a
silent no-op and the macro then times out waiting for the member nav).
Candidate bead: let the typed observation frames poll for presence the way
the visible frame does — an absent element is the first thing a late
render looks like.

## F13 — You cannot count through an element; count through a collection

Needed: "there are 3 cards".
Found: `should see 3 Home.previewCards elements` with previewCards bound
to `.article-preview` fails: "matched 3 elements but no index was given —
add [n]". The count frame resolves the address as a single element first.
Did: `should see 3 Feed.previews elements` — the collection address
counts. Not written down anywhere I found; discovered by the error.

## F14 — Shared state across scenarios is the author's problem

Needed: feed indices that hold for the whole run.
Found: setup.clj resets per RUN; scenarios share the corpus. A scenario
that publishes shifts every later `[n]`; one that deletes removes it.
Did: every publishing scenario deletes what it made; toggles toggle back;
the owner-edit scenario changes a description nothing else reads. The
seed's order (newest first: Bob's first post, Dragons on a budget, How to
train your dragon) is written into the feature headers.

## F15 — `fills` appends; it does not replace

Needed: set the avatar URL in Settings a second time.
Found: the field read `…conduit-logo.svghttp://…conduit-logo.svg`. On the
WebDriver backend `fills` is send-keys into whatever is there; a form that
is prefilled (Settings is, from the current user) or that keeps a value
from an earlier scenario (F14) gets the text appended. The builtins doc
says "Enter text into an input field", which an author reads as "set".
Did: `clears X` before every `fills X with …` on prefilled forms. Candidate
bead: say "appends" in the verb description, or add a replace frame.

No longer true (ShiftLefter 0.5.8, sl-cjpk): `fills` REPLACES what the
field holds on both backends, and `types … into` is the verb that appends.
The `clears` before each `fills` in this project is now redundant and
harmless.

## F16 — Growing the fixture under scenarios that index into it

Needed: more than ten articles for our pagination scenarios (read at the
time as gaps in the application, which they were not:
`runs/2026-11-18-because-tags.md`), without touching
the thirty scenarios that address the seeded three by position
(`Feed.previews[3]` = the dragon article, everywhere).
Found: nothing in SL knows the seed; indices are the author's promise
(F14), and the feed sorts newest first, so anything seeded AFTER the
baseline lands at [1..n] and shifts every index. Nothing warns.
Did: seeded the corpus BEFORE the ruled seed, under its own non-subject
author, so it is older and sorts after the baseline; counts on page 1 that
used to say 3 now say 10 and lean on the title at [1] for their proof. The
`waits for N Collection[*]` frame carried the page transitions (the list
empties and refills on a page click; a count that polls is the only safe
wait across it) — the one wait frame F12 did not need and the one that
makes paging expressible at all. Candidate note for the corpus, not a
bead: "seed order is feed order; add fixtures at the OLD end."

## Dispositions — first pass (Chair + Tower, 2026-10-23)

Ruled from the log above, easy items first; the second pass covers what is
left. Bead ids live in the shiftlefter dev repo.

| Entry | Disposition | Where it went |
|---|---|---|
| F1 | closed — an artifact of how the session was started; the sibling repo settles it | — |
| F2 | 0.6, but registered on the denials work first so it is thought through there | sl-fjet, sl-49oy; 0.6 pre-groom (sl-5nb3) |
| F3 | not a bead; derived-denials vocabulary | sl-64yh groom |
| F4 | bead, 0.5.8 pullback-candidate (ruled 2026-10-23 second pass): parameter segments `:name` and a trailing splat in `:location :path`, segment-wise region match, assertion side only; navigation to an unfilled parametric region is a planning error until the data plane exists | sl-ltlf; author still completes the entry's measurement |
| F5 | skill corpus, both ways: "just log in every time" vs costumes (reliability unknown; maybe the user's call) | sl-4966 |
| F6 | 0.6 — the fixtures / data-plane channel from setup.clj | sl-5nb3 |
| F7 | 0.6 (ruled 2026-10-23 second pass): a labeled harness subject (`:harness/chaos`) with its own interface type and deterministic fault verbs as linear steps; classified as circumstance, never a user; adapter capability-gated (Playwright native, WebDriver later or denied at dry-run) | sl-5nb3 pre-groom |
| F8 | docs rider: probe both address families; a recipe or optional helper, never a default | rides sl-cqtk |
| F9 | bead, 0.5.8, Lane D | sl-csqs |
| F10 | bead, 0.5.8, groom first (env forwarding is small: an accessor, or the notice alone) | sl-cqtk |
| F11 | bead, 0.5.8, Chair sitting first on the rule itself; F13 bundled in | sl-8c3l |
| F12 | bead, 0.5.8, Chair review before planning; no sleeps in this project (setup.clj's poll interval only); Playwright auto-wait behavior of typed observations to verify | sl-k22l |
| F13 | skill corpus; also in the F11 sitting | sl-4966, sl-8c3l |
| F14 | skill corpus; probably permanently the author's problem, maybe 0.6 | sl-4966 |
| F15 | bead, 0.5.8, Chair reads first; backends already disagree (Playwright fill replaces, WebDriver send-keys appends) | sl-cjpk |
| F16 | nothing — SUT behavior; at most a corpus aside, "some SUTs sort newest-first" | sl-4966 (aside) |

Second pass (2026-10-23, same day): F4 and F7 ruled above. Nothing left on this log.

Closed by sl-8c3l (2026-11-13): F11 and F13. The CSS-only rule for elements
of a collection-owning intent was an artifact of how pruning was coded, not a
principle; the boundary is now a set of elements found with any locator kind,
so the Home/Feed and Profile/ProfilePosts splits are merged back
(`Home.previews`, `Profile.previews`). The count frames count what the
address matches, so `should see 10 Home.previews elements` needs no `[*]`.
The F12 half of the waits story closed with sl-k22l (runs/2026-11-13-fewer-waits.md).

## Stage 1.5 — the denials declarations (sl-49oy, 2026-11-03)

## F17 — Declaring denials: `expectations.edn` and the subject `:session`

Needed: the vertical denial expectations for Conduit (visitor at
Editor/Settings, member at Login/Register, the two member-only header
affordances absent for a visitor) and a session per subject type, so the
derived plan (`sl run --dry-run`, the "derived denials" block) could be
measured on a real app.
Found:
- `expectations.edn` is sibling-of-config, fixed name, no config key
  (`lifecycle.md` § plan; the setup.clj rule). Every defect names file and
  line, so the authoring loop is `sl run --dry-run` and read the error.
- The brief's "Conduit has one denial shape" was false. Probing the app in
  a headless browser before declaring — not the guard source alone — showed
  a logged-in member at /login or /register is NOT redirected: the guard
  returns a boolean, Angular cancels the navigation, the URL falls back to
  `/` and the outlet renders nothing. The declaration says what the app
  does, so there are two classes. Consequence for stage 2: Conduit now
  exercises `:class-mismatch` (groom ruling R5) — a redirect observed where
  the cancel was expected is a failure, not a pass.
- `:region-visible` wants a region that renders; the cancel renders nothing,
  so its signature is `{:url-not :region}` alone. The validator accepts it;
  whether "away from the region" is strong enough is the classifier's call.
- `:session {:auth {:macro "…"}}` names ONE macro by its fixed text, and this
  project's login macros are per-instance (F5), so the member type's recipe
  names alice. No instance-neutral spelling exists and `:session` rejects
  unknown keys (no `:as :alice`). Filed: sl-nmrc AC-E.
- The login macro expands into every member scenario as steps under
  `:member/alice` (`fills Login.email` and the rest), so the derived
  allowed set says the member ACTS at Login (102 touches) and the row
  `{:region "Login" :subject :member …}` is reported as a contradiction
  with the suite and planned as no cell. The row stays, loud: today's
  honest state. Filed: sl-nmrc AC-C — steps from the subject's declared
  `:session` recipe earn nothing, since identity is established BY the
  recipe; the row becomes a cell when that lands, without touching the file.
- The provenance of a macro-expanded touch prints the feature file with the
  macro step's line (`article.feature:16` is a different step). Filed:
  sl-nmrc AC-D.
- The bounds listed Comment, Page and Preview among "regions with no door":
  the planner's notion of a component is the intent's `:reusable` marker,
  which nothing I had read made me set. Set on the three card intents.
Did: `expectations.edn` with two classes and four rows; the two session
lines; `:reusable true` on the card intents; this entry. The plan view's
allowed block ran to 27,625 characters on this project — the length is
re-raised to the Chair on sl-49oy with options; the block is recorded in
`runs/2026-11-03-denials-plan.md`.

Closed 2026-11-13 (sl-xl0c, stage 2 sitting rulings S1–S5): who is allowed
is DECLARED, in a page-keyed `:allowed` section of the same file, and the
planner reads no scenario. The root of the contradiction was not the macro
but the frame: a scenario's subject label says who the agent is in the
world (`:member/alice` filling in the login form), not what the system
recognizes the session as (a guest until she is logged in). Reading labels
as policy mis-credited every login and would have mis-credited role
inclusion the same way. With five `:allowed` lines the Login/member row is
an ordinary check, every allowed pair is a check too, the warning is gone
and the block is 1,949 characters (`runs/2026-11-13-declared-allowed.md`).
The three stage 2 items filed above as sl-nmrc AC-C (recipe steps earn
nothing), AC-D (call-site citations) and AC-E (the per-instance recipe
template) are withdrawn with the derivation; `:session {:auth {:macro
":member/alice logs in"}}` stays as the type's recipe for stage 2's
provisioning.

## F18 — Handing an object's address to a second actor (sl-nmmz, 2026-11-17; relieved 2026-11-18)

Needed: ownership — alice makes an article, bob tries to edit it. Bob
needs the article's address, and the editor's (`/editor/<slug>`); slugs
carry a random hash suffix, so neither can be typed into the feature.
Found (sl-nmmz): four walls, in the order hit. (1) `captures` read an
element's VISIBLE TEXT only — not the page address, not an attribute such
as the Edit link's `href`. (2) A `{name}` token is a whole value; it cannot
be a part of a quoted address (`'/editor/{slug}'` is not a thing). (3)
`opens the browser to Article` is a planning error by design — nothing
fills the slug (F4). (4) A project's own step cannot be a DECLARED producer
of a `{name}`: the planner's producer check knows named groups in matcher
slots and hook `:provides`, nothing else. Did then: a hook that made the
article through the API as alice and handed both addresses down under
`:provides` — the object as fixture, the page probed.
Now (sl-rl57, sl-rwbb): wall (1) FELL. `captures the page address path
matching /(?<articleAddress>\/article\/.+)/` reads the address from the
browser alice is on, polls for a single-page app's late move, and its named
group is a declared producer like any capture's; `opens the browser to
{articleAddress}` plans clean with no hook. The feature is the plain story:
alice publishes through the page, captures the article's path the instant
the publish click returns, clicks Edit and captures the editor's path; bob
opens each. Walls (2), (3) and (4) REMAIN as stated — and the feature needed
none of them. (2) and (3) only arose from BUILDING an address out of a slug;
captured whole from the page where alice reaches it by affordance, the
editor address is never composed. (4) only arose because a project step was
the planned workaround for (1); with the built-in step as the producer it
does not come up. The hook that remains (`restore-alices-articles`) hands
the scenario nothing: its Before notes which articles alice has, its After
takes down whatever she published, pass or fail, so the seeded feed the
other features index into comes back (F14, F16). The object is now action,
not fixture. The planner wall (4) is still the strain contracts must
relieve: the object a contract provisions must be a declared producer of
its own addresses.

## F19 — A recorded "app defect" that was ours, twice (sl-uxa7, 2026-11-18)

Needed: say that emptying the avatar URL or the bio in Settings and saving
takes effect on the profile (the hub's null-fields specs).
Found (2026-10-22): both scenarios failed on the WebDriver backend with the
old value still on the profile; the hub's own suite was on record as
failing the same specs. Two independent signs, so they were tagged
`@blocked=null-fields.spec.ts` with a "REPRODUCED" comment and listed in
the README as defects of the app. Neither sign was what it looked like.
(1) Ours: `clears` on WebDriver was the driver's bare Element Clear, which
empties the field and fires `change` but no `input` event. The Settings
form is an Angular reactive form and updates its model on `input`, so the
form saved the old value. Nothing was typed after the clear, so nothing
else told it. On Playwright, `clears` fires `input`, and the same
scenarios passed: that disagreement (found 2026-11-18 by a Playwright pass
for sl-rwbb) is what exposed it. (2) The hub's: our run of the hub suite
had no `API_BASE`, so the specs made their user on the public demo API and
then looked for her on the local backend (`pin/README.md` § Correction).
Did: measured what the SERVER stored after each scenario on each backend,
by asking the API during the run, beside what the last step read; added a
third arm that empties the field with a real key press on WebDriver; ran
the hub's three specs with `API_BASE` set, through the API and through the
form. Every route says the app stores the empty value and shows the
default avatar and an empty bio. ShiftLefter's `clears` now uses real key
presses on WebDriver (0.5.8); the two scenarios are plain scenarios again.
`runs/2026-11-18-null-fields.md` has the tables.
The lesson for an author: before a red scenario is recorded as the app's
fault, check what the server holds (not what the page shows), and run it
on the second backend. A held "known defect" is a claim about someone
else's software; it needs more than our own tool agreeing with itself.

