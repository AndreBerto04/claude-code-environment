#!/bin/sh
# Verifica coerenza di skill, symlink globali e indice wiki. Exit 1 al primo gruppo di errori.
# Uso: scripts/check-skills.sh [root]   (default: root del repo git corrente)
ROOT=${1:-$(git rev-parse --show-toplevel)}
GLOBAL=${CHECK_SKILLS_GLOBAL:-$HOME/.claude/skills}
fail=0
err() { echo "check-skills: $*" >&2; fail=1; }

# a) name: del frontmatter = nome file (skills/<nome>.md) o cartella (skills/<nome>/SKILL.md, ~/.claude/skills/<nome>/SKILL.md)
for f in "$ROOT"/skills/*.md "$ROOT"/skills/*/SKILL.md "$GLOBAL"/*/SKILL.md; do
  [ -f "$f" ] || continue
  name=$(awk 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} /^name:/{sub(/^name:[ \t]*/,""); gsub(/"/,""); print; exit}' "$f")
  [ -n "$name" ] || continue
  case $f in */SKILL.md) want=$(basename "$(dirname "$f")") ;; *) want=$(basename "$f" .md) ;; esac
  [ "$name" = "$want" ] || err "${f#$ROOT/}: name '$name' != '$want'"
done

# b) symlink in ~/.claude/skills (cartella o SKILL.md) che non risolvono
if [ -d "$GLOBAL" ]; then
  for p in "$GLOBAL"/* "$GLOBAL"/*/SKILL.md; do
    [ -L "$p" ] && [ ! -e "$p" ] && err "symlink rotto: $p -> $(readlink "$p")"
  done
fi

# f) ogni skill globale (repo o vendor) è dormiente: disable-model-invocation: true, 0 token all'avvio (ADR 0001),
#    salvo le eccezioni elencate in .claude/skills-allow-auto.txt
if [ -d "$GLOBAL" ]; then
  allow="$ROOT/.claude/skills-allow-auto.txt"  # eccezioni dichiarate: <nome> <motivo>
  for f in "$GLOBAL"/*/SKILL.md; do
    [ -f "$f" ] || continue
    n=$(basename "$(dirname "$f")")
    [ -f "$allow" ] && grep -q "^$n " "$allow" && continue
    awk 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} /^disable-model-invocation:[[:space:]]*true/{ok=1; exit} END{exit !ok}' "$f" \
      || err "$f: manca disable-model-invocation: true (versiona una copia in skills/, ADR 0001)"
  done
fi

# g) nessuna skill chiama via Skill tool una skill dormiente: il tool non può invocarla, va letta come file
dormant() { # dormant <nome>: 0 se la skill esiste ed è disable-model-invocation: true
  for s in "$GLOBAL/$1/SKILL.md" "$ROOT/skills/$1.md" "$ROOT/skills/$1/SKILL.md"; do
    [ -f "$s" ] && { grep -q '^disable-model-invocation:[[:space:]]*true' "$s"; return; }
  done; return 1
}
grep -rn 'Skill tool' "$ROOT"/skills --include='*.md' | while IFS=: read -r file line text; do
  printf '%s\n' "$text" | grep -oE '["`][a-z][a-z0-9-]*["`]' | tr -d '"`' | while read -r n; do
    dormant "$n" && echo "${file#$ROOT/}:$line: Skill tool -> '$n' (dormiente: usa \`~/.claude/skills/$n/SKILL.md\`)"
  done
done > "${TMPDIR:-/tmp}/check-g.$$"
while read -r l; do err "$l"; done < "${TMPDIR:-/tmp}/check-g.$$"
rm -f "${TMPDIR:-/tmp}/check-g.$$"

# d) skill con disable-model-invocation: true -> /<nome> citato in CLAUDE.md, config/global-CLAUDE.md o skills/CATALOG.md
#    (vale anche il percorso skills/<nome>.md: contiene /<nome>), altrimenti nessuno sa che esiste
for f in "$ROOT"/skills/*.md "$ROOT"/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  fm=$(awk 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} NR>1{print}' "$f")
  echo "$fm" | grep -q '^disable-model-invocation:[[:space:]]*true' || continue
  name=$(echo "$fm" | sed -n 's/^name:[[:space:]]*//p' | tr -d '"')
  cat "$ROOT/CLAUDE.md" "$ROOT/config/global-CLAUDE.md" "$ROOT/skills/CATALOG.md" 2>/dev/null | grep -qE "/$name([^a-zA-Z0-9-]|$)" \
    || err "${f#$ROOT/}: /$name non citato in CLAUDE.md, config/global-CLAUDE.md o skills/CATALOG.md"
