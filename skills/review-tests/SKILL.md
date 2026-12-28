---
name: review-tests
description: Audit the tests for a scope I name and write the findings as a new checklist document in the backlog, for /craftstep:fix to work through. Never writes or repairs a test itself.
argument-hint: "what to review — e.g. the whole suite, tests/api, the auth flow, since main; blank asks"
allowed-tools: Read, Grep, Glob, Bash(git:*), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' *), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' *), Bash(backlog:*), Write, Edit, AskUserQuestion
disable-model-invocation: true
---

We are reviewing tests. Scope for this run (blank → step 1 settles it with me): $ARGUMENTS

The findings land on disk as one document, a test review: read by me, and worked through one
finding at a time by `/craftstep:fix`, in a later session that has no memory of this review.

**This skill writes one file: a new test review in the backlog.** It never touches other files,
`.claude/project.md` or CLAUDE.md. If the run turns up a fact worth recording,
propose it once you are done and let me apply it.

## The backlog

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' documents`

## The findings format

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' findings-format`

## How a review reads

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' review-pass`

## Step 0 — Load this project's conventions

Resolve each fact independently; the first source that settles it wins:

1. **The project's CLAUDE.md** — usually in context; read from disk if not (non-root packages
   in a monorepo).
2. **`.claude/project.md`**, sections `commands`, `tests`, `reuse`. A missing file,
   section or key are all normal.
3. **The repo itself** — manifest, runner and coverage config, CI workflows, test layout.

What each fact does here:

- **backlog** — where the review is written, and a folder the review set leaves out: already settled under
  **Where it is** above.
- **cli** — how the review is started, already settled under **How records are written** above.
- **tests** — the tiers, what belongs in each, file naming. Both the review set and the tier a
  missing test belongs in.
- **commands** — how each tier is run, for the enforcement lens. You never run them here.
- **reuse** — shared units, including fixture, factory and helper directories. Duplicated setup is
  a finding only when a reusable unit exists. Infer from where tests import their helpers.

List every fact in one short block, each with the source that settled it.

## Step 1 — Settle the scope, then print the review set

The set has two halves — the tests, and the code they are meant to cover; weak-test findings come
from the first, missing-test findings from the second. Turn the scope into both, as **The review
set** above says:

- **A test path or tier** ("tests/api", "the unit tests") — glob it; the covered code is what
  those tests import.
- **A code path or subsystem** ("src/payments", "the auth flow") — glob or grep it, then find its
  tests by the `tests` patterns anywhere in the tree, co-located ones included, matching on the
  symbols they import. List what you landed on, and say the attribution is your guess, not mine.
- **A range** ("since main", "this branch") — `git diff --stat <base>...HEAD`, split into changed
  tests and changed code. Changed code whose tests didn't move is the point of looking.
- **The whole suite** — every file matching the `tests` patterns, wherever it sits; the covered
  half is what those tests import. That bounds the missing-test lenses to code some test already
  reaches — say so, because a unit no test imports at all is exactly what they would otherwise
  be looking for.

Also in scope unless I say otherwise: runner and coverage config, the CI workflows that run tests,
shared fixtures and factories, and the summary or totals of any coverage report already in the
tree — never a full `lcov`, JSON or HTML report. Print all of it — both halves, config, total
lines, exclusions and why, and the commit or working-tree state under review. Then size it, as
above, both halves.

**In a range scope**, report only on tests the change added or modified, and on tests missing for
the code it changed; a weakness already there in a test the change didn't touch is not a finding.
A changed test file is read whole whatever its size, and counts in full — whether a test is sound
depends on setup elsewhere in its file. Existing tests of the changed code that the change didn't
touch are found by grep and read only as far as it takes to tell what they already cover.

## Step 2 — One pass, all lenses

Ground yourself first: read the runner config and the CI workflow that runs tests. Then walk the
set once, as **One pass, all lenses** above says.

