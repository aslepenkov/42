# 42 Agent Workflow Instructions

## Vision

**42** is a lightweight, stack-agnostic AI SDLC workflow for agent-assisted software development of **any** type (web, API, CLI, library, mobile, data, infra). Its default workflow is stage-driven and human-controlled, with automation added incrementally as needs become clear. It runs natively across **Codex**, **Claude Code**, **Pi**, and **GitHub Copilot** agents.

## Agents & Skills (4 Agents, up to 10 Skills Each)

- **Core flow** (`.agents/skills/`): invoke BA → Planning → Engineer → QA stage skills explicitly, using `docs/` artifacts for handoffs. Optional `/42-fast` runs one full pass; optional `/42` retries QA-reported fixes up to three rounds.
- **Agents** (`.agents/agents/`):
  1. `ba` — Business Analyst (`ba-summarize`, `ba-questions`, `ba-grill`, `ba-spec`)
  2. `team-lead` — Planning Agent that estimates approved specs (`spec-estimate`) and splits them into atomic tasks (`team-lead-split`)
  3. `engineer` — implements tasks, performs clean-context read-only code reviews (comments only in `docs/reviews/`), and resolves comments/conflicts (`eng-implement`, `eng-review`, `eng-resolve`)
  4. `qa` — creates spec/task-based test suites (`qa-suite`), verifies integrated implementation results (`qa-verify`), records evidence in `docs/qa/`, and files bugs (`docs/bugs/B-NNN-*.md`)

## Mandatory `docs/` Artifacts & State Gates

- **Every agent MUST leave an artifact and update state in `docs/`** (`docs/specs/`, `docs/features/`, `docs/reviews/`, `docs/qa/`, `docs/bugs/`).
- **Every agent MUST inspect upstream `docs/` artifacts and state fields before acting**, and **SKIP** if a required handoff is not ready. The Planning Agent estimates BA-approved specs before splitting them into tasks.

## Harness Portability

- **Codex**: reads `AGENTS.md` and `.agents/skills/` natively.
- **Claude Code**: reads `CLAUDE.md`, `.claude/skills/` -> `.agents/skills/`, and `.claude/agents/` -> `.agents/agents/`.
- **Pi**: reads `AGENTS.md` / `CLAUDE.md` and uses `.pi/skills/` -> `.agents/skills/`; agent role guidance is shared in `.agents/agents/`, with no Pi-specific agent copies.
- **GitHub Copilot**: reads `.github/copilot-instructions.md`, `AGENTS.md`, `.github/skills/` -> `.agents/skills/`, and `.github/agents/*.agent.md`.
- Run `bash scripts/setup-harnesses.sh` if symlinks are missing after a snapshot/zip export.
- Without subagent spawning, execute each agent/skill sequentially in one session, keeping clean-context read-only discipline during `eng-review`.

## Workflow Rules & Supplementary Tools

- Invoke stages explicitly by default; do not chain stages or start automatic retry loops unless the user requests it.
- Keep human approval and merge as the final gate.
- Use conventional commits: `type(scope): description`.
- **Use Superpowers** (`obra/superpowers`) alongside this workflow when installed—for example `brainstorming` during `ba`, `test-driven-development` during `eng-implement` / `qa-suite`, `systematic-debugging` during `eng-resolve` / bug fixes, and `verification-before-completion` before `qa-verify`.
- Prefer **CodeGraph**, **Sourcegraph**, or **Aider** repo-maps (when configured) for symbol/call-graph navigation, blast-radius analysis, and disjoint wave checks; fall back to `Grep`/`Glob` when unavailable.
- Run task checks via `bash scripts/ticket-check.sh` (honors `TICKET_CHECK_CMD`, `.agents/check.sh`, or auto-detects project tooling without binding fixed ports).
- Use parallel worktrees via `bash scripts/sdlc-worktree.sh` only when useful for the selected work.
- Never deploy, push, or merge into `main` automatically; merging to `main` is always a human gate.
- Keep secrets and `.env*` files private. Detailed flow: `docs/forge.md` and `README.md`.
