---
name: sdlc-spec
description: Optional Phase 1 orchestration. Runs BA, then the Planning Agent (spec-estimate and team-lead-split) on an sdlc/<feature> branch.
---

Input (`$ARGUMENTS`): any business value, idea, problem statement, or raw requirements.

1. **BA** (`.agents/agents/ba.md`): run its 4 skills in sequence:
   - `ba-summarize`
   - `ba-questions`
   - `ba-grill` (Matt-Pocock-style inconsistency check)
   - `ba-spec` (creates `sdlc/<name>` via `bash scripts/sdlc-worktree.sh feature <name>` and writes `docs/specs/<name>.md` with `status: approved`)
2. **Planning Agent** (`.agents/agents/team-lead.md`): run `spec-estimate` on `docs/specs/<name>.md` (`XS | S | M | L | XL`). If `XL`, pause and get confirmation before splitting.
3. Find the next free ticket number (`ls docs/features docs/bugs 2>/dev/null`) and have the Planning Agent run `team-lead-split` to create implementation tasks (`docs/features/T-<NNN>-<slug>.md`) and a wave + QA plan.
4. **Commit** spec, estimate, and tasks on `sdlc/<name>`:
   `git add docs/specs/<name>.md docs/features/ && git commit -m "docs(sdlc): spec, estimate, and tasks for <name>"`
