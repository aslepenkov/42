---
name: 42
description: Run the complete SDLC cycle and fix QA-reported bugs for up to three verification rounds before escalating.
disable-model-invocation: true
argument-hint: "<business requirements>"
---

Input (`$ARGUMENTS`): business requirements for one feature.

1. Perform the first-pass steps in `.agents/skills/42-fast/SKILL.md`, but retain control of the result instead of stopping on its first QA failure:
   - `PASS`: report completion and stop.
   - `SKIPPED` or `BLOCKED`: report the gate/reason and stop.
   - `FAIL`: proceed to the bounded fix loop below.
2. Set `retry = 1`. While QA reports `FAIL` and `retry <= 3`:
   1. Read each new `docs/bugs/B-*.md` artifact for the feature. Do not invent bug requirements; ask the user if a bug requires a product decision.
   2. For each open bug, create an isolated task worktree with `bash scripts/sdlc-worktree.sh start <B-ID>`, invoke `eng-implement`, and then invoke `eng-review` in a fresh clean-context session. If changes are requested, invoke `eng-resolve` in the worktree and repeat the clean review.
   3. After approval, mark the bug done, commit it with the worktree helper, and merge it into `sdlc/<feature>`. Never merge to `main`.
   4. Run `qa-verify` again against the full feature acceptance criteria and test suite. It must record evidence and any new bug artifacts.
   5. If QA reports `PASS`, report completion and stop. If it reports `SKIPPED` or `BLOCKED`, stop and report why. Otherwise increment `retry`.
3. If all three retries fail, stop and escalate with remaining bug artifacts, review results, test evidence, and limits. Do not start a fourth retry.

Ask the user when a business decision or required confirmation is missing. Do not silently skip a stage, state gate, failing check, or review comment. Never push, deploy, or merge into `main`; human approval and merge remain the final gate.

Return the feature branch, first-pass result, retry count, bug/review states, final QA evidence, unresolved issues, and human merge gate.
