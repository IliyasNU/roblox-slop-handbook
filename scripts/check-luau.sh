#!/usr/bin/env bash
# Luau checks: format, lint, type-check against Roblox definitions, and unit tests.
# Requires the tools in rokit.toml. See research/audits/2026-12-13-independent-audit.md for local results.
set -uo pipefail
cd "$(dirname "$0")/.."

LUAU_PATHS=(modules tests docs/genres examples)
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
need selene && run "selene (lint)" selene "${LUAU_PATHS[@]}"

if need luau-lsp; then
	DEFS="build/globalTypes.d.luau"
	HASH="2857efa8245485f8c25c19c018ee1ef9b46afab4efd2ea70fc3257cd3faf7080"
    PYTHON_BIN="${PYTHON_BIN:-python3}"
    valid() {
        [ -f "$1" ] && "$PYTHON_BIN" -c 'import hashlib, pathlib, sys
sys.exit(hashlib.sha256(pathlib.Path(sys.argv[1]).read_bytes()).hexdigest() != sys.argv[2])' "$1" "$HASH"
    }
    if ! valid "$DEFS"; then
        mkdir -p build
        tmp=$(mktemp build/types.XXXXXX) || exit 1
        trap 'rm -f "$tmp"' EXIT
        curl -fsSL -o "$tmp" https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.70.1/scripts/globalTypes.d.luau &&
            valid "$tmp" && mv "$tmp" "$DEFS"
    fi
    if valid "$DEFS"; then
        ANALYZE_FILES=(modules/*/*.luau tests/*.luau docs/genres/*/*.luau examples/beginner-coin-loop/src/*/*.luau examples/beginner-coin-loop/lessons/*.luau)
		run "luau-lsp analyze (strict, Roblox definitions)" \
			luau-lsp analyze --platform roblox --definitions "@roblox=$DEFS" "${ANALYZE_FILES[@]}"
        check_lab() (
            "$PYTHON_BIN" scripts/build_playground.py --prepare-only &&
                cd build &&
                rojo sourcemap lab.project.json -o lab-map.json &&
                luau-lsp analyze --platform roblox --definitions "@roblox=globalTypes.d.luau" \
                    --sourcemap lab-map.json ../examples/star-lab
        )
        need rojo && run "Star Lab (strict, Rojo sourcemap)" check_lab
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
