---
name: team-lead-split
description: Planning Agent skill — verify the estimate is complete, split the spec into implementation tasks in docs/features/, and persist plan_status.
---

Input: spec path (`docs/specs/<feature>.md`) and starting ticket number (`T-NNN`).

1. **Mandatory precondition check**: read `docs/specs/<feature>.md`:
   - Require `ba_status: done`, `status: approved`, AND `estimate_status: done` (with non-empty `estimate`).
   - If `estimate_status` is `in-progress` (started estimating, not yet finished) or `todo`, **SKIP for now** and return `SKIPPED: spec <feature> estimate_status=<val> — Planning Agent must complete estimation first`.
   - If `plan_status` is `in-progress` or `done`, **SKIP** duplicate splitting.
2. Set `plan_status: in-progress` in `docs/specs/<feature>.md`.
3. Read `AGENTS.md`, `architecture.md`, `docs/features/_TEMPLATE.md`, and touched code. Use **CodeGraph** (or **Sourcegraph** / **Aider** repo-map, falling back to `Grep`/`Glob`) to map symbol dependencies, exact file paths, and verify parallel tasks have disjoint write sets.
4. Decompose into atomic tasks `docs/features/T-<NNN>-<kebab-slug>.md` sized `XS | S | M` (split anything larger than `M`):
   - **Zero guesswork for implementation models**: exact file paths, symbol/API/CLI signatures, types, validation rules, error paths, and ordered steps.
   - **Disjoint parallel writes**: independent tasks in the same wave must not edit the same files; otherwise chain via `depends_on`.
   - **Contract-first**: lock interfaces in `## Contracts & constraints` so Engineer (`eng-implement`) and QA (`qa-suite`) can work in parallel.
   - **Initial task states**: `status: todo`, `review_status: todo`, `qa_suite_status: todo`.
   - **Full coverage**: every `FR-x` and `AC-x` maps to at least one task with explicit verification commands.
5. **Output artifact state**: update `docs/specs/<feature>.md` to `plan_status: done` and `status: planned`.
6. Return the task table (`id | title | area | size | depends_on | files`), parallel wave schedule, and parallel QA readiness. Do not implement code or commit.
