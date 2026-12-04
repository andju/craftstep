# Backlog board

The backlog is a folder in the file format of
[Backlog.md](https://github.com/MrLesk/Backlog.md), a task manager with a
kanban board. That lets you manage it on a board instead of in files. It is
optional: the skills read and write the files themselves and never need
Backlog.md. What the files hold is covered in
[Working files](working-files.md#the-backlog).

## Setting it up

### 1. Pick a viewer

| Viewer | What you need |
|---|---|
| **Web board** (`backlog browser`) and **terminal board** (`backlog board`) | The Backlog.md CLI: `npm i -g backlog.md`, `bun add -g backlog.md`, `brew install backlog-md` or Nix. Without installing: `npx backlog.md browser`, which needs Node.js. |
| **VS Code** | The community extension [Backlog.md for VS Code](https://marketplace.visualstudio.com/items?itemName=ysamlan.vscode-backlog-md), VS Code 1.110 or later. It reads the files itself and needs the CLI only for extras. |

### 2. Point it at the backlog

Backlog.md looks for a `backlog/` folder at the repo root. craftstep keeps the
backlog under `.craftstep/`, so add a `backlog.config.yml` at the repo root:

```yaml
project_name: "<your project>"
backlog_directory: ".craftstep/backlog"
statuses: ["Needs design", "Later", "Ready", "Done"]
default_status: "Ready"
check_active_branches: false
remote_operations: false
```

- **`project_name`** is required: without it, Backlog.md ignores the file.
- **`backlog_directory`** is the folder your
  [`backlog`](configuration.md#projectmd) setting names.
- **`statuses`** are the board's columns. The skills depend on these four
  names: don't rename them.
- **`default_status`** is where an entry created or promoted on the board
  lands. `Ready` matches `/craftstep:backlog add`, which puts an entry there
  unless you say its approach still has to be designed. If it does, move it to
  `Needs design`; if it isn't to be planned yet, to `Later`.
- **`check_active_branches`** and **`remote_operations`** keep the board on
  your current checkout, which is what the skills see. Left on, the board
  shows task states from other branches and runs `git fetch`.

The first time the board starts, Backlog.md writes its remaining defaults into
this file — `task_prefix: "task"`, the port, and so on. Keep them, keep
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
| Plan the next entry | — | `/craftstep:plan next` takes the first entry in `Ready` whose dependencies are done |
| Change priorities | Drag a card within its column | `/craftstep:backlog move <entry> to <position>`, e.g. `to the top` |
| Move an entry to another column | Drag its card there | `/craftstep:backlog move <entry> to <column>` |
| Park an idea you haven't thought through | New draft, on the Drafts page | `/craftstep:backlog add` and pick Draft |
| Make a draft plannable | Promote it; it lands in `default_status` | `/craftstep:backlog move <draft> to Ready` |
| Hold back an entry that's ready to plan | Drag it to `Later` | `/craftstep:backlog move <entry> to Later` |
| Add an entry | New task; it lands in `default_status` | `/craftstep:backlog add`, which interviews you first |
| Archive an entry | Archive it | `/craftstep:backlog archive <entry>`, which names the entries depending on it and archives it once you confirm |
| Delete an entry | — | `/craftstep:backlog drop <entry>`, which names the entries depending on it and deletes it once you confirm |
| Design an entry's approach | — | `/craftstep:design-solution <ID>` links the record and moves it to `Ready` |
| Clear out done entries | Archive them, or run `backlog cleanup` in a terminal | — (`/craftstep:wrap-up` only marks them done) |

Some things to know:

- **Promoting a draft gives it a new ID** — `DRAFT-3` becomes, say, `TASK-14`.
  That's why nothing can depend on a draft.
- **Group the board by milestone** to see the slices `/craftstep:wrap-up` cut
  from each feature. "No milestone" holds the entries you added yourself.
- **Edit an entry's text freely** on its task page. When `/craftstep:plan`
  plans from an entry it reads all of it, so acceptance criteria or notes you
  add there count. Feel free to populate the fields that the skills doesn't
  use — like priority, labels, or assignees.
- **A task created on the board** lacks the line about where it came from that
  the skills write. That's fine; nothing depends on it.

## What it doesn't do here

- **Decisions and documents.** Backlog.md has its own, but craftstep's decision
  records stay under your [`decisions`](configuration.md#projectmd) folder.
  The board creates empty `decisions/`, `docs/` and `milestones/` folders
  inside the backlog; git ignores empty folders, so they never show up in a
  commit.
- **Keeping IDs unique across branches.** The skills number new entries from
  the files in the current checkout. Two branches that each add an entry can
  both use `TASK-13`. After merging, `backlog doctor` shows such pairs and
  `backlog doctor --fix` gives one of them a new ID. Check what depends on it
  afterwards.

Tested with Backlog.md 1.57.4. The VS Code extension wasn't tested with
craftstep.
