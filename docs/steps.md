# The steps in detail

What each skill does, what it leaves behind, and what it needs from a model.
For which steps a change needs, see [How to use it](../README.md#how-to-use-it).

Each step says what it needs from a model, then which model meets that today.
Line-ups change faster than the demands of a step do, so when the
recommendation dates, the first part still tells you what to pick.

- [Setup](#setup)
- [Spec](#spec)
  - [Spec from the backlog](#spec-from-the-backlog)
- [Review the spec](#review-the-spec)
- [Implement](#implement)
- [Review code and tests](#review-code-and-tests)
- [Fix](#fix)
- [Wrap up](#wrap-up)
- [Backlog](#backlog)
- [Diagnose](#diagnose)
- [Design solution](#design-solution)
  - [Design a backlog entry](#design-a-backlog-entry)
- [Spike](#spike)
  - [Finishing a proposed design](#finishing-a-proposed-design)

## Setup

```
/craftstep:setup
```

Creates the [project.md](configuration.md#projectmd) file. It works each
section out from your project, shows you the draft with the evidence behind
every value, and asks you to accept, replace or omit each one before writing.
Sections your `CLAUDE.md` already covers are dropped, and a section whose value
only matches the documented default is recommended for omission. So a repo
might end up with a short file or none at all. Re-run it later and it adds
what's missing, leaving the sections you already have untouched.

**Recommended model: Haiku.** What it needs from a model: speed, not
judgement. It reads the repo, proposes, and writes one short file — every value
passes your acceptance before it lands, so a wrong guess costs a keystroke.

## Spec

```
/craftstep:spec Add user authentication with OAuth
```

It interviews you to clarify open points and writes an implementation-ready
spec into the feature's backlog entry, which moves to `In Progress` — a
feature that isn't in the backlog yet gets a new entry. This is the cheapest
point at which to change your mind: a wrong assumption caught in the spec costs
a sentence, the same one caught later costs a rewrite. Where a decision rests on
what your production data holds, it asks you, with the query that settles it.

Spec is for features. A review finding goes to [Fix](#fix), and a bug you
found yourself to [Diagnose](#diagnose), which turns it into a finding.

### Spec from the backlog

To write the spec for the next entry in the [backlog](backlog-folder.md#entries)
instead of a description, start a fresh session:

```
/craftstep:spec next
```

`next` takes the first entry in `To Do` whose dependencies are done; give an
entry's ID or title instead to pick that one. The entry stands in for the
feature description, so what it records as settled isn't asked again, and the
spec is written into it. From there the feature path runs unchanged. Name an
entry that is already in `In Progress` and Spec revises the spec it holds.

An entry in `Needs design` still needs its approach chosen. Name one and Spec
stops and points you to [Design solution](#design-a-backlog-entry) first.

**Recommended model: Opus (xhigh).** What it needs from a model: completeness,
and the nerve to push back. The spec is executed literally by the next step, so
it has to be right about the codebase and complete enough that nothing is left
to decide later — and the interview has to push back where the spec won't work.
Those two degrade before anything else does on a smaller model, and a spec that
hedges still reads fine.

## Review the spec

Open the entry Spec named — its file, `backlog/tasks/task-12 - ….md`, or its
task page on the board — review the spec, add comments if needed
(e.g., `<!-- Revisit if this statement is correct. -->`) and ask Claude Code to
review your comments. If you are using Visual Studio Code, I recommend the extension
[Markdown Pro](https://marketplace.visualstudio.com/items?itemName=AmartyaKhan.markdown-pro-commenter)
to add comments.

> [!WARNING]
> Opening Markdown Pro's edit mode (double-click) destroys the format of the
> spec, even before you save. Save your comments regularly, and if you end up in
> edit mode, don't save.

## Implement

Start the implementation in a fresh session:

```
/craftstep:implement
```

It will implement the spec of the entry in `In Progress` — name one,
`/craftstep:implement TASK-12`, when there are several — working one item at a
time and verifying each before starting the next. Where the codebase
contradicts the spec it stops and asks. Each acceptance criterion it proves is
ticked in the entry, so its card on the board shows how far it got.

Your answers outlast the session. Each decision you take during a run — the
answer to a contradiction it stopped on, a constraint you add, an approval —
goes into an implementation log in the entry's Implementation Notes the moment
you give it, along with what the run found the spec got
wrong and, when it stops short, which items are still open and why. The next
run reads the log first and asks nothing it records again; the spec itself
stays as you agreed it. A finding that outlasts the spec, such as the syntax
for running a single test, the report proposes for your `CLAUDE.md` or
`project.md`.

**Recommended model: Opus (high–xhigh) for the session.** What it needs from a
model: scepticism on top, diligence underneath. The step splits across two
models. Your session's model clears the spec for dispatch, then runs the full
gate and proves every acceptance criterion itself; the work items go to a
subagent on a cheaper, mid-tier model (the `sonnet` alias, set in
[spec-implementer.md](../agents/spec-implementer.md)), with at most two fix
rounds. Implementation is the token-heaviest step, so that is where a cheaper
model saves the most — and the result is checked by a model that didn't write
it.

## Review code and tests

With the code written, it is time to validate it. craftstep provides two
different commands for code and tests:

```
/craftstep:review-code uncommitted changes
/craftstep:review-tests uncommitted changes
```

Each review writes a new document into the backlog's `docs/findings/`: a
checklist on top, then for each finding what's wrong, where, and which way the
fix should go. Not the
fix itself — [`/craftstep:fix`](#fix) decides that.

The two reviews are independent; run either, both, or neither. Skipping
`review-tests` on a change with no test surface is normal.

**Recommended model: Opus (code: xhigh, tests: xhigh–max).** What it needs from
a model: thoroughness you can't check afterwards. A missed finding leaves no
trace — you can't tell a thorough review from a shallow one by reading the
document it produced — and each run reads its file set once, applying every
lens as it goes. `review-tests` spends half its pass on the tests that *aren't*
there, which needs a model of the covered code rather than a scan of the suite.
Neither review is expensive: a bounded set of files in, one short document out.
Each sizes its set before reading, prints a token estimate, and asks before
going past about 8,000 lines.

## Fix

Work the findings off one at a time — the one you name, or the next one still
open in the newest review of each kind (`/craftstep:fix doc-7 003` reaches an
older one):

```
/craftstep:fix
```

Each run starts by checking the finding against the code as it is now — it is
a claim from one read, and earlier fixes may have moved things. A finding of
wrong behaviour names its failing case — an input, the result the code gives,
the result it should give — and the fixer traces exactly that case through the
code. If the case can't be traced to a result, or whether its input ever
occurs turns on data outside the repo, the finding counts as low confidence,
whatever the review rated it. A low-confidence finding is never applied on its
word: it is settled from the code, by a regression test that has to fail
first, or by asking you.

Mechanical fixes go ahead, since the diff is yours to read before you commit.
It asks first where a fix decides something the finding left open — a public
name, an error-handling policy, behaviour a caller can see — or would change a
result the code already gets right. It fixes code rather than building tests:
a regression test goes in only where it fits the project's existing tests, and
when that's in doubt, it asks too.

A fix too large for one run — one that needs design decisions or several steps
— is left open as needing you. Once Fix has confirmed the defect, write its
spec with [Spec](#spec), described as the change to make. Spec doesn't take a
finding itself: it would build on a claim nobody checked.

Each run ticks its finding off in the checklist — fixed, not a defect, or left
open because it needs you. One finding per run, each in a fresh session, since
a review's worth of fixes in one context pays for every earlier one again on
every turn.

**Recommended model: Opus (high) for the session.** What it needs from a model:
doubt before the edit, judgement in the fix, diligence in the edit. The same
split as [Implement](#implement): your session's model checks the finding,
decides the fix and applies the smallest ones itself; anything larger goes to a
subagent on the `sonnet` alias (set in
[finding-fixer.md](../agents/finding-fixer.md)), whose checks the session
re-runs.

## Wrap up

When the feature is done, close it out:

```
/craftstep:wrap-up
```

It closes the entry in `In Progress` — name one, `/craftstep:wrap-up TASK-12`,
when there are several — in four steps:

1. **Asks about unfinished work items.** If any are left, you choose: go back
   and finish them, defer them, or drop them as no longer needed — item by item
   if you like. Dropped ones are named in the report and the commit message.
2. **Parks what the spec deferred.** Every slice under the spec's **Deferred**
   heading becomes a new entry in the backlog, complete enough to write a spec
   from on its own, with the decisions from the implementation log in the
   entries they bear on. Work items you deferred become one more entry, the
   feature's remainder, placed ahead of the slices.
3. **Closes the feature's entry.** It moves to `Done` with a final summary of
   what was built, dropped and parked; the spec and log stay in it as the
   record. Entries that depend on it gain the new entries as dependencies, so
   they wait for the whole feature, not just this spec.
4. **Drafts a commit message** from the spec and the decisions in its log, as
   the last thing in its final report; it never commits.

It deletes nothing. Findings documents and spike reports are outside its scope:
it neither reports on them nor archives them.

**Recommended model: Sonnet.** What it needs from a model: diligence, not
judgement. It carries text from one file to another and summarizes a spec;
nothing in it is a call the spec hasn't already made.

## Backlog

Wrap-up parks every slice a feature deferred in the
[backlog](backlog-folder.md#entries), and `spec next` takes them out again —
see [Spec from the backlog](#spec-from-the-backlog). Not everything in the
backlog has to come from a wrap-up. Park a whole feature there by hand:

```
/craftstep:backlog add Export invoices as PDF
```

A short interview records what it covers, what you've already settled, why
it's wanted and what it depends on — no spec, and no guesses: anything
unsettled goes in as an open point for the spec interview. It goes to
`To Do`, unless you say its approach still has to be designed — then to
`Needs design`. Ask for `Later` or the drafts, and it goes there instead. It
isn't split either; an entry can be bigger than one spec, and `/craftstep:spec`
settles the size when it gets there, sending the slices it cuts back through
wrap-up.

The order within a column is the priority. Entries from wrap-up carry the
`slice` label and name the feature they were cut from; hand-added ones carry
no such label. By default unfinished work comes first: new hand-added entries
go below the slices, and wrap-up puts its slices above the hand-added ones.
[Backlog board](backlog-board.md#using-it) describes how the board entries can
be managed.

**Recommended model: Sonnet.** What it needs from a model: restraint, not
depth. The interview has to write down what you said and leave the gaps open
rather than fill them with a plausible guess — and stop short of writing a
spec. Moving and dropping entries are mechanical.

## Diagnose

Something is broken and you don't know why. A fix written before the cause is
known tends to patch the line that throws rather than the one that is wrong.

```
/craftstep:diagnose Saving a draft twice throws "duplicate key" in orders.test.ts
```

It pins the symptom, reproduces it with the cheapest command that shows it, and
works back to the root cause one hypothesis at a time — stopping to ask after
three that didn't hold. It edits no code: the result is one finding in the
newest bug findings document in the backlog's `docs/findings/`, with the
reproduction, the mechanism and the direction of the fix, which `/craftstep:fix bug-001`
then works off like any review finding. A cause it couldn't confirm is written
at low confidence, so the fixer settles it with a failing test before changing
anything.

**Recommended model: Opus (high–xhigh).** What it needs from a model: the
discipline to check before believing. The failure mode is a plausible cause
accepted without a test of it.

## Design solution

For when the *approach* is unsettled, not just the scope. The signals: more
than one plausible architecture, a choice that's expensive to reverse (a
schema, a public API, a dependency you'll live with), or a decision someone
will ask you to justify a year from now.

```
/craftstep:design-solution Migrate to a microservices architecture
```

It interviews you, agrees the criteria *before* weighing anything, puts
genuinely different options against them, and recommends one — writing a
decision record under `decisions`: the backlog's `decisions/`, where the board
shows it, unless your repo keeps its records elsewhere. Run `/craftstep:spec`
(in a fresh session) next, and use the record as input. From there the feature
path runs unchanged.

A design can take a second round the same way a spec can — see
[Spike](#spike).

### Design a backlog entry

An entry in the backlog's `Needs design` column still needs its approach chosen.
Give its ID or title instead of a problem:

```
/craftstep:design-solution TASK-12
```

The entry becomes the problem statement. Once the record is written, it is
linked into the entry and the entry moves to the end of `To Do` — so
`/craftstep:spec next` reaches it with the decision already made.

**Recommended model: Opus, or Fable for a one-way door (xhigh).** What it needs
from a model: judgement nothing will check, and restraint. Nothing downstream
checks a decision record: a weak one doesn't fail a test, it quietly misdirects
every spec written after it. The step also asks for self-restraint — hold three
or four genuinely different options at their strongest, and recommend none of
them before the criteria are agreed — which is what a smaller model drops
first, leaving one idea at three sizes. It costs an interview and one document,
so there is little to save here and a lot to lose; where the choice is
expensive to reverse, the most capable model's extra reasoning is worth the
price on that few thousand tokens.

## Spike

Sometimes a decision hangs on a question only running code answers: is the
library fast enough, does the API return what the option needs.

```
/craftstep:spike Can the PDF renderer handle 500-page documents under 2 seconds?
```

It agrees the question with you — and what result means yes, no or inconclusive
— before writing anything, then builds the least that answers it in a separate
git worktree, so your working tree is never touched. The result is a spike
report, a new document in the backlog's `docs/spikes/`: the answer, the
evidence, and what the spike doesn't show. The code is thrown away; anything
worth keeping is rebuilt through `/craftstep:spec`. Point
`/craftstep:design-solution` or `/craftstep:spec` at the report to use it.

### Finishing a proposed design

When a recommendation rests on something nobody has tested, the decision
record is written as `proposed` and names that assumption as a spike question.
Spike it, then finish the record in a fresh session:

```
/craftstep:spike decision-7
/craftstep:design-solution decision-7 doc-4
```

A record in the backlog and a spike report are named by their IDs; a record
kept elsewhere, by its path.

The second run doesn't interview again. The criteria agreed in the first round
stay frozen — evidence may change which option wins, not what the options are
judged on — and the same record is rewritten in place as `accepted`. An
`accepted` record is never revised: reopening it is a new run and a new record.

What has to last from the report is carried into the decision record, which
never links back to it.

**Recommended model: Sonnet, or Opus (medium).** What it needs from a model:
speed, and honesty about the result. The code is disposable, so quality buys
nothing; what matters is stopping at the answer and reporting *inconclusive*
when that is what it is.
