# craftstep

Claude Code plugin with single-step skills for design, implementation, and
review. Run each one when you reach that step; it writes its output to disk and
hands control back. What the skills record about your work is plain Markdown in
[Backlog.md](#works-with-backlogmd)'s file format, so you can also follow it on
a kanban board.

The goal is to keep the developer in control of the process, with room to
course-correct early rather than after a large diff has already landed. The
skills are invoked, never triggered, so how much process a change gets is
your call.

The plugin is intended for small to medium-sized projects maintained by single
developers or small teams. For more complex setups or full automation, an
[alternative framework](docs/alternatives.md) might work better.

## Skills

Each skill is invoked as `/craftstep:<name>`.

| Skill | Leaves on disk | Recommended model |
|---|---|---|
| [`setup`](docs/steps.md#setup) | `.claude/project.md`, for all other skills | Haiku |
| [`design-solution <problem>`](docs/steps.md#design-solution) | a decision record, for `spec` | Opus, or Fable for a one-way door (xhigh) |
| [`spike <question>`](docs/steps.md#spike) | a spike report, for `design-solution` or `spec` | Sonnet, or Opus (medium) |
| [`spec <feature>`](docs/steps.md#spec) | a spec in the feature's backlog entry, for `implement` | Opus (xhigh) |
| [`implement`](docs/steps.md#implement) | code gated and checked against the spec; a log of what you decided in the entry, for `wrap-up` | Opus (high–xhigh) |
| [`review-code <scope>`](docs/steps.md#review-code-and-tests) | a checklist of findings, for `fix` | Opus (xhigh) |
| [`review-tests <scope>`](docs/steps.md#review-code-and-tests) | a checklist of findings, for `fix` | Opus (xhigh–max) |
| [`fix [finding]`](docs/steps.md#fix) | the fix, ticked off in the checklist | Opus (high) |
| [`wrap-up`](docs/steps.md#wrap-up) | deferred work in the backlog, for `spec`; the entry closed; a commit message | Sonnet |
| [`backlog add\|move\|archive\|drop`](docs/steps.md#backlog) | an entry in the backlog, for `spec` or `design-solution` | Sonnet |
| [`diagnose <symptom>`](docs/steps.md#diagnose) | a finding, for `fix` | Opus (high–xhigh) |

`implement` and `fix` hand their larger edits to a subagent on the `sonnet`
alias; the model above is for your session. Line-ups change faster than the
demands of a step do, so [the step details](docs/steps.md) also say what each
step needs from a model — that part still tells you what to pick when the
recommendation dates.

## Installation

> [!WARNING]
> craftstep is under development, and any release might bring breaking changes.
> Check the [release notes](https://github.com/andju/craftstep/releases) before
> you update.

craftstep is installed from its [GitHub repository](https://github.com/andju/craftstep),
which doubles as a plugin marketplace named `craftstep`.

### Claude Code (CLI)

Add the marketplace and install the plugin:

```
/plugin marketplace add andju/craftstep
/plugin install craftstep@craftstep
```

To update, run `/plugin marketplace update craftstep`.

### Claude Code for Visual Studio Code

1. Type `/plugins` in the prompt box to open **Manage plugins**.
2. In the **Marketplaces** tab, add `andju/craftstep`.
3. In the **Plugins** tab, click **Install** on `craftstep` and choose the scope:
   for you (all projects), for the project, or locally.
4. If asked, restart Claude to apply the plugin changes.

### Optional: describe your project

```
/craftstep:setup
```

drafts a `.claude/project.md` with the facts the skills would otherwise infer —
test commands, test layout, where decision records go — and asks you to accept each one.
Skip it and the skills infer those facts and print them before acting on them.
See [Configuration](docs/configuration.md).

## How to use it

Pick the path that fits the change:

| The change | What to run |
|---|---|
| **Small** — a typo, a rename, a version bump: the *what* and the *how* are settled | nothing — prompt directly |
| **Feature** — the everyday case: worth a spec and a review, with the approach clear | [the feature path](#a-feature-end-to-end) |
| **Complex feature** — the approach itself is open, or expensive to reverse | `design-solution`, with `spike` for what only running code answers; then the feature path |
| **Bug** — you don't know the cause | `diagnose`, then `fix` |
| **Next from the backlog** | `spec next`, then the feature path |
| **Park a feature for later** | `backlog add` |

Every step hands over through a file, not a context window, so each one can
start in a fresh session. Those files live in one
[backlog folder](#works-with-backlogmd) in your repo.

### A feature, end to end

Optionally, start on a feature branch: it keeps the spec, the review findings
and the half-finished code off `main` until you're happy with all three.

1. **Spec.** Describe the feature; it interviews you and writes a spec into
   the feature's backlog entry, which moves to `In Progress`.
   ```
   /craftstep:spec Add user authentication with OAuth
   ```
2. **Review the spec.** Read it in the entry, comment where it's wrong
   (`<!-- Is this correct? -->`), and ask Claude to work your comments in.
   This is the cheapest point to change your mind.
3. **Implement**, in a fresh session. It works one item at a time, verifies
   each, and stops to ask where the codebase contradicts the spec.
   ```
   /craftstep:implement
   ```
4. **Review** the result — either, both or neither. Each writes a checklist of
   findings.
   ```
   /craftstep:review-code uncommitted changes
   /craftstep:review-tests uncommitted changes
   ```
5. **Fix** the findings, one per run, each in a fresh session.
   ```
   /craftstep:fix
   ```
6. **Wrap up.** Parks deferred work in the backlog, closes the entry with a
   summary, and drafts a commit message.
   ```
   /craftstep:wrap-up
   ```

## Works with Backlog.md

craftstep keeps its files in the format of
[Backlog.md](https://github.com/MrLesk/Backlog.md), a task manager that stores
everything as Markdown in your repo. For your project, that means:

- **A kanban board without extra upkeep.** Each feature is a card that the
  skills move from `To Do` through `In Progress` to `Done`. Open the board in
  the browser, the terminal or VS Code; there is nothing to export or sync.
- **The whole story of a feature on one page.** Its task page holds the spec,
  the acceptance criteria ticked off as they are proven, the implementation log
  and the final summary. Review findings, spike reports and decision records
  have their own pages on the board.
- **You and the skills share the same files.** Drag a card to change its
  priority or edit a task on the board, and the next skill you run works from
  that.
- **No lock-in and no extra service.** It is all plain Markdown in `backlog/`,
  versioned with your code if you commit it.

Backlog.md is optional. The skills work without it, and you can add it at any
time: the files are already in its format. Once its CLI is set up, the skills
use it to create and move entries.

[Backlog board](docs/backlog-board.md) covers the setup, which is a viewer and a
short config file. [The backlog folder](docs/backlog-folder.md) explains what
each file holds and what to commit.

## Compatibility

The skills are Claude Code-only: they use the `argument-hint` frontmatter
field, a Claude Code extension that validators of the portable Agent Skills
spec (claude.ai, the Skills API) reject with an unexpected-key error.
