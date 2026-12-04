---
name: spec-estimate
description: Planning Agent skill — verify BA completion state, assign a T-shirt size (XS, S, M, L, XL), and persist estimate_status and ## Estimate in docs/specs/<feature>.md.
---

Input: feature spec path (`docs/specs/<feature>.md`).

1. **Mandatory precondition check**: read `docs/specs/<feature>.md`:
   - Require `ba_status: done` and `status: approved`. If `ba_status` is `todo` or `in-progress`, **SKIP for now** and return `SKIPPED: BA not finished (ba_status=<val>)`.
   - If `estimate_status` is `in-progress` or `done`, **SKIP** to avoid duplicate work.
2. Set `estimate_status: in-progress` in `docs/specs/<feature>.md` before analyzing.
3. Read `AGENTS.md`, `architecture.md`, and affected repository files. Use **CodeGraph** (or **Sourcegraph** / **Aider** repo-map, falling back to `Grep`/`Glob`) to trace callers, dependents, and true blast radius.
4. Score against the T-shirt rubric:
   - `XS`: isolated single change, 1–2 tasks, 1 wave
   - `S`: small cohesive feature, 2–4 tasks, 1–2 waves
   - `M`: multi-component feature, 4–7 tasks, 2–3 waves
   - `L`: cross-cutting feature, 7–12 tasks, 3–4 waves (enforce strict task boundaries)
   - `XL`: multi-feature initiative, 12+ tasks, 4+ waves (**recommend splitting** before task decomposition)
5. **Output artifact state**: update `docs/specs/<feature>.md` with `estimate: <SIZE>`, `estimate_status: done`, and populate `## Estimate` (rationale, component breakdown, risks, split recommendation).
6. Return `ESTIMATE: <SIZE>` and whether to proceed to `team-lead-split` or request a split/confirmation first.
