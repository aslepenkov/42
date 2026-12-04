# Claude Code Instructions

@AGENTS.md

## Claude Code Subagents & Skills

- Skills are linked at `.claude/skills/` -> `.agents/skills/`.
- The 4 subagent roles are linked at `.claude/agents/` -> `.agents/agents/` (`ba`, `team-lead` Planning Agent, `engineer`, `qa`).
- Only orchestrate parallel worktrees when explicitly requested; if doing so, keep `eng-review` in a fresh clean context and read-only.
