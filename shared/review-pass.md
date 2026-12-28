**The review set** is the explicit list of files a review reads, settled and printed before any of
it is read. A range is resolved against the repo's actual default branch, not an assumed `main`. An
empty scope is settled with AskUserQuestion, offering the scopes this repo actually has, each with
its file count so the choice is grounded. Never in the set: generated, vendored and lockfile paths,
everything under the backlog folder, and anything not readable as text.

**Size the set before reading it — a file count doesn't bound it.** Count the lines the pass will
read with Grep in count mode on `^`: it gives current line counts for tracked and untracked files
alike. In a diff scope — a range, or uncommitted changes — a file over about 400 lines counts only
for its changed lines and their context. Print the total with a token estimate, at about 12 tokens
a line.

**The budget protects my money, not the context window.** Everything read is paid for again on
every later turn, so cost grows faster than the set does. Above about 8,000 lines, stop and ask me:
narrow the scope, split it into several runs, or go ahead in full knowing the estimate. Never
quietly do a shallow pass instead: one produces confident-sounding noise.

**In a diff scope the unit of review is the change, not the file.** A file up to about 400 lines is
read whole, with `git diff -U0` on it — same base as the scope — to mark what changed. A larger one
is read as `git diff -W`, the change with its enclosing functions, plus a ranged read where a hunk
needs more. A new file is read whole.

**One pass, all lenses.** Walk the set once, applying every lens per file rather than re-scanning
per lens. Never re-read a whole file: capture the line numbers and snippets you need at read time. A
grep, or a ranged read of a few dozen lines, to confirm or refute one specific finding is fine — it
costs less than leaving the finding at low confidence for `/craftstep:fix` to settle.

**Evidence.** Every finding cites `path:line` you actually read, its snippet captured as you read
it. Never report on a file you didn't open. A finding you can't confirm from the code is written at
low confidence with the one thing that would settle it. A clean scope produces an empty checklist,
and saying so is the correct outcome — never pad it.

**The document** is a new one in the backlog's `docs/findings/`, in the findings format above; an
earlier review stays as it is. Start it as **Starting a document** above says. A long one goes in
parts: the header and checklist first, then the findings, appended in order with Edit.
