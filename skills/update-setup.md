---
name: update-setup
description: Applica aggiornamenti e modifiche al setup locale (~/.claude/) partendo da direttive strutturate del Curator.
disable-model-invocation: true
---

Quando invocato con una direttiva di aggiornamento (verdetto di `curate-setup`, con azione e file):
1. `git -C ~/claude-environment pull --ff-only`: altre sessioni modificano il repo in parallelo. Se fallisce, fermati e mostra l'errore.
2. Mostra il diff della modifica proposta e aspetta la conferma dell'utente. Senza conferma non scrivere nulla.
3. I file del repo li versiona git. I file di configurazione fuori dal repo non li scrivi tu (vedi `UPDATE_CONFIG`).
4. Applica in base all'azione:
   - `CREATE_SKILL`: crea `~/claude-environment/skills/<nome>.md` con frontmatter `name`, `description`, `disable-model-invocation: true` (layout a cartella `~/claude-environment/skills/<nome>/SKILL.md` se ha file di riferimento, ADR 0002); poi esegui `~/claude-environment/scripts/bootstrap.sh`, che crea il symlink in `~/.claude/skills/` (ADR 0001). Cita `/<nome>` in `~/claude-environment/CLAUDE.md` §6 (riga di routing o "Skill solo su richiesta") oppure, per skill importate da vendor, in `~/claude-environment/skills/CATALOG.md`.
   - `APPEND` / `REPLACE_SECTION`: modifica `~/claude-environment/config/global-CLAUDE.md` (target del symlink `~/.claude/CLAUDE.md`) rispettando le sezioni esistenti.
   - `UPDATE_CONFIG` (`~/.claude/settings.json` e file correlati): non scrivere il file. Il classifier dell'auto mode blocca le modifiche ai propri permessi e hook, e la configurazione resta dell'utente. Stampa un unico comando da eseguire a mano, in un blocco `bash`, che: copia il file in `~/.claude/backups/<nome_file>.<YYYYmmddHHMM>.bak`, applica la modifica con `jq` leggendo dal backup, valida con `jq empty`. Esempio:
     ```bash
     B=~/.claude/backups/settings.json.$(date +%Y%m%d%H%M).bak && cp ~/.claude/settings.json "$B" && jq '<filtro>' "$B" > ~/.claude/settings.json && jq empty ~/.claude/settings.json && echo ok
     ```
5. Esegui `~/claude-environment/scripts/check-skills.sh`; se esce con errore, correggi e ripeti finché passa.
6. Commit dei soli file della direttiva (`git -C ~/claude-environment add <file>`, mai `add -A`) con il messaggio proposto, poi `git -C ~/claude-environment push`. `UPDATE_CONFIG` non produce commit: il file è fuori dal repo.
