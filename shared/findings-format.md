A findings document is a checklist of findings for `/craftstep:fix` to work through, one finding per
run. It is a document in the backlog folder's `docs/findings/`, and its title says its kind:

| Kind | Written by | Title | A finding is named |
|---|---|---|---|
| Code review | `/craftstep:review-code` | `Code review — <scope>` | `code-003` |
| Test review | `/craftstep:review-tests` | `Test review — <scope>` | `test-007` |
| Bug findings | `/craftstep:diagnose` | `Bug findings` | `bug-001` |

Each review writes a new document. `/craftstep:diagnose` adds to the newest bug findings document,
or starts one when there is none. The newest document of a kind is the one with the highest
`doc-<n>`; `/craftstep:fix` looks a finding up there, and in an older one only when I name that
document's ID along with the number: `doc-7 003`.

**The shape.** After the front matter, in this order:

1. **The header** — a `# ` title line, and for a review a short summary under it; the skill writing
   the document gives both.
2. **`## Checklist`** — one line per finding, in number order:

   ```markdown
   - [ ] **001** · <severity> · <category> — <title>
   - [ ] **002** · <severity> · <category> · low confidence — <title>
   ```

   `· low confidence` only at low confidence. The writer leaves every box empty: the checklist is
   `/craftstep:fix`'s to tick off.
3. **`## Systemic patterns`** — reviews only: the three to five patterns worth fixing at the root
   rather than per instance. One that is itself actionable is a finding of its own, named here by
   number.
4. **`## Findings`** — one section per finding, in number order:

````markdown
### 001 — <title>

- **Category:** <one of the categories the skill writing it lists>
- **Severity:** critical | high | medium | low
- **Confidence:** high | medium | low
- <the fields of its own the skill writing it adds, if any>
- **Sites:** `path:line`, `path:line-range`
- **Apply:** independent | after NNN | together with NNN

<the paragraphs of its own the skill writing it adds, if any>

**What's wrong.** Quoted from the code, for someone who has never opened this repo. A claim of
wrong behaviour states its failing case: an input, the result the code gives for it and the result
it should give — traced through the quoted lines, not inferred from them. A `bug-` finding's
**Reproduce**, when it quotes the failure, is its failing case. A trace that ends in the right
result is no finding; one you can't take to a result is a low-confidence finding.

**Why it matters.** The concrete consequence.

**Direction.** Which way the fix goes. Not the edit itself.

**Check first.** The one place that would make this fine, if anything does — for wrong behaviour,
what would keep the failing case's input from arriving. At low confidence: the one thing that would
settle it. One outside the code — production data, another system — makes the finding low
confidence.
````

**Numbers** are three digits, zero-padded, in the order fixes should be applied. A checklist line
and its section carry the same number and title. **`Apply`** says what a fix waits on: `after NNN`
— that finding is fixed first; `together with NNN` — the two are one fix, checked, briefed and
ticked together.

**One finding is one fix.** Merge findings that share a root cause, repeat one mechanical change
across sites, or would leave the code inconsistent if fixed apart. **Two findings must never point
opposite ways on the same lines** — merge them, or state the dependency in `Apply`.

**Write what only this run knows, and stop there.** The fixer confirms each finding against the
code and decides the edit itself, against the code as it is by then — earlier fixes will have moved
it. What it can't get from the code is what this run saw: every site, how findings depend on each
other, which way a fix should go and what it must stay consistent with. The edit, what it mustn't
touch and the commands that prove it are the fixer's; don't write them.

**The fixer reads one section, never the whole document.** Each finding stands alone: no section
leans on another, or on the systemic patterns, except by number.
