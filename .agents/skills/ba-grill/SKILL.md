---
name: ba-grill
description: BA skill — Matt-Pocock-style "grill me" inconsistency finder. Stress-tests every branch of requirements to expose contradictions, hidden assumptions, and missing edge/failure paths.
---

Input: summarized requirements and answers from `ba-questions`.

1. Walk down **every branch** of the requirement and decision tree relentlessly.
2. Hunt for and challenge:
   - Contradictory rules or conflicting permissions/ownership
   - Ambiguous state transitions, missing empty/loading/error/rollback states
   - Undefined data shapes, validation limits, concurrency, or idempotency behavior
   - Scope mismatch between stated business value and requested behavior
3. Present each inconsistency sharply with concrete failure cases and resolve it one branch at a time until zero ambiguity remains.
4. Log every resolved contradiction and edge-case decision for `## Consistency & grill log` in the spec.
