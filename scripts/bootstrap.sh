#!/bin/sh
# Collega il repo a ~/.claude (istruzioni globali, hook, skill). Idempotente: rilanciabile.
# Non sovrascrive file o cartelle reali: li segnala e li salta. Vendor: vedi README.
R=$(cd "$(dirname "$0")/.." && pwd); C=$HOME/.claude; V=$C/vendor
link() { # link <sorgente> <destinazione>
  if [ -e "$2" ] && [ ! -L "$2" ]; then echo "bootstrap: salto $2 (esiste e non è un symlink)" >&2; return; fi
  ln -sfn "$1" "$2"
}
git -C "$R" config core.hooksPath .githooks
mkdir -p "$C/hooks" "$C/skills" "$C/agents"
link "$R/config/global-CLAUDE.md" "$C/CLAUDE.md"
for h in "$R"/.claude/hooks/*.sh; do link "$h" "$C/hooks/${h##*/}"; done
for a in "$R"/.claude/agents/*.md; do link "$a" "$C/agents/${a##*/}"; done

# Skill del repo con frontmatter: file singolo -> <nome>/SKILL.md, cartella -> <nome> (ADR 0002)
for f in "$R"/skills/*.md; do
  grep -q '^name:' "$f" || continue
  n=$(basename "$f" .md)
  [ -L "$C/skills/$n" ] && rm "$C/skills/$n"  # era un symlink a cartella (vendor o layout precedente)
  mkdir -p "$C/skills/$n"; link "$f" "$C/skills/$n/SKILL.md"
done
for d in "$R"/skills/*/; do [ -f "$d/SKILL.md" ] && link "${d%/}" "$C/skills/$(basename "$d")"; done

# Skill vendor: <nome> <percorso sotto ~/.claude/vendor>, collegate solo se il vendor è clonato
while read -r n p; do
  [ -e "$V/$p" ] && link "$V/$p" "$C/skills/$n" || echo "bootstrap: vendor mancante per $n ($V/$p)" >&2
done <<'EOF'
ego-browser ego-lite/skills/ego-browser
save claude-obsidian/skills/save
wiki claude-obsidian/skills/wiki
wiki-ingest claude-obsidian/skills/wiki-ingest
wiki-query claude-obsidian/skills/wiki-query
ui-ux-pro-max ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max
EOF

# Hook e plugin globali: versionati in config/settings.fragment.json. settings.json è dell'utente
# (il classifier dell'auto mode nega le modifiche dell'agente): stampa il comando, non lo esegue.
S=$C/settings.json; F=$R/config/settings.fragment.json
if [ ! -f "$S" ] || [ -n "$(jq -n --slurpfile f "$F" --slurpfile l "$S" -r '[$f[0]|keys[] as $k|select($f[0][$k]!=$l[0][$k])]|length|select(.>0)')" ]; then
  echo "bootstrap: settings.json da allineare. Esegui:" >&2
  echo "  B=$C/backups/settings.json.\$(date +%Y%m%d%H%M).bak; mkdir -p $C/backups; [ -f $S ] && cp $S \"\$B\" || echo {} > \"\$B\"; jq --slurpfile f $F '. * \$f[0]' \"\$B\" > $S && jq empty $S && echo ok" >&2
fi

"$R/scripts/check-skills.sh"
