# Working files

The skills hand over to each other through files, not a context window. They
write those files into `.craftstep/` at the repo root:

| File | Written by | Lifetime |
|---|---|---|
| `spec.md` | `/craftstep:plan` | one feature — until wrap-up |
| `spec.log.md` | `/craftstep:implement` | goes wherever the spec goes |
| `backlog.md` | `/craftstep:wrap-up`, `/craftstep:backlog`; `/craftstep:design-solution` links its record into an entry | across features — until it's empty |
| `code-findings.md`, `test-findings.md` | the reviews | until the findings are worked off |
| `bug-findings.md` | `/craftstep:diagnose` | until the bugs are fixed |
| `spike-<slug>.md` | `/craftstep:spike` | until the design or spec it fed is written |

The spec and the backlog can live elsewhere — see
[`plans` and `backlog`](configuration.md#projectmd); the log follows the spec.
Decision records are never written here: they go under
[`decisions`](configuration.md#projectmd), with your docs.

## What to commit

What gets committed is your call. A reasonable start is a `.craftstep/.gitignore`
that ignores everything but the backlog — the one file meant to last — and itself:

```gitignore
*
!.gitignore
!backlog.md
```

Remove a line, or the whole file, to share more — committed findings let a
teammate run `/craftstep:fix` on your review.

**The catch: ignored files exist only in the checkout that wrote them.** A fresh
clone, another machine or a second git worktree doesn't have them, so a spec
written in one worktree isn't there for `/craftstep:implement` in another, and
the same goes for findings and `/craftstep:fix`. If you split a feature across
worktrees or machines, commit the files you hand over (on a feature branch,
they stay off `main`), or copy them across.
