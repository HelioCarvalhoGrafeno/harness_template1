#!/bin/bash
# PreToolUse hook (Bash): se o comando contém `git push` ou `git commit`,
# roda pytest nos testes alterados. Se falhar, bloqueia via permissionDecision=deny.

set -u
INPUT=$(cat)
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // ""')

if ! echo "$CMD" | grep -qE '(^|[[:space:];&|])git[[:space:]]+(push|commit)([[:space:];&|]|$)'; then
  exit 0
fi

REPO="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
cd "$REPO" 2>/dev/null || exit 0

BASE_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
BASE_BRANCH=${BASE_BRANCH:-main}

TESTS=$( { git diff --name-only "${BASE_BRANCH}...HEAD" 2>/dev/null; \
           git diff --name-only 2>/dev/null; \
           git diff --cached --name-only 2>/dev/null; } \
         | sort -u \
         | grep -E '(^|/)test_.*\.py$|.*_test\.py$' \
         | while IFS= read -r f; do [ -f "$f" ] && echo "$f"; done )

if [ -z "$TESTS" ]; then
  exit 0
fi

# shellcheck disable=SC2086
OUT=$(poetry run pytest $TESTS 2>&1)
RC=$?

if [ $RC -ne 0 ]; then
  jq -n --arg out "$OUT" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Testes falharam nos arquivos alterados — push/commit bloqueado. Conserte os testes antes de subir:\n\n" + $out)
    }
  }'
  exit 0
fi
exit 0
