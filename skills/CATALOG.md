# Catalogo skill su richiesta (mattpocock/skills)

Non caricato all'avvio. Tutte con `disable-model-invocation: true`: si invocano solo con lo slash command. Se la richiesta ne ricalca lo scopo, proponila in una riga senza eseguirla; superpowers e le skill del repo hanno precedenza. Fonte e licenza: README, sezione Vendor.

## Engineering

- `/ask-matt`: Ask which skill or flow fits your situation. A router over the skills in this repo.
- `/codebase-design`: Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary.
- `/implement-spec`: Implement the result of /to-spec and /to-tickets in code.
- `/implement`: Implement a piece of work based on a spec or set of tickets.
- `/improve-codebase-architecture`: Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick.
- `/pr`: Use when writing a PR body.
- `/prototype`: Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like.
- `/research`: Investigate a question against high-trust primary sources and capture the findings as a Markdown file in the repo. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
- `/setup-matt-pocock-skills`: Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills.
- `/tdd`: Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
- `/to-spec`: Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed.
- `/to-tickets`: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker).
- `/triage`: Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs.
- `/wayfinder`: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear.
- `/wizard`: Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself.

## Produttività

- `/grill-me`: A relentless interview to sharpen a plan or design.
- `/handoff`: Compact the current conversation into a handoff document for another agent to pick up.
- `/teach`: Teach the user a new skill or concept, within this workspace.
- `/to-questionnaire`: Turn a decision you can't fully answer into a questionnaire for someone else to fill in.
- `/wait-what`: Stop. That last message did not land: re-pitch it.
- `/writing-for-agents`: Writing documents for agents. Use when creating or editing skills, or modifying AGENTS.md or CLAUDE.md.

## Misc

- `/git-guardrails-claude-code`: Set up Claude Code hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. Use when user wants to prevent destructive git operations, add git safety hooks, or block git push/reset in Claude Code.
- `/migrate-to-shoehorn`: Migrate test files from `as` type assertions to @total-typescript/shoehorn. Use when user mentions shoehorn, wants to replace `as` in tests, or needs partial test data.
- `/scaffold-exercises`: Create exercise directory structures with sections, problems, solutions, and explainers that pass linting. Use when user wants to scaffold exercises, create exercise stubs, or set up a new course section.
- `/setup-pre-commit`: Set up Husky pre-commit hooks with lint-staged (Prettier), type checking, and tests in the current repo. Use when user wants to add pre-commit hooks, set up Husky, configure lint-staged, or add commit-time formatting/typechecking/testing.

## In sviluppo upstream (instabili)

- `/chief-of-staff`: Delegate the work to fresh subagents and remember what it taught you in a dated wiki, so the next session picks up the thread.
- `/claude-handoff`: Hand the current conversation off to a fresh background agent that picks up the work immediately.
- `/loop-me`: Grill me about specs for the workflows I want to build, within this workspace.
- `/setup-ts-deep-modules`: Wire dependency-cruiser into a TypeScript repo so each package is a deep module, with implementation hidden in subfolders and reachable only through its entry-point files. User-invoked.
- `/writing-beats`: Writing, exploit; assemble raw material into a journey of beats, grounding each term before a beat leans on it.
- `/writing-fragments`: Writing, explore: mine raw fragments, no structure yet.
- `/writing-shape`: Writing, exploit: shape raw material into an article, paragraph by paragraph.

## Everything Claude Code (affaan-m/everything-claude-code, MIT)

Copie adattate in `skills/`, dormienti.

- `/postgres-patterns`: PostgreSQL/Supabase: indici, tipi, RLS, paginazione, query lente.
- `/scholar-evaluation`: valutazione di elaborati accademici, capitoli o paper con rubrica a 9 dimensioni, punteggi e revisioni.
