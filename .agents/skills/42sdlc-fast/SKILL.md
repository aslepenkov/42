---
name: 42sdlc-fast
description: 42 Forge, single pass. Runs BA -> Planning Agent -> Engineer & QA. Reports DONE or files bugs and stops.
disable-model-invocation: true
argument-hint: "<business value / idea | T-001 [T-002 ...] | ticket path | feature name>"
---

Input (`$ARGUMENTS`): business value / idea / plain text, OR task/bug IDs/paths under `docs/features/` or `docs/bugs/`, OR a feature name to resume. See `docs/forge.md`.

1. **Intake (`sdlc-spec`).**
   - Business value / idea → run `.agents/skills/sdlc-spec/SKILL.md` (`ba` → `team-lead` Planning Agent).
   - Task(s) / bug(s) → read them and their spec (backfill with `ba` + the Planning Agent if missing).
   - Feature name → select that feature's tasks whose `status` is not `done`.
2. **Build (`sdlc-ticket`).**
   Run `.agents/skills/sdlc-ticket/SKILL.md` (parallel `engineer` `eng-implement` / `eng-review` / `eng-resolve` + `qa` `qa-suite`).
3. **Verify (`qa-verify`).**
   Spawn `qa` running `.agents/skills/qa-verify/SKILL.md` on `sdlc/<feature>` with the feature name, spec path, merged task IDs, and next free bug number (`ls docs/bugs 2>/dev/null`).
4. **Decide.**
   - `PASS` with no blocked tasks → set spec `status: implemented`, commit `docs(sdlc): mark <feature> implemented`, report **DONE**.
   - `FAIL` or blocked tasks → commit new bug files `docs(sdlc): bugs from <feature> verification`, report **NOT DONE** listing `/42sdlc-fast docs/bugs/B-xxx-....md`, and stop.
5. **Report** concisely: branch, T-shirt estimate, task table, QA test suite & evidence, bugs/blocked items, limits, and human gate (`git log main..sdlc/<feature>`).
