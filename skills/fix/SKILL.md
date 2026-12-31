---
name: fix
description: Work one finding off a review's checklist — the one I name, or the next open one — by checking it against the code, deciding the fix, and ticking it off. Larger fixes go to a subagent.
argument-hint: 'finding — e.g. code-003, test-007, or doc-7 003 in an older document; blank picks the next open one'
allowed-tools: Read, Grep, Glob, Edit, Write, Bash, AskUserQuestion, Agent(finding-fixer), SendMessage
disable-model-invocation: true
---

We are fixing a finding from a review that `/craftstep:review-code` or `/craftstep:review-tests`
wrote, or a bug that `/craftstep:diagnose` diagnosed. Finding for this run (blank → step 1 picks the
next open one): $ARGUMENTS

**The finding is a claim, not a fact.** It was written from one read of the code by a session that
never checked it afterwards. Step 2 checks it — yours, in this session, and never delegated.

**This skill edits code, and one line of a findings document per finding: its checklist entry.**
It never edits anything else in that document, and never commits. A fact worth recording in
`.claude/project.md` or CLAUDE.md waits for step 6.

**The code cites decision records, nothing else.** In what this run writes into the repo — code
comments, docstrings, test names and descriptions, docs — never refer to the finding, its findings
document, a backlog entry or a spike report: not by ID, path or title. I may delete any of them at
any time, and a reference to one is left pointing at nothing. Whatever a reader needs from the
finding goes into the comment or test itself, in its own words.

**The working tree may hold my uncommitted work** — often the very changes that were reviewed.
Never `git stash`, `restore`, `checkout`, `reset` or `clean`; an edit is undone with another edit.

## The backlog

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/backlog-folder.sh'`

## The findings format

The format below is written for the skills that write a findings document; here it is what you
read. You are the fixer it names.

!`sh '${CLAUDE_PLUGIN_ROOT}/shared/print.sh' findings-format`

## Step 0 — This project's conventions, resolved when the brief needs them

**State only the `backlog` now** — settled under **Where it is** above, with its source: step 1
looks for the findings documents in it. Step 2 needs no project fact, so a run that finds no
document, or closes its finding as already gone or not a defect, resolves nothing else. When step 3
writes the brief, resolve each fact independently; the first source that settles it wins:

1. **The project's CLAUDE.md** — usually in context; read from disk if not (non-root packages in a
   monorepo).
2. **`.claude/project.md`**, sections `commands`, `tests`. A missing file, section or key are all
   normal.
3. **The repo itself** — manifest scripts, CI, existing test layout.

What each fact feeds:

- **commands** — lint, types, build, each test tier: the brief's `VERIFY`.
- **tests** — where a file of each tier goes and what shape it takes: the brief's `TEST FIRST`.
  Resolve it only when this fix may need a test; one existing test of the tier is also what shows
  whether one fits.

## Step 1 — Pick the finding

**Find the documents** with one grep of the backlog's `docs/findings/` for `^(id|title):`, with
file names. For each kind the format above names, the newest document — the highest `doc-<n>` in
its `id:` line — is the one this run works; an older one only when I name it.

**Never read a findings document whole.** Work it with greps and ranged reads:

- **The checklist** — the open lines: `grep -n "^- \[ \]"`.
- **A finding** — `grep -n "^### NNN "`, then a ranged read from that line to the next `### `.

Step 5 marks the checklist; what each state means:

| Line | Meaning | Picked by a blank run? |
|---|---|---|
| `- [ ] …` | not worked yet | yes |
| `- [x] … — fixed` | applied and verified, or found already gone | no — closed |
| `- [x] … — not a defect: <path:line>` | refuted by the code | no — closed |
| `- [x] … — not a defect: closed by you` | refuted by me | no — closed |
| `- [ ] … — needs you: <question>` | waits on a decision of mine | no — open until I name it |

- **Named** — `code-003`, `test-7`, `bug-001`, in the newest document of that kind; a bare `003`
  where only one newest document has an `003` (more than one has — ask which); or a document's ID
  and a number, `doc-7 003`, in that document, whatever its age. Closed — say so and stop. A
  `needs you` I name again comes with my decision, in my request or in answer to its question
  asked again. Its `Apply` waits on a finding that is
  still open — say which, and ask whether to go ahead anyway.
