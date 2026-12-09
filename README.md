# claude-code-environment

A versioned, reproducible setup for [Claude Code](https://code.claude.com): global rules, deterministic hooks with tests, on-demand skills, and scripts that read session transcripts to show which model did what and where sessions went wrong.

Rules, ADRs and skills are written in Italian; scripts and hooks are POSIX sh, Python 3 (standard library only) and `jq`. The Obsidian vault (`wiki/`) that the rules refer to is kept private and not included.

Developed using Claude Code as a pair programmer; architecture, guardrails, and test cases designed and reviewed by me.

## Architecture

Four layers, described in [ADR 0001](docs/adr/0001-architettura-4-livelli.md):

| Layer | What it holds | Where |
|---|---|---|
| L1 Gateway | Network proxy for model fallback (not implemented) | — |
| L2 Rules | Output contract, skill routing, delegation rules; global file under a 6 KB budget | `config/global-CLAUDE.md`, `CLAUDE.md` |
| L3 Hooks | Command guard, post-edit lint, end-of-turn quality gate | `.claude/hooks/`, `config/settings.fragment.json` |
| L4 Skills | Loaded only when invoked (`disable-model-invocation: true`), except an explicit allowlist | `skills/`, `.claude/skills-allow-auto.txt` |

## Original work

| Component | What it does |
|---|---|
| `.claude/hooks/pre_tool_guard.sh` | Blocks destructive shell commands (force push, `rm -rf ~`, `git reset --hard`, piping `curl` into a shell, reading `.env` or SSH keys). 33 test cases in `guard-cases.txt` |
| `.claude/hooks/verify_quality_gate.sh` | Runs the project's tests (npm, pytest, cargo, go) when Claude ends a turn and sends failures back |
| `scripts/check-skills.sh` | 9 consistency checks, run at pre-commit and by the quality gate: skill names, broken symlinks, dormant-skill enforcement (`disable-model-invocation`, no Skill-tool calls to dormant skills), documented opt-in skills, wiki links, guard test cases, settings drift, self-tests of the analysis scripts |
| `scripts/who-did-what.sh` | Model and effort of every assistant turn, main session and each subagent, read from the transcripts |
| `scripts/session-friction.py` | Friction signals in a session (errors with the command that caused them, denials, blocks); used by `/retro` |
| `scripts/skill-usage.py` | Real invocations of each skill across all transcripts, to prune unused ones |
| `scripts/bootstrap.sh` | Idempotent install: symlinks into `~/.claude/`, prints a backed-up `jq` merge command when settings drift |
| `.claude/agents/` | `haiku-extractor` (Haiku, low effort, read-only parsing) and `adversarial-reviewer` (Opus, diff against the PRD) |
| `docs/adr/` | ADR 0001 (4-layer architecture), ADR 0002 (multi-file skill layout) |
| Skills | `blind-spot-pass`, `curate-setup`, `diagnosing-bugs`, `eval-calibration`, `grill-with-docs`, `update-setup`, `video-multimodal-inspect`, `web-deep-research` |
| `skills/ui-ux-pro-max.md` | Condensed design reference (spacing scale, WCAG AA palette, component states) read by the routing rules; the full skill is the upstream [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |

## Third-party work

Adapted and included, under their MIT licenses (details in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)):

- `retro`, `grilling`, `grill-with-adr`, `domain-modeling`, `diagnosing-bugs-loop`: local versions of [mattpocock/skills](https://github.com/mattpocock/skills).
- `humanizer`: by Siqi Chen (license in `skills/humanizer/LICENSE`).

Used but not included: 32 further skills from [mattpocock/skills](https://github.com/mattpocock/skills), 2 from [affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code), and the plugins [ponytail](https://github.com/DietrichGebert/ponytail) and [superpowers](https://github.com/obra/superpowers).

## Install

```sh
git clone https://github.com/AndreBerto04/claude-code-environment ~/claude-environment
~/claude-environment/scripts/bootstrap.sh
```

`bootstrap.sh` never overwrites real files. Optional vendor skills ([claude-obsidian](https://github.com/AgriciDaniel/claude-obsidian), [ego-lite](https://github.com/citrolabs/ego-lite), [ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)) are linked only when cloned under `~/.claude/vendor/`; otherwise the script lists them and continues. Global hooks and plugins live in `config/settings.fragment.json`: when `~/.claude/settings.json` differs, the script prints the merge command (with backup) instead of editing it. Requirements: `jq`, `git`, `python3`.

## Verify (without installing)

```sh
git clone https://github.com/AndreBerto04/claude-code-environment && cd claude-code-environment
CHECK_SKILLS_GLOBAL=/nonexistent CHECK_SKILLS_SETTINGS=/nonexistent ./scripts/check-skills.sh && echo ok
```

Runs the consistency checks, the 33 command-guard test cases and the analysis scripts' self-tests on the clone only. The two variables keep it from inspecting your own `~/.claude/` skills and settings; nothing is written there.

## License

MIT for original work ([LICENSE](LICENSE)); third-party files keep their own licenses.
