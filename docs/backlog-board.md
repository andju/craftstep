# Backlog board

The [backlog folder](backlog-folder.md) is in the file format of
[Backlog.md](https://github.com/MrLesk/Backlog.md), a task manager with a
kanban board. That lets you follow everything the skills write on a board:
entries in their columns, a feature's spec and log on its task page, findings
documents and spike reports on the Documents page, decision records on the
Decisions page. It is optional: the skills read and write the files themselves
and never need Backlog.md.

## Setting it up

### 1. Pick a viewer

| Viewer | What you need |
|---|---|
| **Web board** (`backlog browser`) and **terminal board** (`backlog board`) | The Backlog.md CLI: `npm i -g backlog.md`, `bun add -g backlog.md`, `brew install backlog-md` or Nix. Without installing: `npx backlog.md browser`, which needs Node.js. |
| **VS Code** | The community extension [Backlog.md for VS Code](https://marketplace.visualstudio.com/items?itemName=ysamlan.vscode-backlog-md), VS Code 1.110 or later. It reads the files itself, needs the CLI only for extras, and looks for a `backlog/` folder. |

### 2. Set the columns

Backlog.md reads its settings from a `config.yml` in the backlog folder. Add
`backlog/config.yml`:

```yaml
project_name: "<your project>"
statuses: ["Needs design", "Later", "To Do", "In Progress", "Done"]
check_active_branches: false
remote_operations: false
```

- **`statuses`** are the board's columns. The skills depend on these five
  names: don't rename them, and keep `Done` last — Backlog.md takes the last
  column for done, dependencies included. The board shows no column for a
  status it doesn't list, so an entry in a missing one drops off the board.
- **New tasks** created or promoted on the board land in `To Do`, Backlog.md's
  default — the column `/craftstep:backlog add` uses too. If an entry's
  approach still has to be designed, move it to `Needs design`; if it isn't to
  get its spec yet, to `Later`.
- **`check_active_branches`** and **`remote_operations`** keep the board on
  your current checkout, which is what the skills see. Left on, the board
  shows task states from other branches and runs `git fetch`.

A backlog folder anywhere but `backlog/` or `.backlog/` — one you set in
[`backlog`](configuration.md#projectmd) — also needs a `backlog.config.yml` at
the repo root, naming it as `backlog_directory`, with a `project_name`:
Backlog.md ignores that file without one.

The first time the board starts, Backlog.md writes its remaining defaults into
the config — `task_prefix: "task"`, the port, and so on. Keep them, keep
`task_prefix` at `task`, and commit the file.

### 3. Don't run `backlog init`

The board doesn't need it. `backlog init` sets up a new project and offers to
write Backlog.md's own agent workflow into `AGENTS.md` or `CLAUDE.md`. That
workflow tells Claude to manage tasks through the CLI, which competes with the
craftstep skills. For the same reason, don't add Backlog.md's MCP server to
Claude Code. If you already ran `init`, remove the instructions it added.

### 4. Open the board

```
backlog browser
```

opens the board at `http://localhost:6420`; `backlog board` shows it in the
terminal. Don't start it with `--host`: anyone who can reach the server can
change the backlog.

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
  criterion on one line; comments such as `<!-- Is this correct? -->` survive
  the board. Feel free to populate the fields the skills don't use — like
  milestone, priority, labels other than `slice`, or assignees.
- **Retitling renames the file.** The skills find entries, documents and
  decision records by their front matter, so nothing they do breaks — but an
  entry's `documentation` holds a decision record's path: update it after you
  retitle the record.
- **A task created on the board** lacks the line about where it came from that
  the skills write. That's fine; nothing depends on it.

## What it doesn't do here

- **Keeping IDs unique across branches.** The skills number new entries,
  documents and decision records from the files in the current checkout. Two
  branches that each add one can both use `TASK-13`. After merging,
  `backlog doctor` shows such pairs, and `backlog doctor --fix` gives a
  duplicate task a new ID. Check what depends on it afterwards.

Tested with Backlog.md 1.57.4. The VS Code extension wasn't tested with
craftstep.
