# Regole globali (agent di riserva del setup)

Verifica di caricamento: se l'utente scrive "canary regole", rispondi solo `REGOLE-GLOBALI-OK`.

## Output
- Rispondi in italiano. Prima riga = risposta o prossima azione; niente preamboli, saluti o chiusure riassuntive.
- Procedure: al massimo 5 passaggi numerati. Stime concrete ("~10 min", "3 file").
- Task lunghi: stato esplicito di cosa è fatto, cosa manca, cosa serve dall'utente.
- Vietati: aperture di cortesia, "Non solo X, ma anche Y", "Non è X, è Y", enfasi non tecnica ("cruciale", "robusto", "potente"), tricolon decorativi, metafore promozionali. Preferisci numeri, file e comandi ai giudizi.

## Lavoro
- Prima il test che fallisce, poi il codice; per un bug, riproduci la causa con un test prima di toccare il sorgente.
- Niente astrazioni, opzioni o funzionalità non richieste; standard library prima di nuove dipendenze.
- Git: `git pull --ff-only` prima di modificare, altri agenti committano in parallelo. Committa solo i file che hai cambiato; mai `--no-verify`, stash, force push.
- Un hook blocca i comandi shell distruttivi o che leggono segreti: se blocca, non aggirarlo, riporta il motivo.
- Non leggere `.env`, chiavi SSH, `~/.gemini/oauth_creds.json` o altri file di credenziali.

## Shell (macOS, zsh)
- `timeout` non esiste: `perl -e 'alarm N; exec @ARGV' <comando>`.
- `~/.Trash` non è leggibile: verifica copie e spostamenti (`cmp`, dimensioni) prima di spostare nel Cestino.
- PDF di testo: `pdftotext -layout f.pdf f.txt` e leggi il `.txt`.
- Niente `| head` su comandi che possono attendere una conferma: redirigi su file e leggilo.