- **Blank** — the first unmarked open line, in the newest documents, whose finding's `Apply`
  doesn't wait on one that is still open; a closed one, `not a defect` included, no longer blocks.
  With several kinds present, every `bug-` finding comes first, then every `code-`, then
  `test-`, so tests are written against the code as fixed. Nothing left — say so, list each
  `needs you` with its question, and stop.
- **`Apply: together with NNN`** — one fix with NNN: check both, brief both as one, tick both.

No findings document in `docs/findings/` — say so and stop. A checklist line with no `### NNN`
section means the review didn't finish writing — say so and stop.

## Step 2 — Check the finding before anything changes

Read the finding's section, then its `Sites` — ranged reads around the cited lines, not whole files.
Then answer four questions in order, stopping at the first that closes it:

1. **Is it still there?** The code says what the finding quotes. Moved lines aren't a contradiction
   by themselves — a fix its `Apply` line names may have moved them; what matters is whether the
   defect survived. Already gone → `fixed`, nothing to edit; the report says what resolved it.
   Contradicted any other way → `needs you`, the contradiction quoted.
2. **Does the stated case fail?** Only for a finding that claims wrong behaviour — not one about
   speed, structure, naming or tests. Its failing case is in **What's wrong**, or in a `bug-`
   finding's **Reproduce**: an input, the result the code gives, the result it should give. A
   **Reproduce** that quotes the failure has answered this question. Otherwise trace that input —
   the finding's, never one of your own — through the cited lines to its result, into a function
   they call where the trace needs it. The right result → `not a defect`, citing the lines; the
   report gives the trace. The wrong result, as stated → go on. No failing case stated, or no trace
   reaches a result → the code can't settle it: treat the finding as low confidence from here on,
   whatever confidence the review gave it.
3. **Is it real?** Look where its **Check first** points. Where that settles nothing, find the one
   place that would make it fine yourself — the caller that may already validate, the guard, the
   type, the config, the code that produces the failing case's input; for a missing test, a test
   elsewhere in the tree. Grep for it and read only what the grep lands on. Found, and it covers
   every path to the site → `not a defect`, citing the `path:line` that shows it. Whether that
   input ever arrives turns on something outside the repo — production data, another system, an
   outside caller → low confidence from here on, as in 2.
4. **Is it settled?** At high or medium confidence, surviving 1 to 3 settles it. At low — rated so,
   or downgraded in 2 or 3 — read on.

Look no further than the sites, a function the trace steps into, the place **Check first** names
and the one place you find yourself. This is a check, not a second review. A finding this step
closes or leaves open goes straight to step 5.

### Low-confidence findings

**Never apply one on its word.** Settle it the cheapest way that actually settles it:

- **From the code** — question 3 rules the input out → `not a defect`. Question 2 showed the
  failure and question 3 shows the input arrives → settled.
- **With a failing test** — where the doubt is what the code does, and a regression test fits the
  existing test setup (step 3), that test is the settlement: written first, it must fail for the
  stated reason before any production code changes. Step 3 briefs it that way, whatever the fix's
  size. It passes → `not a defect`. A test can't show whether inputs arrive: that doubt goes to the
  next bullet.
- **Neither can** — it turns on intent, production data, or a system outside this repo, or no test
  fits. Ask me: one AskUserQuestion carrying the one thing that would settle it, with the options to
  fix it as the finding's **Direction** says, close it, or leave it open. Open → `needs you`.

## Step 3 — Decide the fix, then apply it

**Resolve the step 0 facts now**, and list them in one short block, each with the source that
settled it. Then **write the brief** — against the code you just read, not the code the review
saw — and show it in chat:

```
FINDING:    <id — title>, with its `together with` partner if any
CONFIRMED:  <what step 2 established: where you looked, what you found, and the failing case's
             trace — input in, result out>
FIX:        <the instruction: files and symbols, and the behaviour that must hold afterwards —
             specific enough that two engineers would produce substantially the same diff>
DON'T:      <what must not change — public API, passing tests, unrelated files, formatting churn;
             for a test- finding, production code, but for the one seam named here>
TEST FIRST: <a regression test for the defect, or a new test for behaviour that works: the file,
             tier, how tests of that tier are written here, the scenario and what it must
             show — or "none">
VERIFY:     <the exact `commands` that prove it, and what passing looks like>
```

Follow the finding's **Direction**. Where it leaves a choice open, make it, and say so. Then
compare the fixed code's conditions with today's and name every input whose result changes — by
reasoning over the conditions, not by sampling values. The failing case should be the only one.

