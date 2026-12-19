# CLAUDE.md

`craftstep` is a Claude Code **plugin**. It ships no application code — the
deliverable is prose: skill instructions that other repos install and invoke.

## The contract skills must honour

Every skill in this plugin resolves its repo-specific facts from **three**
sources, checked in order, taking the first that settles each fact. A skill
never keeps its own config file — these three are all of them (precedence in
this order):

1. **The consuming repo's `CLAUDE.md`.** Usually already in context at launch;
   a skill reads it from disk only when it isn't — a non-root package in a
   monorepo. A subagent resolves no facts: see
   [What binds a subagent](#what-binds-a-subagent).
2. **`.claude/project.md`** in the consuming repo, under a fixed section
   schema: `backlog`, `decisions`, `commands`, `tests`, `docs`, `reuse`.
   A missing file, a missing section, and a missing key are all normal.
3. **Inference from the repo itself** — package manifest, CI config, existing
   test and docs layout — when neither source above settles the fact.

Rules that apply to every skill:

- **Every source, section, and key is optional.** When sources 1 and 2 are
  silent, infer from the repo and print every inferred fact in one block
  *before* acting on it, so the user can catch a bad guess early.
- **Never edit `.claude/project.md` or the consuming `CLAUDE.md` mid-run.** If
  a run turns up a fact worth recording, propose the addition at the end for
  the user to apply.
- **Need a fact the schema doesn't cover?** Propose a schema addition — and
  update the schema in `docs/configuration.md` — rather than inventing a private key.

## Where skills write

Every file a skill hands to a later run lives in the consuming repo's backlog
folder, in [Backlog.md](https://github.com/MrLesk/Backlog.md)'s file format, so
a board can show it. The skills read and write those files directly and must
work without Backlog.md installed — never through its CLI or MCP server.

## What code may cite

A skill or agent that writes code refers, in code comments, docstrings, test
names and the docs it writes, to **decision records only** — never to a backlog
entry, spec, implementation log, findings document or spike report. The user may
delete those at any time. The rule is restated in `skills/fix/SKILL.md`,
`agents/spec-implementer.md` and `agents/finding-fixer.md`; keep the three in step.
A new code-writing skill or agent must state the rule.

## What binds a subagent

An agent never resolves project facts: the skill that dispatches it resolves
them and hands over what the agent needs, in the dispatch prompt or the spec.
An agent can't pull shared files in, and every rule that binds its skill's
writes binds its own, so each agent restates them:

- never commit;
- never edit `.claude/project.md` or a CLAUDE.md;
- never `git stash`, `restore`, `checkout`, `reset` or `clean` — the working
  tree may hold the user's uncommitted work;
- the citation rule above.

Each agent also says that its own file, like its dispatch, outranks a project
CLAUDE.md. Keep each agent in step with the skill that dispatches it — `fix`
with `agents/finding-fixer.md`, `implement` with `agents/spec-implementer.md`.
A new agent that writes to the repo must state all four.

## The skill's arguments

`$ARGUMENTS` appears once in a skill, quoted at the end of its opening line,
which names it (`Scope for this run`, `Notes for this run`, a request). Later
text refers to it by that name or as "my request", never as `$ARGUMENTS`:
Claude Code substitutes the raw argument text for every occurrence, so a
mid-sentence `$ARGUMENTS` reads as the user's words spliced into the prose — or
as nothing when the argument is empty, even after the skill has asked for it.

## Shared prose

Text that several skills must state identically lives in `shared/` and is
pulled into each skill when it loads, with
``!`cat '${CLAUDE_PLUGIN_ROOT}/shared/<file>.md'` `` (plus `Bash(cat:*)` in the
skill's `allowed-tools`, or the skill aborts at start-up outside auto mode).
Edit the shared file, never a copy; a skill adds only what is its own policy.

- `shared/backlog-folder.md` — where the backlog folder is, what it holds, and
  the documents' file format; used by every skill.
- `shared/backlog-format.md` — the entries' file format; used by `backlog`,
  `spec` and `wrap-up`.
- `shared/spec-format.md` — how an entry holds its spec and log; used by
  `spec`, `implement` and `wrap-up`.
- `shared/findings-format.md` — the findings documents' format; written by
  `diagnose`, `review-code` and `review-tests`, read by `fix`.
- `shared/review-pass.md` — how a review settles, sizes and reads its set and
  writes its document; used by `review-code` and `review-tests`, after
  `findings-format.md`.

The `spec-implementer` agent can't pull shared files in: what it needs of
`spec-format.md` is restated in `agents/spec-implementer.md` — keep the two in
step.
