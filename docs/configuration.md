# Configuration

Where the skills get their repo-specific facts from. Where they write their
own files is covered in [The backlog folder](backlog-folder.md).

## Project facts

Skills need a handful of repo-specific facts that they would otherwise have
to guess at or ask you about. For any one fact, a skill takes the first of
three sources that settles it: the repo's own `CLAUDE.md`, then
`.claude/project.md`, then inference from the repo itself — and it says which
facts were inferred.

`backlog`, where the skills keep their files, is a craftstep setting, so it
should go in `.claude/project.md` or in Backlog.md's own config rather than in
`CLAUDE.md`. See [Where it is](backlog-folder.md#where-it-is).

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

## backlog

`project/backlog/`

<!-- A folder in Backlog.md's file format, holding every file the skills
     hand over: entries (an entry in In Progress holds its spec and
     implementation log), findings documents, spike reports, and decision
     records unless `decisions` points elsewhere. Set it only where the
     skills would find the wrong folder; unset, they find it as Backlog.md
     does and fall back to `backlog/`. With the board, set the folder in
     Backlog.md's config instead. See The backlog folder for what it
     holds, Backlog board for the optional board. -->

## decisions

`docs/architecture/decisions/`

<!-- Where design and decision records live. Unset, an existing folder of
     records is kept; with none, records go to the backlog's `decisions/`,
     where the board shows them. -->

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
