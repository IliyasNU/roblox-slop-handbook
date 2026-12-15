---
title: Local development setup
status: NAVIGATION
updated: 2026-12-15
---

# Local setup

Beginners learning Roblox Studio do **not** need any of the tools on this page. This setup is only for contributors who want to run documentation checks, Python simulations, or Luau tests locally.

## Documentation and Python checks

The documentation validator, source generator, algorithm cross-checks, and economy simulator use only the Python standard library—no `pip install` needed.

- **Requirement:** Python 3.11 or newer (`tomllib` is in the standard library).

Run from the repository root:

```bash
# Regenerate research/SOURCES.md after editing research/sources.toml
python3 scripts/build_sources.py

# Validate links, anchors, front matter, citations, skills, specs, and verification metadata
python3 scripts/check.py

# Run independent Python checks of core module math
python3 tests/algorithm_ports.py
python3 examples/economy-simulator/test_progression.py

# Smoke-test the greedy economy simulator
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2
```

On Windows PowerShell, use `python` instead of `python3` if `python3` is not on your `PATH`.

## Luau toolchain (for module and example code)

Tool versions are pinned in [`rokit.toml`](../../rokit.toml):

- **Rojo** (`7.7.1`) — builds `.rbxlx` places from filesystem projects
- **StyLua** (`2.6.0`) — Luau code formatter (`stylua.toml`)
- **Selene** (`0.33.0`) — Luau linter (`selene.toml`)
- **luau-lsp** (`1.70.1`) — strict Luau static type analyzer against Roblox engine definitions
- **Lune** (`0.11.2`) — Luau runtime used to execute the pure-logic unit tests

Install [Rokit](https://github.com/rojo-rbx/rokit), then install the pinned tools from the repository root:

```bash
rokit install
```

Run the full Luau validation suite (Linux, macOS, or Git Bash on Windows):

```bash
./scripts/check-luau.sh
# If only python is on PATH in Git Bash, use PYTHON_BIN=python ./scripts/check-luau.sh
```

What `./scripts/check-luau.sh` does:

1. Checks formatting with `stylua --check`.
2. Lints Luau files with `selene`.
3. Checks Roblox type definitions with Python SHA-256, downloading them if needed. Runs strict `luau-lsp analyze` on the toolkit and beginner scripts, then on Star Lab with a generated Rojo sourcemap.
4. Runs the unit test suite with `lune run tests/run.luau`.

## Building the Star Lab Studio place

With Python and Rojo on your `PATH`:

```bash
python3 scripts/build_playground.py
```

This generates a disposable `build/HandbookLab.rbxlx` file that you can open directly in Roblox Studio. See [Star Lab](../../examples/star-lab/README.md) for the step-by-step verification checklist.

> **Windows non-ASCII path note:** If your checkout path contains non-ASCII characters (for example Cyrillic usernames), some Luau CLI / `luau-lsp` builds fail to resolve relative imports. Map the parent directory temporarily with `subst H: (Resolve-Path '..').Path`, run the Luau commands from `H:\roblox-slop-handbook`, and remove the mapping afterward with `subst H: /D`.

## Check both coin builds

Once `build` exists, run the same checks as CI from the repository root.

```bash
rojo build examples/beginner-coin-loop/default.project.json -o build/CoinScripts.rbxlx
rojo build examples/beginner-coin-loop/play.project.json -o build/BeginnerCoinLoop.rbxlx
python3 scripts/check_coin_build.py
```

The checker compares both embedded scripts to their source files and checks the standalone spawn, coin and floor. Open the standalone place and [test two pickups](../../examples/beginner-coin-loop/README.md#two-pickup-check) to verify runtime behavior.

## Optional prose linting (Vale)

If you have [Vale](https://vale.sh/) installed, you can check educational pages against the repository's lightweight style rules (`.vale.ini` and `.vale/`):

```bash
vale docs/ README.md
```

Vale flags vague AI-style phrasing and unverified marketing claims as review prompts—use judgment rather than blindly rewriting technically accurate sentences.

## Building the Coin Rush checkpoints

Run these commands at the repository root with Python and Rojo installed.

```bash
python3 scripts/build_lessons.py
rojo build examples/beginner-coin-loop/play.project.json -o build/BeginnerCoinLoop.rbxlx
```

The [builder](../../scripts/build_lessons.py) extends the original map and verifies the exported scripts,
coin counts and shops in `build/lessons`. Open the files in [lesson order](../learning-paths/first-multiplayer-game.md).
These XML checks cannot tell you whether a player saw a prompt or saved a score.
