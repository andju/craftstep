---
name: spec
description: Write the spec for a feature — interview me, push back on what won't work, then write an implementation-ready spec into its backlog entry and move it to In Progress. Writes the spec and stops; never implements.
argument-hint: "short description of the feature, a backlog entry's ID or title, or next for the first one in To Do"
allowed-tools: Read, Grep, Glob, AskUserQuestion, Write, Edit, Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' *), Bash(sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' *), Bash(backlog:*), Agent(Explore)
disable-model-invocation: true
---

We are writing the spec for a new feature (if that's empty, ask what we're building
before anything else): $ARGUMENTS

**This skill writes one file: the backlog entry that holds the spec.** The entry moves to
`In Progress`; a feature that isn't in the backlog yet gets a new entry. It never touches other
entries, other files, `.claude/project.md` or CLAUDE.md. If the run turns up a fact worth
recording, propose it once you are done and let me apply it.

## The backlog

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh' entries`

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' backlog-format`

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' spec-format`

**An entry this skill creates** starts its description with the origin line
`Created with its spec on <YYYY-MM-DD>.`, followed by the spec's feature, and never gets the `slice`
label.

## Step 0 — Load this project's conventions

The facts below drive this skill. Resolve each one independently, taking the first source that
settles it:

1. **The project's CLAUDE.md.** Usually already in context; read it from disk if it
   isn't (a non-root package in a monorepo).
2. **`.claude/project.md`**, sections `commands`, `tests`, `docs`, `reuse`.
   A missing file, a missing section, and a missing key are all normal.
3. **The repo itself** — package manifest, CI config, existing test and docs layout.

What each fact is, and how to infer it from the repo:

- **backlog** — the folder, already settled under **Where it is** above. Read to match my request against its
  entries and to read the one I ask for; written only at step 4.
- **cli** — how step 4 writes the entry, already settled under **How records are written** above.
- **tests** — the tiers that exist here and what belongs in each. Infer by globbing for
  test locations and per-language test file patterns, reading one or two existing tests
  from each tier, and checking the CI config for how they're run.
- **docs** — which docs are user-facing. Infer by finding the docs directory and working
  out which part is user-facing. If nothing is, treat this as a project with no user docs.
- **reuse** — directories holding shared units to check before writing new code. Infer
  from where shared code lives in this stack.
- **commands** — how to run each test tier and how to verify a work item. Infer from the
  package manifest's scripts and the CI config.

List every fact in one short block, each with the source that settled it.

## Step 1 — Settle what is already decided, then the scope

**If my request points at a decision record or design to build the spec on** — named by path, or by ID
as **By ID** above says, or pasted or attached in full — read it first. Never go looking for one.
A record I did point you at has already settled things this skill would otherwise interview for:

- Its decision **is** the Approach. Step 3 pushes back on how that decision meets this
  codebase, never on the decision itself. If you think the decision is wrong, say so once
  and stop.
- Its discarded options are **Rejected alternatives**. Carry each across with the reason it
  was recorded under; add to that list rather than re-arguing it.
- Interview strictly below its altitude: Anything the record settles is not a question.
- Its risks describe operating the decision, not places the codebase might contradict this
  spec. They don't belong in **When this spec is wrong**.

**A record whose status is `proposed` rests on an assumption nobody has tested.** Warn me before
anything else: quote the assumption from its **Revisit if**, name the option that takes over if
it fails, and say that a spec written now is built on it. Then ask me with AskUserQuestion, the
assumption restated in the question itself: **stop** — so I can run `/craftstep:spike <record>` and
finish the record first — or **write the spec anyway**. If I choose that, the assumption goes
under **When this spec is wrong**, in the record's words.

**Check whether I asked for a backlog entry.** If the backlog folder step 0 found exists, grep `tasks/`
and `drafts/` once, as **Reading it** above says. That grep is all you read of it until you know which
entry you need. I asked for an entry when my request is:

- `next`,
- an entry's exact ID, or
- an entry's exact title, ignoring case.

If my request comes close to a title without matching it, ask me with AskUserQuestion, the entry's
ID and title in the question itself: **write that entry's spec**, or **treat my text as a new feature**.
Anything else is a feature description, and the rest of this section doesn't apply. Once you know
the entry, read its file.

`next` is the first entry with `status: To Do` — lowest `ordinal` first, entries without one after,
by `created_date` — whose dependencies are met, as **`dependencies`** in the entries' format says.
Name each `To Do` entry you skip for a dependency that never will be met, with its ID, and say that
removing the ID from its `dependencies` unblocks it. Nothing qualifies — say so and stop.

