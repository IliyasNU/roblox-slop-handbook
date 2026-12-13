---
title: Unit tests
status: EXPERIMENTAL
updated: 2026-12-13
---

# Unit tests

Pure-logic specs for the modules in [modules/](../modules/README.md), plus a minimal runner with no
dependencies.

```bash
lune run tests/run.luau        # with Lune (pinned in rokit.toml)
luau tests/run.luau            # or with the luau CLI (require-by-string paths)
python3 tests/algorithm_ports.py   # independent Python cross-check of four algorithms
```

| File | Covers |
|---|---|
| [TestRunner.luau](TestRunner.luau) | `describe`, `it`, `expect` (toBe, toEqual, toBeCloseTo, toBeTruthy, toBeFalsy, toBeGreaterThan, toBeLessThan, toThrow) |
| [run.luau](run.luau) | Runs every spec; raises an error (non-zero exit) on failure |
| `*.spec.luau` | One per module with pure logic (13 specs) |
| [algorithm_ports.py](algorithm_ports.py) | Python ports of Spring, WeightedRandom selection, NumberFormat.abbreviate, ProgressionCurves.maxAffordable |
| [Contracts.spec.luau](Contracts.spec.luau) | 17 regressions across module boundaries and the runner |

**2026-12-13.** All 84 cases passed in Lune (and `luau-lsp analyze` now checks `modules/`, `tests/`, and
`genres/`); the prior 71-case baseline at commit `ec801b1` also ran in Luau CLI and a local Studio server.
The Python ports in [algorithm_ports.py](algorithm_ports.py) assert each expectation and fail non-zero on drift,
though they check the maths independently and do not exercise the Luau runtime. See
[Studio steps](../playground/README.md) and [audit](../AUDIT.md).
