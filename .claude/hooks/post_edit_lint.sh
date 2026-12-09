#!/bin/sh
# Lint del file modificato se il tool esiste; errore -> exit 2.
f=$(jq -r '.tool_input.file_path // empty'); [ -f "$f" ] || exit 0
case "$f" in
  *.json) out=$(jq empty "$f" 2>&1) ;;
  *.sh)   out=$(sh -n "$f" 2>&1) ;;
  *.py)   out=$(python3 -m py_compile "$f" 2>&1) ;;
  *.ts|*.tsx|*.js|*.jsx) if [ -f package.json ] && command -v npx >/dev/null; then out=$(npx --no-install eslint "$f" 2>&1); fi ;;
esac || { echo "$out" >&2; exit 2; }
