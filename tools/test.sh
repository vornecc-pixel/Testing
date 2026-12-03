#!/usr/bin/env bash
#
# tools/test.sh — build the script and run every check.
#
#   ./tools/test.sh
#
# The static checks need luaparse, the runtime checks need fengari. Both are
# resolved from the environment (LUAPARSE_PATH / FENGARI_PATH), the local
# node_modules or a few common fallbacks.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

export LUAPARSE_PATH="${LUAPARSE_PATH:-/tmp/luacheck/node_modules/luaparse}"
export FENGARI_PATH="${FENGARI_PATH:-/tmp/luatest/node_modules/fengari}"

step() {
	printf '\n\033[1m==> %s\033[0m\n' "$1"
}

step "build"
python3 tools/build.py

step "syntax"
node tools/luacheck.js overtonight.lua library.lua src/overtonight.lua src/ovx/*.lua

step "globals"
node tools/globals.js library.lua src/ovx/*.lua src/overtonight.lua overtonight.lua

step "unit test (OVX modules)"
node tools/selftest.js

step "end to end test (generated script)"
node tools/e2e.js

step "documentation sync"
python3 tools/docsync.py

step "gameplay preview"
python3 tools/preview_gameplay.py
node tools/preview_test.js

printf '\n\033[32mAll checks passed\033[0m\n'