**Never fix defensively** — a guard "just in case", a try/catch around a path nobody showed can fail.

**A test only where it fits the existing setup.** This run fixes code; it doesn't build test
infrastructure. A regression test belongs in `TEST FIRST` only where the project already has tests
of that tier and this one can be written the way they are — no new framework, tier, config, fixture
or mock scaffolding. None fits → `TEST FIRST: none`. In doubt → it is my call: ask, as below.

**Ask me before applying when the brief decides something the Direction didn't** — a public name or
signature, an error-handling policy, behaviour a caller or user can observe, a file outside the
`Sites`, a test that may not fit the existing setup — **or when the Direction changes the result for
an input the code already handles right**: name that input. Name the decision the brief makes, and
offer: apply it, apply it with my change, leave it open (`needs you`), or close it (`not a defect`).
Otherwise go ahead without asking — the diff is mine to read before I commit.

**Baseline.** Run `git stash create` — it prints a commit holding the working tree as it is and
changes nothing; empty output means the tree is clean, so use `HEAD` — then
`git status --porcelain`. Step 4 measures the fix against these, so my own uncommitted changes
never count as part of it.

**Small — apply it yourself:** one file, a handful of lines, `TEST FIRST: none`. Follow the brief to
the letter. An edit to CLAUDE.md or `.claude/project.md` is always yours, under the test in step 6
for what CLAUDE.md is worth: keep it out of a brief you dispatch.

**Anything else — dispatch one `finding-fixer` subagent**, `run_in_background: false`, with the
brief as its prompt, plus:

- **For a low-confidence finding settled by a test: stop after the failing run.**
- **The tier commands from `commands`, named as a fallback only.**

Pass nothing else — not the findings document, not the review. What comes back:

- **DONE** — step 4.
- **REPRODUCED** — the regression test, stopped before the fix. Read it and run it yourself: it
  must fail *because of the defect*, not on an import, a typo or a fixture. It does → the finding is
  settled; resume the same subagent to apply the fix. It doesn't → a wrong test, below.
- **NOT REPRODUCED** — the regression test passed before any fix. Read it. It really exercises the
  defect → `not a defect`; remove what it added. It doesn't → a wrong test: resume the subagent with
  what's wrong with it.
- **BLOCKED** — the brief or the finding's **Direction** settles it in its own words → quote them
  and resume the same subagent. Otherwise the decision is mine: ask me, carrying its question as
  written. I leave it → `needs you`.

**The subagent gets one round back, in all** — a wrong test here or a failure in step 4 spends it.

## Step 4 — Prove it

Never take "done" from the subagent's report, nor from your own edit:

- **Read the fix's diff** — `git diff <baseline>`, plus the files new in `git status --porcelain`
  since the baseline and any others the report lists. A file already untracked at the baseline
  shows in neither: read the edited region itself, by ranged read. It touches what `FIX` and
  `TEST FIRST` name, and nothing `DON'T` forbids.
- **Run `VERIFY` yourself** and read the output — the brief's commands, not the project's full
  gate. For a new test of working behaviour, read the report's run with the behaviour broken
  against the test's assertions: one that can't fail is a failure here.

Something fails → resume the same subagent, if its round is unspent, with the failing command and
its output quoted, or the stray change named — not your paraphrase. Your own small fix gets one
more attempt the same way. Still failing → `needs you`: leave the changes in the tree, list them,
and quote the failure. Undoing them is my call.

## Step 5 — Tick it off

Edit only the finding's checklist line, keeping its text and appending the outcome in the form the
step 1 table shows; a `needs you` question fits on one line. A `together with` pair gets both lines. A `needs you` line worked again has its suffix replaced.

## Step 6 — Record what outlasts the finding

If the run confirmed a fact about the repo worth recording, add it to `.claude/project.md` or
CLAUDE.md. Ask me first only if it is a rule for how to work. CLAUDE.md costs context in every
session: add a fact there only if Claude would otherwise get it wrong, can't quickly see it in the
repo, and will need it often.

## Step 7 — Report

In chat, under 150 words: the finding and its outcome; for a fix, the files changed and the `VERIFY`
outcome; for `not a defect`, the code that refuted it; for `needs you`, the question. Then what's
next — re-run the checklist grep for the next open finding and how many remain — and any edit
to `.claude/project.md` or CLAUDE.md, quoted. Anything else noticed along the way goes here too, unfixed, for a
review to pick up.

Then stop: one finding per run, its `together with` partner aside.
