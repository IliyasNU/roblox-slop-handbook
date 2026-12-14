---
name: roblox-economy-balancer
description: Balance a Roblox game's economy and progression (currencies, faucets and sinks, upgrade curves, zone prices, rebirth formulas) using simulation and funnel data, without slowing players down to sell shortcuts. Use when tuning prices, finding progression walls or designing prestige.
---

# Roblox economy balancer

All paths are relative to the roblox-slop-handbook repository.

## Inputs

The game's config tables (prices, rewards, zones, upgrades), the target pacing, and analytics funnels if the game is live.

## Load

`docs/game-design/economy.md`, `docs/genres/incremental/README.md` (the maths), and the game's genre handbook.

## Workflow

1. List every currency with its faucets and sinks. Flag any currency with no sink.
2. Translate the config into `examples/economy-simulator/sim-config.example.json` format (extend the simulator if needed).
3. Run `python3 examples/economy-simulator/simulate_progression.py <config> --hours 2 --csv out.csv`. Read the walls and when content runs out.
4. Adjust one lever at a time (growth rate, zone multiplier, zone price), and re-run after each change.
5. For prestige: set the first rebirth inside session 1 or 2, and show a live preview of the gain.
6. If the game is live, compare simulated milestone times with funnel data. Fix whichever is wrong.
7. Put tunable values behind ConfigService so changes ship without a republish.

## Deliverable

An updated config, a before-and-after simulation summary, and a note on the trade-offs chosen.

## Validation

No wall longer than the phase target in the simulation. Formulas unit-tested (bulk-buy totals equal the sum of single purchases).

## Common mistakes

- Tuning by feel without a simulation.
- Fixing a wall by selling a skip.
- Many currencies with unclear purposes.

## Done when

Record the configuration, horizon, largest wait and target threshold. Without cohort data label the result a simulation. Do not claim agreement with an absent funnel.
