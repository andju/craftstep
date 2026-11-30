# Alternative frameworks

craftstep is one of several attempts to bring discipline to AI-assisted development, but it's deliberately narrower than most: it supplies expertise for individual steps you invoke, not a methodology that runs your process for you.

[mattpocock-skills](https://github.com/mattpocock/skills) starts from the same complaint — frameworks that own the process take away your control — and answers it with small, composable skills: get grilled about a plan, turn it into a spec, split that into tracer-bullet tickets, implement, review the diff against your standards and the spec. It carries a discipline of its own: implementation drives red-green-refactor TDD at agreed seams, a `GLOSSARY.md` and ADRs keep one domain language, and specs and tickets go to your issue tracker — GitHub, GitLab or a local folder. You type the skills that orchestrate; the ones that hold the discipline, TDD and code review among them, the agent can also reach for on its own.

> craftstep shares the stance but not the discipline: no skill fires on its own, none asks for test-first or a glossary, and there is no tracker to configure — each step leaves a plain file in your working tree. It is also narrower: the steps of one change, from decision to wrap-up, with nothing around them for triage or handoffs.

[OpenSpec](https://github.com/Fission-AI/OpenSpec) makes the same first move — agree on a spec before any code is written — and then keeps the spec. Each change gets a folder with a proposal, a design, a task list and spec deltas (requirements with WHEN/THEN scenarios); `/opsx:apply` works through the tasks, and archiving the change merges its deltas into `openspec/specs/`, a living description of what the system does. An npm CLI installs its slash commands into 30+ AI assistants, and it is built for existing codebases as much as new ones.

> craftstep keeps a record of *why* — the decision records — but not of *what*: its spec serves one change, and once that change is in, the code is the source of truth and the file is yours to delete. There is no CLI or folder convention to adopt, and the weight sits on the steps around the spec rather than on its format — an interview that pushes back before it's written, a gate and proven acceptance criteria after implementation, and reviews from a session that never saw the code being written.

## Further afield

- [feature-dev](https://github.com/anthropics/claude-code/tree/main/plugins/feature-dev), Anthropic's own plugin, covers the same lifecycle as one command: seven phases in a single session, with the plan and the findings held in its context. craftstep splits it into steps you invoke one at a time, each handing over through a file.
- [Superpowers](https://github.com/obra/superpowers)' skills fire automatically and carry a methodology: an approved design doc before any plan, then strict TDD. craftstep never triggers itself and requires neither.
- [GSD Core](https://github.com/open-gsd/gsd-core) drives a phase loop of its own across sessions and parallel subagents, carrying project state forward. craftstep skills keep no state of their own between invocations: what one run leaves for the next — a ticked work item, a logged decision — is a file you can read and edit.
- [gstack](https://github.com/garrytan/gstack) models an entire organization — CEO, engineering manager, designer, security officer, release engineer — each a command with its own gate. craftstep stands in for the steps a solo engineer already owns, not for roles.
