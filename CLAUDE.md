# Contratto Operativo e Linee Guida di Sistema (Stack a 4 Livelli)

Stile di output e regole anti-slop: `config/global-CLAUDE.md` (caricato come `~/.claude/CLAUDE.md`). Numerazione delle sezioni stabile: §2, §3 e §6 sono citati da ADR e skill.

## 2. Metodologia Core & Rigore Ingegneristico (superpowers)
- **Planning**: Prima di un'implementazione complessa, esplicita Non-Goals, assunzioni e contratti di interfaccia.
- **Test-Driven Development (TDD)**: Scrivi prima il test unitario o di integrazione e confermane il fallimento, poi il codice di produzione: un test che non fallisce in partenza non dimostra nulla.
- **Sub-Agent Isolation**: Operazioni speculative, refactoring paralleli o verifiche di sicurezza/prestazioni devono essere delegate ad alberi di lavoro isolati (Git worktrees) per prevenire collisioni e corruzione del branch principale.

## 3. Vincoli Architetturali & Anti-Overengineering (ponytail)
- **Postura Lazy Senior Developer**: Evita astrazioni premature e architetture ipotetiche (YAGNI).
- **Standard Library First**: Privilegia sempre gli standard nativi del runtime o del sistema operativo rispetto all'introduzione di dipendenze esterne di terze parti non strettamente giustificate.
- **Massima Densità Sintattica**: Preferisci la soluzione più compatta che resta leggibile.

## 6. Mappatura dei Moduli e Routing Automatico del Contesto
Identifica autonomamente il contesto operativo della richiesta e applica la relativa competenza:
- **Nuove feature / Refactoring / TDD**: Segui il ciclo a 7 fasi di Superpowers, consulta docs/prd/templates/prd-template.md per i Non-Goals e le specifiche Given-When-Then.
- **Scrittura codice / Scelte di architettura**: Applica costantemente Ponytail (YAGNI, standard library prima dei pacchetti esterni, codice compatto).
- **Modulo o codebase sconosciuti**: Consulta skills/blind-spot-pass.md (on-demand) prima del PRD per mappare le incognite e tracciare le deviazioni dal piano.
- **Classificatori / prompt LLM / output non deterministici**: Consulta skills/eval-calibration.md per benchmark congelato, split dev/test e soglie di macro-F1 al posto degli unit test.
- **Bug, crash o anomalie**: Usa `superpowers:systematic-debugging`; se superpowers non è attivo, consulta skills/diagnosing-bugs.md (fonte di riserva versionata, ADR 0001). In entrambi i casi: causa radice riprodotta con un test che fallisce prima di modificare il sorgente.
- **Integrazione nuove API / SDK terzi**: Consulta skills/grill-with-docs.md per mettere sotto stress le assunzioni contro la documentazione ufficiale (concorrenza, limiti di allocazione, contratti).
- **Documentazione / decisioni architetturali**: Ogni decisione architetturale diventa un ADR snello in docs/adr/NNNN-titolo.md (Contesto, Decisione, Conseguenze). Per interrogatori di design usa `/grill-with-adr` (intervista + ADR e glossario); `/grill-with-docs` (skills/grill-with-docs.md) resta riservato alla verifica della documentazione API.
- **Frontend / CSS / Design System**: Consulta skills/ui-ux-pro-max.md per le scale di spaziatura, palette WCAG AA e stati interattivi dei componenti.
- **Precedenza Repo > Global (ADR 0001)**: per `ui-ux-pro-max` e `diagnosing-bugs` vale skills/<nome>.md del repository, non la skill omonima indicata in ~/.claude/CLAUDE.md.
- **Valutazione nuovi tool / post tecnici**: Consulta skills/curate-setup.md per filtrare l'hype, verificare l'impatto sui token e mappare lo stack corretto.
- **Manutenzione CLAUDE.md / skill (dopo cambio modello)**: Esegui `/claude-api prompt-audit` (bundled, on-demand); applica solo le modifiche approvate.
- **Knowledge base**: `wiki/` (vault Obsidian, indice `wiki/index.md`).
- **Skill solo su richiesta** (`/retro`, `/grilling`, `/update-setup`): se la richiesta ne ricalca lo scopo, proponila in una riga senza eseguirla.
- **Skill su richiesta, catalogo** (stessa regola; superpowers e le skill del repo hanno precedenza): skills/CATALOG.md elenca le 32 skill mattpocock per categoria; leggilo quando la richiesta potrebbe ricalcarne una.
- **Video tecnici / Ricerca web profonda**: Consulta skills/video-multimodal-inspect.md (trascrizione + frame chiave) o skills/web-deep-research.md (testo pulito da doc, blog, GitHub).
- **Test web / Automazione autenticata**: Sfrutta ego-lite negli Spaces dedicati usando sessioni SSO e cookie esistenti.