done

# avviso non bloccante: config/global-CLAUDE.md si carica in ogni sessione di ogni progetto (budget ~6 KB)
g="$ROOT/config/global-CLAUDE.md"
[ -f "$g" ] && b=$(($(wc -c < "$g"))) && [ "$b" -gt 6144 ] && echo "check-skills: avviso: config/global-CLAUDE.md pesa $b B (>6144), unisci o sposta regole prima di aggiungerne" >&2

# c) [[wikilink]] di wiki/index.md (fuori dal codice inline, come Obsidian) -> file <nome>.md tracciato da git (risoluzione per nome, come Obsidian;
#    un file solo su disco passerebbe qui ma resterebbe link rotto dopo il clone)
idx="$ROOT/wiki/index.md"
if [ -f "$idx" ]; then
  # avviso non bloccante: oltre 100 righe valutare indici per cartella (wiki/<categoria>/index.md)
  n=$(($(wc -l < "$idx"))); [ "$n" -gt 100 ] && echo "check-skills: avviso: wiki/index.md ha $n righe (>100), valuta indici per cartella" >&2
  sed 's/`[^`]*`//g' "$idx" | grep -o '\[\[[^]]*\]\]' | sed 's/^\[\[//; s/\]\]$//; s/[|#].*//' | sort -u | while read -r link; do
    git -C "$ROOT" ls-files | grep -qE "(^|/)$link\.md$" || echo "$link"
  done > "${TMPDIR:-/tmp}/check-skills.$$"
  while read -r link; do err "wiki/index.md: [[${link}]] senza file"; done < "${TMPDIR:-/tmp}/check-skills.$$"
  rm -f "${TMPDIR:-/tmp}/check-skills.$$"
fi

# e) pre_tool_guard.sh rispetta i casi in .claude/hooks/guard-cases.txt (block -> exit 2, allow -> exit 0)
cases="$ROOT/.claude/hooks/guard-cases.txt"
if [ -f "$cases" ]; then
  grep -v '^#' "$cases" | while read -r want cmd; do
    jq -cn --arg c "$cmd" '{tool_input:{command:$c}}' | "$ROOT/.claude/hooks/pre_tool_guard.sh" 2>/dev/null
    case "$want:$?" in block:2|allow:0) ;; *) echo "$want $cmd" ;; esac
  done > "${TMPDIR:-/tmp}/check-guard.$$"
  while read -r line; do err "guard-cases: atteso $line"; done < "${TMPDIR:-/tmp}/check-guard.$$"
  rm -f "${TMPDIR:-/tmp}/check-guard.$$"
fi

# e2) scripts/agy_guard.sh (adattatore PreToolUse di agy) rispetta scripts/agy-guard-cases.txt (deny -> JSON deny, pass -> output vuoto)
cases="$ROOT/scripts/agy-guard-cases.txt"
if [ -f "$cases" ]; then
  grep -v '^#' "$cases" | while read -r want payload; do
    # HOME temporaneo: i casi sintetici non finiscono nel log del canary (~/.gemini/agy_guard.log)
    out=$(printf '%s' "$payload" | HOME="${TMPDIR:-/tmp}" GUARD="$ROOT/.claude/hooks/pre_tool_guard.sh" "$ROOT/scripts/agy_guard.sh")
    got=pass; [ -n "$out" ] && got=$(printf '%s' "$out" | jq -r .decision)
    [ "$got" = "$want" ] || echo "$want $payload"
  done > "${TMPDIR:-/tmp}/check-agy.$$"
  while read -r line; do err "agy-guard-cases: atteso $line"; done < "${TMPDIR:-/tmp}/check-agy.$$"
  rm -f "${TMPDIR:-/tmp}/check-agy.$$"
fi

# e3) post_edit_lint.sh: un .js in un progetto con package.json ma senza eslint locale passa (exit 0)
t="${TMPDIR:-/tmp}/check-lint.$$"; mkdir -p "$t" && echo '{}' > "$t/package.json" && echo 'x = 1' > "$t/a.js"
( cd "$t" && jq -cn --arg f "$t/a.js" '{tool_input:{file_path:$f}}' | "$ROOT/.claude/hooks/post_edit_lint.sh" >/dev/null 2>&1 ) \
  || err "post_edit_lint.sh: exit != 0 su un .js senza eslint locale"
