# Shared Agents & Skills

This workflow uses **4 focused agents** (`.agents/agents/`), each equipped with modular skills (`.agents/skills/`, up to 10 skills per agent). The default workflow invokes BA, Planning, Engineer, and QA stages explicitly, with `docs/` artifacts as handoffs.

## Agents (`.agents/agents/`)
- `ba.md` — skills: `ba-summarize`, `ba-questions`, `ba-grill`, `ba-spec`
- `team-lead.md` — Planning Agent skills: `spec-estimate`, `team-lead-split`
- `engineer.md` — skills: `eng-implement`, `eng-review` (comments only), `eng-resolve`
- `qa.md` — skills: `qa-suite`, `qa-verify`

## Optional Orchestration Skills (`.agents/skills/`)
- `sdlc-spec`: Automates BA and Planning handoffs.
- `sdlc-ticket`: Automates Engineering and QA work, including optional parallel waves.
- `42sdlc-fast`: Optional single-pass end-to-end orchestration.
- `42sdlc`: Optional end-to-end orchestration with a retry loop.

These are extensions for teams that explicitly choose more automation; they are not required by the basic workflow.
