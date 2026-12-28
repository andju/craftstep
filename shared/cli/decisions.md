**Create a decision record** in the backlog's `decisions/`.
`backlog decision create '<title>' -s <status>`, which prints `Created decision decision-<n>`; find
its file with one grep of `decisions/` for that `id:` line, and replace everything below its front
matter — the CLI wrote empty sections there — with the record.
