# Backlog board

The [backlog folder](backlog-folder.md) is in the file format of
[Backlog.md](https://github.com/MrLesk/Backlog.md), a task manager with a
kanban board. That lets you follow everything the skills write on a board:
entries in their columns, a feature's spec and log on its task page, findings
documents and spike reports on the Documents page, decision records on the
Decisions page. It is optional: the skills read and write the files themselves
and never need Backlog.md. Install it whenever you like — the files are already
in its format, and from then on the skills
[use its CLI](#how-the-skills-use-the-cli) for what it does better.

> [!WARNING]
> **If you run `backlog init`, two things need your attention:**
>
> - **Add the missing statuses afterwards.** It sets up only `To Do`,
>   `In Progress` and `Done`; the skills also need `Needs design` and `Later`.
>   See [Set the columns](#2-set-the-columns).
> - **Don't let it install its agent instructions.** Answer No when it asks to
>   install them in `AGENTS.md` or `CLAUDE.md` (Yes is preselected), or pass
>   `--no-agent-instructions`; with `--defaults` alone it installs them without
>   asking. They tell Claude to change records only through the CLI, competing
>   with the craftstep skills, which always write some text straight into the
>   files. If you already have them, remove them: until you do, every craftstep
>   skill that writes to the backlog stops. See
>   [The setup the skills need](#the-setup-the-skills-need).

## Setting it up

### 1. Pick a viewer

| Viewer | What you need |
|---|---|
| **Web board** (`backlog browser`) and **terminal board** (`backlog board`) | The Backlog.md CLI: `npm i -g backlog.md`, `bun add -g backlog.md`, `brew install backlog-md` or Nix. Without installing: `npx backlog.md browser`, which needs Node.js. |
| **VS Code** | The community extension [Backlog.md for VS Code](https://marketplace.visualstudio.com/items?itemName=ysamlan.vscode-backlog-md), VS Code 1.110 or later. It reads the files itself, needs the CLI only for extras, and looks for a `backlog/` folder. |

### 2. Set the columns

Backlog.md reads its settings from a `config.yml` in the backlog folder.
These are the ones to set:

```yaml
project_name: "<your project>"
statuses: ["Needs design", "Later", "To Do", "In Progress", "Done"]
check_active_branches: false
remote_operations: false
```

The skills need the `statuses` line as it is here. The last two lines are a
recommendation.

Either add `backlog/config.yml` with these lines yourself, or let `backlog init`
create it:

```
backlog init "<your project>" --no-agent-instructions --check-branches false
```

Then replace its `statuses` line with the one above. `init` doesn't ask for the
statuses, and `backlog config set` can't change them, so edit the file. If you
run `init` without `--check-branches false`, it turns both branch settings on
unless you change them in its advanced settings.

- **`statuses`** are the board's columns. The skills depend on these five
  names: don't rename them, and keep `Done` last — Backlog.md takes the last
  column for done, dependencies included. The board shows no column for a
  status it doesn't list, so an entry in a missing one drops off the board.
- **New tasks** created or promoted on the board land in `To Do`, Backlog.md's
  default — the column `/craftstep:backlog add` uses too. If an entry's
  approach still has to be designed, move it to `Needs design`; if it isn't to
  get its spec yet, to `Later`.
- **`check_active_branches: false`** keeps the board on your current checkout,
  which is what the skills see. Turned on, the board also shows task states
  from other branches. That has one upside: where the skills use the CLI, a new
  entry, document or decision record gets an ID no local branch or worktree has
  used yet.
- **`remote_operations`** matters only while `check_active_branches` is on. If
  both are on, the board and new IDs also take in the branches on `origin`, and
  Backlog.md runs `git fetch` to see them. The catch: while `origin` can't be
  reached, the CLI refuses to create an entry, document or decision record or to
  promote a draft, and a skill that uses the CLI stops there.
- **Leave `auto_commit` off.** The craftstep skills never commit; where it's
  on, they edit the files rather than run a CLI that would.

To keep the backlog folder anywhere but `backlog/` or `.backlog/`, put these
settings in a `backlog.config.yml` at the repo root instead, with the folder as
`backlog_directory`. The skills find the folder there too, so it needs no
[`backlog`](configuration.md#projectmd) entry. Backlog.md ignores that file
without a `project_name`, and while it reads that file, it ignores any
`config.yml` in the folder.

The skills number entries `TASK-<n>`, Backlog.md's default. If your config
sets a `task_prefix`, keep it at `task`. Commit the file.

### 3. Open the board

```
backlog browser
```

opens the board at `http://localhost:6420`; `backlog board` shows it in the
terminal. Don't start it with `--host`: anyone who can reach the server can
change the backlog.

The first `backlog` command you run adds a `backlog_data_version` line to
`config.yml`. Commit it with the rest of the folder.

## The setup the skills need

A craftstep skill that writes to the backlog stops before writing anything if
your `CLAUDE.md`, or a file it imports such as `AGENTS.md`, tells Claude to
write to the backlog in another way than the skill does. It quotes the
instruction and ends the run; fix the setup, then run the skill again:

| The instruction | The fix |
|---|---|
| Rules out editing the backlog's files directly, as the block `backlog init` offers to install does | Remove it. For Backlog.md's own block, that means the whole block, start and end markers included; only `backlog init` can add it back, if you let it. |
| Says to use the `backlog` CLI, but the skill edits the files | Remove it, or set up the CLI as below. The skill says why it doesn't use the CLI. |

**Then start a new Claude Code session.** The old one still holds the
instructions you removed.

The skills need no CLI. For them to use it, all of these must hold:

- `backlog --version` prints 2.0.2 or later.
- Backlog.md's config is in place, as in [step 2](#2-set-the-columns), with
  `auto_commit` off and no `projects`.
- That config is for the folder the skills use. If `.claude/project.md` has a
  [`backlog`](configuration.md#projectmd) section, it names the same folder;
  the simplest is to leave the section out.

## Using it

The board and the skills work on the same files. The board picks up what a
skill writes while it's open, and every skill reads the files afresh, so
there's nothing to reload or sync.

| You want to | On the board | With a skill |
|---|---|---|
| Write the next entry's spec | — | `/craftstep:spec next` takes the first entry in `To Do` whose dependencies are done, writes its spec into it and moves it to `In Progress` |
| Review a spec | Open the task: its Acceptance Criteria and Implementation Plan | `/craftstep:spec <ID>` works your edits and comments in |
| See how far implementation got | The ring on the card counts the acceptance criteria proven so far | `/craftstep:implement` ticks them |
| Close a feature | — | `/craftstep:wrap-up` parks its deferred slices and moves it to `Done` |
| Change priorities | Drag a card within its column | `/craftstep:backlog move <entry> to <position>`, e.g. `to the top` |
| Move an entry to another column | Drag its card there | `/craftstep:backlog move <entry> to <column>` |
| Park an idea you haven't thought through | New draft, on the Drafts page | `/craftstep:backlog add` and pick Draft |
| Make a draft ready for a spec | Promote it; it lands in `To Do` | `/craftstep:backlog move <draft> to To Do` |
| Hold back an entry that's ready for a spec | Drag it to `Later` | `/craftstep:backlog move <entry> to Later` |
| Add an entry | New task; it lands in `To Do` | `/craftstep:backlog add`, which interviews you first |
| Archive an entry | Archive it | `/craftstep:backlog archive <entry>`, which names the entries depending on it and archives it once you confirm |
| Delete an entry | — | `/craftstep:backlog drop <entry>`, which names the entries depending on it and deletes it once you confirm |
| Design an entry's approach | — | `/craftstep:design-solution <ID>` links the record and moves it to `To Do` |
| Read findings and spike reports | The Documents page | — |
| Read decision records | The Decisions page | — |
| Clear out done entries and old documents | Archive them, or run `backlog cleanup` in a terminal for done entries | — (`/craftstep:wrap-up` only marks entries done) |

Some things to know:

- **`In Progress` belongs to the skills.** An entry gets there when
  `/craftstep:spec` writes its spec into it, and leaves for `Done` through
  `/craftstep:wrap-up`. Dragging a card into `In Progress` gives
  `/craftstep:implement` nothing to work from, and dragging it straight to
  `Done` skips the wrap-up.
- **Promoting a draft gives it a new ID** — `DRAFT-3` becomes, say, `TASK-14`.
  That's why nothing can depend on a draft.
- **The `slice` label** marks the entries `/craftstep:wrap-up` cut from a
  feature; the first line of each names the feature. Take the label off and
  the skills treat the entry as one you added directly.
- **Edit an entry's text freely** on its task page. When `/craftstep:spec`
  writes the spec for an entry it reads all of it, so acceptance criteria or
  notes you add there count. When you edit a spec, keep each acceptance
  criterion on one line; comments such as `<!-- Is this correct? -->` stay in
  the file, where `/craftstep:spec` finds them, but the web board shows them
  only while you edit the text. Feel free to populate the fields the skills
  don't use — like milestone, priority, labels other than `slice`, or
  assignees.
- **Retitling an entry renames its file**; retitling a document or decision
  record keeps the file's name, and one created on the board is named after
  its title alone. The skills find all of them by their front matter, so
  nothing they do breaks.
- **A task created on the board** lacks the line about where it came from that
  the skills write. That's fine; nothing depends on it.

## How the skills use the CLI

Where Backlog.md 2.0.2 or later is installed and set up for the backlog
folder, as [step 2](#2-set-the-columns) does,
the skills create, move, archive and delete records through the `backlog`
CLI, and tick acceptance criteria with it. Backlog.md then picks IDs and file
names, applies your config, and records each status change in the task's
history, as if you had done it on the board. The text inside an entry — its
description, spec, log, summary — and the body of a document or decision
record they still write into the file, which Backlog.md keeps as written.
Which way applies is checked as a skill starts, and only the instructions for
that way are loaded; every skill that writes records says which it is.

They edit the files instead when any of the
[conditions for the CLI](#the-setup-the-skills-need) doesn't hold.

One difference to know: `/craftstep:backlog drop` through the CLI also takes
the dropped entry's ID out of every entry that depended on it, and names them.
Editing the files, those entries keep the ID, for you to change.

The skills don't keep IDs unique across all local branches unless they use the
CLI and `check_active_branches` is on. With it off, the CLI still avoids IDs
used in the repo's other worktrees. Editing the files, they number new entries,
documents and decision records from the current checkout, so two branches that
each add one can both use `TASK-13`; so can two clones. After merging,
`backlog doctor` shows such pairs, and `backlog doctor --fix` gives a duplicate
task a new ID. Check what depends on it afterwards.

Written for Backlog.md 2.1.1. The VS Code extension wasn't tested with
craftstep.
