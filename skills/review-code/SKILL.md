---
name: review-code
description: Review a scope I name — uncommitted changes, a folder, a branch — and write the findings as a new checklist document in the backlog, for /craftstep:fix to work through. Never fixes what it finds and excludes tests.
argument-hint: "what to review — e.g. uncommitted changes, src/api, since main; blank asks"
allowed-tools: Read, Grep, Glob, Bash(git:*), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' *), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' *), Bash(backlog:*), Write, Edit, AskUserQuestion
disable-model-invocation: true
---

We are reviewing code. Scope for this run (blank → step 1 settles it with me): $ARGUMENTS

The findings land on disk as one document, a code review: read by me, and worked through one
finding at a time by `/craftstep:fix`, in a later session that has no memory of this review.

**This skill writes one file: a new code review in the backlog.** It never touches other files,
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
2. **`.claude/project.md`**, sections `commands`, `tests`, `docs`, `reuse`. A missing
   file, section or key are all normal.
3. **The repo itself** — manifest, CI, lint/formatter/type config, test and docs layout.

What each fact does here:

- **backlog** — where the review is written, and a folder the review set leaves out: already settled under
  **Where it is** above.
- **cli** — how the review is started, already settled under **How records are written** above.
- **commands** — lint, formatter, types; their config sets the standards step 2 reviews against.
- **tests** — how to identify test files, that drop out of the review set wherever they sit.
- **docs** — which docs are user-facing, for findings about docs the code has outgrown. If none
  are, the project has no user docs.
- **reuse** — directories of shared units. Duplication is a finding only when something reusable
  already exists — check here — or when both copies sit in the review set.

List every fact in one short block, each with the source that settled it.

## Step 1 — Settle the scope, then print the review set

Turn the scope into the review set, as **The review set** above says:

- **Working tree** ("uncommitted", "staged", "what I just wrote") — `git status --porcelain`, plus
  `git diff --stat` and `git diff --cached --stat`.
- **A range** ("since main", "this branch", "the last three commits") —
  `git diff --stat <base>...HEAD`. For either diff scope this is the list and its size only; step 2
  reads the diff itself, per file.
- **A path** — glob it, directories included.
- **A subsystem in prose** ("the auth flow") — grep its entry points, follow imports one level,
  list what you landed on, and say the boundary is your guess, not mine.

Remove **test files, matched by the `tests` patterns anywhere in the tree**, fixtures, test
factories, mocks and snapshots. Print the set: file count, total lines, exclusions and why, and the
commit or working-tree state under review. Then size it, as above.

In a diff scope, report only what the change introduced or broke.

## Step 2 — One pass, all lenses

Ground yourself first: Read the lint, formatter and type config `commands` points at, for the
standards this project set. Don't hunt for violations the linter reports by itself; what it can't
flag is an inline suppression, so judge whether each one is justified.

Then walk the set once, as **One pass, all lenses** above says. The lenses, in priority order,
which is also how findings rank:

1. **Correctness** —  logic errors, wrong operators and boundaries, unhandled null, stale or
   shared-mutable state, unawaited or mis-sequenced async, races, swallowed exceptions, missing
   timeouts, resources not released on error paths, broken assumptions about where code runs
   (server vs client, build vs request, before vs after hydration).
2. **Performance** — repeated work in a hot path, unoptimized loops/data structures, sequential
   awaits that could be concurrent, N+1 and unbounded loads, missing memoization where the mechanism
   is visible, work on the wrong side of a boundary.
3. **Security** — Not a security audit — only the severe: unvalidated input, exposed or
   hardcoded secrets, an entry point missing an authorization check, path traversal, unsafe
   deserialization, permissive CORS.
4. **Maintainability** — duplicated logic (a `reuse` unit already covers it, or both copies sit in
   the review set), dead code, magic values, escape-hatch types (`any` and equivalents, unchecked
   casts), needless complexity (nesting an early return would flatten, an abstraction, wrapper or
   option with one use, hand-rolled code the stdlib or framework provides, handling for a state
   that can't occur), names that mislead about what a unit does or holds, poor separation of
   concerns, inconsistent patterns across similar files, units too large or entangled to test.
   A simplicity or naming finding must name the simpler form in one sentence and preserve
   behaviour; taste alone is not a finding. Never above medium severity.
5. **Architecture** — coupling that shouldn't exist, misuse of the framework's own conventions,
   business logic in a layer that shouldn't hold it.
6. **Documentation and standards** — missing or wrong doc comments, user-facing docs (per `docs`)
   the code has outgrown (grep the `docs` paths for the public names the scope changes or exposes,
   and read only the hits), violations of the language's accepted conventions, inline
   suppressions of a configured rule that aren't justified.

## Step 3 — Write the findings document

Write the document, as **The document** above says, titled `Code review — <scope>`.

What is this review's own:

- **The header** — `# Code review — <scope> · <commit, or working tree> · <date>`, then the scope,
  the exclusions and why, and counts by severity and by category.
- **Category** — `correctness`, `performance`, `security`, `maintainability`, `architecture` or
  `documentation`.
- **What's wrong** — the behaviour today; for wrong behaviour, its failing case, as the format
  above asks. **Why it matters** — the bug that fires, the cost paid,
  the change this makes harder.
- **Direction** — in a sentence or two: the unit to route the fix through, the `reuse` unit that
  already covers it, the adjacent change it must stay consistent with.
- **Check first** — the caller that may already validate, the guard, the type, the config.

## Step 4 — Report

In chat, under 200 words: the document's ID and path, counts by severity, the three findings to
fix first and why those,
anything the scope left unreviewed, and any fact in `.claude/project.md` or CLAUDE.md worth
adding, changing or removing — one this run found missing, wrong or out of date.
