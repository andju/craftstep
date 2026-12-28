**Record operations.** What a skill does to an entry goes through one of these. Everything else in
an entry is a direct edit. The CLI picks IDs and file names itself.

- **Create an entry.** `backlog task create '<title>' -s '<column>' --ordinal <n>`, adding
  `--dep <ID>` per dependency, `-l slice` for a slice and `--doc '<path>'` for a decision record.
  It prints `Created task TASK-<n>` and the file's path. A draft: `backlog draft create '<title>'`,
  which prints `Created draft DRAFT-<n>`. Then write the description into that file, below the
  front matter, as the entries' format shows.
- **Move an entry** — to another column, another place, or both: `backlog task edit <ID>` with
  `-s '<column>'`, `--ordinal <n>`, or both. Into `Done`, the CLI refuses while an acceptance
  criterion or a Definition of Done item is unticked, and lists them: repeat the command with
  `--force`, leave their boxes unticked, and name them in the report.
- **Add to an entry's lists.** `backlog task edit <ID>` with `--add-dep <ID>`, `--add-label slice`
  or `--add-doc '<path>'`. Never `--dep`, `-l` or `--doc` on an edit: they replace the whole list.
  The CLI refuses a dependency on a task it can't find.
- **Tick or untick a criterion.** `backlog task edit <ID> --check-ac <n>` or `--uncheck-ac <n>`.
- **Promote a draft** to a task. `backlog draft promote <DRAFT-ID>`, which prints the new
  `TASK-<n>` and puts it in `To Do`; then move it where it goes.
- **Demote an entry** to a draft. `backlog task demote <ID>`, which prints the new `DRAFT-<n>`; it
  leaves the old `status:` line in place, so a draft is known by its folder.
- **Archive an entry.** `backlog task archive <ID>` or `backlog draft archive <DRAFT-ID>`.
- **Delete an entry.** Archive it as above, then `backlog task delete <ID>` — with `--force` for a
  task that was in `Done` — or `backlog draft delete <DRAFT-ID>`. Backlog.md then takes the ID out
  of every entry that listed it and prints them: name them in the report.
