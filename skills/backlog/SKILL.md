---
name: backlog
description: Add a feature to the backlog by hand, or move, archive or drop an entry — a short interview for add, never a spec. Writes only backlog entries; never writes specs or touches code.
argument-hint: "add <feature> | move <entry> [to <column or position>] | archive <entry> | drop <entry>"
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(rm:*), Bash(mkdir:*), Bash(mv:*), Bash(cat:*), AskUserQuestion
disable-model-invocation: true
---

We are changing the backlog by hand (if that's empty, ask which action — **add**, **move**,
**archive** or **drop** — and on what, before anything else): $ARGUMENTS

**This skill writes backlog entries only.** It never writes a spec, never touches documents,
decision records, code, `.claude/project.md`, CLAUDE.md or any Backlog.md config file, and never
commits. If the run turns up a fact worth recording, propose it once you are done and let me apply
it.

## The backlog

!`cat '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.md'`

!`cat '${CLAUDE_PLUGIN_ROOT}/shared/backlog-format.md'`

**Entries this skill writes** start their description with the origin line
`Added directly on <YYYY-MM-DD>.`, and never get the `slice` label.

## Step 0 — Load this project's conventions

This skill needs one fact: the **backlog**, as **Where it is** above says. A TODO or roadmap file
isn't a backlog. State the path and the source that settled it.

## Step 1 — Read the backlog's shape

Grep `tasks/` and `drafts/` once, as **Reading it** above says; read more only as it allows.

No folder at the `backlog` path: for **add**, it is created in step 2; for **move**, **archive**
and **drop**, say so and stop.

**I can name an entry by ID or by title.** One that matches nothing — list the titles and ask which
I meant.

## Step 2 — Do the action

### add <feature>

**Interview, briefly.** Just enough that the entry stands alone for `/craftstep:spec`, which will
start from it with nothing else: what it covers, the requirements I have already settled, why it's
wanted, what it depends on — an existing entry, or something in the code — and a decision record,
if one exists. One round, two at most; ask open questions as plain text and genuine either/ors
with AskUserQuestion.

**Which column:** `To Do`, unless I decide the approach still has to be chosen between genuinely
different options — then `Needs design`. Put that either/or to me in the interview round, with
AskUserQuestion and `To Do` recommended, unless a decision record I named or my answers already
settle it. Never pick `Needs design` on your own reading of the feature. `Later` or a draft only
when I ask for it; never `In Progress` — an entry gets there through `/craftstep:spec`, with its
spec.

**Write down what I said; don't fill the gaps.** Anything I haven't settled goes into the entry as
an open point for the spec interview, never as a guess. Don't write a spec: no approach, no work
items, no file list. Don't split the feature either — an entry may be bigger than one spec, and
`/craftstep:spec` settles the size when it gets there.

**Always a new entry.** Title it from my words. If that title is already in `tasks/` or `drafts/`,
ask me for another, so that a title never names two entries.

**Read code only to check a dependency.** A dependency on something in the code: confirm it exists
with a Grep or Glob, nothing more, and say if it doesn't. A dependency on an entry: it must be a
task — on a draft, say why it can't be one and record it in the description instead. A decision
record: check the path exists; if I named it by title, ask me for the path. If I say an existing
task waits on the new entry, that is that task's dependency, not something for the new entry's
description: append the new ID to its `dependencies`, change nothing else in its file, and name
it in the report.

**Placement** — drafts have none. In the column the entry goes to: if it is empty, put the entry
there without asking. If it holds only `slice` entries, put the new one at the end
without asking. Otherwise list that column's titles, numbered, each marked `slice` or
`added directly`. Then ask me with AskUserQuestion where the new entry goes: **at the end**
(recommended), or **before** one of the `added directly` entries — offer the three most recently
added, the ones with the highest task IDs, by title; I can type any other position. Put it above
a `slice` entry only if I ask for that. Where the spot I chose is above an entry it depends on,
warn me once, but place it where I said. The ordinal for that spot follows **Ordinals** above.

### move <entry> [to <column or position>]

Move the entry to the column or position I name — to another column, before or after another entry,
to the top, or to the end. No target given: list the columns with their numbered titles and ask.

- **Within a column, or into another one** — set `status` and `ordinal` as for **add**, and nothing
  else in the file.
- **Out of the drafts** — write the entry as a new task in `tasks/` with the next free task ID, the
  column I named, and an ordinal; carry the rest of the file across unchanged, then delete the
  draft with `rm`. Tell me its new ID.
- **Into the drafts** — the reverse: next free draft ID, `status: Draft`, no ordinal. Entries that
  depend on it would point at an ID that no longer exists, so name them and ask me first.
- **Into `In Progress`** — that column holds entries `/craftstep:spec` wrote a spec into. One
  without an implementation plan gives `/craftstep:implement` nothing to work from: say so, point
  me at `/craftstep:spec <ID>`, and move it only if I confirm.

**Warn, never refuse.** Say which, then move it anyway, if the move:

- puts the entry above something it depends on in the same column, or an entry that depends on it
  above it;
- moves it to `To Do` while a dependency isn't met — `/craftstep:spec next` passes over it until it
  is; say so if it never will be;
- moves it to `Later` while entries in `To Do` depend on it — they wait as long as it does;
- moves it from `Needs design` to `Later` — its approach hasn't been designed yet, so it isn't ready
  for a spec when I take it out again;
- moves it out of `In Progress` — its spec stays in its file, and `/craftstep:spec` reads it as an
  earlier pass when the entry comes up again; to `Done`, nothing parks its deferred slices, which
  is what `/craftstep:wrap-up` does.

Moving a `slice` entry below an `added directly` one is my call; don't warn about kind.

### archive <entry>

What the board's Archive does: the file moves, unchanged, off the board — a task in `Done` from
`tasks/` to `completed/`, any other task from `tasks/` to `archive/tasks/`, a draft from `drafts/`
to `archive/drafts/`. Its ID stays taken, and `/craftstep:spec` still finds it there when it checks
a dependency.

Show the entry, and name any other entry whose `dependencies` lists it. If the entry isn't in `Done`,
warn that those entries can never get a spec, since archiving leaves its status as it is. Then ask me
with AskUserQuestion to **archive** or **keep** it, naming the entry in the question itself. On
*archive*: if a file of the same name is already in the folder it moves to, say so and stop; otherwise
create the folder with `mkdir -p` if it's missing and `mv` the file there. Change nothing in it, and
leave the dependent entries as they are; they're mine to change.

### drop <entry>

Show the entry, and name any other entry whose `dependencies` lists it. Then ask me with
AskUserQuestion to **drop** or **keep** it, naming the entry in the question itself. Delete its file
with `rm` only on *drop*. Leave the dependent entries as they are; they're mine to change.

## Step 3 — Report

Under 100 words: the backlog path; the entry added, moved, archived or dropped, by ID and title,
and its column and position now; any dependency warning from step 2; for **add**, the open points
recorded and any task whose `dependencies` gained the new ID.
Then the next step, if the backlog isn't empty: `/craftstep:spec next`, or `/craftstep:spec <ID>`
for a `To Do` entry I just added — `/craftstep:design-solution <ID>` instead for one in
`Needs design` — in a fresh session. A draft has no next step until I move it to a column, and an
entry in `Later` none until I move it to `To Do`.
