---
name: eng-implement
description: Engineer skill — verify upstream spec/task/dependency states, implement one task inside an isolated worktree, run checks, and update task status to in-review.
---

Input: task ID (`T-NNN` or `B-NNN`) and absolute worktree path `WT`.

1. **Mandatory precondition check**:
   - Read `$WT/docs/features/...` (or `$WT/docs/bugs/...`) and its linked spec `$WT/docs/specs/<feature>.md`.
   - Require spec `plan_status: done` (for feature tasks), task `status: todo`, and every ID in `depends_on` to have `status: done`.
   - If task `status` is `in-progress`, `in-review`, `done`, or `blocked`, or any dependency is not `done`, **SKIP for now** and return `SKIPPED: <reason>`.
2. Work **only** inside `WT` (use absolute paths under `WT`, `cd "$WT" && ...`, or `git -C "$WT"`). Never touch the main checkout or other worktrees.
3. Read `$WT/AGENTS.md` and `$WT/architecture.md`. If the task is ambiguous or impossible as written, stop immediately, set `status: blocked`, and return `BLOCKED: <reason>` instead of guessing.
4. Set frontmatter `status: in-progress` in the task file inside `WT`.
5. Implement strictly per the task's steps, contracts, and file list; add/update focused unit tests named in the task. Do not widen scope or add unrequested dependencies.
6. Run `bash "$WT/scripts/ticket-check.sh"` (and any task-specific command) until passing. Never bind fixed ports.
7. **Output artifact state**: set frontmatter `status: in-review` in the task file inside `WT`. Do **not** commit.

Return: `STATUS: IN_REVIEW` (or `SKIPPED` / `BLOCKED`), changed files, last lines of check output, and proposed conventional commit `type(scope): description`.
