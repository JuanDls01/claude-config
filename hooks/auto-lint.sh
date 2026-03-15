#!/bin/bash
# Generic auto-lint hook — works across any project
# Finds the nearest package.json with a lint:fix script and runs it

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('file_path',''))" 2>/dev/null)

# Only lint JS/TS files
case "$FILE_PATH" in
  *.ts|*.tsx|*.js|*.jsx) ;;
  *) exit 0 ;;
esac

# Walk up from the file to find the nearest package.json with lint:fix
DIR=$(dirname "$FILE_PATH")
while [ "$DIR" != "/" ]; do
  if [ -f "$DIR/package.json" ]; then
    HAS_LINT_FIX=$(python3 -c "import json; d=json.load(open('$DIR/package.json')); print('yes' if 'lint:fix' in d.get('scripts',{}) else 'no')" 2>/dev/null)
    if [ "$HAS_LINT_FIX" = "yes" ]; then
      cd "$DIR" && npm run lint:fix --silent 2>/dev/null || true
      exit 0
    fi
    # Fallback: try npx eslint directly if eslint config exists
    if [ -f "$DIR/.eslintrc.json" ] || [ -f "$DIR/.eslintrc.js" ] || [ -f "$DIR/eslint.config.js" ] || [ -f "$DIR/eslint.config.mjs" ]; then
      cd "$DIR" && npx eslint --fix "$FILE_PATH" 2>/dev/null || true
      exit 0
    fi
    break
  fi
  DIR=$(dirname "$DIR")
done

exit 0
