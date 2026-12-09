#!/bin/sh
# Lint del file modificato se il tool esiste; errore -> exit 2.
f=$(jq -r '.tool_input.file_path // empty'); [ -f "$f" ] || exit 0
case "$f" in
  *.json) out=$(jq empty "$f" 2>&1) ;;
  *.sh)   out=$(sh -n "$f" 2>&1) ;;
  *.py)   out=$(python3 -m py_compile "$f" 2>&1) ;;
  *.ts|*.tsx|*.js|*.jsx) if [ -x node_modules/.bin/eslint ]; then out=$(node_modules/.bin/eslint "$f" 2>&1); fi ;;  # solo eslint del progetto: npx senza eslint fallisce
esac || { echo "$out" >&2; exit 2; }
