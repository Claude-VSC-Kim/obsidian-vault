#!/usr/bin/env bash
set -euo pipefail
export PATH="/opt/data/.local/bin:$PATH"

usage() {
  echo "usage: profile-pr <profile> <task> <commit-message> <pr-title> [body-file]" >&2
  echo "  profile: pm|designer|architect|dev|qa|default|human" >&2
  echo "  task: 영문/숫자/하이픈/언더스코어만" >&2
}

if [ "${1:-}" = "--check" ]; then
  repo="${VAULT_REPO:-/opt/data/obsidian_vault}"
  cd "$repo"
  echo "repo=$repo current=$(git rev-parse --abbrev-ref HEAD)"
  exit 0
fi

profile="${1:-}"
task="${2:-}"
msg="${3:-}"
title="${4:-}"
body_file="${5:-}"

if [ -z "$profile" ] || [ -z "$task" ] || [ -z "$msg" ] || [ -z "$title" ]; then
  usage
  exit 2
fi

case "$profile" in
  pm|designer|architect|dev|qa|default|human) ;;
  *) echo "error: unsupported profile: $profile" >&2; exit 2 ;;
esac

active_profile="${HERMES_SESSION_PROFILE:-}"
if [ -n "$active_profile" ] && [ "$active_profile" != "$profile" ]; then
  echo "error: HERMES_SESSION_PROFILE='$active_profile' != argument '$profile'" >&2
  exit 2
fi

case "$task" in
  ""|.*|*/*) echo "error: invalid task slug: $task" >&2; exit 2 ;;
esac

repo="${VAULT_REPO:-/opt/data/obsidian_vault}"
cd "$repo"
branch="$profile/$task"
current="$(git rev-parse --abbrev-ref HEAD)"

if [ "$current" = "main" ]; then
  echo "error: main에서 직접 작업 금지. 먼저: git switch -c $branch origin/main" >&2
  exit 1
fi

case "$current" in
  "$profile"/*) ;;
  *) echo "error: current branch '$current' is not '$profile/*'. Use '$branch'." >&2; exit 1 ;;
esac

gh auth status >/dev/null 2>&1 || { echo "error: gh auth required" >&2; exit 1; }

git fetch origin main

if ! git merge-base --is-ancestor origin/main HEAD; then
  if git merge --no-edit origin/main; then
    :
  else
    echo "error: main merge conflict; resolve manually on $branch" >&2
    exit 1
  fi
fi

if [ -z "$(git status --porcelain)" ]; then
  echo "error: no changes to commit on $branch" >&2
  exit 1
fi

git add -A

if git diff --cached --name-only | grep -Eq '(^|/)\.env$|(^|/)secrets?/|(^|/)id_rsa'; then
  echo "error: secret-like path staged; unstage/remove it." >&2
  git reset >/dev/null
  exit 1
fi

git -c user.name="$profile" -c user.email="$profile@local" commit -m "$msg"
GIT_TERMINAL_PROMPT=0 git push -u origin "$branch"

if gh pr list --head "$branch" --base main --state open --json number --jq '.[0].number' | grep -q .; then
  echo "PR already open: $(gh pr view --json url -q .url)"
else
  if [ -n "$body_file" ]; then
    gh pr create --draft --base main --head "$branch" --title "$title" --body-file "$body_file"
  else
    gh pr create --draft --base main --head "$branch" --title "$title" --body "Automated PR for $profile/$task."
  fi
fi
