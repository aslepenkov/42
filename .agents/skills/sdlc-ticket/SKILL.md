---
name: sdlc-ticket
description: Phase 2 of 42 Forge. Executes waves with Engineer (eng-implement, eng-review, eng-resolve) and QA (qa-suite) running in parallel across isolated git worktrees.
---

Input: task/bug IDs or paths (`T-xxx`, `B-xxx`) sharing one `feature`.

1. **Prepare.** Run `bash scripts/sdlc-worktree.sh feature <feature>` so the main checkout is on `sdlc/<feature>` (commit new task/bug files first). Skip items with `status: done`.
2. **Schedule waves.** Order tasks by `depends_on`. Run each wave in parallel and wait for all non-blocked tasks in the wave to merge before starting the next.
3. **Run Implement, Review, and QA in Parallel** (orchestrator = you; subagents cannot spawn subagents):
   - **Track A — Engineer (`eng-implement`):**
     For every task in the wave, run `WT=$(bash scripts/sdlc-worktree.sh start <ID>)` and spawn `engineer` using an economical coding-capable model to run `.agents/skills/eng-implement/SKILL.md` in parallel. `BLOCKED` → mark `status: blocked` with reason and continue.
   - **Track B — QA (`qa-suite`):**
     At the same time as Track A, start `QA_WT=$(bash scripts/sdlc-worktree.sh qa-start <ID>)` (or `qa-start <feature>` if feature-scoped) and spawn `qa` running `.agents/skills/qa-suite/SKILL.md` to create the test suite from spec + task contracts in parallel.
   - **Track C — Engineer Review (`eng-review`) & Comment Resolver (`eng-resolve`):**
     As soon as any task reaches `status: in-review`:
     1. Spawn a fresh, clean-context `engineer` running **only** `.agents/skills/eng-review/SKILL.md` on `(ID, WT, BASE=sdlc/<feature>)` (strictly read-only, leaves comments only). Never pass implementer reasoning.
     2. If `CHANGES_REQUESTED` → spawn `engineer` using an economical coding-capable model to run `.agents/skills/eng-resolve/SKILL.md` with `(ID, WT, comments)`, then re-run `eng-review`. After 2 failed review rounds, mark `status: blocked` and continue.
     3. On `APPROVE` → set `status: done` in `WT`, run `bash scripts/sdlc-worktree.sh commit <ID> "<type(scope): description>"`, and merge one at a time in ID order: `bash scripts/sdlc-worktree.sh merge <ID>`. On exit code `2` (conflict), spawn `engineer` running `eng-resolve` to merge `sdlc/<feature>` into `WT`, resolve conflicts, re-check, commit, then re-review and retry merge.
   - **Integrate Parallel QA Test Suite:**
     Once the wave's tasks merge into `sdlc/<feature>`, have `qa` merge `sdlc/<feature>` into `QA_WT`, run the new test suite, commit (`bash scripts/sdlc-worktree.sh qa-commit <ID> "test(qa): add suite for <ID>"`), and merge (`bash scripts/sdlc-worktree.sh qa-merge <ID>`).

Without subagent support, run each agent/skill sequentially in one session, keeping clean-context read-only discipline during `eng-review`. Never merge `sdlc/<feature>` into `main`, push, or deploy.
