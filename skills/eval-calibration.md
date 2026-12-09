---
name: eval-calibration
description: Valida classificatori, prompt LLM-as-judge, estrazione o matching con benchmark congelato, split dev/test e soglie per classe. Usare al posto degli unit test quando l'output corretto è statistico, non un valore singolo.
disable-model-invocation: true
---

# Skill: Eval Calibration

## Scopo Operativo
Estende il TDD al codice con output probabilistico: il test rosso diventa una metrica sotto soglia su dati etichettati che il sistema non ha visto.

## Fase 1: Benchmark (prima di prompt o modello)
1. **Rubric**: Definisci le classi con un criterio di etichettatura verificabile. Includi sempre `insufficient_evidence`: un'astensione corretta costa meno di un falso positivo.
2. **Split**: Separa `dev` (iterazione) e `test` (congelato). Se il `test` serve a scegliere tra varianti è diventato `dev`: ne serve uno nuovo. Sotto i 200 esempi usa k-fold stratificato sul `dev`.
3. **Soglie (Fase Red)**: Fissa prima dell'implementazione macro-F1 minima e tasso massimo di falsi positivi sulla classe critica. Misura una baseline banale (classe maggioritaria, regex): se la soluzione non la batte, è complessità ingiustificata.

## Fase 2: Ciclo diagnostico (solo `dev`)
1. Salva le predizioni errate in `eval-errors.jsonl` (input, atteso, predetto, motivazione).
2. Raggruppa gli errori per causa (rubric ambigua, evidenza mancante, sbilanciamento di classe) e correggi il cluster più grande, mai il singolo esempio.
3. Su un positivo ad alto costo richiedi un'evidenza indipendente (altra modalità, altra fonte, controllo deterministico). In disaccordo, l'esito è `insufficient_evidence`.
4. Metriche con standard library o stack già presente: nessuna dipendenza nuova per la sola eval.

## Fase 3: Verifica (`test`)
1. Un solo run. Riporta accuracy, macro-F1, matrice di confusione, tasso di astensione.
2. Gap dev→test oltre 5 punti di macro-F1 = overfitting: torna alla Fase 2 con dati nuovi, non con il `test`.
3. Benchmark, soglie e risultato vanno nel PRD o in un ADR; lo script di eval entra nella suite come regressione.
