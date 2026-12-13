---
title: Changelog
status: NAVIGATION
updated: 2026-12-13
---

# Changelog

## PR 1 follow-up (2026-12-13)

- Added adaptive single percentages and balanced full-table labels in WeightedRandom.
- Kept pool counters at zero during callback teardown and ignored late releases.
- Reserved room for the animated total on wide phones and added a Studio layout probe.
- Verified 89 cases in Luau CLI, Lune and Studio. See [the follow-up](research/audits/2026-12-13-independent-audit.md#pr-1-follow-up-verification).

## 0.3.0: 2026-12-13 (iteration 3, peer-review engineering hardening)

### Fixed

- **RemoteGuard**: replaced weak-keyed `Player` buckets (vulnerable to GC reset while a player remains connected)
  with strong `player.UserId` buckets cleared on `Players.PlayerRemoving` and on `:Disconnect()`, added rate/validator
  config validation, backwards-clock clamping, and finite `Vector3.Magnitude` enforcement.
- **WeightedRandom**: checked pity rule eligibility eagerly on roll 1, validated `maxLuckMultiplier` and `luck.multiplier`,
  and prevented `formatPercent` from rounding positive probabilities down to `"0%"` (now `"<0.01%"`, etc.).
- **FloatingNumbers**: eliminated per-hit `TweenService:Create` Instance allocations by driving pop/rise/fade on one
  idle-disconnecting `RenderStepped` loop, switched anchors to `Attachment` under `workspace.Terrain`, switched default
  sizing to world-space studs (`UDim2.fromScale`), fixed `999999 -> "1000K"` / `"-0"` formatting, added `_destroyed`
  guard and public `GetActiveCount()`.
- **StateMachine**: ran `initial.enter` with `_busy = true` so initial transitions queue as documented, notified
  `OnChanged` observers (with `pcall` isolation) even when `enter` throws, added optional `onRefused` callback for
  refused queued transitions, and fixed duplicate listener unsubscribe identity.
- **Spring**: replaced adaptive Euler sub-stepping loop (up to ~6,334 steps/frame at extreme stiffness) with O(1)
  closed-form analytical damped harmonic oscillator integration across underdamped, critically damped, and overdamped
  regimes, plus `Step(NaN)` and finite-input guards.
- **Remaining modules**: hardened `DataSchema` (consistent deep copy on `Migrate`, exact key check in `isArray`),
  `NumberFormat` (no `"-0"`, `decimals` bounds, non-finite `duration`), `ButtonFeedback` (`InputEnded` touch drag-off
  release, gamepad `ButtonA` squash, safe sound speed restore, idempotent detach), `AnimatedCounter` (no `"-0"`,
  skip no-op `RenderStepped`, `_destroyed` guard, `dt` clamp), `CameraShake` (`dt` clamp so hitches do not erase
  trauma, `_destroyed` guard, config validation), `Cleanup` (reject plain tables without cleanup methods, skip
  self-canceling running thread), `ObjectPool` (reject non-finite `max`/`Prewarm`, `_destroyed` guard, isolated
  `Destroy` callbacks), and `Signal` (0/1-listener `Fire` fast paths and O(N) `DisconnectAll`).
- **Tests, playground and CI**: added 13 regression tests (84 total in Lune, including `RemoteGuard.connect` end-to-end
  coverage), synced `tests/algorithm_ports.py` with real assertions, expanded `luau-lsp analyze` in
  `scripts/check-luau.sh` to cover `tests/` and `genres/`, replaced hardcoded route names in `scripts/check.py` with
  structural table validation, and updated `examples/star-lab/Lab.client.luau` + `Audit.server.luau` to use public APIs,
  exercise `CameraShake:Start()/Stop()` and `Vector3` overflow checks, and avoid mobile touch-control zones.
- **Documentation and sources**: fixed broken `ledger:credit` call in [genres/incremental/README.md](docs/genres/incremental/README.md),
  added `RaycastParams.ExcludeInstances`/`IncludeInstances` to [engineering/platform-changes-2026.md](docs/engineering/platform-changes-2026.md),
  documented `Highlight.Enabled = false` slot consumption, updated `luau-analyze` to `luau-lsp analyze` in
  [CONTRIBUTING.md](.github/CONTRIBUTING.md), and corrected license/type metadata in [research/sources.toml](research/sources.toml).

### Verification performed

- `stylua --check`, `selene` (0 errors, 0 warnings), `luau-lsp analyze` across `modules/`, `tests/`, and `genres/`.
- `lune run tests/run.luau`: 84 passed, 0 failed.
- `python3 tests/algorithm_ports.py`: all assertions passed.
- `python3 scripts/check.py`: 0 errors, 0 warnings.
- `python3 scripts/build_playground.py`: built `build/HandbookLab.rbxlx`.
- `python3 economy/simulate_progression.py economy/sim-config.example.json --hours 2`: passed.

### Not verified

- Studio verification was pending at `e4e469e` and completed in the follow-up above.
- Multi-client tests, physical mobile hardware profiling, gamepad hardware, and audio playback remain unverified.

## 0.2.0: 2026-12-13 (iteration 2, audit, Studio lab and CI gating)

### Added and fixed

- Published [AUDIT.md](research/audits/2026-12-13-independent-audit.md) and built [Star Lab](examples/star-lab/README.md) (`scripts/build_playground.py`,
  `examples/star-lab/Audit.server.luau`, `examples/star-lab/Lab.client.luau`, and Studio captures under `playground/screens/`).
- Fixed strict Luau diagnostics, added `tests/Contracts.spec.luau` (expanding unit tests from 54 to 71),
  added `WeightedRandom:OddsWithPity`, and gated CI Luau checks with pinned Rokit tools and Roblox definitions.
- Expanded `scripts/check.py` to check skill `Load` paths and spec registrations; expanded `research/sources.toml`
  from 58 to 70 entries.

## 0.1.0: 2026-12-13 (iteration 1, foundation)

### Added

- Knowledge standards, verification labels, citation format and evidence classes ([STANDARDS.md](docs/reference/standards.md)).
- Source registry with generated [SOURCES.md](research/SOURCES.md), [research workflow](research/README.md),
  [research queue](research/queue.md) and the [initial source audit](research/audits/2026-12-initial-source-audit.md).
- Agent navigation ([AGENTS.md](AGENTS.md), [CLAUDE.md](CLAUDE.md)) with task and genre routing.
- Dated [market snapshot](docs/publishing/market-snapshot.md) for November and December 2026.
- [Genre taxonomy](docs/genres/README.md) (five-axis classification, 25 entries) and the
  [comparison and decision framework](docs/game-design/choosing-a-genre.md).
- Handbooks: [simulators](docs/genres/simulators/README.md), [tycoons](docs/genres/tycoons/README.md),
  [incremental](docs/genres/incremental/README.md), [RNG and collection](docs/genres/rng-collection/README.md),
  [brainrot](docs/genres/brainrot/README.md), [destruction](docs/genres/destruction/README.md).
- Craft guides: [game juice](docs/game-feel/README.md), [UI/UX](docs/ui-ux/README.md), [assets](docs/art/assets.md),
  [Blender](docs/art/blender.md), [world generation](docs/art/world-building.md), [economy](docs/game-design/economy.md)
  (with a working progression simulator), [monetization and analytics](docs/publishing/monetization.md),
  [gameplay patterns](docs/game-design/gameplay-patterns.md), [AI workflows](docs/engineering/ai-workflows.md).
- Engineering guides, including [platform changes 2025-2026](docs/engineering/platform-changes-2026.md).
- 17 Luau modules, 13 unit specs, and a Python algorithm cross-check ([modules](modules/README.md), [tests](tests/README.md)).
- 12 agent skills ([agent-skills](agent-skills/README.md)) and templates.
- Checks: `scripts/check.py` (links, anchors, metadata, labels, citations, registry), `scripts/check-luau.sh`,
  and a CI workflow.

### Verification performed

- `scripts/check.py`: passes (see the commit that adds this entry).
- Economy simulator run on the example config (output recorded in [economy](docs/game-design/economy.md#simulate-before-you-ship)).
- Python ports of four module algorithms: all expectations matched.
- Engine API names used by the modules checked against Roblox/creator-docs at commit `f1ece7c`.

### Not verified

- The Luau toolchain was not run: no formatting, lint, type check or unit test execution.
- No Roblox Studio tests. Nothing is labeled `TESTED`.
- The three starting YouTube videos could not be read.
