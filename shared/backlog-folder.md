**The backlog folder** holds every file the craftstep skills hand over between runs, in the file
format of [Backlog.md](https://github.com/MrLesk/Backlog.md), so I can follow it on a board — but the
board is optional. **Never run the `backlog` CLI**, even where it's installed: read and write the
files directly.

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
| `archive/`, `completed/` | what the board or I archived | — |

`config.yml`, and any file no skill names, are mine: leave them alone.

**The archive** — `archive/` and `completed/` — is mine too. Never edit, create, move or delete a
file in it; only `/craftstep:backlog archive` moves a file in, at my word. Never read what an
archived file says: take only its file name, to number a new ID, and the `status:` line of a task
that a dependency names. What I archived is out of every run's scope.

**Documents** — findings documents and spike reports — are Backlog.md documents:

- **Never overwrite one.** Whether a run starts a new document or adds to one is its skill's call;
  old documents are mine to archive or delete.
- **The file** is `doc-<n> - <title>.md`, in the subfolder its skill names: the title with spaces
  turned into `-` and anything but letters, digits, `-` and `.` dropped. `<n>` is the next free
  number — the highest `doc-<n>` among the file names anywhere under `docs/` and `archive/docs/`,
  plus one, ignoring leading zeros.
- **Front matter** opens it; the body below is plain Markdown, which the board keeps exactly as
  written. `title` is single-quoted, a `'` inside doubled (`'Don''t'`):

  ```markdown
  ---
  id: doc-<n>
  title: '<title>'
  type: other
  created_date: '<YYYY-MM-DD>'
  ---
  ```

- **Find a document by its front matter, never by its file name** — the board renames the file
  when its title changes. One grep of the subfolder for `^title:`, with file names, gives every
  document there: its ID from the file name, what it is from its title.

**By ID.** I may name a document by its ID, `doc-7`: it is the file `doc-7 - …` anywhere under
`docs/`. A decision record named `decision-3` is the file `decision-3 - …` in `decisions/`.
Ignore leading zeros in both.
