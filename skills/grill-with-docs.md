---
name: grill-with-docs
description: Mette sotto stress le assunzioni su librerie, framework o API confrontandole con la documentazione ufficiale (vincoli, versioni, breaking change) prima di scrivere codice.
disable-model-invocation: true
---

# Skill: Grill With Docs

## Scopo Operativo
Interroga criticamente la documentazione tecnica di librerie, framework o API ufficiali per validare assunzioni ingegneristiche prima della stesura del codice.

## Protocollo di Esecuzione
1. **Analisi dei Vincoli**: Ispeziona la documentazione per verificare vincoli di concorrenza, formati di serializzazione, limiti di rate-limiting e gestione del ciclo di vita della memoria.
2. **Individuazione Breaking Changes**: Verifica la corrispondenza esatta tra la versione indicata nel file di build/manifest e le API utilizzate, evidenziando deprecazioni o feature rimosse.
3. **Report Sintetico**:
   - Assunzioni errate nel codice o nell'idea iniziale.
   - Contratti e quote imposte dalla libreria.
   - Snippet minimo di invocazione conforme alle best practice ufficiali.
