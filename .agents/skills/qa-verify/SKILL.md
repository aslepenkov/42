---
name: qa-verify
description: QA skill — verify upstream task/review/QA-suite states, run full test suite and live runtime checks, record results in docs/qa/<feature>.md, and file B-NNN bugs on failures.
---

Input: feature name, spec path (`docs/specs/<feature>.md`), task ID(s), checkout path (`sdlc/<feature>`), and next free bug number (`B-NNN`).

1. **Mandatory precondition check**:
   - Read `docs/specs/<feature>.md`, all `docs/features/T-*.md` for `<feature>`, all `docs/reviews/*.md`, and `docs/qa/<feature>.md`.
   - Verify non-blocked tasks in scope have `status: done`, their `docs/reviews/<ID>.md` has `review_status: approved`, and `docs/qa/<feature>.md` has `qa_suite_status: ready | merged` (if no suite artifact exists yet, run `qa-suite` first).
   - If any active task in scope is still `in-progress` or `in-review` (or a review is `in-progress`), **SKIP for now** (`SKIPPED: upstream engineering/review still in progress`).
2. Set `qa_status: in-progress` in `docs/qa/<feature>.md` and `docs/specs/<feature>.md`.
3. **Check spec & tasks**: build a checklist covering every task's acceptance criteria and every spec `FR-x` / `AC-x`.
4. **Execute test suite & checks**: run `bash scripts/ticket-check.sh` and the full QA/project test suite.
5. **Live runtime verification**: when applicable, start/invoke the built artifact (CLI commands, HTTP/API calls, browser/UI checks via Playwright if available) and verify actual outputs, exit codes, error states, and logs against expected spec behavior.
6. **Output artifact state**:
   - Record the verification table and limits in `docs/qa/<feature>.md`.
   - On **PASS**: set `qa_status: pass` in `docs/qa/<feature>.md` and `docs/specs/<feature>.md` (`status: implemented`).
   - On **FAIL**: set `qa_status: fail` in `docs/qa/<feature>.md` and `docs/specs/<feature>.md`, and write `docs/bugs/B-<NNN>-<slug>.md` from `docs/bugs/_TEMPLATE.md` (`status: todo`, `found_by: <ID>`, observed vs expected, exact reproduction — one bug per distinct root cause). Never patch production code silently during verification.
7. Stop any started services cleanly. Do not commit.

Return:
```
RESULT: PASS | FAIL | SKIPPED
QA_ARTIFACT: docs/qa/<feature>.md
| criterion | task | test_case | PASS/FAIL | evidence |
TEST_SUITE: <paths and pass/fail counts>
BUGS: B-xxx (path), ... or none
LIMITS: anything not verifiable locally
```
