---
id: T-000
title: Short imperative title
feature: kebab-case-name
spec: docs/specs/kebab-case-name.md
type: feature          # feature | bug | chore
area: core             # core | api | ui | cli | data | infra | tests | docs
size: S                # XS | S | M (tasks > M should be split by team-lead)
status: todo           # todo | in-progress | in-review | done | blocked
review_status: todo    # todo | in-progress | changes-requested | approved
qa_suite_status: todo  # todo | in-progress | ready | merged
depends_on: []         # e.g. [T-001, T-002]
---

## Goal
One or two sentences: what changes when this task is done.

## Context
Exact files to read first and exact files expected to change. Relevant spec sections (`FR-x`, `AC-x`).

## Contracts & constraints
Locked interfaces, signatures, schemas, or edge cases so Engineer and QA can work in parallel without guessing.

## Steps
1. Concrete, ordered steps an implementation model can follow without making design decisions.

## Acceptance criteria
- [ ] AC: observable result mapped to spec `AC-x`, with how to check it (test name, command, HTTP request, or UI step).

## Verification
Commands to run in the task worktree, e.g. `bash scripts/ticket-check.sh`.

## Out of scope
What not to touch in this task.
