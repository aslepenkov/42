---
feature: kebab-case-name
status: draft          # draft | approved | planned | implemented
ba_status: todo        # todo | in-progress | done
estimate_status: todo  # todo | in-progress | done
estimate:              # XS | S | M | L | XL (set by Planning Agent)
plan_status: todo      # todo | in-progress | done
qa_status: todo        # todo | in-progress | pass | fail
source: "one-line original business value or stakeholder request"
---

# <Feature title>

## Problem and goal
Who needs what business value, and why. Plain language first.

## Estimate
- **T-shirt size:** `XS | S | M | L | XL`
- **Rationale:** why this size applies (scope, unknowns, integration surface, expected waves)
- **Breakdown:** components/areas touched and testing complexity
- **Split recommendation:** required if `XL`, optional otherwise

## Users and scenarios
Numbered end-to-end scenarios. Each one should be demonstrable or testable against the implementation.

## Functional requirements
- FR-1 ... (observable behavior, inputs, outputs, errors, edge cases)

## Interfaces and contracts
Data models, APIs, CLI flags/commands, function signatures, events, UI states, or schema changes (whichever apply to this project).

## Non-functional requirements
Performance, security boundaries, reliability, accessibility, limits.

## Acceptance criteria
- AC-1 ... (each maps to FR-x and names a concrete, verifiable check or test case)

## Consistency & grill log
- Resolved contradictions, ambiguous branches, and edge-case decisions surfaced during BA grilling.

## Assumptions
Decisions made with defaults when left open, with the reason for each.

## Out of scope
What this feature deliberately does not do.
