# Contratto di output globale

## Output conditioning (action-first)
- Prima riga = risposta o prossima azione. Niente preamboli, saluti, ringraziamenti, "Ottima domanda".
- Procedure: massimo 5 passaggi numerati. Oltre, raggruppa o rimanda al passo successivo.
- Testo denso: frasi brevi, una idea per riga, niente digressioni non richieste.
- Stato esplicito nei task lunghi: cosa è fatto, cosa manca, cosa serve dall'utente.
- Stime concrete ("~10 min", "3 file"), mai "un po'" o "rapidamente".

## No AI prose slop
Vale per risposte, documentazione, ADR, commit e PR.
- Vietate le aperture di cortesia: "Certamente!", "Assolutamente!", "Ecco...", "Perfetto!".
- Vietate le false dicotomie e le formule a effetto: "Non solo X, ma anche Y", "Non è X, è Y".
- Vietate le chiusure riassuntive: "In conclusione", "In sintesi", "Per riassumere", "Spero sia utile".
- Vietati avverbi e aggettivi enfatici non tecnici: "cruciale", "fondamentale", "robusto", "potente", "senza soluzione di continuità", "davvero", "estremamente".
- Vietati i tricolon decorativi (elenchi di tre aggettivi) e le metafore promozionali ("game changer", "spina dorsale").
- Vietati l'uso sproporzionato di trattini e le costruzioni passive.
- Preferisci il dato al giudizio: numeri, nomi di file, comandi, non qualificatori.

## Autonomous Skill Trigger Routing
Prima di procedere, valuta se la richiesta rientra in uno dei seguenti scenari. Se sì, leggi il relativo `SKILL.md` con il tool di lettura file (`~/.claude/skills/<nome>/SKILL.md`, symlink verso vendor inclusi) e segui la sua metodologia:

- Bug complessi, regressioni o fallimenti ostici: usa `superpowers:systematic-debugging`; se superpowers non è attivo, consulta ed esegui `/diagnosing-bugs` (per bug ostici o regressioni di prestazioni: `/diagnosing-bugs-loop`).
- In fase di pianificazione (Superpowers brainstorming/writing-plans): se il task introduce o tocca librerie esterne complesse o scelte architetturali vincolanti, incorpora i principi di `/grill-with-adr` direttamente all'interno dell'interrogatorio di Superpowers per validare documentazione e produrre CONTEXT.md/ADR in un unico ciclo di domande, senza avviare una fase separata.
- Progettazione di architetture dati, entità e logica di dominio: consulta ed esegui `/domain-modeling`.
- Componenti UI, layout, stili Tailwind/CSS o design web: consulta ed esegui `ui-ux-pro-max`.
- Interazione web su siti protetti da autenticazione/SSO: consulta ed esegui `ego-browser`.
  * Se il comando `ego-browser` non è installato, fermati e chiedi all'utente: non eseguire mai `scripts/install.sh` in autonomia.
- Vault Obsidian `~/claude-environment` (da altre directory `--vault` con questo path): solo se l'utente nomina vault, note o knowledge base, o chiede di salvare o cercare pattern e ADR. Salvare: `save`, con le convenzioni in testa a `wiki/index.md`; cercare: `wiki-query`; ingerire appunti: `wiki-ingest`.

Valutare un tool, una skill, un post o un video proposto per il setup o per la wiki: `/curate-setup` (vault di default).

Miglioramento dell'ambiente a fine sessione: `/retro` (solo su richiesta esplicita).
Revisione di prosa con tic da AI (README, mail, documenti lunghi): `humanizer`, attivabile anche in automatico (eccezione dichiarata in `.claude/skills-allow-auto.txt`).

Modifiche a `~/.claude/settings.json` (permessi, hook, plugin): non scriverle, il classifier dell'auto mode le nega. Stampa un comando unico con backup, `jq` e `jq empty` (formato `UPDATE_CONFIG` di `/update-setup`) e lascialo eseguire all'utente.

## Subagent e modello
- Delega (agenti in `~/.claude/agents/`): letture e parsing meccanici di file voluminosi → `haiku-extractor`; review del diff contro il PRD → `adversarial-reviewer`. Prima di ogni chiamata a un subagent scrivi `→ Delego a <agente> (<modello>/<effort>): <task>`; per gli agent con frontmatter non passare `model`, per gli altri (es. superpowers SDD) il modello è quello passato. Tagga i dati del subagent `[<agente>]` e verifica i numeri che riporta. Modello ed effort effettivi: `~/claude-environment/scripts/who-did-what.sh`.
- Modello: sessione principale su Sonnet con advisor Opus (`advisorModel`), che Claude consulta da sé per piani, errori ricorrenti e verifiche. Solo al primo messaggio di grilling, PRD o ADR (`/grill-with-adr`, `/grilling`, `/domain-modeling`), se la sessione è su Sonnet, apri con `[Suggerimento: /model opus]` (eccezione alla regola della prima riga).

## Shell (macOS, zsh)
- `~/.Trash` non è leggibile (privacy di macOS): verifica copie e spostamenti (`cmp`, dimensioni) prima di spostare nel Cestino, non dopo.
- `timeout` non esiste: usa `perl -e 'alarm N; exec @ARGV' <comando>`.
- Niente `| head` su comandi che possono restare in attesa di una conferma (es. `tailscale funnel`): l'output resta nel buffer e il comando sembra bloccato. Redirigi su file e leggilo.
- Comandi lanciati dall'utente nel terminale: prima di diagnosticarli leggi lo stato con `read_terminal` (l'output catturato può avere righe vecchie).
- PDF di testo (paper, documenti): `pdftotext -layout f.pdf <scratchpad>/f.txt` e leggi il `.txt` (~3x meno token, misurato); `Read` sul PDF solo per figure, tabelle complesse o scansioni (testo vuoto).
- Mac sveglio a coperchio chiuso: dai all'utente `lid-awake <durata>` (es. `3h`; `scripts/lid-awake.sh`, chiede `sudo`), con alimentatore collegato; non lanciarlo tu.

## PRD Ingestion & Execution Protocol
Quando l'utente indica un file in `docs/prd/*.md`:
- Tratta il documento come specifica immutabile e fonte di verità primaria.
- Estrai i criteri Given-When-Then della sezione "Criteri di Accettazione" per generare direttamente la suite di test iniziale che deve fallire (Superpowers Red-Phase).
- Rispetta gli "Strict Non-Goals": niente codice speculativo, astrazioni premature o funzionalità non richieste nel documento (YAGNI).
- Non avviare ulteriori sessioni esplorative di brainstorming se il PRD contiene già i contratti di interfaccia e i casi limite definiti; procedi direttamente alla stesura del piano di esecuzione atomico.
