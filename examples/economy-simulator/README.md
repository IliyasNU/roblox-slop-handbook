---
title: Compare upgrade and zone strategies
status: EXPERIMENTAL
updated: 2026-12-15
---

# Economy simulator

Should you lower the zone price or show players a different upgrade route?
Change one decision rule at a time. Run these commands from the repository root with Python 3.12.

```bash
cd examples/economy-simulator
python3 simulate_progression.py sim-config.example.json --seconds 300 --strategy all
python3 simulate_progression.py sim-config.example.json --seconds 216
python3 simulate_progression.py sim-config.example.json --hours 2 --csv out.csv
python3 test_progression.py
```

## One price list, four routes

These are [model](simulate_progression.py) results on 2026-12-15 with the [example configuration](sim-config.example.json).
Each rule chooses an income-increasing target, then saves until it can pay. Figures cover the first 300 seconds.

| Rule | Decision | Purchases | First zone unlock | Longest observed wait |
|---|---|---:|---:|---:|
| `greedy` (default) | Highest additional income per coin | 34 | 234.8 s | 166.7 s |
| `upgrade-first` | When greedy first prefers a zone, buy up to five more best-value upgrades, then unlock. Repeat per zone. | 39 | 211.9 s | 111.1 s |
| `zone-first` | Save for the next zone whenever possible | 0 | Still saving | 300.0 s |
| `cheapest` | Pick the lowest price | 34 | Still upgrading | 16.7 s |

The five extra purchases move the first unlock forward by 22.9 seconds. Cheapest has no long gaps
and still misses the zone. Compare milestone times **and** waits before calling a change an improvement.

## How to read the output

A wall is a wait strictly longer than the target at its unrounded start time. At 216 seconds,
greedy has bought nine items and spent 147.8 seconds saving against a 120-second target.
That unfinished wait counts once. The [CSV](example-progression.csv) and `simulate` return only completed
purchases. Use `analyze(...).waits` for unfinished intervals. An empty shop ends the run.

Prices follow the [whole-coin rule](../../docs/game-design/economy.md#quote-and-charge-the-same-price).
Income is continuous and spending is immediate. The example omits travel, storage, resets,
random drops and interruptions. The rules are hypotheses. Check them against [observed behavior](../../docs/game-design/economy.md#finding-bottlenecks-in-live-games).
