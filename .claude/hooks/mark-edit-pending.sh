#!/bin/bash
# PostToolUse(Write|Edit): marca que houve edição neste turno.
# O Stop hook usa esse sentinel para decidir se roda lint.
INPUT=$(cat)
SESSION=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
touch "/tmp/claude-lint-pending-${SESSION}" 2>/dev/null
exit 0
