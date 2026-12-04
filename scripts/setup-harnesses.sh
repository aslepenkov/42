#!/usr/bin/env bash
# Wire canonical .agents/ and AGENTS.md into Codex, Claude Code, Pi, and GitHub Copilot.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

mkdir -p .claude .pi .github
ln -sfn ../.agents/skills .claude/skills
ln -sfn ../.agents/agents .claude/agents
ln -sfn ../.agents/skills .pi/skills
ln -sfn ../.agents/skills .github/skills
rm -f agents.md
ln -s AGENTS.md agents.md

printf 'Cross-harness symlinks ready (.claude, .pi, .github, agents.md -> AGENTS.md).\n'
