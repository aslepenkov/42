# 42 — AI SDLC Workflow

42 is a lightweight, extensible workflow for agent-assisted software development across web, API, CLI, library, mobile, data, automation, and infrastructure projects. It starts with focused stages and human-controlled handoffs rather than a highly automated system.

The pipeline uses four focused agents and modular skills, with `docs/` as shared state. Teams can automate individual steps incrementally as quality, cost, and needs become clearer. It supports Codex, Claude Code, Pi, and GitHub Copilot.

---

## Basic Flow: Explicit Stage Handoffs

People invoke each stage and decide when to proceed. Outputs and status live in `docs/`; no end-to-end run or retry loop starts automatically. QA results flow to a human for approval and merge.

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

### Stage Handoffs

1. **BA** clarifies and stress-tests business requirements, then records an agreed spec in `docs/specs/`.
2. **Planning** estimates scope and splits the spec into tasks in `docs/features/`.
3. **Engineering** implements tasks, reviews changes, and resolves review feedback; records task status and reviews in `docs/`.
4. **QA** creates and runs the relevant tests, records evidence in `docs/qa/`, and files bugs in `docs/bugs/` when needed.
5. **A human** reviews the outcome, decides whether further work is needed, and approves and merges changes.

Each stage checks its upstream artifacts and state before proceeding. The team may run independent work in parallel when useful, but orchestration, retries, and merges are not automatic in the basic flow.

### Agent Responsibilities

```mermaid
flowchart TD
    HUMAN["Human Session Driver"] --> BA["BA Agent"]
    HUMAN --> PLAN["Planning Agent"]
    HUMAN --> ENG["Engineer Agent"]
    HUMAN --> QA["QA Agent"]

    BA --> SPEC["docs/specs"]
    PLAN -->|Estimate · Split tasks| SPEC
    PLAN --> TASKS["docs/features"]
    ENG --> REVIEWS["docs/reviews"]
    QA --> EVIDENCE["docs/qa · docs/bugs"]
```

---

## Mandatory `docs/` Artifacts & State Gates

Every agent reads the previous stage's artifact state before acting and leaves a concrete artifact in `docs/`:

| Agent | Checks Previous State (Skips if Not Ready) | Artifact & State Left in `docs/` |
|---|---|---|
| **BA** | Checks `docs/specs/` for existing `ba_status: done` | `docs/specs/<feature>.md` (`ba_status: in-progress → done`, `status: approved`) |
| **Planning Agent** | Checks BA approval; estimates if needed; splits only after estimation and any required XL confirmation | Estimate and plan status in `docs/specs/<feature>.md`; tasks in `docs/features/T-NNN-*.md` |
| **Engineer** (`eng-implement`) | Checks `plan_status == done`, `depends_on` all `done`, task `status == todo` | `docs/features/T-NNN-*.md` (`status: in-progress → in-review`) |
| **Engineer** (`eng-review`) | Checks task `status == in-review` & no active review | `docs/reviews/<ID>.md` (`review_status: in-progress → changes-requested \| approved`) |
| **Engineer** (`eng-resolve`) | Checks `docs/reviews/<ID>.md` has `review_status == changes-requested` | `docs/reviews/<ID>.md` (`resolution_status: in-progress → done`) |
| **QA** (`qa-suite`) | Checks `plan_status == done` & `qa_suite_status != ready` | `docs/qa/<feature>.md` (`qa_suite_status: in-progress → ready`) + task `qa_suite_status` |
| **QA** (`qa-verify`) | Checks tasks `done`, reviews `approved`, `qa_suite_status` ready | `docs/qa/<feature>.md` (`qa_status: pass \| fail`), `docs/specs/<feature>.md`, `docs/bugs/B-NNN-*.md` |

```mermaid
stateDiagram-v2
    [*] --> Todo
    Todo --> InProgress
    InProgress --> InReview
    InReview --> Done: approved
    InReview --> InProgress: changes requested
    InProgress --> Blocked: cannot proceed
    Done --> [*]
    Blocked --> [*]
```

---

## Agent Roles & Skills (4 Agents, up to 10 Skills Each)

