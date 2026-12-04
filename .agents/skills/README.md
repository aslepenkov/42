# Shared Agents & Skills

This workflow uses **4 focused agents** (`.agents/agents/`), each equipped with modular skills (`.agents/skills/`, up to 10 skills per agent). The default workflow invokes BA, Planning, Engineer, and QA stages explicitly, with `docs/` artifacts as handoffs.

## Agents (`.agents/agents/`)
- `ba.md` — skills: `ba-summarize`, `ba-questions`, `ba-grill`, `ba-spec`
- `team-lead.md` — Planning Agent skills: `spec-estimate`, `team-lead-split`
- `engineer.md` — skills: `eng-implement`, `eng-review` (comments only), `eng-resolve`
- `qa.md` — skills: `qa-suite`, `qa-verify`

## Stage Skills (`.agents/skills/`)
Invoke the relevant agent skills explicitly, then inspect the resulting `docs/` handoff before starting the next stage. Optional worktree tooling is available for tasks where isolation or parallel execution is useful.

## Explicit Full-Cycle Commands
- `42-fast`: one BA → Planning → Engineering → QA pass; stops and reports on failure.
- `42`: the same full cycle, with up to three QA-failure fix and reverification rounds before escalation.

Both are opt-in commands. They use the stage skills listed above; no stage chain or retry starts unless the user invokes a command.
