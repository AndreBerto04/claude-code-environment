#!/bin/sh
# Blocca comandi distruttivi: exit 2 = blocco + stderr a Claude.
# Match sull'intera stringa: blocca anche testo citato (es. echo). Casi di test: guard-cases.txt.
cmd=$(jq -r '.tool_input.command // empty')
re='git push\b.*(\s-f\b|\s--force(\s|$)|\s\+[^ ])'
re="$re"'|rm(\s+-[a-zA-Z]+)+\s+"?(/|~|\$\{?HOME\}?)"?/?\*?"?(\s|$)'  # anche "$HOME", ${HOME}, ~/*
re="$re"'|git reset --hard|git clean\s+-\S*f'
re="$re"'|curl[^|]*\|\s*(sudo\s+)?((ba|z|da)?sh|python3?|perl|node)\b'
re="$re"'|chmod -R 777|mkfs|dd if=|find\b.*\s-delete\b'
re="$re"'|git checkout\b[^|;&]*\s--(\s|$)|git restore\s+[^-]|git restore\b[^|;&]*--worktree|git stash (drop|clear)'  # scartano modifiche non committate
re="$re"'|(cat|less|more|head|tail|grep|sed|awk|bat|strings|base64|xxd)\b[^|;&]*(\.env(\s|$|\.local|\.production)|\.ssh/|id_(rsa|ed25519))'
if printf '%s' "$cmd" | grep -Eq "$re"; then
  echo "Bloccato da pre_tool_guard: $cmd" >&2
  echo "Il guard legge l'intera stringa, testo citato incluso. Per testare un pattern: aggiungi il caso a .claude/hooks/guard-cases.txt (con Write) ed esegui scripts/check-skills.sh." >&2
  exit 2
fi
