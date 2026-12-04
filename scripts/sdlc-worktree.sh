#!/usr/bin/env bash
# Deterministic git plumbing for the 42 Forge flow (see docs/forge.md).
#   feature   <name>            switch main checkout to sdlc/<name>, creating it from HEAD if needed
#   start     <ticket>          create .worktrees/<ID> on ticket/<ID>-<slug> from sdlc/<feature>; prints path
#   commit    <ticket> <msg>    stage everything in the ticket worktree and commit
#   merge     <ticket>          merge the ticket branch into sdlc/<feature>, then remove worktree and branch
#   path      <ticket>          print the ticket worktree path
#   qa-start  <ticket-or-name>  create .worktrees/QA-<ID> on qa/<ID>-<slug> from sdlc/<feature>; prints path
#   qa-commit <ticket-or-name> <msg>  stage everything in the QA worktree and commit
#   qa-merge  <ticket-or-name>  merge the QA branch into sdlc/<feature>, then remove QA worktree and branch
#   qa-path   <ticket-or-name>  print the QA worktree path
# <ticket> is a ticket ID (T-001, B-002) or a path to its markdown file.
set -euo pipefail

MAIN="$(dirname "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --path-format=absolute --git-common-dir)")"
WT_DIR="$MAIN/.worktrees"

die() { printf '%s\n' "$*" >&2; exit 1; }

field() { # frontmatter value: field <file> <key>
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit}
    NR>1 && index($0, k": ")==1 {print substr($0, length(k)+3); exit}' "$1"
}

ticket_file() {
  if [[ -f "$1" ]]; then printf '%s\n' "$1"; return; fi
  local found
  found=$(find "$MAIN/docs/features" "$MAIN/docs/bugs" -name "$1-*.md" -print -quit 2>/dev/null || true)
  [[ -n "$found" ]] || die "Ticket not found: $1"
  printf '%s\n' "$found"
}

load_ticket() {
  FILE=$(ticket_file "$1")
  ID=$(field "$FILE" id)
  FEATURE=$(field "$FILE" feature)
  [[ "$ID" =~ ^[A-Z]+-[0-9]+$ ]] || die "Missing or invalid 'id' in $FILE"
  [[ "$FEATURE" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Missing or invalid 'feature' in $FILE"
  local name; name=$(basename "$FILE" .md)
  BRANCH="ticket/$ID-${name#"$ID"-}"
  QA_BRANCH="qa/$ID-${name#"$ID"-}"
  FEATURE_BRANCH="sdlc/$FEATURE"
  WT="$WT_DIR/$ID"
  QA_WT="$WT_DIR/QA-$ID"
}

load_qa_target() {
  local target="$1"
  if [[ -f "$target" ]] || [[ "$target" =~ ^[A-Z]+-[0-9]+$ ]]; then
    load_ticket "$target"
    return
  fi
  [[ "$target" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Invalid QA target (expected ticket ID/path or kebab-case feature): $target"
  ID="QA-$target"
  FEATURE="$target"
  FEATURE_BRANCH="sdlc/$FEATURE"
  QA_BRANCH="qa/$target"
  QA_WT="$WT_DIR/QA-$target"
}

require_feature_checkout() {
  [[ "$(git -C "$MAIN" branch --show-current)" == "$FEATURE_BRANCH" ]] ||
    die "Main checkout must be on $FEATURE_BRANCH; run: bash scripts/sdlc-worktree.sh feature $FEATURE"
}

ensure_worktree() {
  local wt_path="$1" branch_name="$2"
  git -C "$MAIN" show-ref --verify --quiet "refs/heads/$FEATURE_BRANCH" || die "Missing $FEATURE_BRANCH; run feature $FEATURE first."
  if [[ ! -d "$wt_path" ]]; then
    if git -C "$MAIN" show-ref --verify --quiet "refs/heads/$branch_name"; then
      git -C "$MAIN" worktree add --quiet "$wt_path" "$branch_name"
    else
      git -C "$MAIN" worktree add --quiet -b "$branch_name" "$wt_path" "$FEATURE_BRANCH"
    fi
  fi
  printf '%s\n' "$wt_path"
}

commit_worktree() {
  local wt_path="$1" id="$2" msg="$3"
  [[ -d "$wt_path" ]] || die "No worktree at $wt_path"
  git -C "$wt_path" add -A
  git -C "$wt_path" diff --cached --quiet && die "Nothing to commit in $wt_path"
  git -C "$wt_path" commit --quiet -m "$msg" -m "Ticket: $id"
  git -C "$wt_path" log -1 --oneline
}

merge_worktree() {
  local wt_path="$1" branch_name="$2" id="$3"
  require_feature_checkout
  [[ -z "$(git -C "$wt_path" status --porcelain 2>/dev/null)" ]] || die "Uncommitted changes in $wt_path"
  if ! git -C "$MAIN" merge --no-ff --quiet "$branch_name" -m "chore(sdlc): merge $id into $FEATURE_BRANCH"; then
    git -C "$MAIN" merge --abort
    printf 'Merge conflict: merge %s into %s inside %s, resolve, re-check, commit, then retry.\n' \
      "$FEATURE_BRANCH" "$branch_name" "$wt_path" >&2
    exit 2
  fi
  git -C "$MAIN" worktree remove "$wt_path"
  git -C "$MAIN" branch -d --quiet "$branch_name"
  git -C "$MAIN" log -1 --oneline
}

cmd="${1:-}"; shift || true
case "$cmd" in
  feature)
    [[ "${1:-}" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Usage: feature <kebab-case-name>"
    if git -C "$MAIN" show-ref --verify --quiet "refs/heads/sdlc/$1"; then
      git -C "$MAIN" switch "sdlc/$1"
    else
      git -C "$MAIN" switch -c "sdlc/$1"
    fi
    ;;
  start)
    load_ticket "${1:?Usage: start <ticket>}"
    ensure_worktree "$WT" "$BRANCH"
    ;;
  commit)
    load_ticket "${1:?Usage: commit <ticket> <message>}"
    [[ -n "${2:-}" ]] || die "Usage: commit <ticket> <message>"
    commit_worktree "$WT" "$ID" "$2"
    ;;
  merge)
    load_ticket "${1:?Usage: merge <ticket>}"
    merge_worktree "$WT" "$BRANCH" "$ID"
    ;;
  path)
    load_ticket "${1:?Usage: path <ticket>}"
    printf '%s\n' "$WT"
    ;;
  qa-start)
    load_qa_target "${1:?Usage: qa-start <ticket-or-feature>}"
    ensure_worktree "$QA_WT" "$QA_BRANCH"
    ;;
  qa-commit)
    load_qa_target "${1:?Usage: qa-commit <ticket-or-feature> <message>}"
    [[ -n "${2:-}" ]] || die "Usage: qa-commit <ticket-or-feature> <message>"
    commit_worktree "$QA_WT" "$ID" "$2"
    ;;
  qa-merge)
    load_qa_target "${1:?Usage: qa-merge <ticket-or-feature>}"
    merge_worktree "$QA_WT" "$QA_BRANCH" "$ID"
    ;;
  qa-path)
    load_qa_target "${1:?Usage: qa-path <ticket-or-feature>}"
    printf '%s\n' "$QA_WT"
    ;;
  *)
    sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 1
    ;;
esac
