**Backlog entries.** Each entry is one file. Its column is its `status`, and its place in that
column is its `ordinal` — lowest first; entries without an ordinal come after those with one, by
`created_date`.

- **`drafts/`** — entries I'm still clarifying, `status: Draft`. No spec, no ordinal, not on
  the board's columns.
- **`tasks/`** — every other entry, in one of five columns:
  - `Needs design` — the approach still has to be chosen in a decision record. An entry deferred
    before it was designed stays here.
  - `Later` — the approach is settled, but the entry isn't to get its spec yet: `/craftstep:spec
    next` never takes it.
  - `To Do` — ready for a spec: `/craftstep:spec next` takes the first one whose dependencies are met.
  - `In Progress` — has its spec: `/craftstep:spec` wrote its spec into it, and `/craftstep:implement`
    works from it until `/craftstep:wrap-up` closes it.
  - `Done` — closed.
- **`archive/tasks/`**, **`completed/`** and **`archive/drafts/`** — entries archived from the
  board. Only read to look up IDs and the status of a dependency.

**Reading it.** Never read the backlog whole. Grep `tasks/` — and `drafts/`, where the run deals
with drafts — once for `^(id|title|status|ordinal|labels):|^\s+- slice\s*$` with file names: that
gives every entry, its column, its place and its kind — `slice` when its labels include `slice`,
on the `labels:` line or as a `- slice` line below it, `added directly` when they don't. Read an entry's front matter — up to its second `---` line — only where you need
its dependencies, and its whole file only where you have to change, move or remove it.

**File names and IDs.** A file is named `<id in lower case> - <title>.md`, the title with spaces
turned into `-` and anything but letters, digits, `-` and `.` dropped. The ID in the name must match
the `id:` line. A new entry takes the next free number: for a task, the highest `task-<n>` among the
file names in `tasks/`, `archive/tasks/` and `completed/`, plus one; for a draft, the highest
`draft-<n>` in `drafts/` and `archive/drafts/`, plus one. Ignore anything after a `.` in the number.

````markdown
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

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
<the origin line, as the skill writing the entry gives it>

What the entry covers, the requirements already settled, and why it's wanted — complete enough that
`/craftstep:spec` can start from this entry alone. Then any open points, each one a question the
spec interview has to answer.
<!-- SECTION:DESCRIPTION:END -->
````

- **Drafts** sit in `drafts/` and use `id: DRAFT-<n>`, `status: Draft`, and no `ordinal`.
- **`title`** is single-quoted when a skill writes it, a `'` inside doubled (`'Don''t'`). The board
  drops the quotes when it saves an entry, unless YAML needs them: compare a title by its value,
  never by its quotes, and leave an unquoted title as it is unless you change it.
- **`labels`** holds `slice` on an entry `/craftstep:wrap-up` cut from a feature — one item per
  line, the way the board writes lists: `labels:`, then `  - slice` — and is `[]` on any other
  entry a skill creates. To mark an entry that already has labels, add `slice` to its list in the
  style the list is written in, and keep the others. If I take the label off, the entry is
  `added directly` from then on.
- **`dependencies`** lists IDs of other tasks (`dependencies: []` when there are none). One is met
  when that task's `status` is `Done`, wherever it is: `tasks/`, `archive/tasks/` or `completed/`.
  A task in any other column isn't met yet; one that can't be found, or was archived short of
  `Done`, never will be — until I take its ID out. A draft gets
  a new ID once it's promoted, so it can't be depended on: a dependency on a draft, or on something
  in the code, goes into the description instead.
  A dependency is recorded only on the entry that waits. Never write into an entry — its
  description or anywhere else — which entries wait on it.
- **`documentation`** holds the decision record's path, relative to the repo root; leave the field
  out when there is none.
- Fields I or the board added — `priority`, `milestone`, `references`, any label but `slice`, extra
  sections — are mine: leave them as they are.

**Ordinals.** The ordinal for a spot in a column: at the end, the column's highest ordinal plus
`1000` (`1000` in an empty column); at the top, half its lowest, rounded down — never `0` or less;
between two entries, a whole number between theirs. Where no whole number fits, or an entry in the
column has no ordinal, first renumber the column `1000`, `2000`, … in its current order — those
`ordinal:` lines only.
