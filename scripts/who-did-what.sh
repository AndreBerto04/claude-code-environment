#!/bin/sh
# Modello ed effort effettivi della sessione principale e dei suoi subagent, letti dai transcript
# (campi message.model ed effort di ogni risposta). Uso: scripts/who-did-what.sh [sessione.jsonl]
P=$HOME/.claude/projects/$(pwd | sed 's/[^A-Za-z0-9]/-/g')
S=${1:-$(ls -t "$P"/*.jsonl 2>/dev/null | head -1)}
[ -f "$S" ] || { echo "who-did-what: nessuna sessione in $P" >&2; exit 1; }
mix() { jq -r 'select(.type=="assistant") | "\(.message.model)/\(.effort // "n/d")"' "$1" | sort | uniq -c | awk '{printf "%s%s×%s", (NR>1?", ":""), $2, $1}'; }
echo "principale | $(mix "$S") | ${S##*/}"
for t in "${S%.jsonl}"/subagents/agent-*.jsonl; do
  [ -f "$t" ] || continue
  m=${t%.jsonl}.meta.json
  echo "$(jq -r '.agentType // "?"' "$m" 2>/dev/null) | $(mix "$t") | $(jq -r '.description // ""' "$m" 2>/dev/null)"
done
