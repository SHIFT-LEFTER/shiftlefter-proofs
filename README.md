# shiftlefter-proofs

ShiftLefter projects written against applications we did not write, kept
with the dated records of what happened when we ran them.

The framework is in the
[shiftlefter](https://github.com/shift-lefter/shiftlefter) repository, and
so is its changelog. This repository holds only projects that use it.

There is one project so far, against one application: Conduit. One
application shows that a thing can be done once. It says nothing about
applications in general, and nothing here claims otherwise.

## Layout

| Directory | Application | Status |
|---|---|---|
| `conduit/` | Conduit, the demo application of the RealWorld project: an Angular frontend and a Nitro/Prisma backend, pinned as a pair | Measured. Records in `conduit/runs/` |

Inside a project directory:

| Path | What it is |
|---|---|
| `sl/` | The ShiftLefter project: glossary, intents, features, macros, hooks, `setup.clj`, and the declaration of who may reach what |
| `pin/` | Which commits of the application we run, and how to start, reset and seed it |
| `runs/` | One dated record per run: the build, the command, the tallies |
| `FRICTION.md` | What the framework made hard while the project was written |

Records are not rewritten. A correction is a dated note in the record or a
later record that names the one it corrects.

## Reading the records

The records were written for the people doing the work, and they are
published as written. They use the framework project's working vocabulary,
which its README explains under
[How this project is built](https://github.com/shift-lefter/shiftlefter#how-this-project-is-built).
A role name such as Chair or Tower names a job on that project. An id such
as `sl-c809` cites an entry in its tracker, which is private: treat it as a
citation, not a link. Numbers prefixed S, R, U or P are design rulings and
review pins in the same private record. A path that names a framework
checkout, in a command or a provenance table, is a development checkout of
the framework at the commit the record gives.

## The application

Conduit is somebody else's. The frontend, the backend and the shared
end-to-end suite are three repositories of the `realworld-apps`
organization, cloned and pinned at the commits in
[`conduit/pin/README.md`](conduit/pin/README.md). We did not fork them and
none of their source is in this repository. The one change we make is a
single line that points the frontend at the local backend. It is left
uncommitted in the clone, and the pin notes show the diff.

Conduit's own shared end-to-end suite, run against the same pinned pair in
the mode it defines for a frontend and backend wired together: 73 passed, 1
failed, 49 skipped by the suite's own gates
([record](conduit/runs/2026-11-18-because-tags.md)). The one failure is a
locator in the suite that matches two links. The suite was taken twice more
on 2026-12-09. One take gave the same figure. In the other, one test failed
its first attempt and passed on the suite's own retry
([record](conduit/runs/2026-12-09-release-0.5.8.md), which shows both).

## What was shown

Every number below is a record's, not this page's, and every one was taken
on the released ShiftLefter 0.5.8. Follow the link for the build, the
command and the full output.

- **The project runs.** 37 scenarios over Conduit's pages, 37 passed, on
  each of the two browser backends, WebDriver and Playwright
  ([record](conduit/runs/2026-12-09-release-0.5.8.md), runs 1 and 3).

- **Derived denials.** The project declares who may reach each page and
  control ([`conduit/sl/expectations.edn`](conduit/sl/expectations.edn)).
  ShiftLefter derives every denial from that and checks each one in a real
  browser, once as a visitor and once as a logged-in member. In the words
  of the record that first showed it:

  > Demonstrated on a pre-existing application we did not write (Conduit): 4
  > page denials and 2 control denials, and a deliberately removed route
  > guard was caught.

  The guard was the one on the new-article route. We removed it in the
  pinned frontend, locally and uncommitted. The run went red, exit 1, and
  named the check: a visitor let in to the editor. Then we put the guard
  back and showed it back. The released 0.5.8 gives the same numbers
  ([record](conduit/runs/2026-12-09-release-0.5.8.md), runs 1 and 4; first shown in the
  [acceptance record](conduit/runs/2026-11-15-acceptance.md)).

- **A stopped application is not a denial.** With the frontend stopped,
  no check gets an answer: each one reads as unobserved or is not run.
  Nothing is counted as a denial and nothing as a failed check, and the run
  exits 4, which is neither a pass nor a fail (same record, run 6). A page
  that never answered did not refuse anybody.

- **Ownership, written by hand.** One feature in which one member publishes
  an article and a second member is offered no way to edit it through the
  page. It is one of the 37 scenarios above, so it passes on both backends.
  Nothing derives this check. We wrote it, and its own
  [record](conduit/runs/2026-11-18-ownership-plain.md) says how deep it
  goes.

## What was not shown

- **Breadth.** One application. It has two kinds of user, a visitor and a
  member, and refuses in two ways, a redirect and a canceled navigation.
  Every other shape exists only in the fixture bundled with the framework.

- **A defect found in Conduit.** The route guard was missing because we
  removed it, to see whether the run would notice. No run here found a
  fault in Conduit's access rules that we did not plant.

- **Anything below the page.** The scope of derived denials, as every
  report states it:

  > Page and control level. It shows what the page offers each user, not
  > what the server would do if asked. It does not yet test whether one user
  > can reach another user's data, and it does not test the API.

  Conduit's backend has its own refusal for a member who tries to change
  another member's article. No run here exercises it.

- **An independent run.** The project was written and run by the authors of
  ShiftLefter, with the framework's source open beside them. The pins,
  commands and records are here so that somebody else can run it.

The framework's own statement of what derived denials do and do not show is
the last section of
[its documentation page](https://github.com/shift-lefter/shiftlefter/blob/main/docs/derived-denials.md).

## Framework version

The Conduit project runs on the released ShiftLefter 0.5.8, the artifact on
the GitHub Release, not a development build. None of the framework is
committed here. The framework's public install command, given
`--version 0.5.8`, fetches the release into `conduit/sl/`, and the project
runs with `sl/sl run`. [`conduit/README.md`](conduit/README.md), § Run, has
the command and the checksums.

Beyond that a reader needs Java 21 or later, Chrome and a matching
ChromeDriver. The Playwright backend is optional and needs three more jars.
The framework's
[install guide](https://github.com/shift-lefter/shiftlefter/blob/main/docs/INSTALL-TIERS.md)
names them.

The record of the project on the release is
[`conduit/runs/2026-12-09-release-0.5.8.md`](conduit/runs/2026-12-09-release-0.5.8.md).
The earlier records were made on development builds while 0.5.8 was being
written, and each one's provenance table names its build. The new record
ends with a table that sets every number beside the earlier ones.

## Running it

Two steps, each with its own page: start the pinned application
([`conduit/pin/README.md`](conduit/pin/README.md)), then run the project
([`conduit/README.md`](conduit/README.md), § Run). The project's setup
resets and seeds the backend on every run, so a run starts from the same
data each time.

The recipes assume the three Conduit clones sit under `~/dev`, which is
where ours are. If yours are elsewhere, set `CONDUIT_NITRO_DIR` for the
project's setup, and `CONDUIT_ANGULAR_DIR` and `CONDUIT_HUB_DIR` for the run
of Conduit's own suite, and change the `cd` in the commands you type.

## License

Our files are under the MIT license ([`LICENSE`](LICENSE)).

## Third-party software

Conduit is not ours and is not redistributed here. The project runs against
three repositories of the `realworld-apps` organization:
`angular-realworld-example-app`, `nitro-prisma-zod-realworld-example-app`
and `realworld`. All three are under the MIT license, copyright Thinkster
and c4ffein. They are cloned and pinned by commit
([`conduit/pin/README.md`](conduit/pin/README.md)), and they stay in their
own repositories under their own license.
