# 2. Skill multi-file: cartella in `skills/` e symlink a cartella

- **Stato**: Accettato
- **Data**: 2026-10-02
- **Estende**: ADR 0001 (L4, precedenza Repo > Global)

## Contesto
Le skill L4 sono file singoli `skills/<nome>.md`, esposti a livello globale con un symlink al file: `~/.claude/skills/<nome>/SKILL.md -> skills/<nome>.md`.
Una skill con file di riferimento (`reference.md`, `deep-details.md`) usa link relativi in `SKILL.md`. Con il symlink al file, quei link si risolvono in `~/.claude/skills/<nome>/`, dove i file di riferimento non esistono: Claude legge `SKILL.md` ma non trova il resto.

## Decisione
Due layout, scelti in base al numero di file:

1. **File singolo** (invariato): `skills/<nome>.md`, symlink al file.
   ```sh
   mkdir -p ~/.claude/skills/<nome>
   ln -s ~/claude-environment/skills/<nome>.md ~/.claude/skills/<nome>/SKILL.md
   ```
2. **Multi-file**: cartella `skills/<nome>/` con `SKILL.md` e file di riferimento accanto, symlink all'intera cartella.
   ```sh
   ln -s ~/claude-environment/skills/<nome> ~/.claude/skills/<nome>
   ```
   Il target `~/.claude/skills/<nome>` non deve esistere prima del link: altrimenti `ln` crea il symlink dentro la cartella esistente.

Regole per il layout multi-file:
- `SKILL.md` sotto le 500 righe, con frontmatter `name`, `description`, `disable-model-invocation: true`.
- Ogni file di riferimento è linkato direttamente da `SKILL.md` (1 livello), con l'indicazione di quando leggerlo. I file di riferimento non si linkano tra loro.
- File oltre 100 righe: indice delle sezioni in testa.
- Il routing di `CLAUDE.md` §6 punta a `skills/<nome>/SKILL.md`.

Una skill a file singolo passa al layout a cartella quando le serve il primo file di riferimento: `git mv skills/<nome>.md skills/<nome>/SKILL.md`, sostituzione del symlink, aggiornamento del routing.

## Conseguenze
- **Positive**:
  - I link relativi funzionano sia dal repo sia da `~/.claude/skills/`.
  - Un solo symlink per skill, anche se i file di riferimento aumentano.
- **Negative**:
  - Due layout coesistono in `skills/`; il routing deve indicare il percorso corretto per ciascuna skill.
  - Il passaggio da file singolo a cartella richiede di rifare il symlink a mano.
