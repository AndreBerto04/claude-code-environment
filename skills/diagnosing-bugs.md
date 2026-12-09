---
name: diagnosing-bugs
description: Isola la causa radice di un bug riproducendolo con un test che fallisce prima di modificare il sorgente. Fonte di riserva se superpowers non è attivo.
disable-model-invocation: true
---

# Skill: Diagnosing Bugs

## Scopo Operativo
Esegue l'isolamento causale e deterministico dei difetti del software, evitando correzioni speculative o modifiche a tentativi.

## Protocollo di Diagnosi
1. **Isolamento dell'Anomalia**: Identifica la discrepanza esatta tra comportamento atteso e comportamento reale (stato, payload, codici di errore o crash log).
2. **Riproduzione Minima (Fase Red)**: Redigi un test isolato (unit o integration test) che riproduca deterministicamente il bug. La diagnosi è considerata non valida se il test non fallisce prima della modifica.
3. **Analisi Causale (Root Cause)**: Individua la singola riga o condizione logica scatenante, spiegando il motivo esatto del fallimento senza alterare porzioni di codice non correlate.
4. **Verifica della Regressione**: Applica la modifica correttiva minima (approccio YAGNI) e conferma il passaggio del test di riproduzione senza rompere la suite esistente.
5. **Retrospettiva**: se il bug rivela un controllo automatico mancante (lint, typing, hook), esegui `/retro`.

Per bug ostici o regressioni di prestazioni, loop completo con script HITL: `~/.claude/skills/diagnosing-bugs-loop/SKILL.md`.
