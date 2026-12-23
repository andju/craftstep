**The backlog folder** holds every file the craftstep skills hand over between runs, in the file
format of [Backlog.md](https://github.com/MrLesk/Backlog.md), so I can follow it on a board. Without a
**How records are written** section below, never run the `backlog` CLI.

**If this skill writes to the backlog, stop before writing anything** where the project's CLAUDE.md,
or a file it imports such as `AGENTS.md`, rules out editing the backlog's files directly.
Backlog.md's own agent instructions do: they allow changes through the CLI only, and the skills
always write some text straight into the files. Stop too if it says to use the CLI for records and
**How records are written** says to edit the files. Quote the instruction, say what it conflicts
with — in the second case with the source given there — and point me to
[the setup the skills need](https://github.com/andju/craftstep/blob/main/docs/backlog-board.md#the-setup-the-skills-need),
which says how to fix it. Then end the run: don't offer to go on regardless. Once it's fixed I need a
new session, since this one still holds the old instructions.

**What's in it**: backlog entries in `tasks/` and `drafts/`, findings documents in `docs/findings/`,
spike reports in `docs/spikes/`, and decision records in `decisions/`, unless the repo keeps its own
elsewhere. Every other file in it, `config.yml` included, is mine: leave it alone.

**The archive** — `archive/` and `completed/` — is mine too. Never edit, create, move or delete a
file in it; only `/craftstep:backlog archive` and `drop` move a file in or out, at my word. Never
read what an archived file says: take only its file name and its `id:` line, to number a new ID,
and the `status:` line of a task that a dependency names.

**By ID.** I may name a findings document or spike report by its ID, `doc-7`: it is the file anywhere
under `docs/` whose `id:` line is `doc-7`. A decision record named `decision-3` is the file in
`decisions/` whose `id:` line is `decision-3`. Go by that line, never by the file name: a file the
board created has no ID in its name. Ignore leading zeros and letter case.

A folder a CLAUDE.md names doesn't count: if one does, say so in the report.
