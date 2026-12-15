---
title: Game economy and progression balancing
status: RESEARCHED
updated: 2026-12-15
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
Here are whole-coin quotes for `base = 25`, rounded independently per level.

| Level n | Linear `25 + 10n` | Exponential `25 × 1.07^n` | Exponential `25 × 1.15^n` | Polynomial `25 × (n+1)^2` |
|---|---|---|---|---|
| 0 | 25 | 25 | 25 | 25 |
| 1 | 35 | 27 | 29 | 100 |
| 10 | 125 | 49 | 101 | 3,025 |
| 25 | 275 | 136 | 823 | 16,900 |
| 50 | 525 | 736 | 27,091 | 65,025 |
| 100 | 1,025 | 21,693 | 29,357,836 | 255,025 |

| Curve | Use for | Watch out for |
|---|---|---|
| Linear | Small, capped upgrade tracks (5 to 20 levels) | Costs fall behind income quickly; the track trivializes itself |
| Exponential (`growth^n`) | The default for generators and stat upgrades | Each level costs `growth` times the last: at 1.07 cost doubles every about 10.2 levels, at 1.15 every about 5 levels |
| Polynomial (`n^k`) | Requirements that should grow steadily (XP per level) | Slower than exponential in the long run |
| Logarithmic (`a × log(1 + n)`) | **Rewards** with diminishing returns (luck, crit chance) | Never use it for costs, because they become trivial |
| Piecewise | Different phases: gentle early, steep mid, soft cap late | Sudden jumps at phase boundaries ("discontinuities") feel like unfair walls—blend smoothly at the joins |

**Rule of thumb** [S:pecorella-math-of-idle-games]: exponential costs against linear or polynomial income
produce walls on purpose. Milestone multipliers (×2 at 25, 50, 100 owned), new zones and prestige are the
tools that break each wall. Measure exits at the wall before changing prices.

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
- Prototype a reset after two zones. Ask players to describe what they expect to lose before they confirm.
- List retained collectibles and lost upgrades on the confirmation screen.

## Quote and charge the same price

`exponential`, `geometricTotal` and `maxAffordable` describe fractional curves. The default
[CurrencyLedger](../../modules/CurrencyLedger/CurrencyLedger.luau) expects integer debits.
Use `coinQuote` for whole coins. Start at level zero, multiply the **raw** value by growth
each step, round each price to the nearest coin (ties up), then sum. The first three
prices are 25, 29 and 33. Three singles and a pack both cost 87.

```luau
-- Server handler after checking the requested action, wallet and level cap.
local owned = profile.level
local remaining = 200 - owned
if remaining <= 0 then return end
local nextPrice = Curves.coinQuote(25, 1.15, owned, 1)
local balance = ledger:Balance(player.UserId, "Coins")
local price, count = Curves.coinQuote(25, 1.15, owned, remaining, balance)
-- Show nextPrice and "Buy <count> for <price>" in the HUD.
-- Recompute on purchase using server state. Reject stale previews.
if count > 0 and ledger:Spend(player.UserId, { Coins = price }, "buy_max") then
    profile.level += count
end
```

Use the same call with a count of 1 or 10 and no budget for a fixed pack. Check the cap
first and display the exact debit. With a budget the function can return fewer units.
Keep the level and wallet in one server session and serialize purchases. The example
assumes the wallet is attached and shows only the final Buy Max calculation and debit.
It costs O(owned + count), so refresh on changes. The guardrail is 10,000 levels and
safe integer totals, with any lower wallet cap still in force.
See the [ledger integration tests](../../tests/ProgressionCurves.spec.luau).

## Simulate before you ship

Run the [strategy comparison](../../examples/economy-simulator/README.md) before changing a price.
The [two-hour trace](../../examples/economy-simulator/example-progression.csv) has 131 purchases,
including zone unlocks at 234.8 and 614.3 seconds. Both waits exceed the limit in effect
when saving began. The second starts at 289.4 seconds, so it still uses the 120-second
limit even though the purchase comes after the ten-minute boundary.

Try stopping at 216 seconds. Nine purchases finish and the player is still saving for
Thunder Coast. A purchase-only chart hides that wait. In a playtest, record both
the last purchase and exit time, and distinguish leaving mid-goal from exhausting the shop.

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