rm -rf "$t"

# e4) verify_quality_gate.sh: test rossi -> exit 2; dopo un gate passato, Stop senza modifiche al repo -> exit 0 senza rilanciare i test
t="${TMPDIR:-/tmp}/check-gate.$$"; mkdir -p "$t"
printf '%s' '{"scripts":{"test":"test -z \"$GATE_FAIL\""}}' > "$t/package.json"
git -C "$t" init -q && git -C "$t" add -A && git -C "$t" -c user.name=t -c user.email=t@t commit -qm init
gate() { echo '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$t" "$ROOT/.claude/hooks/verify_quality_gate.sh" >/dev/null 2>&1; echo $?; }
r1=$(GATE_FAIL=1 gate); r2=$(gate); r3=$(GATE_FAIL=1 gate); touch "$t/nuovo"; r4=$(GATE_FAIL=1 gate)
[ "$r1$r2$r3$r4" = 2002 ] || err "verify_quality_gate.sh: atteso 2 0 0 2 (rosso, verde, invariato saltato, modificato), ottenuto $r1 $r2 $r3 $r4"
rm -f "${TMPDIR:-/tmp}/quality-gate.$(cd "$t" && pwd | cksum | cut -d' ' -f1)"; rm -rf "$t"

# i) ~/.claude/settings.json allineato a config/settings.fragment.json (hook e plugin versionati).
#    Avviso, non errore: il file è dell'utente; il comando di allineamento lo stampa bootstrap.sh.
frag="$ROOT/config/settings.fragment.json"; live=${CHECK_SKILLS_SETTINGS:-$HOME/.claude/settings.json}
if [ -f "$frag" ] && [ -f "$live" ]; then
  d=$(jq -n --slurpfile f "$frag" --slurpfile l "$live" '[$f[0] | keys[] as $k | select($f[0][$k] != $l[0][$k]) | $k] | join(", ")' -r)
  [ -n "$d" ] && echo "check-skills: avviso: ~/.claude/settings.json diverge da config/settings.fragment.json su: $d (comando: scripts/bootstrap.sh)" >&2
fi

# j) script lanciati anche da terminale: niente comandi che diventano interattivi solo con un TTY (nelle sessioni agent passano)
for f in "$ROOT"/scripts/*.sh "$ROOT"/.claude/hooks/*.sh "$ROOT"/private/export/*.sh; do
  [ -f "$f" ] || continue
  n=$(grep -nE '\brm -[rR]( |$)' "$f" | grep -v '^[0-9]*:[[:space:]]*#' | cut -d: -f1 | paste -sd' ' -)
  [ -n "$n" ] && err "${f#$ROOT/} righe $n: rm ricorsivo senza -f chiede conferma sui file in sola lettura"
  n=$(grep -nE '\bgit( -C [^ ]+)? (log|show|diff)\b' "$f" | grep -vE -- '^[0-9]*:[[:space:]]*#|--no-pager|--quiet|\||>|\$\(' | cut -d: -f1 | paste -sd' ' -)
  [ -n "$n" ] && err "${f#$ROOT/} righe $n: git log/show/diff senza --no-pager apre il pager"
done

# k) who-did-what.sh conta le consulenze dell'advisor una volta per messaggio (le righe del transcript possono ripetere lo stesso messaggio)
t="${TMPDIR:-/tmp}/check-wdw.$$.jsonl"
a='{"type":"assistant","effort":"high","message":{"id":"%s","model":"claude-sonnet-5-5","usage":{"iterations":[{"type":"message"},{"type":"advisor_message","model":"claude-opus-5-5"}]}}}\n'
{ printf "$a" m1; printf "$a" m1; printf "$a" m2; } > "$t"
"$ROOT/scripts/who-did-what.sh" "$t" 2>/dev/null | grep -q '^advisor | claude-opus-5-5×2$' || err "who-did-what.sh: attesa la riga 'advisor | claude-opus-5-5×2'"
rm -f "$t"

# h) gli strumenti di /retro funzionano
for t in session-friction skill-usage; do
  [ -f "$ROOT/scripts/$t.py" ] && { python3 "$ROOT/scripts/$t.py" --selftest >/dev/null 2>&1 || err "scripts/$t.py: selftest fallito"; }
done

exit $fail
