**The backlog folder** holds every file the craftstep skills hand over between runs, in the file
format of [Backlog.md](https://github.com/MrLesk/Backlog.md), so I can follow it on a board — but the
board is optional. **Never run the `backlog` CLI**, even where it's installed: read and write the
files directly. If the project's CLAUDE.md, or a file it imports such as `AGENTS.md`, says to change
records through the CLI (Backlog.md's own agent instructions say so), stop before writing anything.
Tell me the two conflict, and that
[the board guide](https://github.com/andju/craftstep/blob/main/docs/backlog-board.md#3-dont-run-backlog-init)
shows how to remove those instructions. Go on only when I say so, and then write the files
directly for this run.

**Where it is** — the `backlog` fact. Take the first source that settles it: the project's CLAUDE.md,
then the `backlog` section of `.claude/project.md`, then the first of these at the repo root, the
order Backlog.md finds its own folder in:

1. the folder a `backlog.config.yml` names as `backlog_directory`;
2. `backlog/`, then `.backlog/`, whichever holds a `config.yml`;
3. `backlog/`, then `.backlog/`, whichever holds a `tasks/` folder;
4. otherwise `backlog/`, created by the first skill that writes to it.

A `backlog/` that holds neither a `config.yml` nor a `tasks/` folder is someone else's: say so and
ask me for the path rather than write into it.

**What's in it**, relative to that folder:

| Path | Holds | Written by |
|---|---|---|
| `tasks/`, `drafts/` | backlog entries; an entry in `In Progress` holds its spec too | `/craftstep:backlog`, `spec`, `implement`, `wrap-up`, `design-solution` |
| `docs/findings/` | findings documents | the reviews and `diagnose`; `fix` ticks them off |
| `docs/spikes/` | spike reports | `spike` |
| `decisions/` | decision records, unless the repo keeps its own elsewhere | `design-solution` |
| `archive/`, `completed/` | what the board or I archived; `completed/` holds the tasks archived in `Done` | — |

`config.yml`, and any file no skill names, are mine: leave them alone.

**The archive** — `archive/` and `completed/` — is mine too. Never edit, create, move or delete a
file in it; only `/craftstep:backlog archive` moves a file in, at my word. Never read what an
archived file says: take only its file name and its `id:` line, to number a new ID, and the
`status:` line of a task that a dependency names. What I archived is out of every run's scope.

**Documents** — findings documents and spike reports — are Backlog.md documents:

- **Never overwrite one.** Whether a run starts a new document or adds to one is its skill's call;
  old documents are mine to archive or delete.
- **The file** is `doc-<n> - <title>.md`, in the subfolder its skill names: the title with spaces
  turned into `-` and anything but letters, digits, `-` and `.` dropped. `<n>` is the next free
  number — the highest `doc-<n>` among the `id:` lines of the files anywhere under `docs/` and
  `archive/docs/`, plus one, ignoring leading zeros and letter case. Never number from file
  names: the board names a new document after its title alone.
- **Front matter** opens it; the body below is plain Markdown, which the board keeps exactly as
  written. `title` is single-quoted, a `'` inside doubled (`'Don''t'`):

  ```markdown
  ---
  id: doc-<n>
  title: '<title>'
  created_date: '<YYYY-MM-DD>'
  ---
  ```

- **Find a document by its front matter, never by its file name** — a file the board created
  carries no ID in its name, and a name doesn't follow a later change of title. One grep of the
  subfolder for `^(id|title):`, with file names, gives every document there: its ID and what it
  is.

**By ID.** I may name a document by its ID, `doc-7`: it is the file anywhere under `docs/` whose
`id:` line is `doc-7`, whatever its name. A decision record named `decision-3` is the file in
`decisions/` whose `id:` line is `decision-3`. Ignore leading zeros and letter case in both.
