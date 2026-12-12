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

**Status (2026-12-13):** the Luau specs are written but have **not been executed**, because the authoring
environment could not run the Luau toolchain. The Python cross-check **was run** and passed: the Spring peak
was 0.9999999999999994 at critical damping (no overshoot), WeightedRandom frequencies were within 0.0004 of the
displayed odds over 200,000 seeded rolls, and NumberFormat and maxAffordable matched every expected value.

Roblox-dependent modules (CameraShake, FloatingNumbers, AnimatedCounter, ButtonFeedback, `RemoteGuard.connect`)
need Studio tests. Use the MCP integration loop in [engineering/testing.md](../engineering/testing.md).
