---
name: ba-questions
description: BA skill — ask focused extra questions with concrete options and recommended defaults to resolve material unknowns before specification.
---

Input: summarized requirements and repository context.

1. Identify material unknowns across: actors/permissions, primary & alternate flows, data models/contracts, validation & error handling, limits/quotas, non-functional targets, and explicit non-goals.
2. Skip anything already answered by the existing codebase or conventions.
3. Ask focused questions in batches of up to 4–5 (max 10 total). For each question, provide 2–4 concrete options with the `(Recommended)` option listed first.
4. Record user answers (or sensible defaults under `## Assumptions` if delegated).
