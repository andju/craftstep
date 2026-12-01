---
name: backlog
description: Add a feature to the backlog by hand, or move or drop an entry — a short interview for add, never a spec. Writes only the backlog file; never touches specs or code.
argument-hint: "add <feature> | move <title> [to <position>] | drop <title>"
allowed-tools: Read, Grep, Glob, Write, Edit, AskUserQuestion
disable-model-invocation: true
---

We are changing the backlog by hand (if that's empty, ask which action — **add**, **move** or
**drop** — and on what, before anything else): $ARGUMENTS

**This skill writes one file: the `backlog`.** It never touches specs, code, `.claude/project.md`
or CLAUDE.md, and never commits. If the run turns up a fact worth recording, propose it once you
are done and let me apply it.

The order of entries in the file is their priority: `/craftstep:plan next` takes the first entry
whose **Depends on** is met. Two kinds of entry share the file, told apart by their **From:** line:
`/craftstep:wrap-up` writes `From: <feature> · <date>` for work cut from a feature, and this skill
writes `From: added directly · <date>`. By default, unfinished work comes first: `wrap-up` entries
sit above `added directly` ones.

## Step 0 — Load this project's conventions

The **backlog** is the single file work agreed but not yet specified is parked in. Take its path
from the first source that settles it:

1. **The project's CLAUDE.md** — usually in context; read from disk if not (non-root packages in a
   monorepo).
2. **`.claude/project.md`**, section `backlog`. A missing file, section or key are all normal.
3. **The default**, `.craftstep/backlog.md`. Never adopt a TODO or roadmap file in another format.

State the path and the source that settled it.

## Step 1 — Read the backlog's shape

**Never read the backlog whole.** Grep it once for `^## `, `^- \*\*From:\*\*` and
`^- \*\*Depends on:\*\*` with line numbers: that gives every title, its kind, its dependencies and
its position, in file order — enough for every dependency check below. Use a ranged read — from an
entry's `## ` line to the line before the next one — only for an entry you have to move or drop.

No file at the `backlog` path: for **add**, it is created in step 2; for **move** and **drop**, say
so and stop. For **move** and **drop**, a title I gave that matches no entry — show the titles and
ask which I meant.

## Step 2 — Do the action

### add <feature>

**Interview, briefly.** Just enough that the entry stands alone for `/craftstep:plan`, which will
start from it with nothing else: what it covers, the requirements I have already settled, why it's
wanted, what it depends on — an existing entry's title, or something in the code — and a decision
record, if one exists. With no record, ask whether the approach is clear, or still has to be chosen
between genuinely different options — a design pass before any planning. One round, two at most; ask
open questions as plain text and genuine either/ors with AskUserQuestion.

**Write down what I said; don't fill the gaps.** Anything I haven't settled goes into the entry as
an open point for the planning interview, never as a guess. Don't write a spec: no approach, no work
items, no file list. Don't split the feature either — an entry may be bigger than one spec, and
`/craftstep:plan` settles the size when it gets there.

**Always a new entry.** Title it from my words. If that title is already in the backlog, ask me for
another — `/craftstep:plan` and `/craftstep:wrap-up` find entries by title.

**Read code only to check a dependency.** A dependency on something in the code: confirm it exists
with a Grep or Glob, nothing more, and say if it doesn't. A dependency on an entry: check the title
is in the backlog. A decision record: check the path exists; if I named it by title, ask me for the
path.

**Placement.** If the file is new or empty, write the entry without asking where. If it holds only
`wrap-up` entries, put the new one at the end without asking. Otherwise list the
existing titles, numbered, each marked `wrap-up` or `added directly`. Then ask me with
AskUserQuestion where the new entry goes: **at the end** (recommended), or **before** one of the
`added directly` entries — offer up to three by title; I can type any other position. Put it above a
`wrap-up` entry only if I ask for that. Where the spot I chose is above an entry it depends on, warn
me once, but place it where I said.

**Decision record** is the record's path, relative to the repo root, when one exists; `needed` only when I said the approach
still has to be designed — never on your own reading of the feature; otherwise `none`.
`/craftstep:design-solution` replaces `needed` with the path of the record it writes.

Create the file, with its two header lines, if it isn't there. The entry:

````markdown
# Backlog

Work agreed but not yet specified, in the order it should be built. `/craftstep:plan next` picks up the first entry.

## <feature title>

- **From:** added directly · <YYYY-MM-DD>
- **Depends on:** <what has to exist first> | nothing
- **Decision record:** <repo-relative path> | needed | none

What the feature covers, the requirements already settled, and why it's wanted. Then any open
points, each one a question the planning interview has to answer.
````

### move <title>

Move the entry to the position I name — before or after another entry, to the top, or to the end.
No position given: list the numbered titles and ask.

**Warn, never refuse.** If the move puts the entry above something it depends on, or puts an entry
that depends on it above it, say which, then move it anyway. Moving a `wrap-up` entry below an
`added directly` one is my call; don't warn about kind.

Move the entry's text unchanged.

### drop <title>

Show the entry, and name any other entry whose **Depends on** points at it. Then ask me with
AskUserQuestion to **drop** or **keep** it, naming the entry in the question itself. Remove it only
on *drop* — its whole text, nothing around it. Leave the dependent entries as they are; they're
mine to change.

## Step 3 — Report

Under 100 words: the backlog path; the entry added, moved or dropped, by title, and where it now
sits; any dependency warning from step 2; for **add**, the open points recorded. Then the next step,
if the backlog isn't empty: `/craftstep:plan next`, or `/craftstep:plan <title>` for the one I just
added — `/craftstep:design-solution <title>` instead when its decision record is `needed` — in a
fresh session.
