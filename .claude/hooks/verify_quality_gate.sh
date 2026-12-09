#!/bin/sh
# Quality gate su Stop. stop_hook_active evita loop infiniti.
[ "$(jq -r '.stop_hook_active')" = true ] && exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
if   [ -f package.json ]; then out=$(npm test --silent 2>&1)
elif [ -f pyproject.toml ] || [ -d tests ]; then out=$(python3 -m pytest -q 2>&1)
elif [ -f Cargo.toml ]; then out=$(cargo test -q 2>&1)
elif [ -f go.mod ]; then out=$(go test ./... 2>&1)
elif [ -x scripts/check-skills.sh ]; then out=$(scripts/check-skills.sh 2>&1)
else exit 0; fi || { printf 'Quality gate fallito:\n%s\n' "$out" | tail -40 >&2; exit 2; }
