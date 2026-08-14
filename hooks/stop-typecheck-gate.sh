#!/bin/bash
# Generic type-check/lint gate — works across any Node/TS project
# Runs once per turn (Stop), blocks Claude from finishing if checks fail

cd "$(git rev-parse --show-toplevel 2>/dev/null)" 2>/dev/null || exit 0

[ -f package.json ] || exit 0

CHANGED=$(git status --porcelain 2>/dev/null | awk '{print $2}' | grep -E '\.(ts|tsx|js|jsx)$')
[ -z "$CHANGED" ] && exit 0

SCRIPT=""
for candidate in lintCIAll lint:ci typecheck type-check lint; do
  HAS=$(python3 -c "
import json
try:
    d = json.load(open('package.json'))
    print('yes' if '$candidate' in d.get('scripts', {}) else 'no')
except Exception:
    print('no')
" 2>/dev/null)
  if [ "$HAS" = "yes" ]; then
    SCRIPT="$candidate"
    break
  fi
done

[ -z "$SCRIPT" ] && exit 0

OUTPUT=$(npm run "$SCRIPT" 2>&1)
STATUS=$?

[ $STATUS -eq 0 ] && exit 0

REASON=$(printf '%s' "$OUTPUT" | tail -c 4000)
jq -n --arg script "$SCRIPT" --arg reason "$REASON" \
  '{decision: "block", reason: ("`npm run " + $script + "` está fallando, corregilo antes de terminar la tarea:\n\n" + $reason)}'
