# Architecture Overview

A map of the **42** AI SDLC workflow. Its basic workflow is stage-driven and human-controlled; details and diagrams live in `docs/forge.md` and `README.md`.

## 1. Repository Structure

```
/
├── AGENTS.md                       # Canonical cross-harness instructions (symlinked by agents.md)
├── CLAUDE.md                       # Claude Code entrypoint importing @AGENTS.md
├── package.json                    # Minimal zero-dep runner/lint manifest
├── .agents/                        # Canonical agents and skills (Codex, Pi, shared source of truth)
│   ├── agents/                     # 4 focused agents (each hosts up to 10 modular skills)
│   │   ├── ba.md                   # Business Analyst (ba-summarize, ba-questions, ba-grill, ba-spec)
│   │   ├── team-lead.md            # Planning Agent (spec-estimate, team-lead-split)
│   │   ├── engineer.md             # Implement, review (comments only), resolve (eng-implement, eng-review, eng-resolve)
│   │   └── qa.md                   # Test suite + verification (qa-suite, qa-verify)
│   └── skills/
│       ├── 42sdlc/SKILL.md         # Optional closed-loop orchestration
│       ├── 42sdlc-fast/SKILL.md    # Optional single-pass orchestration
│       ├── sdlc-spec/SKILL.md      # Optional BA -> Planning orchestration
│       ├── sdlc-ticket/SKILL.md    # Optional Engineering / QA orchestration
│       ├── ba-summarize/SKILL.md
│       ├── ba-questions/SKILL.md
│       ├── ba-grill/SKILL.md
│       ├── ba-spec/SKILL.md
│       ├── spec-estimate/SKILL.md
│       ├── team-lead-split/SKILL.md
│       ├── eng-implement/SKILL.md
│       ├── eng-review/SKILL.md
│       ├── eng-resolve/SKILL.md
│       ├── qa-suite/SKILL.md
│       ├── qa-verify/SKILL.md
│       └── README.md
├── .claude/                        # Symlinks: skills -> ../.agents/skills, agents -> ../.agents/agents
├── .pi/                            # Symlink: skills -> ../.agents/skills
├── .github/
│   ├── copilot-instructions.md     # GitHub Copilot repository instructions
│   ├── skills -> ../.agents/skills # Copilot skills discovery
│   ├── agents/*.agent.md           # 4 Copilot custom agent wrappers referencing .agents/agents/*.md
│   └── workflows/ci.yml            # Harness validation CI
├── docs/
│   ├── forge.md                    # Pipeline overview, state gates, worktree parallelism & diagrams
│   ├── specs/_TEMPLATE.md          # Spec artifact template (ba_status, estimate_status, plan_status, qa_status)
│   ├── features/_TEMPLATE.md       # Task artifact template (status, review_status, qa_suite_status)
│   ├── reviews/_TEMPLATE.md        # Review comment & resolution artifact template
│   ├── qa/_TEMPLATE.md             # QA test traceability & verification evidence template
│   └── bugs/_TEMPLATE.md           # Bug ticket artifact template
├── scripts/
│   ├── sdlc-worktree.sh            # Deterministic git worktree plumbing (task + QA)
│   ├── setup-harnesses.sh          # Recreates cross-harness symlinks for Claude/Pi/Copilot
│   └── ticket-check.sh             # Stack-agnostic, parallel-safe checks
└── README.md
```

## 2. Artifact-Driven State Machine

The default operating model is explicit stage invocation: a human starts each stage after inspecting the prior `docs/` handoff. Every skill validates relevant upstream state (skipping if a dependency is still `in-progress` or `todo`) and writes persistent artifacts in `docs/`. Optional orchestration skills can automate selected handoffs when explicitly chosen.
- `docs/specs/<feature>.md`: `ba_status` → `estimate_status` → `plan_status` → `qa_status`
- `docs/features/T-NNN-*.md`: `status` (`todo` → `in-progress` → `in-review` → `done` | `blocked`)
- `docs/reviews/<ID>.md`: `review_status` (`in-progress` → `changes-requested` | `approved`) & `resolution_status`
- `docs/qa/<feature>.md`: `qa_suite_status` (`todo` → `in-progress` → `ready` → `merged`) & `qa_status` (`pass` | `fail`)
- `docs/bugs/B-NNN-*.md`: filed on `qa-verify` failures
