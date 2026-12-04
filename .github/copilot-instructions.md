# GitHub Copilot Instructions

Follow `AGENTS.md` and `docs/forge.md` for the **42** AI SDLC workflow. The default is explicit, human-controlled stage handoffs.

## Key Locations

- 4 Agent roles: `.agents/agents/*.md` (Copilot wrappers in `.github/agents/*.agent.md`: `ba`, `team-lead` Planning Agent, `engineer`, `qa`)
- Skills: `.agents/skills/` (linked at `.github/skills/`)
- Templates: `docs/specs/_TEMPLATE.md`, `docs/features/_TEMPLATE.md`, `docs/bugs/_TEMPLATE.md`
- Worktree & check scripts: `scripts/sdlc-worktree.sh`, `scripts/ticket-check.sh`

## Operating Rules

- Invoke BA, Planning, Engineer, and QA stages explicitly, checking their `docs/` handoffs before proceeding.
- Do not start end-to-end orchestration, automatic retry loops, or parallel worktrees unless the user requests them.
- Keep human approval and merge as the final gate.
- Run `bash scripts/ticket-check.sh` inside task worktrees (never bind fixed ports).
- Never merge into `main`, push, or deploy automatically.
