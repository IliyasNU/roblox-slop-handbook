---
title: RNG and collection games
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-effective-odds, rbx-docs-feature-guidance, rbx-docs-policyservice, rolearn-market-2026-11, w3c-wcag22-flashes]
---

# RNG and collection games

The core loop is **roll → reveal → collect**. Players roll eggs, crates, spins, catches, or auras; the reveal turns a random number into a small celebration; and the collection index gives players long-term goals to chase.

Because random rewards are also the most strictly regulated mechanic on Roblox, start with the platform rules before designing a single egg or crate.

## 0. Rules first (Roblox policy)

Full policy rules live in [Monetization and analytics](../../publishing/monetization.md#rules-that-are-not-optional) (`DOCUMENTED` [S:rbx-docs-feature-guidance] [S:rbx-docs-policyservice]). For RNG games, four rules are non-negotiable whenever an egg, crate, spin, **or luck boost** can be bought with Robux (or with a currency bought with Robux):

1. Call `PolicyService:GetPolicyInfoForPlayerAsync(player)` (inside `pcall`) before showing or selling paid random items. If `ArePaidRandomItemsRestricted` is `true`, hide the paid option—and reject purchase requests on the server too.
2. Display every possible outcome's odds **as percentages summing to 100%** before the player buys, updated for any active luck boost or pity guarantee [S:rbx-effective-odds].
3. Check `IsPaidItemTradingAllowed` before letting players trade paid items.
4. Declare paid random items accurately in the maturity questionnaire and test with Studio's **Player Emulator**.

> **Handbook recommendation (stricter than Roblox policy):** Make random rolls **earned through gameplay**, not bought with Robux. Sell direct cosmetics, storage slots, or guaranteed passes instead. You avoid regulatory risk and earn more player trust.

## 1. Why RNG loops work (and how they break)

Collection rarity powers some of Roblox's largest hits—for example, *Steal An Egg* (791,406 average CCU in November 2026) and *Adopt Me!* (229,983 average CCU) [S:rolearn-market-2026-11]. In pure "aura rolling" games, the reveal spectacle and social flexing *are* the whole game.

Most RNG games fail for four predictable reasons:

- Top-tier odds are so tiny that completing the index feels pointless.
- Duplicate rolls feel like wasted clicks.
- Reveal animations are slow and cannot be skipped after the first few tries.
- Unprotected trading lets a single duplication bug ruin every rare item's value overnight.

## 2. Designing fair, readable RNG systems

### Use weights instead of raw percentages

Store item probabilities as **weights** in your data table (`{ common = 600, rare = 300, epic = 95, legendary = 5 }`) rather than hardcoded percentages. The chance of any item is simply `itemWeight / totalWeight`. When you add a new item later, you never have to manually re-balance every other row to sum to 100.

Pair rarity tiers with a consistent color ladder players recognize right away—Common (gray), Uncommon (green), Rare (blue), Epic (purple), Legendary (gold/orange), Mythic (red/pink), Secret (black or rainbow)—and always include the tier **name** or frame shape so colorblind players can read it too ([UI accessibility](../../ui-ux/README.md#accessibility)). Show the odds panel on *every* egg or table, even free ones.

### Luck boosts

When a player earns a luck boost, multiply only the weights of rarer tiers above a threshold, then **renormalize** (recompute each item's share of the new total weight) and show those updated **effective odds** in the UI. Always put a hard cap on total luck—uncapped stacking turns rare drops into commons and flattens your economy.

### Pity (bad-luck protection)

A **pity counter** tracks how many rolls a player has made on a table without hitting a target rarity (for example Epic or higher). After `N` misses, the next roll guarantees an eligible item from that tier and resets the counter. Pity keeps rare items exciting without letting an unlucky player roll 500 times and get nothing.

[`modules/WeightedRandom/WeightedRandom.luau`](../../../modules/WeightedRandom/WeightedRandom.luau) implements weighted tables, capped luck, pity, and odds formatting:

1. **Always preview and roll with the exact same inputs.** Call `pool:OddsWithPity(state, rule, luck)` on the server to build the preview shown to the player, then call `pool:RollWithPity(state, rule, luck)` when they roll. Plain `Odds(luck)` ignores pity guarantees, so do not mix them when pity is active.
2. **Refresh the preview whenever anything changes.** If the player's luck boost expires, their pity counter advances, or you swap the table, recompute the preview before letting them accept the offer. Disclose pity rules right next to the odds [S:rbx-effective-odds].
3. **Format full odds tables with `WeightedRandom.formatOdds(preview)`.** It returns percentage strings that balance rounding so the table sums cleanly to 100% without ever rounding a real chance down to `"0%"`. Include a brief rounding note beside the table [S:rbx-effective-odds]. If an item's probability is below `1e-8` (or the table is invalid), `formatOdds` raises an error—validate your catalog on startup and hide any offer whose odds cannot be displayed cleanly. Use `formatPercent` only for compact single-item labels.

### Make duplicates useful

Never make a duplicate feel like a dead roll. Convert duplicates into shards toward a guaranteed pick, combine copies to upgrade the owned item ("+1 star"), or let players auto-sell lower tiers for currency.

### Collection index

Group collectibles by zone or tier, show silhouettes for unowned items, display completion percentage where players see it often, and tie milestones (25%, 50%, 100%) to visible rewards like an aura, title, or permanent multiplier.

### The reveal

A good reveal has three beats: **anticipation → reveal → payoff**. Keep common reveals brisk (~0.6–1.5 seconds), give rare tiers extra build-up, and let players toggle **Skip** once they have seen the animation a few times (`EXPERIMENTAL`):

| Beat | Common drop | Rare and higher |
|---|---|---|
| Anticipation | Short shake of the egg or crate | Longer shake, light leaks, rising audio pitch |
| Reveal | Pop + small particle burst | Flash within safe limits, shockwave ring, tier color |
| Payoff | Item card slides in | Server-wide banner for top tiers, camera punch, distinct sound |

Always honor `GuiService.ReducedMotionEnabled` and keep flashing below 3 flashes per second [S:w3c-wcag22-flashes] ([Accessibility and comfort](../../game-feel/README.md#accessibility-and-comfort)).

## 3. Server-authoritative engineering

- **Roll on the server only.** Use a server-side `Random` object. The client sends a "request roll" message and animates whatever result the server sends back.
- **Check eligibility before rolling.** Confirm on the server that the player owns the egg or has enough currency, is within interaction range if required, and passes your rate limit.
- **Charge and grant together.** Deduct the cost and add the rolled item in one server operation on the player's profile ([`CurrencyLedger`](../../../modules/CurrencyLedger/CurrencyLedger.luau)) so an error never eats currency without granting the roll.
- **Log economy events.** Record roll costs (sinks) and rare drops (sources) with `AnalyticsService:LogEconomyEvent` ([Analytics](../../publishing/monetization.md#analytics-and-experiments)).
- **Trading (skip in early versions).** If you add trading later, follow the full server-locked swap protocol in [Networking and security](../../engineering/networking-security.md#trading).
- **Verify odds with seeded tests.** Use a fixed seed (`Random.new(42)`) in unit tests to run hundreds of thousands of rolls and verify that observed frequencies match the displayed percentages (see `tests/WeightedRandom.spec.luau`).

## 4. Visual direction and content pace

Rarity has to read from across the map: distinct frame colors, trails or auras on equipped rare items, and clear pedestals or name tags. Plan your art budget around the reveal effects—they are the genre's signature moment.

Engineering complexity is modest (as long as you postpone trading), so your main ongoing cost is **content**: shipping fresh items every update while keeping one consistent visual style ([Art direction](../../art/assets.md#art-direction)).

## 5. MVP blueprints

| Scope | Ship | Cut for now |
|---|---|---|
| 1 day | One table, server rolls, reveal animation, odds panel | Saves, index |
| 3 days | Inventory + index, duplicate-to-shards conversion, saves | Trading, luck boosts |
| 7 days | 2 tables, pity protection, earned luck, rare server announcements | Trading |
| 14 days | Equip bonuses, index milestone rewards, policy-checked shop (if anything paid) | Trading |
| 30 days | Safeguarded trading **or** keep trading disabled; timed events with limited items | Paid random items (prefer direct cosmetics) |

## 6. Monetization

Prefer selling things players know they are getting: direct cosmetic skins, extra inventory or equip slots, convenience auto-roll, or event passes with fixed milestone rewards. If you sell paid random rolls or paid luck boosts, enforce every policy check in Section 0.

## 7. Modules and pre-release checklist

- **Helpful modules:** `WeightedRandom`, `CurrencyLedger`, `DataSchema`, `FloatingNumbers`, `Spring` (reveal bounce), `CameraShake`.
- **Test checklist:**
  - [ ] Displayed odds equal `weight / total` after active luck, sum to 100%, and include a rounding note.
  - [ ] A large seeded roll test (e.g., 1,000,000 rolls) matches displayed odds within tolerance.
  - [ ] Pity triggers on roll `N` and resets cleanly when the target tier drops.
  - [ ] A restricted-policy test account (via Studio's Player Emulator) cannot see paid random items, and the server rejects forged purchase remotes.
  - [ ] Roll spam is rate-limited and no roll is granted without paying its cost.
