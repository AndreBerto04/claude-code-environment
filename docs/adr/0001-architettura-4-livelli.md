# 1. Architettura deterministica a 4 livelli per Claude Code

- **Stato**: Accettato
- **Data**: 2026-10-01

## Contesto
Prompt lunghi e skill esterne installate in blocco caricano nel contesto, a ogni sessione, istruzioni che servono solo per task specifici. Il risultato: meno spazio utile, regole in conflitto, comportamento non riproducibile tra sessioni. Serve un impianto in cui le regole permanenti siano poche, le skill pesanti si carichino su richiesta e i controlli critici non dipendano dal modello.

## Decisione
Si adottano 4 livelli con responsabilità separate:

1. **L1 - Network & Gateway**: routing locale e isolamento degli endpoint, a monte della CLI. *Non implementato*: si introduce solo con un caso d'uso concreto (fallback di modello, compressione token).
2. **L2 - Metodologia e vincoli** (`CLAUDE.md` §2-3): Superpowers (planning socratico, TDD Red/Green/Refactor, sub-agenti su worktree) e Ponytail (YAGNI, standard library first).
3. **L3 - Lifecycle hooks deterministici** (`.claude/settings.json`, `.claude/hooks/`): `exit 2` blocca e rimanda l'errore a Claude.
   - `PreToolUse` / `Bash` → `pre_tool_guard.sh`: comandi distruttivi.
   - `PostToolUse` / `Edit|Write` → `post_edit_lint.sh`: sintassi del file modificato.
   - `Stop` → `verify_quality_gate.sh`: suite di test, con guardia `stop_hook_active` contro i loop.
4. **L4 - Knowledge base e skill on-demand** (`skills/`, `docs/`): caricate solo tramite il routing di `CLAUDE.md` §6.

**Precedenza skill: Repo > Global.**
- `skills/*.md` del repository è la fonte di verità: versionata e condivisa da chi clona. Layout delle skill multi-file: ADR 0002.
- `~/.claude/CLAUDE.md` è un symlink a `config/global-CLAUDE.md`: le istruzioni globali sono versionate qui.
- `~/.claude/skills/` è fallback personale, con `disable-model-invocation: true` (nessun caricamento automatico).
- In caso di nome uguale con scopo diverso, `CLAUDE.md` §6 dichiara esplicitamente quale variante usare (es. `grill-with-docs` per la documentazione API; l'intervista con ADR è stata rinominata `grill-with-adr`).

## Conseguenze
- **Positive**:
  - Costo basale ridotto: le skill hanno `disable-model-invocation: true` (controllo (f) di `scripts/check-skills.sh`), quindi entrano nel contesto solo se invocate, qualunque sia la dimensione (`du -sh skills ~/.claude/vendor/*`).
  - Guardrail indipendenti dal modello: un comando bloccato resta bloccato anche se il prompt viene ignorato.
  - Setup riproducibile da `git clone`.
- **Negative**:
  - Gli hook richiedono `jq` e `sh`; il quality gate allunga ogni chiusura di turno del tempo della suite di test.
  - La blocklist di `pre_tool_guard.sh` è una regex: copre i casi noti, non è un sandbox.
  - Le copie in `skills/` e in `~/.claude/skills/` possono divergere; vanno riallineate a mano.
