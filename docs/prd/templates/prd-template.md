# [Feature Name] - Architectural PRD & Specification

## 1. Sintesi Operativa (Action-First)
- **Problema Architetturale**: [Descrizione oggettiva del vincolo o collo di bottiglia, senza filler]
- **Soluzione Tecnica**: [Proposta architetturale e confini del componente]

## 2. Non-Goals (Confini YAGNI)
- [ ] [Esclusione tassativa 1: cosa NON deve essere implementato per evitare over-engineering]
- [ ] [Esclusione tassativa 2: dipendenze esterne o astrazioni vietate]

## 3. Specifiche Funzionali Deterministiche (Given-When-Then)
- **Scenario 1 (Flusso Nominale)**:
  - **Given**: [Stato iniziale del sistema e pre-condizioni verificate]
  - **When**: [Evento scatenante, chiamata API o comando eseguito]
  - **Then**: [Mutazione di stato attesa ed esito deterministico]
- **Scenario 2 (Edge Case / Gestione Anomalie)**:
  - **Given**: [Stato di errore, rate-limit, o input non valido]
  - **When**: [Invocazione del componente]
  - **Then**: [Gestione dell'errore controllata, log strutturato e assenza di crash]

## 4. Contratti, Schemi & Tipi
- **Firme / Payload Inbound**: [Interfacce TypeScript, struct Rust/C o schema JSON]
- **Firme / Risposta Outbound**: [Tipo o struttura del record restituito]
- **Codici di Uscita ed Errori**: [Codici numerici o eccezioni gestite]

## 5. Quality Gate & Acceptance Criteria (TDD Core)
Ogni criterio porta un tag: `[AGENTE]` se è verificabile da un comando nel repo (test, script, exit code), `[UTENTE]` se richiede macchina reale, credenziali o giudizio visivo. Un criterio `[UTENTE]` resta aperto finché l'utente non lo conferma; un mock non lo chiude.
- [ ] Test di fallimento iniziale redatto ed eseguito (Fase Red).
- [ ] Implementazione minima basata su standard library / idiomi nativi completata (Fase Green).
- [ ] Linter e formattatore eseguiti con successo senza avvisi.
- [ ] Suite di test completa superata con successo (Fase Refactor).