- The entry is the request. What it records as settled is not a question.
- Acceptance criteria it has from before it got its spec are requirements I set: the spec's
  criteria must cover each one. One that conflicts with the code, the record or my request is
  settled in the interview, never dropped or merged silently at step 4.
- It was written against the code as it was then: check what it assumes against the code as it is
  now before relying on it.
- Read the decision record its `documentation` names, and treat it as above.
- **`status: Needs design`** — the approach is still to be designed, and that comes first. Say so
  before anything else, then ask me with AskUserQuestion, the entry's ID and title in the question
  itself: **stop** — so I can run `/craftstep:design-solution <ID>`, which writes the record, links
  it into the entry and moves it to `To Do` — or **write the spec anyway**. If I choose that, the
  approach is settled in the interview like any other open point.
- **`status: Later`** — I parked it: its approach is settled, but it isn't to get its spec yet. Say
  so, then ask me the same way: **stop**, or **write the spec anyway**.
- **It holds an implementation plan**, and isn't `Done` — in `In Progress`, or moved out of it
  since — so this run is a revision pass: see below. Its acceptance criteria are that earlier
  spec's, not requirements I set before it got its spec.
- **A draft** — I'm still clarifying it, and a draft holds no spec. Say so and stop: point me at
  `/craftstep:backlog move <ID> to To Do`.
- **`status: Done`** — it's closed; anything left of it was parked as entries of its own. Say so
  and stop.

**Settle the size.** Whatever you're working from can cover more than one feature. If what
you're holding needs more than one spec, say so now: propose the split as an ordered list
of slices, name the one this run specs, and record the rest under **Deferred**. Interview about
that slice only.

**A revision pass.** An entry with an implementation plan holds an earlier pass at this feature.
Read its spec in full first — description, acceptance criteria and implementation plan — including
any annotations or edits I made directly in the file. You'll rewrite it incorporating them, so ask only
about what those changes left ambiguous, and don't re-interview on settled points. Carry its
**Rejected alternatives** forward into the rewrite — drop an entry only if the revision explicitly
revives that option, and then say so under **Approach**. Read its implementation notes too, if
`/craftstep:implement` left any: their decisions are answers I already gave and their findings are
facts about the code. Fold in each one that changes what gets built, and ask about none of them
again. The rewrite supersedes the notes, so step 4 removes them.

This step still ends by naming the scope: say in one line what this run specs, and what it
leaves out.

## Step 2 — Interview me

Cover requirements, edge cases, and tradeoffs. Ask open questions as plain text; use
AskUserQuestion for genuine either/ors. Don't ask me to confirm what I've already told
you — dig into the hard parts I might not have considered. Read enough of the codebase
first that your questions are grounded in how this project actually works.

**Locate before you read.** Grep and Glob first; read what they land on, by ranged read where a
file is long. Where finding the area would take a sweep across many files or directories, hand
the search to one `Explore` subagent: give it the question and ask for paths, symbols and line
ranges back, not file contents. Then read what it located yourself — the spec has to be right
about the code, and a subagent's summary is a pointer, not evidence.

Ask in rounds, not one question at a time. A round is one turn: the either/ors go in a
single AskUserQuestion call — it takes up to four — with any open questions as plain text
alongside them. Batch what stands alone; hold back a question whose right form depends on
an answer you don't have yet.

Stop when you could write the step 4 work items — each one's files, finish condition, and
verify command — without guessing. Track the options you raise and I reject, and why.

Two or three rounds settle a normal feature. That count is a diagnostic, not a budget —
never stop asking because you've hit it, and never guess to stay under it. If a fourth
round is starting, something structural is off. Name which before you continue:

- This is several features. Propose the split; spec one slice now and put the rest under
  **Deferred**.
- You're asking around an unsettled decision upstream of the questions. Name it and settle
  only that.
- You're asking things the repo answers. Go read it instead — see the grounding rule above.
- The answers stopped changing any work item. Stop and go to step 3.

Two things always send you back for another round, and neither becomes a caveat in the spec:
an unsettled requirement, and a fact a decision rests on that the repo can't show — what
production data holds, how another system behaves.

Ask me for such a fact; don't infer it from the code that writes the data. Where a read-only query
or command would settle it, put it in your question and wait for the result. Don't park it under
**When this spec is wrong** either: the implementer checks that section against the code, and the
code can't show it.

## Step 3 — Push back

