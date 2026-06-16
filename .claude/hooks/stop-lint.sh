#!/bin/bash
# Stop hook: formata (black) e checa (flake8 + mypy) os arquivos .py alterados
# (vs base + working tree + staged) APENAS se houve Edit/Write neste turno
# (sentinel criado por mark-edit-pending.sh).
# Se flake8/mypy falharem, retorna exit 2 com saída em stderr — o Claude é notificado e tem que consertar.

set -u
INPUT=$(cat)
SESSION=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
SENTINEL="/tmp/claude-lint-pending-${SESSION}"

if [ ! -f "$SENTINEL" ]; then
  exit 0
fi
rm -f "$SENTINEL"

REPO="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
cd "$REPO" 2>/dev/null || exit 0

BASE_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
BASE_BRANCH=${BASE_BRANCH:-main}

FILES=$( { git diff --name-only "${BASE_BRANCH}...HEAD" 2>/dev/null; \
           git diff --name-only 2>/dev/null; \
           git diff --cached --name-only 2>/dev/null; } \
         | sort -u \
         | grep -E '\.py$' \
         | while IFS= read -r f; do [ -f "$f" ] && echo "$f"; done )

if [ -z "$FILES" ]; then
  exit 0
fi

# Auto-fix de formatação (black não quebra build) e checagens que precisam de conserto manual.
# shellcheck disable=SC2086
poetry run black $FILES >/dev/null 2>&1
# shellcheck disable=SC2086
OUT=$( { poetry run flake8 $FILES; poetry run mypy $FILES; } 2>&1 )
RC=$?

if [ $RC -ne 0 ]; then
  {
    echo "flake8/mypy falharam nos arquivos .py alterados desta branch. Conserte antes de encerrar:"
    echo "$OUT"
  } >&2
  exit 2
fi
exit 0
