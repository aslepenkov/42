---
name: ba-spec
description: BA skill — generate a complete, unambiguous feature spec at docs/specs/<feature>.md from docs/specs/_TEMPLATE.md with FR-x, verifiable AC-x, and ba_status state.
---

Input: summarized requirements, question answers, and resolved grill log.

1. **Precondition check**: inspect `docs/specs/<feature>.md` if it exists. Set/ensure `ba_status: in-progress` while drafting so downstream agents wait.
2. Choose a `kebab-case` feature name and ensure the feature branch exists (`bash scripts/sdlc-worktree.sh feature <feature>`).
3. Write `docs/specs/<feature>.md` using `docs/specs/_TEMPLATE.md`.
4. Ensure:
   - Every behavior has a numbered `FR-x` requirement (including validation, errors, and edge states).
   - Every acceptance criterion (`AC-x`) maps to `FR-x` and names an objective, verifiable check (test, command, API call, or UI check).
   - `## Consistency & grill log` and `## Assumptions` capture all resolved decisions.
   - Zero `TBD` or "decide later" placeholders remain.
5. **Output artifact state**: set frontmatter `ba_status: done`, `status: approved`, `estimate_status: todo`, `plan_status: todo`, `qa_status: todo`.
