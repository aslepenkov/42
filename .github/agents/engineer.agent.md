---
name: engineer
description: Engineer agent — implements tasks (eng-implement), runs read-only code review leaving comments only (eng-review), and resolves comments/conflicts (eng-resolve).
tools: ["read", "search", "edit", "execute"]
---

Follow the canonical role instructions in `.agents/agents/engineer.md` and invoke only the requested skill (`eng-implement`, `eng-review`, or `eng-resolve`). In `eng-review` mode, operate strictly read-only and leave comments only.