| Agent | Core Idea | Assigned Skills | Model Guidance (examples only) |
|---|---|---|---|
| **BA** (`ba.md`) | Eliminates ambiguity before coding—turns business value into a stress-tested, verifiable spec. | `ba-summarize`, `ba-questions`, `ba-grill`, `ba-spec` | Strong reasoning model (e.g. OpenAI GPT-5, Anthropic Claude Sonnet/Opus) |
| **Planning Agent** (`team-lead.md`) | Estimates scope and risk, then turns approved specs into atomic tasks with locked contracts and wave plans. | `spec-estimate`, `team-lead-split` | Main workforce model by default; escalate for unusually risky or ambiguous work (e.g. OpenAI GPT-5, Claude Sonnet; Opus is optional, not required) |
| **Engineer** (`engineer.md`) | One engineering agent with strict skill separation: implement, read-only review comments, and resolve. | `eng-implement`, `eng-review` *(comments only)*, `eng-resolve` | Economical coding model for implement/resolve; stronger independent model for review (e.g. OpenAI GPT-5 mini/GPT-5, Claude Haiku/Sonnet) |
| **QA** (`qa.md`) | Test-suite author and independent verifier checking the spec, tasks, test results, and runtime behavior. | `qa-suite`, `qa-verify` | Economical model for suite authoring; capable model for verification (e.g. OpenAI GPT-5 mini/GPT-5, Claude Haiku/Sonnet) |

Model names are illustrative examples, not requirements or fixed routing. Choose equivalent models available in the active platform/harness; the canonical agent definitions intentionally do not pin a vendor-specific model.

> **Human-controlled operation:** The user or session driver explicitly chooses and invokes each stage. The orchestration skills and worktree tooling are available as optional automation extensions; they are not the default path.

### Preserved Mapping from v1

| Previous Role (v1) | Current Agent & Skill(s) |
|---|---|
| `Orchestrator` | Human/session driver explicitly invoking the required stage skills |
| `sdlc-planner` | `team-lead` Planning Agent (`spec-estimate` + `team-lead-split`) |
| `sdlc-implementer` | `engineer` (`eng-implement` + `eng-resolve`) |
| `sdlc-reviewer` | `engineer` (`eng-review`, clean-context, read-only comments in `docs/reviews/`) |
| `sdlc-verifier` | `qa` (`qa-suite` + `qa-verify`, keeping live runtime verification) |

---

## All Available Skills (`.agents/skills/`)

### Pipeline Entrypoints
- **Stage skills** — Invoke the BA, planning, engineering, and QA skills individually; each stage reads and updates its `docs/` artifacts.
- **Optional orchestration skills** — `/sdlc-spec`, `/sdlc-ticket`, `/42sdlc-fast`, and `/42sdlc` can automate handoffs for teams that explicitly choose that extension. They are not required by the basic flow.

### Agent Skills
- **BA**: `ba-summarize`, `ba-questions`, `ba-grill` *(Matt Pocock style)*, `ba-spec`
- **Planning Agent**: `spec-estimate` *(T-shirt sizing `XS`–`XL`)*, `team-lead-split` *(atomic tasks + wave plan)*
- **Engineer**: `eng-implement`, `eng-review` *(read-only comments in `docs/reviews/`)*, `eng-resolve`
- **QA**: `qa-suite` *(test-suite authoring)*, `qa-verify` *(spec/task checks + live runtime verification + bug filing)*

---

## Multi-Harness Compatibility & Superpowers

`AGENTS.md` and `.agents/` are the canonical source of truth across all 4 supported harnesses:

| Coding Agent | Root Instructions | Skills Discovery | Agents Discovery |
|---|---|---|---|
| **Codex** | `AGENTS.md` | `.agents/skills/` | `.agents/agents/*.md` |
| **Claude Code** | `CLAUDE.md` (`@AGENTS.md`) | `.claude/skills/` → `.agents/skills/` | `.claude/agents/` → `.agents/agents/` |
| **Pi** | `AGENTS.md` / `CLAUDE.md` | `.pi/skills/` & `.agents/skills/` | `.agents/agents/*.md` |
| **GitHub Copilot** | `.github/copilot-instructions.md` + `AGENTS.md` | `.github/skills/` → `.agents/skills/` | `.github/agents/*.agent.md` |

> If symlinks are missing after importing/exporting a zip archive, run `bash scripts/setup-harnesses.sh` once to recreate `.claude/`, `.pi/`, `.github/skills`, and `agents.md` links.

### Using Superpowers (`obra/superpowers`)

