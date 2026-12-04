---
name: qa-suite
description: QA skill — verify spec/plan state, create an executable test suite in the feature checkout or an optional QA worktree, and record traceability in docs/qa/<feature>.md.
---

Input: feature name, spec path (`docs/specs/<feature>.md`), task ID(s), and workspace path (the `sdlc/<feature>` checkout by default, or an optional QA worktree).

1. **Mandatory precondition check**:
   - Read `<workspace>/docs/specs/<feature>.md` and target task file(s).
   - Require spec `ba_status: done` and `plan_status: done`. If `plan_status` is `todo` or `in-progress`, **SKIP for now** (`SKIPPED: Planning Agent has not finished splitting tasks`).
   - Check `<workspace>/docs/qa/<feature>.md` (if present): if `qa_suite_status` is `in-progress` or `ready` for this exact task scope, **SKIP** duplicate authoring.
2. Initialize/update `<workspace>/docs/qa/<feature>.md` (from `docs/qa/_TEMPLATE.md`) with `qa_suite_status: in-progress`.
3. Read `FR-x`, `AC-x`, `## Interfaces and contracts`, and task `## Contracts & constraints` / `## Acceptance criteria`. Use **CodeGraph** (or **Sourcegraph** / **Aider** repo-map) to trace call paths and boundary dependencies.
4. Design a traceability matrix mapping every `AC-x` and task criterion to explicit test cases (happy path, validation errors, edge cases, failure/empty states).
5. Inside the selected workspace, author or expand the executable test suite using the target repository's test framework (unit, contract, integration, CLI, or E2E tests).
6. **Output artifact state**: record the traceability matrix in `<workspace>/docs/qa/<feature>.md` with `qa_suite_status: ready` and update `qa_suite_status: ready` on covered task files. If using a separate QA worktree, integrate it into `sdlc/<feature>` through the normal human-reviewed branch workflow.
7. Run the new test suite and `bash "<workspace>/scripts/ticket-check.sh"` and report the results. Do not commit or merge automatically.

Return: test file paths created/updated, `docs/qa/<feature>.md`, and run summary (or `SKIPPED: <reason>`).
