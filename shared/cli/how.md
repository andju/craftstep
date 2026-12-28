Only the record operations go through the CLI: creating, moving, archiving and deleting a record,
its lists, its criteria's boxes. Text between a section's markers — a description, a plan, notes, a
summary, the body of a document or decision record — and the boxes of work items and findings are
edited in the file. Run each command from the repo root, every value in single quotes, a `'` inside
written `'\''`. A command that fails has changed nothing: quote its message and stop that
operation — never redo it by editing the file. The first command may add a `backlog_data_version`
line to Backlog.md's config file; leave it, and name it in the report.
