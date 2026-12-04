---
name: 42-fast
description: Run one complete, user-requested SDLC pass from business requirements through QA verification, then stop.
disable-model-invocation: true
argument-hint: "<business requirements>"
---

Input (`$ARGUMENTS`): business requirements for one feature.

Run one complete pass, invoking the existing stage skills and inspecting each `docs/` handoff before proceeding. Ask the user when a business decision or required confirmation is missing.

1. **Preflight.** Require a clean working tree so existing user changes are not moved between branches or included in commits. If the tree is dirty, stop and report it. Do not push, deploy, or merge into `main`.
2. **BA.** Invoke the `ba` agent's `ba-summarize`, `ba-questions`, `ba-grill`, and `ba-spec` skills in order. The spec skill creates/selects the `sdlc/<feature>` branch and writes the approved spec. If requirements remain unresolved, stop for the user.
3. **Planning.** Invoke `team-lead` with `spec-estimate`, then `team-lead-split`. If the estimate is `XL`, pause for human confirmation before splitting. Verify spec state and task artifacts.
4. **Persist plan.** Commit only the approved spec and exact generated task files reported by Planning to `sdlc/<feature>` with a conventional commit. Do not stage the entire `docs/features/` directory or include unrelated files.
5. **Engineer tasks.** Process tasks in dependency order. For each task, create an isolated worktree with `bash scripts/sdlc-worktree.sh start <ID>`, run `eng-implement`, then run `eng-review` in a fresh clean-context session. If review requests changes, run `eng-resolve` in the task worktree and repeat the clean review. On approval, mark the task done, commit with the worktree helper, and merge it into `sdlc/<feature>`. Never merge to `main`.
6. **QA suite.** After task implementation and review, invoke `qa-suite` for the feature and tasks on the `sdlc/<feature>` checkout. The QA skill may use this checkout directly or an isolated QA worktree when explicitly needed.
7. **QA verify.** Invoke `qa-verify` on the integrated feature branch.
   - `PASS`: report the result, artifacts, tests, and limits. Stop; human approval and merge remain required.
   - `FAIL`: leave the QA-created bug artifacts open, report them, and stop. Do not fix or retry bugs in this command.
   - `SKIPPED` or `BLOCKED`: stop and report the unmet gate or reason.

Do not silently skip a stage, state gate, failing check, or review comment. Do not start automatic retries.

Return the feature branch, spec, estimate, task/review states, QA artifact and result, bug paths, test evidence, and the human merge gate.
