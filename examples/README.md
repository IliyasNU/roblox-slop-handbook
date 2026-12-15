---
title: Runnable examples
status: NAVIGATION
updated: 2026-12-15
---

# Examples

Small, focused projects you can open, run, tweak, and break.

Examples are separate from [`modules/`](../modules/README.md) on purpose:

- A **module** is a standalone API you can copy into your own game.
- An **example** shows how pieces fit together so you can learn or verify behavior.

| Example | Good for | What it demonstrates | Verification status |
|---|---|---|---|
| [Beginner Coin Loop](beginner-coin-loop/README.md) | Complete beginners | Collectible coin, server-owned `leaderstats`, debounce, and a basic HUD counter (Studio-first or Rojo) | `TESTED` — Test: [two-client pickup and phone layout](beginner-coin-loop/README.md#what-we-verified), 2026-12-14 |
| [Coin Rush checkpoints](../docs/learning-paths/first-multiplayer-game.md) | After your first pickup | Six incremental places with upgrades, scoring, optional record storage and visit summaries | `EXPERIMENTAL` (build checks only) |
| [Star Lab](star-lab/README.md) | Developers & contributors | Disposable Studio place that runs the module suite plus an interactive desktop/mobile reward HUD and VFX scene | `EXPERIMENTAL` ([two-client balance check](star-lab/README.md#two-client-check) and phone emulator, 2026-12-14) |
| [Economy Simulator](economy-simulator/README.md) | Game designers | Python CLI that models four saving strategies and reports completed and unfinished waits | `EXPERIMENTAL` (Python regressions and two-hour trace, 2026-12-15) |

See [Verification and evidence](../docs/reference/verification.md) and [`research/verification.toml`](../research/verification.toml) for full verification details.
