---
name: qa-suite
description: QA skill — verify spec/plan state, create an executable test suite from spec and tasks in QA_WT (parallel with engineering), and record traceability in docs/qa/<feature>.md.
---

Input: feature name, spec path (`docs/specs/<feature>.md`), task ID(s), and QA worktree path `QA_WT` (from `scripts/sdlc-worktree.sh qa-start <ID>`).

1. **Mandatory precondition check**:
   - Read `$QA_WT/docs/specs/<feature>.md` and target task file(s).
   - Require spec `ba_status: done` and `plan_status: done`. If `plan_status` is `todo` or `in-progress`, **SKIP for now** (`SKIPPED: Planning Agent has not finished splitting tasks`).
   - Check `$QA_WT/docs/qa/<feature>.md` (if present): if `qa_suite_status` is `in-progress` or `ready` for this exact task scope, **SKIP** duplicate authoring.
2. Initialize/update `$QA_WT/docs/qa/<feature>.md` (from `docs/qa/_TEMPLATE.md`) with `qa_suite_status: in-progress`.
3. Read `FR-x`, `AC-x`, `## Interfaces and contracts`, and task `## Contracts & constraints` / `## Acceptance criteria`. Use **CodeGraph** (or **Sourcegraph** / **Aider** repo-map) to trace call paths and boundary dependencies.
4. Design a traceability matrix mapping every `AC-x` and task criterion to explicit test cases (happy path, validation errors, edge cases, failure/empty states).
5. Inside `QA_WT`, author or expand the executable test suite using the target repository's test framework (unit, contract, integration, CLI, or E2E tests).
6. **Output artifact state**: record the traceability matrix in `$QA_WT/docs/qa/<feature>.md` with `qa_suite_status: ready` (and update `qa_suite_status: ready` on covered task files in `QA_WT`, or `merged` after merging into `sdlc/<feature>`).
7. Once implementation merges into `sdlc/<feature>`, merge `sdlc/<feature>` into `QA_WT`, run the new test suite + `bash "$QA_WT/scripts/ticket-check.sh"`, fix any test-side issues, and prepare for `qa-commit` + `qa-merge`.

Return: test file paths created/updated, `docs/qa/<feature>.md`, and run summary (or `SKIPPED: <reason>`).
