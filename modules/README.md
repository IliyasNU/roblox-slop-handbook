---
title: Reusable Luau module library
status: EXPERIMENTAL
updated: 2026-12-15
sources: [rbx-creator-docs, rbx-docs-security, gdc-2016-eiserloh-cameras, gh-profilestore]
---

# Module library

Standalone, typed (`--!strict`) Luau ModuleScripts. **Each module is one file with no dependencies on the
others**, so you can copy only what you need. The documentation (API, configuration, usage, behavior, errors,
limitations, genres and verification status) is the header comment at the top of each file.

## Verification status: read this first

| Check | Status |
|---|---|
| Engine API names used by the Roblox-facing modules | Checked against the engine reference in Roblox/creator-docs (commit `f1ece7c`) [S:rbx-creator-docs] |
| Static review | Done by the author |
| Algorithm cross-check | Python ports of analytical Spring, WeightedRandom selection, NumberFormat.abbreviate and ProgressionCurves.maxAffordable assert every expectation and fail non-zero on drift ([tests/algorithm_ports.py](../tests/algorithm_ports.py)). This checks the maths, not the Luau code |
| Formatting and lint | StyLua and Selene passed locally and in CI |
| Static types | `luau-lsp` with pinned Roblox definitions passed for 17 modules, 14 test specs + runner, and genre config (`modules/`, `tests/`, `docs/genres/`) |
| Unit tests | 93 cases passed in Lune and Luau CLI (2026-12-15). The earlier 89 ran in Studio (2026-12-13) |
| Integration | [Star Lab](../examples/star-lab/README.md) ran in Studio after the refactor, including motion controls and emulated phone rotation |

See [Verification and evidence](../docs/reference/verification.md), the canonical record in [`research/verification.toml`](../research/verification.toml), and the [historical audit matrix](../research/audits/2026-12-13-independent-audit.md#module-verification-matrix). Modules retain `EXPERIMENTAL` status—always verify migration errors, callback contracts, network ownership, and mobile budgets inside your own game.

## Index

| Module | Side | Purpose | Unit spec | Genres |
|---|---|---|---|---|
| [Signal](Signal/Signal.luau) | both | Lightweight events for module APIs | yes | all |
| [Cleanup](Cleanup/Cleanup.luau) | both | Release connections, instances, threads and callbacks per lifetime | yes (non-Roblox types) | all |
| [StateMachine](StateMachine/StateMachine.luau) | both | Rounds, NPC brains, boss phases, UI flows | yes | party, horror, tower defense, fighting |
| [ObjectPool](ObjectPool/ObjectPool.luau) | both | Reuse debris, pickups, labels; hard caps | yes | destruction, simulators, shooters |
| [Cooldowns](Cooldowns/Cooldowns.luau) | server (mirror on client) | Per-key ability and tool cooldowns | yes | fighting, RPG, shooters |
| [RateLimiter](RateLimiter/RateLimiter.luau) | server | Token-bucket limits per player | yes | all networked |
| [WeightedRandom](WeightedRandom/WeightedRandom.luau) | server | Drop tables, displayable odds, capped luck, pity | yes | RNG, simulators, procedural generation |
| [NumberFormat](NumberFormat/NumberFormat.luau) | both | 1.23M, 1,234,567, 1h 02m | yes | simulators, incremental |
| [ProgressionCurves](ProgressionCurves/ProgressionCurves.luau) | both | Cost curves, bulk buy, prestige, time to afford | yes | simulators, tycoons, incremental |
| [Spring](Spring/Spring.luau) | client | Analytical O(1) damped spring for bounce and smooth follow | yes | all UI and juice |
| [DataSchema](DataSchema/DataSchema.luau) | server | Versioned saves: defaults, migrations, reconcile | yes | all with saves |
| [CurrencyLedger](CurrencyLedger/CurrencyLedger.luau) | server | Single writer of balances, coordinated debits, bounded local duplicate detection | yes | all with currency |
| [RemoteGuard](RemoteGuard/RemoteGuard.luau) | server | Declarative remote validation (NaN-safe, finite Vector3) and UserId-keyed rate limiting | yes (validators + connect) | all networked |
| [CameraShake](CameraShake/CameraShake.luau) | client | Trauma-based screen shake with reduced-motion support [S:gdc-2016-eiserloh-cameras] | no (Roblox APIs) | destruction, fighting, shooters |
| [FloatingNumbers](FloatingNumbers/FloatingNumbers.luau) | client | Pooled, merging world-space number popups (zero per-hit Instances) | no (Roblox APIs) | simulators, RPG, destruction |
| [AnimatedCounter](AnimatedCounter/AnimatedCounter.luau) | client | Rolling, popping currency labels | no (Roblox APIs) | simulators, tycoons |
| [ButtonFeedback](ButtonFeedback/ButtonFeedback.luau) | client | Hover, press, release (mouse, touch, gamepad) and click sound for buttons | no (Roblox APIs) | all UI |

Not provided on purpose: **session-locked saving**. Use ProfileStore (Apache-2.0) [S:gh-profilestore] with
DataSchema for migrations ([data-persistence](../docs/engineering/data-persistence.md)).

## Install

Copy the `.luau` file into your game:

- **Rojo:** put it in `src/shared/Vendor/` (or `src/server/Vendor/` for server-only modules). The file name
  becomes the ModuleScript name.
- **Script Sync:** put it in a synced `ReplicatedStorage` folder on disk.
- **Studio only:** create a ModuleScript with the same name and paste the contents.

Then `require` it: `local CurrencyLedger = require(game:GetService("ServerScriptService").Vendor.CurrencyLedger)`.
Keep the header comment. It is the documentation and records the verification status.

## Conventions

- Read the header for each signature, including `Spring.new(initial, config)` and `ButtonFeedback.attach(button, config)`. Methods use PascalCase (`ledger:Spend`). Pure helper modules use
  lowercase functions (`NumberFormat.abbreviate`).
- **Programmer errors raise** (bad configuration). **Player-caused problems return `(false, reason)`** and
  never throw. Hostile input must not be able to crash a server thread [S:rbx-docs-security].
- Clocks and random generators are injectable, so logic is testable outside Roblox.
- Roblox-only globals (`task`, `warn`, `Random`) are guarded in modules that also run under the luau CLI or Lune.

## Adding a module

1. Write the header from [the module README template](../docs/contributing/templates/module-readme.md).
2. Keep it standalone. If it needs another module's feature, accept a function in its config instead.
3. Add a spec in `tests/` for every pure function, including NaN, infinity and boundary cases.
4. Run `./scripts/check-luau.sh`. Record the results in the module header and in this table.
5. Update [AGENTS.md](../AGENTS.md#route-by-genre) if it serves a genre.
