#!/usr/bin/env bash
# Luau checks: format, lint, type-check against Roblox definitions, and unit tests.
# Requires the tools in rokit.toml. Status: written but NOT yet run (see modules/README.md).
set -uo pipefail
cd "$(dirname "$0")/.."

LUAU_PATHS=(modules tests genres)
failed=0

run() {
	local name="$1"; shift
	echo "==> $name"
	if "$@"; then echo "    ok"; else echo "    FAILED: $name"; failed=1; fi
}

need() {
	if ! command -v "$1" >/dev/null 2>&1; then
		echo "    missing tool: $1 (install with: rokit install)"
		failed=1
		return 1
	fi
}

need stylua && run "stylua (format check)" stylua --check "${LUAU_PATHS[@]}"
need selene && run "selene (lint)" selene modules tests

if need luau-lsp; then
	DEFS="build/globalTypes.d.luau"
	if [ ! -f "$DEFS" ]; then
		mkdir -p build
		echo "    downloading Roblox type definitions for luau-lsp"
		curl -fsSL -o "$DEFS" https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau || true
	fi
	if [ -f "$DEFS" ]; then
		mapfile -t MODULE_FILES < <(find modules -name '*.luau' | sort)
		run "luau-lsp analyze (strict, Roblox definitions)" \
			luau-lsp analyze --platform roblox --definitions "@roblox=$DEFS" "${MODULE_FILES[@]}"
	else
		echo "    could not get Roblox definitions; skipping type check"
		failed=1
	fi
fi

need lune && run "unit tests (lune)" lune run tests/run.luau

if [ "$failed" -ne 0 ]; then
	echo "Luau checks failed or were incomplete."
	exit 1
fi
echo "All Luau checks passed."
