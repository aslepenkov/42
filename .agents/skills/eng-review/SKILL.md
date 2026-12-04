---
name: eng-review
description: Engineer skill — clean-context code review of one task worktree. Checks task state, never edits source code, and writes structured review comments to docs/reviews/<ID>.md.
---

Input: task ID (`T-NNN` or `B-NNN`), worktree path `WT`, and base branch `BASE` (`sdlc/<feature>`).
Must run in a **clean context** with no prior implementer reasoning.

## Strict Rule: Only Leave Comments
- **NEVER** edit, write, or delete source code, tests, or task implementation files, and **NEVER** commit or merge.
- Your sole written artifact in `docs/` is `docs/reviews/<ID>.md` (created/updated from `docs/reviews/_TEMPLATE.md`).

## Steps
1. **Mandatory precondition check**:
   - Read the task file (`$WT/docs/features/...` or `$WT/docs/bugs/...`), its spec, and `$WT/docs/reviews/<ID>.md` (if present).
   - Require task `status: in-review`. If `status` is `todo` or `in-progress`, **SKIP for now** (`SKIPPED: implementation not in-review`).
   - If `$WT/docs/reviews/<ID>.md` already has `review_status: in-progress` or `approved`, **SKIP**.
2. Initialize/update `$WT/docs/reviews/<ID>.md` with `review_status: in-progress` and `round` incremented.
3. Inspect the full diff and commits:
   - `git -C "$WT" add -A -N && git -C "$WT" diff "$BASE"`
   - `git -C "$WT" log --oneline "$BASE"..HEAD`
   - Read surrounding context files, not only diff hunks. Use **CodeGraph** (or **Sourcegraph**, falling back to `Grep`/`Glob`) to verify all callers/dependents of modified symbols.
4. Audit: every task AC & mapped spec `AC-x` is implemented and tested; correctness, edge cases, validation, error handling; no scope creep, no secrets, conventions followed.
5. Optionally run read-only checks (`bash "$WT/scripts/ticket-check.sh"`).
6. **Output artifact state**: write findings to `$WT/docs/reviews/<ID>.md` with `review_status: approved` (if clean / minor only) or `review_status: changes-requested` (`resolution_status: todo` if changes requested, `n/a` if approved).

## Output Format (exact)
```
VERDICT: APPROVE | CHANGES_REQUESTED | SKIPPED
REVIEW_ARTIFACT: docs/reviews/<ID>.md
COMMENTS:
- id: C-1
  severity: blocker | major | minor
  location: path/to/file:line
  comment: concise issue and concrete failure scenario
  suggestion: smallest targeted fix
```
