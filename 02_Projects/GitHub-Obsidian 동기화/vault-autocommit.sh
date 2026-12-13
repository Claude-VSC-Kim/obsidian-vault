#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

if [ -z "$(git status --porcelain)" ]; then
  echo "변경 없음"
  exit 0
fi

git add -A

if git diff --cached --quiet; then
  echo "스테이징된 변경 없음"
  exit 0
fi

if git diff --cached --name-only | grep -Eq '(^|/)\.env($|\.)|/(credentials|auth\.json|secrets?)(/|\.|$)|\.pem$|\.key$'; then
  echo "시크릿으로 보이는 경로가 스테이징됨. 커밋 중단:" >&2
  git diff --cached --name-only
  exit 1
fi

git commit -m "vault: update ($(date -u +%Y-%m-%dT%H:%MZ))"
git push