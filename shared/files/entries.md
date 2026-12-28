**Record operations.** What a skill does to an entry goes through one of these. Everything else in
an entry is a direct edit too.

- **Create an entry.** A new file: its name and ID as **File names and IDs** below says, its front
  matter as **The front matter** below shows, then the description, as the entries' format shows.
- **Move an entry** — to another column, another place, or both: change the `status:` and `ordinal:`
  lines.
- **Add to an entry's lists** — `dependencies`, `labels`, `documentation`: add the item to the list,
  in the style the list is written in. An entry without the field gets it just above `ordinal:`, or
  at the end of the front matter.
- **Tick or untick a criterion.** The box on its line.
- **Promote a draft** to a task. Write the entry as a new task in `tasks/` with the next free task
  ID, its column and ordinal, the rest of the file carried across unchanged; then delete the draft
  with `rm`.
- **Demote an entry** to a draft. The reverse of a promotion — the next free draft ID,
  `status: Draft`, no ordinal.
- **Archive an entry.** A task in `Done` moves to `completed/`, any other task to `archive/tasks/`,
  a draft to `archive/drafts/` — create the folder with `mkdir -p` if it's missing, and `mv` the
  file there, unchanged. A file of the same name already there: say so and stop.
- **Delete an entry.** `rm` the file. Entries that list it keep the ID: leave them as they are,
  they're mine to change.

**File names and IDs.** A file is named `<id in lower case> - <title>.md`, the title with spaces
turned into `-` and anything but letters, digits, `-` and `.` dropped. The ID in the name must match
the `id:` line. A new entry takes the next free number: for a task, the highest `task-<n>` among the
file names in `tasks/`, `archive/tasks/` and `completed/`, plus one; for a draft, the highest
`draft-<n>` in `drafts/` and `archive/drafts/`, plus one. Ignore anything after a `.` in the number.

**The front matter** of a new entry:

```markdown
---
id: TASK-<n>
title: '<title>'
status: <column>
assignee: []
created_date: '<YYYY-MM-DD>'
labels: []
dependencies:
  - TASK-<n>
documentation:
  - <repo-relative path of the decision record>
ordinal: <number>
---
```

- **A draft** has `id: DRAFT-<n>`, `status: Draft`, and no `ordinal`.
- **`title`** is single-quoted, a `'` inside doubled (`'Don''t'`). In an existing entry, leave an
  unquoted title as it is.
- **Lists** have one item per line, the way the board writes them: `labels:`, then `  - slice`. An
  empty `labels` or `dependencies` is `[]`; leave `documentation` out when there is no record.
