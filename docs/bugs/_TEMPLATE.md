---
id: B-000
title: Short description of the wrong behavior
feature: kebab-case-name
spec: docs/specs/kebab-case-name.md
type: bug
area: core             # core | api | ui | cli | data | infra | tests | docs
size: S                # XS | S | M
status: todo           # todo | in-progress | in-review | done | blocked
depends_on: []
found_by: T-000        # task ID or QA verification run that exposed it
---

## Observed
What happened, with exact commands, test output, responses, logs, or exit codes.

## Expected
What the task or spec requires (quote the `FR-x` / `AC-x`).

## Reproduction
1. Minimal, deterministic steps from a clean checkout or test run.

## Suspected cause
Files/lines if known. Leave blank rather than guess.

## Acceptance criteria
- [ ] AC: the reproduction now yields the expected result.
- [ ] A regression test in the QA/project test suite covers this failure.

## Verification
Commands to run, e.g. `bash scripts/ticket-check.sh`.
