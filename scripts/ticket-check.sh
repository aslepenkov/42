#!/usr/bin/env bash
# Parallel-safe, stack-agnostic checks for one task worktree.
# Never binds fixed ports so parallel worktrees do not collide.
#
# Override priority:
#   1. TICKET_CHECK_CMD env var
#   2. .agents/check.sh in the target repository
#   3. Auto-detected language/project checks + harness script validation
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ -n "${TICKET_CHECK_CMD:-}" ]]; then
  echo "Running TICKET_CHECK_CMD: $TICKET_CHECK_CMD"
  bash -c "$TICKET_CHECK_CMD"
  printf '\nTicket checks passed.\n'
  exit 0
fi

if [[ -x ".agents/check.sh" ]]; then
  echo "Running .agents/check.sh"
  bash .agents/check.sh
  printf '\nTicket checks passed.\n'
  exit 0
fi

ran=0

# Harness shell syntax check
for sh_file in scripts/*.sh; do
  if [[ -f "$sh_file" ]]; then
    bash -n "$sh_file"
    ran=1
  fi
done

# Node.js / TypeScript (root package.json)
if [[ -f "package.json" ]] && command -v npm >/dev/null 2>&1; then
  ran=1
  [[ -d "node_modules" ]] || npm ci --prefer-offline --no-audit --no-fund || npm install --no-audit --no-fund
  if npm run | grep -qE '^  lint'; then npm run lint; fi
  if npm run | grep -qE '^  build'; then npm run build; fi
  if npm run | grep -qE '^  test'; then npm test; fi
fi

# Python
if [[ -f "pyproject.toml" || -f "requirements.txt" || -d "tests" ]]; then
  if command -v pytest >/dev/null 2>&1; then
    ran=1
    pytest
  fi
fi

# Go
if [[ -f "go.mod" ]] && command -v go >/dev/null 2>&1; then
  ran=1
  go test ./...
fi

# Rust
if [[ -f "Cargo.toml" ]] && command -v cargo >/dev/null 2>&1; then
  ran=1
  cargo test
fi

# .NET
if compgen -G "*.sln" >/dev/null 2>&1 || compgen -G "*/*.csproj" >/dev/null 2>&1 || compgen -G "*/*/*.csproj" >/dev/null 2>&1; then
  if command -v dotnet >/dev/null 2>&1; then
    ran=1
    dotnet test
  fi
fi

if [[ "$ran" -eq 0 ]]; then
  echo "No language-specific test runner detected; add .agents/check.sh or set TICKET_CHECK_CMD."
fi

printf '\nTicket checks passed.\n'
