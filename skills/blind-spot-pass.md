---
name: blind-spot-pass
description: Mappa le incognite prima di toccare un modulo o una codebase sconosciuti e registra le deviazioni dal piano durante l'implementazione. Usare prima del PRD.
disable-model-invocation: true
---

# Skill: Blind Spot Pass

## Scopo Operativo
Fa emergere ciò che l'utente non sa di non sapere su un'area di codice prima della pianificazione, e traccia le deviazioni dal piano mentre si implementa.

## Fase 1: Pass Pre-Implementazione (prima del PRD)
1. **Perimetro**: Leggi i moduli toccati dalla richiesta e i loro chiamanti diretti. Niente modifiche.
2. **Report Incognite**, ordinato per impatto sull'architettura:
   - Invarianti e contratti impliciti (ordine di chiamata, lock, cache, migrazioni).
   - Convenzioni locali che la richiesta violerebbe.
   - Punti di estensione esistenti già pronti per il caso d'uso.
   - Domande aperte la cui risposta cambierebbe il design.
3. **Uscita**: Le domande aperte alimentano i Non-Goals e gli scenari Given-When-Then di docs/prd/templates/prd-template.md.

## Fase 2: Log delle Deviazioni (durante l'implementazione)
1. Mantieni `implementation-notes.md` nella root del repository o worktree corrente (ignorato da `.gitignore`).
2. Su un edge case che forza una deviazione dal piano: se l'impatto è locale, scegli l'opzione conservativa, registra `piano → scelta → motivo` in una riga e prosegui; se tocca contratti o architettura, fermati e chiedi.
3. A fine task: le deviazioni con impatto architetturale diventano un ADR in docs/adr/; il file viene eliminato.
