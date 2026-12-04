# 42 AI SDLC Workflow

42 is a lightweight, extensible workflow for agent-assisted software development. Its initial goal is to help teams move from business requirements to human-approved software through focused stages, without requiring a highly automated system.

The basic workflow is intentionally human-controlled: people invoke stages, inspect their outputs, and decide when to continue. Automation can be added incrementally as the team learns what is reliable and cost-effective.

## Basic Flow

```mermaid
flowchart TD
    INPUT["Business Requirements"] --> BA["BA Agent<br/>Summarize · Clarify · Grill · Specify"]
    BA --> ESTIMATE["Planning Agent<br/>Estimate scope"]
    ESTIMATE --> SPLIT["Planning Agent<br/>Split spec into tasks"]
    SPLIT --> IMPLEMENT["Engineer<br/>Implement"]
    IMPLEMENT --> REVIEW["Engineer<br/>Review"]
    REVIEW -->|Changes requested| RESOLVE["Engineer<br/>Resolve"]
    RESOLVE --> REVIEW
    REVIEW -->|Approved| VERIFY["QA<br/>Test suite · Verify"]
    SPLIT --> QA_SUITE["QA<br/>Prepare test suite"]
    QA_SUITE --> VERIFY
    VERIFY --> HUMAN["Human Review<br/>Approval & Merge"]

    DOCS[("Shared State: docs/<br/>Specs · Tasks · Reviews<br/>QA Evidence · Bugs")]
    BA -.-> DOCS
    ESTIMATE -.-> DOCS
    SPLIT -.-> DOCS
    IMPLEMENT -.-> DOCS
    REVIEW -.-> DOCS
    VERIFY -.-> DOCS
```

## Stage Handoffs

1. **BA** summarizes requirements, asks clarifying questions, checks for contradictions and missing cases, and writes `docs/specs/<feature>.md`.
2. **Planning Agent** first estimates scope with `spec-estimate`, then splits the approved spec into tasks with `team-lead-split`. If the estimate is `XL`, it asks for human confirmation before splitting.
3. **Engineering** implements tasks, reviews changes, resolves review feedback, and updates task and review artifacts.
4. **QA** authors and runs relevant tests, records evidence in `docs/qa/`, and files a bug artifact in `docs/bugs/` when verification fails.
5. **Human review** decides whether work is ready, requests further stages as needed, and owns approval and merge.

Planning can begin QA preparation from the spec and tasks; integrated verification depends on the engineering output. Independent tasks may be run in parallel when useful, but the basic flow does not require parallel worktrees or an orchestrator.

## Shared State and Stage Gates

`docs/` is the handoff contract between stages. Each skill checks relevant upstream artifacts and status before acting, and records its result for the next stage.

| Stage / Skill | Reads | Writes |
|---|---|---|
| BA (`ba-*`) | Existing spec state and business requirements | `docs/specs/<feature>.md` (`ba_status`, approval state) |
| Planning Agent (`spec-estimate`, `team-lead-split`) | Completed BA spec; existing estimate and plan state | Estimate and plan status in the spec; `docs/features/T-NNN-*.md` |
| Engineering (`eng-implement`) | Planned task and completed dependencies | Task status in `docs/features/` |
| Engineering (`eng-review`) | In-review task and code changes | Review status and comments in `docs/reviews/` |
| Engineering (`eng-resolve`) | Review comments requesting changes | Resolution status in `docs/reviews/`; updated task |
| QA (`qa-suite`) | Spec, plan, and task contracts | Test suite and traceability in `docs/qa/` |
| QA (`qa-verify`) | Completed tasks, reviews, and test suite | Verification evidence/status in `docs/qa/`; bug artifacts on failure |

The exact state fields and templates are defined in `docs/specs/`, `docs/features/`, `docs/reviews/`, `docs/qa/`, and `docs/bugs/`.

## Full-Cycle Commands and Worktree Tooling

The stage skills are the core interface and are invoked explicitly. Git worktrees (`scripts/sdlc-worktree.sh`) can be used selectively for isolation or parallel tasks. Keep human decisions explicit, especially around requirements, failed verification, and approval to merge. Never push, deploy, or merge to `main` automatically.

Two opt-in full-cycle commands compose these stage skills:
- `/42-fast <business requirements>` runs BA, Planning, Engineering, and QA once, then stops and reports.
- `/42 <business requirements>` runs the same cycle and retries QA-reported fixes for up to three verification rounds before escalating.

Neither command pushes, deploys, nor merges into `main`; human approval and merge remain the final gate.

## Harnesses and Supplementary Tools

The canonical agent and skill definitions under `.agents/` are shared across Codex, Claude Code, Pi, and GitHub Copilot. Optional tools such as Superpowers, CodeGraph, Sourcegraph, Aider, AST search, browser testing, and security scanning can be integrated when they provide value; none is required for the basic flow.
