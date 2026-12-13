---
title: Game economy and progression balancing
status: RESEARCHED
updated: 2026-12-13
sources: [pecorella-math-of-idle-games, rbx-docs-analytics-events, rbx-docs-configs, rbx-docs-feature-guidance]
---

# Economy and progression

Good game progression makes every few minutes of play feel rewarding and gives players meaningful choices about what to buy next. Slowing progression down artificially just to sell skips frustrates players and hurts long-term retention ([Monetization](../publishing/monetization.md#patterns-to-avoid)).

## Faucets and sinks

Think of every in-game currency like water in a tub: **faucets** (sources) add currency into the game, and **sinks** permanently remove currency when players spend it. Write down both before you build:

| Currency | Faucets (sources) | Sinks | Controls |
|---|---|---|---|
| Coins (soft) | actions, passive income, quests, offline income | upgrades, zones, crafting, rebirth reset | costs grow faster than income |
| Gems (premium-ish) | dailies, achievements, Robux packs | cosmetics, slots, convenience | fixed prices, limited faucets |
| Items (collectibles) | rolls, drops, events | fusing, selling, trading fees | duplicate conversion, pity |

Log both directions with `AnalyticsService:LogEconomyEvent` so the dashboards show where currency comes
from and goes [S:rbx-docs-analytics-events]. A currency with no meaningful sink inflates. A currency with
no visible faucet frustrates.

## Curves

All curves below are in [ProgressionCurves](../../modules/ProgressionCurves/ProgressionCurves.luau).
Values for `base = 25` (computed):

| Level n | Linear `25 + 10n` | Exponential `25 × 1.07^n` | Exponential `25 × 1.15^n` | Polynomial `25 × (n+1)^2` |
|---|---|---|---|---|
| 0 | 25 | 25 | 25 | 25 |
| 1 | 35 | 27 | 29 | 100 |
| 10 | 125 | 49 | 101 | 3,025 |
| 25 | 275 | 136 | 823 | 16,900 |
| 50 | 525 | 736 | 27,091 | 65,025 |
| 100 | 1,025 | 21,693 | 2.94e+07 | 255,025 |

| Curve | Use for | Watch out for |
|---|---|---|
| Linear | Small, capped upgrade tracks (5 to 20 levels) | Costs fall behind income quickly; the track trivializes itself |
| Exponential (`growth^n`) | The default for generators and stat upgrades | Each level costs `growth` times the last: at 1.07 cost doubles every about 10.2 levels, at 1.15 every about 5 levels |
| Polynomial (`n^k`) | Requirements that should grow steadily (XP per level) | Slower than exponential in the long run |
| Logarithmic (`a × log(1 + n)`) | **Rewards** with diminishing returns (luck, crit chance) | Never use it for costs, because they become trivial |
| Piecewise | Different phases: gentle early, steep mid, soft cap late | Sudden jumps at phase boundaries ("discontinuities") feel like unfair walls—blend smoothly at the joins |

**Rule of thumb** [S:pecorella-math-of-idle-games]: exponential costs against linear or polynomial income
produce walls on purpose. Milestone multipliers (×2 at 25, 50, 100 owned), new zones and prestige are the
tools that break each wall. If nothing breaks a wall, players leave.

## Multipliers

- Add within a category, multiply across categories:
  `total = (1 + sum of pet bonuses) × (1 + sum of rebirth bonuses) × zone × pass`.
  Adding inside one category stops a single stat from exploding; multiplying across categories keeps every progression system meaningful.
- Show the multiplier breakdown in the UI. Players who understand where their power comes from make choices.

## Prestige and rebirth

| Formula | Behavior | Use |
|---|---|---|
| `p = floor(sqrt(lifetime / k))` | Gain grows with the square root of earnings: 4x the earnings for 2x the prestige | Common default. With `k = 1e6`: 1M → 1, 4M → 2, 100M → 10, 10B → 100 |
| `p = floor(log10(lifetime / k))` | One point per order of magnitude | Very long-lived games; slow |
| Fixed cost, growing (`cost_r = c × g^r`) | Rebirth is a purchase, each one pricier | Simulators (see `Config.Rebirth` in the [example config](../genres/simulators/example-config.luau)) |

Realm Grinder's published formula, `p = (sqrt(1 + 8 × cM / 1e12) − 1) / 2`, where `cM` is the maximum currency, is an example
of a triangular-number prestige curve [S:pecorella-math-of-idle-games].

Design rules:

- Show a live preview before players reset: `"Rebirth now for +3 (×2.5 total)"`.
- Place the first rebirth after players have experienced 2–3 zones or meaningful upgrades—typically late in session 1 for fast incremental games, or session 2 for larger simulators.
- What you keep defines the feel: keeping pets or collectibles makes rebirth exciting; wiping everything makes it feel punishing.

## Simulate before you ship

Before tuning dozens of upgrade prices by hand, test your economy with [`simulate_progression.py`](../../examples/economy-simulator/simulate_progression.py). It models a **greedy player** (an automated player that always buys whichever affordable upgrade gives the best income gain per coin) and flags "walls" where the wait between purchases exceeds your target pacing. Configs are plain JSON ([example](../../examples/economy-simulator/sim-config.example.json), matching the [simulator example config](../genres/simulators/example-config.luau)).

```bash
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2 --csv examples/economy-simulator/example-progression.csv
```

**Actual output on 2026-12-13** (tool run, not a game test):

```text
purchases: 131 in 2.0 h
  zone:thunder_coast at 3.9 min
  zone:twister_plains at 10.2 min
walls (gap longer than the phase target): 2
  2.8 min gap before zone:thunder_coast (starting at 1.1 min)
  5.4 min gap before zone:twister_plains (starting at 4.8 min)
longest gap: 7.4 min before upgrade:net_strength:80
```

What it tells us about the example config:

1. Content runs out after about 10 minutes. The last zone unlocks at 10.2 min and the following 110 minutes
   are upgrade grinding. A real game needs more zones, a rebirth, or collection goals in that window.
2. The greedy player saves for zones and buys no cheap upgrades in between, which produces the two "walls". Real
   players behave differently, so treat flagged walls as places to look, not verdicts.
3. The full timeline is in [example-progression.csv](../../examples/economy-simulator/example-progression.csv). Open it in any spreadsheet
   to plot income over time.

Limitations: one player archetype, no randomness, no active and passive mix, no rebirth. Extend the script
as your game's systems grow, and always confirm with funnel data from real players.

## Finding bottlenecks in live games

1. Instrument funnel steps for progression milestones (`LogFunnelStepEvent`) and economy events
   [S:rbx-docs-analytics-events].
2. Look for the step with the largest drop **relative to its neighbors**, not the absolute largest drop.
3. Compare time-to-step distributions: a long tail at one step is a wall.
4. Tune live values with ConfigService (prices, rewards) instead of republishing, and run experiments on them
   [S:rbx-docs-configs].

## Trading economies and inflation

- Inflation signs: rising prices of fixed-supply items, a falling value of common items, and currency piling up in a few accounts.
- Controls: sinks that remove currency or items (fees, crafting consumption, upgrades that destroy duplicates),
  limited-time items with a fixed supply, and a trade tax.
- Duplication exploits are the fastest route to inflation. Trading must be atomic and session-locked
  ([networking-security](../engineering/networking-security.md#trading)).
- Paid items can be traded only where `IsPaidItemTradingAllowed` is true [S:rbx-docs-feature-guidance].
