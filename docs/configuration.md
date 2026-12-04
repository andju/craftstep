# Configuration

Where the skills get their repo-specific facts from. Where they write their
own files is covered in [Working files](working-files.md).

## Project facts

Skills need a handful of repo-specific facts that they would otherwise have
to guess at or ask you about. For any one fact, a skill takes the first of
three sources that settles it: the repo's own `CLAUDE.md`, then
`.claude/project.md`, then inference from the repo itself — and it says which
facts were inferred.

Put a fact in `CLAUDE.md` when every session should have it in context anyway;
put it in `.claude/project.md` when only the skill that asks for it needs it — that
file is read on demand, so facts parked there cost no context in sessions where no
skill runs.

`/craftstep:setup` drafts `.claude/project.md` for you — see
[Setup](steps.md#setup).

## project.md

The schema is organized into sections, each covering one category of
repo-specific fact. Any section, or the file itself, may be absent. **Skip any
section whose content your `CLAUDE.md` already describes** — a second copy is
one more thing to keep current.

````markdown

## plans

`docs/specs/current.md`

After wrap-up: move to `docs/specs/archive/`

<!-- A single file: skills work one spec at a time.
     Defaults to `.craftstep/spec.md` when unset.
     `After wrap-up:` is what `/craftstep:wrap-up` recommends doing with the
     spec once the feature is closed out: `delete`, `leave`, or
     `move to <folder>`. It still asks first. Defaults to `delete` when
     unset. `/craftstep:implement` keeps its log beside the spec, the path
     with `.md` replaced by `.log.md`; wrap-up treats it the same way. -->

## backlog

`docs/backlog/`

<!-- A folder in Backlog.md's file format: work agreed but not yet
     specified, one file per entry. Written by `/craftstep:wrap-up` and
     `/craftstep:backlog`, read by `/craftstep:plan next`.
     `/craftstep:design-solution` started from an entry links the record
     into it and moves it to `Ready`. Defaults to `.craftstep/backlog/` when
     unset. See Working files for the format, Backlog board for the
     optional board. -->

## decisions

`docs/architecture/decisions/`

<!-- Where design and decision records live. Never inside `.craftstep/`.
     Defaults to `docs/architecture/decisions/` when unset. -->

## commands

```bash
npm test         # test
npm run lint     # lint
npm run build    # build
```

## tests

- Named `*.test.ts`, wherever they sit — pure logic, no I/O, no framework mounting
- `tests/integration` — crosses a real boundary (db, filesystem, HTTP client)
- `tests/e2e` — drives the app through the browser; expensive, keep the count low

<!-- Two halves: the tiers, and how test files are named. The latter is important
     to identify co-located tests. Information is maintained to avoid expensive
     discovery. -->

## docs

- `docs/user/` — user-facing.
- `docs/internal/` is not user-facing; changes there don't count as
  documentation for this checklist.

<!-- Set to `none` for projects with no user-facing docs. -->

## reuse

- `src/lib/components/` — shared UI components
- `src/lib/hooks/` — shared stateful logic
- `src/lib/api/` — service clients; never call fetch directly from a component
- `tests/fixtures/` — shared fixtures and factories; new test setup builds on these

<!-- Shared test fixtures, factories and helpers belong here too. -->
````
