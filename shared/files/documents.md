**Starting a document.** Write the file `doc-<n> - <title>.md` in the subfolder its skill names: the
title with spaces turned into `-` and anything but letters, digits, `-` and `.` dropped. `<n>` is the
next free number — the highest `doc-<n>` among the `id:` lines of the files anywhere under `docs/`
and `archive/docs/`, plus one, ignoring leading zeros and letter case. Never number from file names:
the board names a new document after its title alone. It opens with this front matter, `title`
single-quoted, a `'` inside doubled (`'Don''t'`), and the body goes below it:

```markdown
---
id: doc-<n>
title: '<title>'
created_date: '<YYYY-MM-DD>'
---
```
