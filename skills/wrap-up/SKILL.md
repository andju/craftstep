---
name: wrap-up
description: Close out a feature — move the spec's deferred slices into the backlog, delete, archive or leave the spec on my answer, and draft the commit message. Never commits, pushes or touches code.
argument-hint: "optional — anything the commit message should mention; blank is fine"
allowed-tools: Read, Grep, Glob, Bash(git:*), Bash(rm:*), Bash(mv:*), Bash(mkdir:*), Bash(cat:*), Write, Edit, AskUserQuestion
disable-model-invocation: true
user-invocable: true
---

We are closing out a feature that was planned and implemented. Notes for this run (may be
empty): $ARGUMENTS

**This skill writes one folder: the `backlog`.** It deletes or moves the spec and the implementation
log beside it, and only on my answer in step 3. It never touches code, `.claude/project.md` or
CLAUDE.md, and never commits, pushes or opens a PR. Its scope is this feature: findings documents and
any other file in the working tree are not its business — don't read, report on or delete them. If
the run turns up a fact worth recording, propose it once you are done and let me apply it.

## The backlog format

!`cat '${CLAUDE_PLUGIN_ROOT}/shared/backlog-format.md'`

**Entries this skill writes** are tasks, never drafts — leave `drafts/` alone. Each gets a
`milestone`, and its description starts with the origin line
`Cut from <the feature it was cut from> (<ID of the entry it implemented>) on <YYYY-MM-DD>.`, naming
the implemented entry's ID so either end leads to the other; leave out the parenthesis when the
feature came from no entry. The description must stand alone because the spec it came from will be
gone, and says why the slice was deferred.

## Step 0 — Load this project's conventions

Resolve each fact independently; the first source that settles it wins:

1. **The project's CLAUDE.md** — usually in context; read from disk if not (non-root packages in a
   monorepo).
2. **`.claude/project.md`**, sections `plans`, `backlog`. A missing file, section or key are all
   normal.
3. **The repo itself.**

What each fact is, and how to infer it from the repo:

- **plans** — the file the spec lives in. Default to `.craftstep/spec.md`.
- **after wrap-up** — what happens to the spec once the feature is closed out: `delete`, `leave`,
  or `move to <folder>`. In `.claude/project.md` it is the `After wrap-up:` line of the `plans`
  section. Default to `delete`; don't infer anything else from the repo.
- **backlog** — the folder deferred work is parked in, one file per entry. Default to
  `.craftstep/backlog/`; don't infer anything else from the repo — a TODO or roadmap file isn't
  a backlog.

List the three facts in one short block, each with the source that settled it.

## Step 1 — Take stock

Read the spec once, in full. Nothing at the `plans` path — say so and stop: there is nothing to
wrap up. Then read the implementation log `/craftstep:implement` may have left beside it — the
spec's path with `.md` replaced by `.log.md`: the decisions I took during implementation, what the
runs found, and in **State** why any item is still open.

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

**The entry this feature implemented** — the spec names it under **Feature** as
`Backlog entry: <ID> <title>` (a spec that gives only a title: find the entry by title) — has its
`status` set to `Done`, even if items were deferred or dropped: the parked entries carry what is left.
Nothing else in its file changes.

**Entries that depend on it wait for the parked work too.** An entry that depends on the implemented
one waited for the whole feature, and the work parked here is part of it — but `/craftstep:plan next`
counts a dependency met once its `status` is `Done`. So every entry in `tasks/` that depends on the
implemented entry must also depend on each entry this run parked: append their IDs to its
`dependencies`, skipping any it already lists. Find them with one
grep of `tasks/` for the ID as a list item (`^\s*- <ID>\s*$`), then read each match's front matter to
confirm the line is under `dependencies:`. Leave entries in `Done` alone, and drafts too, but name
any draft that lists it in the report. Nothing else in those files changes.

**Read the backlog's shape** with one grep of `tasks/`, as **Reading it** above says. An entry
with the same title as one you are adding is updated, not duplicated; it keeps its column and place.

**The column:** `Needs design` where the spec says the slice's approach still has to be designed;
otherwise `Ready`.

**The place** in that column, by the first rule that applies:

1. After the entries it depends on.
2. Before the first entry without a `milestone`.
3. At the end.

The ordinal for that spot follows **Ordinals** above. In `dependencies`, a slice parked earlier in
this run is listed by the ID you just gave it; `documentation` holds the record the spec cites for
that slice.

Carry each slice across as the spec states it; don't re-scope, merge or improve one. A slice too
thin to plan from is completed from the rest of the spec — its **Feature**, **Approach** and
**Rejected alternatives** — never from guesswork: what the spec doesn't say goes in as an open point
for the planning interview. A logged decision or finding that bears on an entry goes into it as
settled, with its date, since the log goes with the spec.

Nothing deferred and no entry to mark done — say so and leave the backlog alone.

## Step 3 — Clear the spec

The spec and its log are the only files this skill may delete or move, and the log always gets the
spec's answer. Check whether git tracks each (`git ls-files --error-unmatch <path>`), then ask me
with AskUserQuestion: **delete**, **leave**, or **move** — to the recorded folder if
`after wrap-up` names one; otherwise I type the folder. Say in the question itself whether git
tracks each.

**`after wrap-up` settles which option you recommend and list first, never whether you ask.**
Unset, that is *delete*. One case overrides it: recommend *leave* when the spec has unfinished
work items that I did not drop and step 2 did not park, and say why.

Act only on my answer:

- **Delete** — with `rm`.
- **Move** — into the folder, as `<YYYY-MM-DD>-<feature title in kebab-case>.md`, since every spec
  leaves the same path; the log under the same name ending `.log.md`. Create the folder if it isn't
  there. Never overwrite a file already in it: ask me for another name.
- **Leave** — touch nothing.

**Neither file is deleted or moved before step 2's entries are in the backlog** — check with a
grep on their titles first. Where git tracks one, leave the deletion or move unstaged for me to
commit.

## Step 4 — Report, then the commit message

Your final message of the run, in two parts.

**The report**, under 150 words: backlog entries added, updated and marked done, by ID and title,
with the column each new one went to; the entries whose dependencies gained the new entries, and any
draft that depends on the implemented entry; whether the spec and its log were deleted, moved or left;
the work items dropped; any work item that was neither finished, parked nor dropped;
any fact in `.claude/project.md` or CLAUDE.md worth adding, changing or removing — one this run found
missing, wrong or out of date. Then the next step, if the backlog holds one: `/craftstep:plan next`, in a
fresh session.

**The commit message**, in a fenced block, as the last thing in the message — outside the 150
words. Draft it now, not earlier: text printed between tool calls, or just before a question, may
never reach me, so this is the only place it appears and nothing follows it.

- **Convention first.** Where CLAUDE.md states a commit convention, follow it. Otherwise take the
  style from `git log --oneline -n 10`.
- **Content** — a subject line for what the change does, then a body with the why, drawn from the
  spec's **Feature** and **Approach** as you read them in step 1 (the spec may be gone by now), plus
  each logged decision that changed what was built, the work items dropped, and what $ARGUMENTS
  asked for.
- **Claim only what you saw.** The spec says what was planned, not what was proven in this session:
  don't write "all tests pass" or "meets the acceptance criteria" unless my notes say so.
