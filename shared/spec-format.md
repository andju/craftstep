**An entry with a spec** is a backlog entry in `In Progress` whose file holds its spec as well.
`/craftstep:spec` writes the spec into it, `/craftstep:implement` works from it and keeps its log
in it, and `/craftstep:wrap-up` closes it. After the front matter come up to five sections, each a
`## ` heading with its content between Backlog.md's marker lines, in this order:

````markdown
## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
<the origin line>

<the feature: what we're building, and the requirements>
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 <criterion>
- [ ] #2 <criterion>
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
### Approach

…

### Work items

1. [ ] <what the item does>

…
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
<the implementation log>
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
<what was built, and what was left>
<!-- SECTION:FINAL_SUMMARY:END -->
````

- **The spec** is the description, the acceptance criteria and the implementation plan together.
  The description holds the spec's **feature** — what is being built, and the requirements — below
  the entry's origin line; the plan holds the rest of the spec, under the `### ` headings
  `/craftstep:spec` gives. **The log** is the implementation notes. A section not written yet is
  left out, heading and markers included.
- **The origin line** is the description's first line — `Added directly on …`, `Cut from …` or
  `Created with its spec on …` — and says where the entry came from. An entry without one has the
  feature alone.
- **Who writes what.** `/craftstep:spec` writes the description — keeping the origin line, and
  replacing the rest, the request the entry held before it got its spec — the acceptance criteria
  and the implementation plan; `/craftstep:implement` the implementation notes and the criteria's
  boxes; its subagent the work items' boxes; `/craftstep:wrap-up` the final summary.
- **Acceptance criteria** are numbered from 1, one line each, with no continuation lines: the board
  rebuilds those lines from their text. A box is ticked, `- [x] #<n>`, only once
  `/craftstep:implement` has proven the criterion.
- **Inside a section**, headings are `### ` or deeper, never `## `. Comments such as
  `<!-- Is this right? -->` are fine; a line shaped like a marker, `<!-- SECTION:…:BEGIN -->`, is
  not.
- Sections the board added — `Definition of Done`, `Comments` — are mine: leave them as they are.
