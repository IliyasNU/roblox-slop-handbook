---
title: Greedy progression economy simulator
status: EXPERIMENTAL
updated: 2026-12-13
---

# Economy simulator

A zero-dependency Python 3 script that simulates a greedy player progressing through simulator-style zones and upgrades, flagging "walls" (long waits between purchases) in milliseconds.

## Run it

From the repository root:

```bash
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2
```

To export the full purchase timeline to CSV:

```bash
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2 --csv out.csv
```

## Files

- [`simulate_progression.py`](simulate_progression.py) — simulation script (Python standard library only)
- [`sim-config.example.json`](sim-config.example.json) — sample economy config matching [`docs/genres/simulators/example-config.luau`](../../docs/genres/simulators/example-config.luau)
- [`example-progression.csv`](example-progression.csv) — sample output trace

## Limitations

This is a design aid, not player telemetry. Real players miss optimal buys, explore, and quit earlier than a greedy optimizer. Pair simulation results with real playtest funnel data (see [Economy design](../../docs/game-design/economy.md)).
