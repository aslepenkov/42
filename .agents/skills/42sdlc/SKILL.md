---
name: 42sdlc
description: 42 Forge, closed loop. Optional repeatable pipeline running BA -> Planning Agent -> Engineer & QA, then fixing filed bugs and re-verifying up to 3 iterations.
disable-model-invocation: true
argument-hint: "<business value / idea | T-001 [T-002 ...] | ticket path | feature name>"
---

Input (`$ARGUMENTS`): same as `42sdlc-fast`. Overview and diagrams: `docs/forge.md`.

1. Run steps 1–3 of `.agents/skills/42sdlc-fast/SKILL.md`. Set `iteration = 1`.
2. **Loop** while `qa` (`qa-verify`) returns `FAIL`, or tasks are `blocked`, and `iteration < 3`:
   1. Commit new bug files: `docs(sdlc): bugs from <feature> verification #<iteration>`.
   2. For blocked tasks, read the recorded reason: have `team-lead` (`team-lead-split`) refine under-specified tasks and reset `status: todo`, or consult the user via `ba` (`ba-questions` / `ba-grill`) if a business decision is missing.
   3. Run `.agents/skills/sdlc-ticket/SKILL.md` for open bug files plus reset tasks.
   4. Re-run `qa` (`qa-verify`) across **all** spec acceptance criteria and the full test suite to catch regressions.
   5. `iteration += 1`.
3. **Finish.**
   - `PASS` → run step 4 of `42sdlc-fast` (`DONE`).
   - Still failing after 3 iterations → **ESCALATE** with remaining failures, attempted fixes, test results, and hypotheses; leave open bug files for the user.
4. Report as in `42sdlc-fast` step 5, plus iteration count. Never merge to `main`, push, or deploy.
