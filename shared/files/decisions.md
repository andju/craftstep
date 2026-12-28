**Create a decision record** in the backlog's `decisions/`. The file is `decision-<n> - <title>.md`,
the title with spaces turned into `-` and anything but letters, digits, `-` and `.` dropped, and
`<n>` the highest `decision-<n>` among the `id:` lines of the files in `decisions/` and
`archive/decisions/`, plus one, ignoring leading zeros and letter case — never from file names,
since the board names a new record after its title alone. It opens with this front matter, `title`
single-quoted, a `'` inside doubled (`'Don''t'`):

```markdown
---
id: decision-<n>
title: '<title>'
date: '<YYYY-MM-DD>'
status: <proposed | accepted>
---
```
