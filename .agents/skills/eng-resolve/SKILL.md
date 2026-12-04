---
name: eng-resolve
description: Engineer skill — comment resolver that checks docs/reviews/<ID>.md state, fixes review comments (or merge conflicts) in WT, re-runs checks, and updates resolution state.
---

Input: task ID (`T-NNN` or `B-NNN`), worktree path `WT`, and optional merge-conflict flag.

1. **Mandatory precondition check**:
   - Read `$WT/docs/features/...` (or `$WT/docs/bugs/...`) and `$WT/docs/reviews/<ID>.md`.
   - Unless resolving a merge conflict, require task `status: in-review` AND `docs/reviews/<ID>.md` `review_status: changes-requested` (with `resolution_status != in-progress` and `!= done`).
   - If `review_status` is `in-progress`, `todo`, or `approved`, **SKIP for now** (`SKIPPED: review_status=<val>`).
2. Work **only** inside `WT`. Never touch the main checkout or other worktrees.
3. Set `resolution_status: in-progress` in `$WT/docs/reviews/<ID>.md`.
4. Read every comment (`C-1`, `C-2`, ...) alongside the task and spec in `WT`.
   - If resolving a merge conflict: merge `sdlc/<feature>` into `WT`, resolve conflicts carefully preserving spec intent, and verify.
5. Resolve every `blocker` and `major` comment with minimal, targeted fixes (and fix safe `minor` comments, or note deferral). Do not widen scope.
6. If a comment exposes an impossible requirement or spec contradiction, stop, set task `status: blocked`, and return `STATUS: BLOCKED (<reason>)`.
7. Run `bash "$WT/scripts/ticket-check.sh"` until passing.
8. **Output artifact state**: update `$WT/docs/reviews/<ID>.md` (`resolution_status: done` + per-comment resolution notes) and ensure task `status: in-review` (do **not** commit).

Return:
```
STATUS: RESOLVED | SKIPPED (<reason>) | BLOCKED (<reason>)
RESOLUTIONS:
- C-1: RESOLVED (<one-line summary of change>)
CHECKS: <last lines of ticket-check output>
PROPOSED_COMMIT: <type(scope): description>
```