**Is what's there sound** — `approach`, `weak test`, `remove/replace`:

1. **Shape and boundaries** — the balance of fast narrow tests against slow broad ones, and
   whether it fits this kind of system; a unit under test that was never defined; mocking
   third-party internals instead of an owned seam; tests that assert only their own mocks.
2. **Determinism** — wall-clock time, timezone, locale, unseeded randomness, real network, real
   filesystem, order dependence between tests, shared mutable state, `sleep` used as
   synchronisation, anything unsafe under the parallelism CI actually configures.
3. **Isolation and data** — state leaking between tests, a hand-maintained shared database,
   fixture sprawl, per-test setup cost that belongs to the suite.
4. **Assertion quality** — smoke-only tests that assert nothing capable of failing,
   over-specification that breaks on a harmless refactor, snapshots standing in for expectations,
   assertions on implementation where behaviour was the point.
5. **Enforcement** — which tiers actually gate a merge, and what coverage measures, excludes and
   enforces. Coverage is a signal, never a target: high coverage over weak assertions is the
   finding; a percentage is not.
6. **Readability** — names that state the behaviour, arrange/act/assert clarity, helper
   indirection deep enough to hide what is being asserted, duplication a `reuse` unit already
   covers. Test code is held to the standard of production code.

**What isn't there** — `missing test`, in risk order:

7. **Untested units** — exported functions, classes and modules in the covered code that no test
   reaches.
8. **Risk the suite doesn't reach** — critical paths (auth, permissions, money, migration,
   deletion, concurrency, retries, idempotency); failure paths (raised errors, timeouts, partial
   failure, rollback, malformed input, rate limits); boundaries (empty, null, zero, one, maximum,
   unicode, very large, duplicate, out-of-order).
9. **Seams** — API and DB schemas, message formats, external clients: a contract untested, or
    asserted only against a stub this repo also wrote.

For a missing test, the `path:line` a finding cites is the code that lacks one. Never invent a test
name, framework version or coverage number. A bug turned up in the code under test belongs to
`/craftstep:review-code`.

## Step 3 — Ask only what the repo can't answer

Test intent often isn't in the tests. Ask me in one round, only where the answer changes a
finding. If nothing is worth asking, skip this step.

## Step 4 — Write the findings document

Write the document, as **The document** above says, titled `Test review — <scope>`.

What is this review's own:

- **The order** — an `approach` finding that changes a convention comes before the tests that would
  be written under it.
- **One fix** — besides merging, split anything that would touch unrelated files. What this pass
  saw also includes which scenarios matter; the test code is the fixer's.
- **The header** — `# Test review — <scope> · <commit, or working tree> · <date>`, then the scope,
  the exclusions and why, counts by severity and by category, and any step 3 question I left
  unanswered.
- **Category** — `approach`, `missing test`, `weak test` or `remove/replace`.
- **`Tier`**, a field of its own, before `Sites` — the tier from `tests` this belongs in.
- **Sites** — for a missing test, the code that has none.
- **What's wrong** — the suite as it stands today; for a missing test, the behaviour that ships with
  nothing watching it. **Why it matters** — the bug that ships undetected, the flake that costs a
  rerun and the trust that goes with it, the refactor this makes unsafe.
- **Direction** — for a missing test: the scenarios to cover and the behaviour each must show, and
  the fixtures, factories and helpers to build on, by path. Otherwise: what replaces what's there,
  and the tests it must stay consistent with. Never the test code.
- **Check first** — for a missing test, a test elsewhere in the tree that may already cover it; for
  determinism, a setup file the runner loads that may already fake time or seed randomness.

## Step 5 — Report

In chat, under 200 words: the document's ID and path, counts by severity and category, the three
findings to fix first and why those, anything left unreviewed or dropped as infeasible, any fact in
`.claude/project.md` or CLAUDE.md worth adding, changing or removing — one this run found missing,
wrong or out of date — and confirmation that nothing besides the new document was touched.
