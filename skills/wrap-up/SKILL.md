---
name: wrap-up
description: Close out a feature — move the spec's deferred slices into the backlog, close its entry with a final summary, and draft the commit message. Never commits, pushes or touches code.
argument-hint: "optional — the entry's ID when several are In Progress, and anything the commit message should mention; blank is fine"
allowed-tools: Read, Grep, Glob, Bash(git:*), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' *), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' *), Bash(backlog:*), Write, Edit, AskUserQuestion
disable-model-invocation: true
---

We are closing out a feature whose spec was implemented. Notes for this run (may be
empty): $ARGUMENTS

**This skill writes only backlog entries:** new ones for the deferred work, the `dependencies` of
entries waiting on this feature, the `ordinal` lines of a column **Ordinals** has it renumber, and
the feature's own entry, which it closes. It deletes nothing,
never touches code, other files, `.claude/project.md` or CLAUDE.md, and never commits, pushes or
opens a PR. Its scope is this feature: findings documents and spike reports are not its business —
don't read, report on or archive them. If the run turns up a fact worth recording, propose it once
you are done and let me apply it.

## The backlog

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' entries`

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' backlog-format`

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' spec-format`

**Entries this skill writes** are tasks, never drafts — leave `drafts/` alone. Each gets the
`slice` label, and its description starts with the origin line
`Cut from <the feature it was cut from> (<ID of the entry it implemented>) on <YYYY-MM-DD>.`, so
either end leads to the other. The description must stand alone — `/craftstep:spec` starts from it
with nothing else — and says why the slice was deferred.

## Step 0 — Load this project's conventions

This skill needs two facts: the **backlog**, already settled under **Where it is** above, and **cli**,
already settled under **How records are written**. State both, with the source that settled each.

## Step 1 — Take stock

Grep `tasks/` once, as **Reading it** above says. The entry to close is the one my notes name by
ID, else the one in `In Progress`:

- **None in `In Progress`, and none named** — say so and stop: there is nothing to wrap up.
- **Several, and none named** — ask me which, with AskUserQuestion, naming each by ID and title.
- **One I named that isn't in `In Progress`** — it isn't a feature in progress: say so and stop.

Read its file once, in full: the spec, and the implementation notes `/craftstep:implement` may have
left — the decisions I took during implementation, what the runs found, and in **State** why any
item is still open.

Report which work items are marked `[x]` and which are not, with the reason State gives for each
open one, in one short block. **Unfinished work items are a question, not a stop:** ask me once,
with AskUserQuestion, whether to

- **go back** — end the wrap-up here, so I can finish them with `/craftstep:implement`;
- **defer** them — wrap up and park them in the backlog;
- **drop** them — wrap up without them, because they are no longer needed. Say in the option that
  entries waiting on this feature stop waiting for them.

Name the unfinished items in the question itself, by number and a few words each, since the open
dialog can hide the block above it. Where there are several, add that I can type which to defer and
which to drop.

## Step 2 — Park the deferred work

What goes into the backlog, in this order, each entry given a column and a place as described under
**The column** and **The place** below:

- **Unfinished work items I chose to defer** in step 1 — as one entry, titled
  `<feature title> (remainder)`, carrying the items' own text, why each is still open, and what the
  finished items already put in place. From here on it is a slice like the others.
- **Every slice under the spec's `Deferred` heading**, in its order.

**Entries that depend on this feature's entry wait for the parked work too.** An entry that depends
on it waited for the whole feature, and the work parked here is part of it — but
`/craftstep:spec next` counts a dependency met once its `status` is `Done`, which step 3 sets. So
every entry in `tasks/` that depends on this feature's entry must also depend on each entry this run
parked: add their IDs to its `dependencies` (**Add to an entry's lists**), skipping any it already
lists. Find them with one
grep of `tasks/` for the ID as a list item (`^\s*- <ID>\s*$`), then read each match's front matter to
confirm the line is under `dependencies:`. Leave entries in `Done` alone, and drafts too, but name
any draft that lists it in the report. Nothing else in those files changes.

**An entry with the same title as one you are adding** is updated, not duplicated; it keeps its
column and place.

**The column:** `Needs design` where the spec says the slice's approach still has to be designed;
otherwise `To Do`.

**The place** in that column, by the first rule that applies:

1. After the entries it depends on.
2. Before the first entry without the `slice` label.
3. At the end.

The ordinal for that spot follows **Ordinals** above. Each new entry is written as **Create an entry**
says, with the `slice` label. In `dependencies`, a slice parked earlier in this run is listed
by the ID it was given; `documentation` holds the record the spec cites for that slice.

Carry each slice across as the spec states it; don't re-scope, merge or improve one. A slice too
thin to write a spec from is completed from the rest of the spec — its **feature** (the
description, below its origin line), **Approach** and **Rejected alternatives** — never from
guesswork: what the spec doesn't say goes in as an open point for the spec interview. A logged
decision or finding that bears on an entry goes into it as settled, with its date.

Nothing deferred — say so, and change no other entry.

## Step 3 — Close the entry

**Only once step 2's entries are in the backlog** — check with a grep on their titles first. Then
change two things in the feature's entry, even if items were deferred or dropped — the parked
entries carry what is left:

- **`status`** — `Done`, as **Move an entry** says. The entry closes even with criteria open, where
  step 1 left any.
- **The final summary** — added as the format above says: what was built, in two or three sentences
  drawn from the spec's **feature** and **Approach**; each logged decision that changed what was
  built; the work items dropped; and the entries parked, by ID and title. Under 120 words.

Nothing else in it changes: the description, the spec and the log stay as they are, as the record
of what the spec intended and what was decided.

## Step 4 — Report, then the commit message

Your final message of the run, in two parts.

**The report**, under 150 words: backlog entries added, updated and closed, by ID and title, with the
column each new one went to; the entries whose dependencies gained the new entries, and any draft
that depends on the closed entry; the work items dropped; any work item that was neither finished,
parked nor dropped; any fact in `.claude/project.md` or CLAUDE.md worth adding, changing or
removing — one this run found missing, wrong or out of date. Then the next step, if the backlog
holds one: `/craftstep:spec next`, in a fresh session.

**The commit message**, in a fenced block, as the last thing in the message — outside the 150
words. Draft it now, not earlier: text printed between tool calls, or just before a question, may
never reach me, so this is the only place it appears and nothing follows it.

- **Convention first.** Where CLAUDE.md states a commit convention, follow it. Otherwise take the
  style from `git log --oneline -n 10`.
- **Content** — a subject line for what the change does, then a body with the why, drawn from the
  spec's **feature** and **Approach** as you read them in step 1, plus each logged decision that
  changed what was built, the work items dropped, and what my notes asked for.
- **Claim only what you saw.** The spec says what was intended, not what was proven in this session:
  don't write "all tests pass" or "meets the acceptance criteria" unless my notes say so.