This workflow pairs cleanly with **[Superpowers](https://github.com/obra/superpowers)** when installed in Claude Code, Codex, or Pi:
- **`brainstorming` / `writing-plans`** complement `ba` and `team-lead` with structured design dialogue.
- **`test-driven-development`** complements `eng-implement` and `qa-suite` (write failing spec/contract tests before or alongside implementation).
- **`systematic-debugging`** powers `eng-resolve` and bug-fix iterations in `/42sdlc` so root causes are isolated before patching.
- **`verification-before-completion`** aligns with `qa-verify`—no task or spec is marked `done`/`pass` without fresh command/test output.

---

## Integrating Supplementary Context & Navigation Tools (`CodeGraph`, `Sourcegraph`, `Aider`)

To cut token burn and eliminate blind file-grepping in medium and large repositories, pair the workflow with these three supplementary tools:

### 1. CodeGraph (AST Symbol & Call-Graph Intelligence)
- **What it adds:** Builds a local AST/dependency graph of symbols, definitions, callers, and module edges so agents query exact blast radius instead of reading entire directories.
- **Where it plugs into 42:**
  - `spec-estimate`: calculates true integration surface and caller count for accurate `XS`–`XL` T-shirt sizing.
  - `team-lead-split`: verifies parallel tasks modify disjoint dependency subgraphs.
  - `eng-review` & `qa-suite`: checks every caller/dependent of modified functions and finds untested call paths.
- **How to integrate:**
  1. Index your repository with your preferred CodeGraph CLI / MCP server (e.g., `codegraph index` or a Tree-sitter/SCIP CodeGraph MCP in `.mcp.json` / `~/.codex/config.toml`).
  2. Expose the CodeGraph MCP server to Claude Code, Codex, Pi, or GitHub Copilot.
  3. All 42 skills already instruct agents to prefer CodeGraph when present and fall back to `Grep`/`Glob` if unavailable.

### 2. Sourcegraph (Cross-Repo Search, Cody Context & `src` CLI)
- **What it adds:** Instant regex/structural search, symbol navigation, and cross-repository reference lookup via Sourcegraph (`src` CLI or Sourcegraph MCP), ideal for monorepos or multi-service ecosystems.
- **Where it plugs into 42:**
  - `ba-summarize` & `ba-grill`: checks how shared APIs, contracts, or schemas are consumed across sibling services before locking spec requirements.
  - `team-lead-split`: locates exact cross-package references and shared contracts without loading megabytes of files into context.
  - `eng-review`: spots breaking contract changes across external/downstream consumers.
- **How to integrate:**
  1. Install and authenticate the Sourcegraph CLI (`src login`) or configure the Sourcegraph MCP server with `SRC_ENDPOINT` and `SRC_ACCESS_TOKEN` (keep tokens in `.env` / secret store, never committed).
  2. Add a short note in the target repo's `.agents/check.sh` or `AGENTS.md` naming your Sourcegraph org/repo filters (e.g., `repo:^github\.com/your-org/`).
  3. Agents can query `src search` or Sourcegraph MCP tools during `sdlc-spec` and `eng-review`.

### 3. Aider (Low-Token Repo Maps & Automated Worktree Edits)
- **What it adds:** Fast Tree-sitter **repo-map** generation (compact skeleton of classes, functions, and signatures across the codebase) plus optional CLI-driven edits by cheap models inside isolated worktrees.
- **Where it plugs into 42:**
  - `ba` and the Planning Agent: feed `aider --show-repo-map` (or `--map-tokens 2048`) as compact architectural context during planning.
  - `engineer` (`eng-implement` / `eng-resolve`): optionally delegate scoped task execution inside `.worktrees/T-NNN` to `aider` using an economical coding model (for example, an OpenAI GPT-5 mini-class or Anthropic Claude Haiku-class model) guided by `docs/features/T-NNN-*.md`.
- **How to integrate:**
  1. Install Aider (`pipx install aider-chat` or `uv tool install aider-chat`) and configure your model key in your local environment.
  2. Generate a repo map for planning:
     ```bash
     aider --no-git --show-repo-map --map-tokens 2048
     ```
  3. Or run a scoped task edit inside a worktree without touching `main`:
     ```bash
     WT=$(bash scripts/sdlc-worktree.sh start T-001)
     aider --yes-always --file "$WT/docs/features/T-001-*.md" --message "Implement T-001 strictly per steps and run bash scripts/ticket-check.sh"
     ```

### Additional Recommended Tools
- **`ast-grep` / LSP MCP**: AST-level structural search/replace and live type/compiler diagnostics.
- **Playwright CLI / Browser MCP**: real browser E2E, console, and network verification during `qa-verify`.
- **Semgrep / Gitleaks**: automated security and secret checks inside `eng-review` and `.agents/check.sh`.

---

## Using This Workflow in Any Project

1. Copy `.agents/`, `.claude/`, `.pi/`, `.github/`, `docs/`, `scripts/`, `AGENTS.md`, `agents.md`, and `CLAUDE.md` into your repository (or initialize from `42`).
2. Run `bash scripts/setup-harnesses.sh` if symlinks are not already present.
3. Optionally add `.agents/check.sh` (executable) or set `TICKET_CHECK_CMD`; otherwise `scripts/ticket-check.sh` auto-detects Node, Python, Go, Rust, .NET, and shell checks without binding fixed ports.
4. Start by invoking the BA skills for your business requirements, then review each stage's `docs/` handoff before explicitly starting the next one.

## License

MIT
