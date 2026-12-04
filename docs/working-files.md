# Working files

The skills hand over to each other through files, not a context window. They
write those files into `.craftstep/` at the repo root:

| File | Written by | Lifetime |
|---|---|---|
| `spec.md` | `/craftstep:plan` | one feature — until wrap-up |
| `spec.log.md` | `/craftstep:implement` | goes wherever the spec goes |
| `backlog/` | `/craftstep:wrap-up`, `/craftstep:backlog`; `/craftstep:design-solution` links its record into an entry | across features — for as long as you keep entries in it |
| `code-findings.md`, `test-findings.md` | the reviews | until the findings are worked off |
| `bug-findings.md` | `/craftstep:diagnose` | until the bugs are fixed |
| `spike-<slug>.md` | `/craftstep:spike` | until the design or spec it fed is written |

The spec and the backlog can live elsewhere — see
[`plans` and `backlog`](configuration.md#projectmd); the log follows the spec.
Decision records are never written here: they go under
[`decisions`](configuration.md#projectmd), with your docs.

## The backlog

The backlog is a folder in the file format of
[Backlog.md](https://github.com/MrLesk/Backlog.md), so you can manage it on a
kanban board. The board is optional: the skills read and write the files
directly and never need the Backlog.md CLI.

| Where | What | Column on the board |
|---|---|---|
| `drafts/` | entries you're still clarifying — never planned | — (the Drafts page) |
| `tasks/`, `status: Needs design` | the approach still has to be chosen in a decision record | `Needs design` |
| `tasks/`, `status: Later` | the approach is settled, but it isn't to be planned yet; `plan next` passes it over. A deferred entry that still needs design stays in `Needs design` | `Later` |
| `tasks/`, `status: Ready` | ready to plan; `/craftstep:plan next` takes the first whose dependencies are done | `Ready` |
| `tasks/`, `status: Done` | closed; wrap-up marks an entry done instead of deleting it, and parks anything left of it as new entries | `Done` |

Each entry is one file, `task-12 - Export-invoices-as-PDF.md`, with its facts
in the front matter and its text under `## Description`:

| Field | Holds |
|---|---|
| `id`, `title` | `TASK-12`, the entry's title. Skills accept either. |
| `status` | its column |
| `ordinal` | its place in the column — lowest first; dragging a card on the board changes it |
| `milestone` | the feature `/craftstep:wrap-up` cut it from; none for entries added by hand |
| `dependencies` | IDs of entries that have to be done first; a dependency on code goes into the description |
| `documentation` | the decision record's path |
| `created_date` | when it was parked |

Fields the skills don't use — `priority`, `labels`, acceptance criteria — are
yours; the skills leave them alone. Entries in `Done` stay until you archive them.

To manage the backlog on a kanban board, see [Backlog board](backlog-board.md).

## What to commit

What gets committed is your call. A reasonable start is a `.craftstep/.gitignore`
that ignores everything but the backlog — the one file meant to last — and itself:

```gitignore
*
!.gitignore
!backlog/
!backlog/**
```

Remove a line, or the whole file, to share more — committed findings let a
teammate run `/craftstep:fix` on your review.

**The catch: ignored files exist only in the checkout that wrote them.** A fresh
clone, another machine or a second git worktree doesn't have them, so a spec
written in one worktree isn't there for `/craftstep:implement` in another, and
the same goes for findings and `/craftstep:fix`. If you split a feature across
worktrees or machines, commit the files you hand over (on a feature branch,
they stay off `main`), or copy them across.
