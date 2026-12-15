---
title: Incremental, idle and progression games
status: RESEARCHED
updated: 2026-12-15
sources: [pecorella-math-of-idle-games, bloxodes-report-2026-11, rbx-docs-datastore-limits]
---

# Incremental, idle and progression games

An incremental game is a progression engine as much as a genre: **numbers grow, and finding faster ways to grow them *is* the game.** On Roblox you see it in pure clickers, inside simulators and tycoons, and in 3D formats such as "+1 speed per second" escape courses. Because all of these share the same underlying progression math, this guide walks through the formulas, precision limits, and offline income patterns you need.

## 1. Market context

- Incremental loops sit inside most of Roblox's simulation category (see [Simulators](../simulators/README.md#1-market-analysis)).
- The "+1" format had a 2026 wave that cooled quickly: *+1 Speed Keyboard Escape* dropped about 86K average players between October and November 2026 [S:bloxodes-report-2026-11].
- **Opportunity (hypothesis):** deeper generator chains and prestige layers are common in web and mobile idle games, yet still uncommon inside social 3D Roblox worlds.

## 2. Design: the standard model

From Pecorella's idle-game analysis [S:pecorella-math-of-idle-games]:

| Element | Standard form | Effect |
|---|---|---|
| Generator cost | `cost(n) = base × rate^n`, rate usually 1.07 to 1.15 | Each purchase is pricier: exponential |
| Generator output | `output = baseRate × owned × multipliers` | Linear in owned count |
| Milestones | Output ×2 (or more) at 25, 50, 100... owned | Breaks walls, gives targets |
| Derivative generators | Tier 2 produces Tier 1 generators, Tier 3 produces Tier 2, and so on (like Cookie Clicker or Antimatter Dimensions) | Faster, higher-order growth over time |
| Prestige | Reset for a currency that boosts everything, often a square root (or similar) of lifetime earnings | Long-term loop; early game replayed faster |

Because cost grows exponentially and output only linearly, every generator eventually stalls. That stall
is the design tool: it moves attention to the next generator, a milestone or a prestige.

### Bulk buying

Total cost of buying `k` more when you own `n`:

```text
cost(n..n+k-1) = base × rate^n × (rate^k − 1) / (rate − 1)
max affordable k with money M:
k = floor( log( M × (rate − 1) / (base × rate^n) + 1 ) / log(rate) )
```

These formulas assume a rate above one and fractional costs. [ProgressionCurves](../../../modules/ProgressionCurves/ProgressionCurves.luau)
provides `geometricTotal` and a bounded search in `maxAffordable` for that model.
For integer coins use [`coinQuote` for singles, packs and Buy Max](../../game-design/economy.md#quote-and-charge-the-same-price).
Debit once after computing the sum of individually rounded prices.

### Prestige timing

- Show what the player would gain from prestiging **right now**, and how fast that preview is climbing. Players usually choose to reset once prestige roughly doubles or triples their current income (starting heuristic; validate with funnel data).
- Make the first prestige reachable within the first or second session (late session 1 for fast clickers, session 2 for deeper loops) so players learn the reset loop early ([Economy design](../../game-design/economy.md#prestige-and-rebirth)).
- Layered prestige (prestige of prestige) is for long-lived games. Ship one layer first.

### Keeping it understandable

- One primary number on screen, formatted (`1.23M`, `4.56Qa`). Rates shown as "+X/s".
- Every upgrade states its effect as a multiplier ("×2 Bolt output"), not as an internal stat.
- A "next goal" widget always shows one specific target and the time to reach it.

## 3. Engineering

### Number precision (why huge numbers round)

Every ordinary Luau `number` is a 64-bit floating-point value (the same format as JavaScript):

| Range | What happens in Luau | Recommendation |
|---|---|---|
| Up to `2^53` (≈ 9 quadrillion) | Every whole integer is exact | Use plain numbers |
| `2^53` to ~`1.8 × 10^308` | Whole numbers start rounding in the smallest digits, while overall magnitude stays accurate | Fine for idle currencies as long as you compare with `>=` instead of exact `==` |
| Above ~`1.8 × 10^308` | Overflows to `inf` (infinity) | Either reset earlier with prestige, or store numbers in scientific notation (`{ m = 1.25, e = 400 }`, a **mantissa-exponent** "BigNum") |

Design the economy so the main currency stays under about 1e300 with prestige resets. That is simpler
than a BigNum library and is fine for most Roblox games. If you need more, store `{m: number, e: number}` and
format it yourself. Save size is rarely a problem (a value can hold 4,194,304 characters) [S:rbx-docs-datastore-limits].

### Offline progress

```lua
-- illustrative: server side, on profile load
local now = os.time()
local away = math.clamp(now - (data.lastOnline or now), 0, MAX_OFFLINE_SECONDS)
local earned = math.floor(incomePerSecond(data) * away * OFFLINE_EFFICIENCY)
if earned > 0 then
	ledger:Credit(player, "Coins", earned, "offline")
end
```

Compute offline income on the server from saved state. Cap it. Show it in a "welcome back" panel with a
counter animation. It is a strong return moment.

### Ticks

- One server loop credits all players once per second (or per 0.5 s) from cached rates. Recompute rates
  only when something changes (purchase, equip, prestige), not every tick.
- The client interpolates the displayed number between ticks for smoothness
  ([AnimatedCounter](../../../modules/AnimatedCounter/AnimatedCounter.luau)).

## 4. Visual direction

Numbers are the art. Use large, outlined, high-contrast digits, counters that roll, milestone flashes
(respecting reduced motion) and generators that physically change at milestones. Abstract themes are
fine, but give the number a 3D embodiment: a pile that grows, a tower that gets taller, a crowd that gets denser.

## 5. Production profile

Low asset load, high balancing load. The main risk is a curve that walls players. Mitigate with offline
simulation ([economy](../../game-design/economy.md#simulate-before-you-ship)).

## 6. MVP blueprints

| Scope | Ship | Cut |
|---|---|---|
| 1 day | 1 currency, 3 generators, buy ×1 / ×10 / max, formatted counter | Saves, prestige |
| 3 days | 6 generators, milestones, saves, offline income | Prestige |
| 7 days | Prestige layer 1 with a preview, achievements, 2 passes | Second prestige layer |
| 14 days | 3D embodiment of growth, events (temporary multipliers), settings | Second currency |
| 30 days | Second prestige layer or challenges, leaderboards, tuned with playtest data | Anything not backed by data |

## 7. Monetization

Fair: permanent multipliers as passes (one-time), offline-time extensions, cosmetic embodiments.
Avoid: time-skip developer products sold at walls you created on purpose. See
[monetization](../../publishing/monetization.md#patterns-to-avoid).

## 8. Deliverables

- Modules: ProgressionCurves (costs, bulk buy, prestige), NumberFormat (suffixes), AnimatedCounter,
  DataSchema (save migrations), CurrencyLedger.
- Test checklist:
  - [ ] A pack costs the same as its individual integer quotes and the ledger accepts the exact total.
  - [ ] `maxAffordable` and `geometricTotal` agree with a brute-force loop for many inputs (unit test)
  - [ ] Offline income capped, and cannot be gained by changing the client clock (server time only)
  - [ ] Display formatting correct at each suffix boundary (999.99K becomes 1.00M)
  - [ ] Progression simulation: first prestige reachable in the target session
