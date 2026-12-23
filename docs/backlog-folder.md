# The backlog folder

Every file a skill hands to a later run lives in one folder, in
[Backlog.md](https://github.com/MrLesk/Backlog.md)'s file format, which is why
a [board](backlog-board.md) can show it all. The skills write those files
themselves, or partly through Backlog.md's CLI where it is installed — see
[How the skills use the CLI](backlog-board.md#how-the-skills-use-the-cli).

## Where it is

Each skill settles the folder as it starts, and says which it is and why. It
takes the first of:

1. the [`backlog`](configuration.md#projectmd) section of `.claude/project.md`;
2. the folder Backlog.md itself uses — the one a root `backlog.config.yml`
   names as `backlog_directory`, else a `backlog/` or `.backlog/` with a
   `config.yml`;
3. a `backlog/` or `.backlog/` the skills already wrote to;
4. a new `backlog/`, created by the first skill that writes to it.

A `backlog/` that holds none of that is taken for someone else's, and the skill
asks you for the path.

The folder is a craftstep setting, so it should be set in `.claude/project.md`
or in Backlog.md's config rather than in your `CLAUDE.md`: the skills don't look
for it there.

If you use the [board](backlog-board.md), prefer Backlog.md's config. A folder
that only `.claude/project.md` names is one the board doesn't show, and the
skills then edit its files rather than use the CLI.

## What it holds

| Path | What |
|---|---|
| `tasks/`, `drafts/` | [backlog entries](#entries) |
| `docs/findings/` | findings documents: code reviews, test reviews, bug findings |
| `docs/spikes/` | spike reports |
| `decisions/` | decision records, unless your repo keeps them elsewhere — see [`decisions`](configuration.md#projectmd) |
| `archive/`, `completed/` | what you archived; `completed/` holds entries archived in `Done` |

Documents are Backlog.md documents, `doc-7 - Code-review-src-api.md`; decision
records are Backlog.md decisions, `decision-3 - Pdf-rendering.md`. The skills
put the ID in the names of the files they write; the board names a new file
after its title alone. Either way, the ID that counts is the `id` in the
front matter. Nothing leaves the folder until you archive or delete it. A spike report has served its
purpose once the design or spec it fed is written.

### Archived content

Skills never change, add or remove a file in `archive/` or `completed/`; only
`/craftstep:backlog archive` moves one in, when you tell it to. They don't read
what an archived file says either.

**Don't archive a decision record the code cites.** Decision records are
the one thing code comments may cite, and the skills look a record up by ID
only in `decisions/`, so archiving one leaves those references pointing at
nothing. To retire a decision, set its `status` to `superseded`, or write a
record that supersedes it, and leave it where it is.

## Entries

Each entry is one file, `task-12 - Export-invoices-as-PDF.md`: front matter,
then its text under `## Description`. Its `status` is its column on the board:

| Status | The entry |
|---|---|
| — (in `drafts/`) | is still being clarified |
| `Needs design` | needs its approach chosen in a decision record |
| `Later` | has its approach settled, but isn't to get its spec yet |
| `To Do` | is ready for a spec |
| `In Progress` | holds its spec and its implementation log |
| `Done` | is closed; spec and log stay in it as the record |

Besides Backlog.md's own fields, the skills use:

| Field | Holds |
|---|---|
| `ordinal` | the entry's priority in its column; lower numbers come first (entries without one come last) |
| `labels` | `slice` on an entry cut from a feature at wrap-up; the other labels are yours |
| `dependencies` | IDs of entries that have to be done first; a dependency on code goes into the description |
| `documentation` | its decision record's path |

### An entry with a spec

An entry with a spec holds its spec and log in the sections the board shows on a
task page:

| Section | Holds |
|---|---|
| Description | where the entry came from, then the spec's feature: what is being built, and the requirements. It replaces the request the entry held before it got its spec |
| Acceptance Criteria | the spec's checkable statements of done, ticked as they are proven |
| Implementation Plan | the rest of the spec: approach, rejected alternatives, work items, tests, docs, reuse, deferred slices, and where the spec may be wrong |
| Implementation Notes | the implementation log: the decisions you took, what the runs found, where the last one stopped |
| Final Summary | once wrapped up: what was built, dropped and parked |

## What to commit

What gets committed is your call. A reasonable start is to commit the backlog
folder and ignore the working documents in it — in the repo's `.gitignore`:

```gitignore
backlog/docs/findings/
backlog/docs/spikes/
```

Entries, specs, logs and decision records then travel with the code: an entry
given its spec on a feature branch is there for `/craftstep:implement` in any
worktree, and stays off `main` until the branch is merged. Remove a line to
share more — committed findings let a teammate run `/craftstep:fix` on your
review.

**The catch: ignored files exist only in the checkout that wrote them.** A
fresh clone, another machine or a second git worktree doesn't have them, so
findings written in one worktree aren't there for `/craftstep:fix` in another.
If you split that work across worktrees or machines, commit the documents you
hand over, or copy them across.