If any part is impossible or conflicts with how the system works today, say so. If
there's a better route to the same goal, propose it with the tradeoff. Settle this with
me before writing anything.

## Step 4 — Write the spec

The implementer will only have the repo and this entry.

So the spec contains no questions, no TODOs, no "decide during implementation," and no
alternatives left side by side for the implementer to choose between. If something is
still undecided when you reach this step, go back to step 2 and settle it.

Use these headings, each a `### ` heading in the implementation plan, in this order — except
**Feature**, which fills the description below its origin line, and **Acceptance criteria**, which
fill the entry's acceptance criteria section, as the format above says:

- **Feature** — what we're building and the requirements, in enough detail that someone
  who wasn't in the interview can tell whether the result is right. It is written as the
  entry's description, without a heading of its own.
- **Approach** — the chosen implementation route. Where a decision record settled it, cite
  the record and cover only what the record left to this level.
- **Rejected alternatives** — each option raised and dropped, with the reason, including
  any carried forward from an earlier revision or from a decision record. If the interview
  produced no real alternatives, write that instead of inventing some.
- **Work items** — numbered and ordered. Each one small enough to finish and verify
  alone, and self-contained: the files it touches, what it must not touch, its finish
  condition, and the exact command that proves it. Only write something new when
  nothing existing fits; Where an item builds on an existing unit from the
  `reuse` directories, it names that unit and the extension it needs — a prop,
  a variant, a parameter, an interface change. Work item titles are written as an
  unchecked checkbox: `1. [ ] <what the item does>`
- **Acceptance criteria** — checkable statements of done, in terms of behaviour rather
  than implementation, one line each. Include what must *not* change.
- **Tests** — which tests and which tier each belongs to, justified against the boundary
  you observed in the existing suite rather than the tier's name, plus the exact command
  to run each. Mark any command you inferred rather than read from a stated convention.
  If you conclude no tests are warranted, justify that.
- **Docs** — which user-facing file(s) change, or whether a new page is needed and where
  it links from. If the change is internal-only or there is no user-facing documentation,
  say so explicitly.
- **Reuse** — the units from the `reuse` directories you checked and did *not* build
  on, and what didn't fit about each. If everything you checked fits, say that instead
  of leaving the section empty.
- **Deferred** — every slice cut from this spec, at any step, that is still meant to be built,
  in the order it should be built. Per slice: a title, what it covers, the requirements the
  interview already settled, what it depends on, whether its approach still has to be designed,
  and why it was cut. `/craftstep:wrap-up` moves these to the backlog and a later run writes a
  spec from them, so each stands alone without the rest of this spec. The implementer builds none
  of it. If nothing was cut, say so.
  Entries that depend on this one need nothing from you or me: `/craftstep:wrap-up` adds the parked
  slices to their `dependencies` before it closes this entry. Don't ask about them or leave me a
  follow-up for them.
- **When this spec is wrong** — name the specific places you're least confident the
  codebase matches the spec, then state the rule: if reality contradicts this spec, stop
  and report the contradiction rather than improvising around it. Only take uncertainty
  about the codebase, not decisions nobody made.

**Check the spec against itself before you write it.** For each acceptance criterion, name the work
item that makes it true. A criterion no item reaches, or one that an item's must-not-touch rules
out, sends you back to step 2. A criterion about the source text — what a file contains — is
implementation: restate it as behaviour, or make it a work item's finish condition.

**Then write the entry:**

- **An entry from the backlog** — find its file again by its ID; it may have changed or been
  renamed during the run. Replace its description below the origin line with the feature — the spec
  already holds the request it held — keeping any dependency the request recorded, on a
  draft or on code, that still holds. Add the acceptance criteria and the implementation plan after
  the description, then move it to `In Progress`, at the ordinal at the end of that column
  (**Move an entry**). The spec's criteria replace any the entry had, which they already cover, as
  step 1 says. On a revision pass, replace all three sections and remove the implementation notes;
  an entry already in `In Progress` keeps its status and ordinal. Nothing else in the file changes.
- **A feature from a description** — a new task (**Create an entry**): titled after the feature,
  in `In Progress` at the ordinal at the end of that column, with dependencies only on entries I
  named it waiting on, and the record's path in `documentation` when the spec rests on a decision
  record. Its description is the origin line and the feature; the rest of the spec follows it.

The ordinal at the end of `In Progress` is its highest ordinal plus `1000`, or `1000` when none
has one. Renumber nothing: this run changes no other entry.

Summarize the spec here, with the entry's ID and path, and wait for my review.
