# 42 Agent Workflow Instructions

## Vision

**42** is a lightweight, stack-agnostic AI SDLC workflow for agent-assisted software development of **any** type (web, API, CLI, library, mobile, data, infra). Its default workflow is stage-driven and human-controlled, with automation added incrementally. It runs across **Codex**, **Claude Code**, **Pi**, and **GitHub Copilot** agents.

## Pipeline & Agents

- **Core flow** (`.agents/skills/`): explicitly invoke BA → Planning → Engineer → QA stage skills, using `docs/` artifacts for handoffs. `/42sdlc-fast`, `/42sdlc`, `sdlc-spec`, and `sdlc-ticket` are optional orchestration extensions.
- **Agents** (`.agents/agents/`):
  - `ba` — Business Analyst (clarifies requirements, stress-tests assumptions, and writes specs in `docs/specs/`)
  - `team-lead` — Planning Agent (`spec-estimate` + `team-lead-split`) estimates approved specs and creates implementation tasks (`docs/features/T-NNN-*.md`)
  - `engineer` — implements tasks, performs clean-context read-only reviews, and resolves review feedback
  - `qa` — creates test suites, verifies implementation results, and files bugs (`docs/bugs/B-NNN-*.md`); parallel worktrees are optional

## Harness Portability

- **Codex**: reads `AGENTS.md` and `.agents/skills/` natively.
- **Claude Code**: reads `CLAUDE.md`, `.claude/skills/` -> `.agents/skills/`, and `.claude/agents/` -> `.agents/agents/`.
- **Pi**: reads `AGENTS.md` / `CLAUDE.md`, `.agents/skills/`, and `.pi/skills/` -> `.agents/skills/`.
- **GitHub Copilot**: reads `.github/copilot-instructions.md`, `AGENTS.md`, `.github/skills/` -> `.agents/skills/`, and `.github/agents/*.agent.md`.
- If your current harness lacks subagent spawning, execute each phase/role sequentially in a single session by following `.agents/agents/<role>.md`, keeping clean-context discipline during `code-reviewer` (read-only diff inspection, comments only).

## Workflow Rules

- Invoke stages explicitly by default; do not start an end-to-end orchestration or automatic retry loop unless the user requests it.
- Keep human approval and merge as the final gate.
- Use conventional commits: `type(scope): description`.
- Run task checks via `bash scripts/ticket-check.sh` (honors `TICKET_CHECK_CMD`, `.agents/check.sh`, or auto-detects project tooling without binding fixed ports).
- Use parallel worktrees via `bash scripts/sdlc-worktree.sh` only when useful for the selected work.
- Never deploy, push, or merge into `main` automatically; merging to `main` is always a human gate.
- Keep secrets and `.env*` files private.
- Detailed flow and diagrams: `docs/forge.md`.
