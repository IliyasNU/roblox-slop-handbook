---
title: RNG and collection games
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-effective-odds, rbx-docs-feature-guidance, rbx-docs-policyservice, rolearn-market-2026-11, w3c-wcag22-flashes]
---

# RNG and collection games

The core loop is **roll, reveal, collect**. Rolls come from eggs, crates, spins, catches or auras. Rarity
makes each reveal a small event, and the collection index turns randomness into long-term goals.
Randomness is also the most regulated mechanic on Roblox, so this handbook starts with the rules.

## 0. Rules first (Roblox policy)

`DOCUMENTED` [S:rbx-docs-feature-guidance] [S:rbx-docs-policyservice]

- Eggs, crates, spins **and luck boosts** bought with Robux, or with a currency bought with Robux, are
  **paid random items**, and the rules apply to them.
- Before showing or selling one, call `PolicyService:GetPolicyInfoForPlayerAsync(player)` (in `pcall`).
  If `ArePaidRandomItemsRestricted` is true, hide the paid option or offer a direct purchase or free path,
  **and enforce it on the server**.
- Before purchase, show every outcome's odds **as percentages that sum to 100**, updated for any active luck boost.
- Allow trading of paid items only if `IsPaidItemTradingAllowed` is true for the player.
- Declare it in the maturity and compliance questionnaire. Test with Studio's Player Emulator.

**Handbook recommendation (stricter than policy):** randomness should be **earned through play**, not
bought. Sell direct items, cosmetics and convenience instead. If you sell anything random, apply every rule above.

## 1. Market analysis

- RNG layers sit inside the biggest games. Steal An Egg (791,406 average CCU in November 2026) and Adopt Me!
  (229,983) both depend on collectible rarity [S:rolearn-market-2026-11].
- Pure "aura rolling" games are a sub-genre where the roll itself is the whole game. *Hypothesis:* the reveal
  animation and the social display of rare rolls carry these games.
- **Failure patterns:** odds so low that the index feels impossible; duplicates that are worthless; reveals that
  are slow and cannot be skipped; and trading economies flooded by duplication exploits.

## 2. Design

### Probability tables

- Use **weights**, not percentages, in data (`weight = 600, 300, 95, 5`). Odds are `weight / total`. Adding
  an item then never breaks the sum.
- Rarity tiers are a display layer over weights. A conventional color ladder that players read instantly:
  Common gray, Uncommon green, Rare blue, Epic purple, Legendary gold/orange, Mythic red/pink, Secret
  black or rainbow. Do not rely on color alone; add the tier name and an icon frame
  ([ui-ux](../../ui-ux/README.md#accessibility)).
- **Show odds** in the UI for every table, whether paid or not. It builds trust and is required for paid tables.

### Luck

- Apply luck as a multiplier on the weights of tiers above a threshold, then renormalize. Show the
  **effective** odds after luck.
- Cap total luck. Uncapped luck stacking collapses rarity and with it the economy.

### Pity (bad-luck protection)

A counter per player per table. After `N` rolls without a tier ≥ X, the next roll guarantees it. The
counter resets when that tier drops. Pity makes rare items reachable without making them common.
Implemented in [WeightedRandom](../../../modules/WeightedRandom/WeightedRandom.luau) (`RollWithPity`). Disclose pity rules next to the odds [S:rbx-effective-odds].

Use `pool:OddsWithPity(state, rule, luck)` for the server preview, then `pool:RollWithPity(state, rule, luck)`
under the same conditions. The preview lists eligible rows only. Invalidate an open offer when luck,
the counter or the table changes. Ordinary `Odds(luck)` ignores guarantees. Never round a possible
outcome down to a visible 0%. Verify policy eligibility separately.

Pass the full preview to `WeightedRandom.formatOdds(preview)` once per offer change.
It returns labels in input order, balancing the last displayed digits to total 100%.
Show a rounding notice [S:rbx-effective-odds]. Validate the catalog first. A missing distribution
or a positive probability below 1e-8 exceeds this formatter's supported contract and raises an error.
Withhold the offer until its odds can be represented. Reserve `formatPercent` for individual compact labels.

### Duplicates

Convert duplicates into something useful: shards toward a guaranteed pick, an upgrade of the owned copy
("+1 star"), or currency. Never let a duplicate feel like nothing.

### Collection index

Group items by zone or tier, show silhouettes for missing ones, and reward completion with something
visible (a title, an aura, a permanent multiplier). Completion percentage on the HUD is a strong goal.

### The reveal

Anticipation, then reveal, then payoff. Fixed timing is about 0.6 to 1.5 s for commons and longer for rare
tiers, and every reveal can be skipped after the first few. `EXPERIMENTAL`

| Beat | Common | Rare and up |
|---|---|---|
| Anticipation | short shake of the egg or crate | longer shake, light leaks, rising pitch |
| Reveal | pop, small particle burst | flash (within flash limits), shockwave, color of the tier |
| Payoff | item card slides in | server-wide announcement for top tiers, camera punch, a unique sound |

Respect reduced motion and the three-flashes-per-second limit [S:w3c-wcag22-flashes]
([game-juice](../../game-feel/README.md#accessibility-and-comfort)).

## 3. Engineering

- **All rolls happen on the server**, using a server-side `Random` object. The client asks to roll and
  receives the result to animate. The client never chooses or "confirms" an outcome.
- Validate roll requests: player owns the egg or has the currency (server-computed), is near the hatch
  point if required, and is within the rate limit.
- Debit cost and credit item **in one server-side operation** on the profile, so a failure can't leave a paid roll without its item ([CurrencyLedger](../../../modules/CurrencyLedger/CurrencyLedger.luau)).
- Log economy events for sources (rolls, drops) and sinks (fuse, sell) ([analytics](../../publishing/monetization.md#analytics-and-experiments)).
- **Trading:** a server-owned trade session with both offers locked, a confirmation countdown, an
  atomic swap that uses session-locked profiles, an `IsPaidItemTradingAllowed` check, and a log ([networking-security](../../engineering/networking-security.md#trading)).
- **Auditing:** use a seeded `Random` in tests to check that observed frequencies match the displayed
  odds over many rolls (see the WeightedRandom tests).

## 4. Visual direction

Rarity must be readable at a glance from across a server: tier colors on item frames, trails and auras for
equipped rares, pedestals or name tags. The reveal effects are the genre's signature. Budget art time for them.

## 5. Production profile

Low engineering complexity apart from trading, which is high and security-critical. Content is the
treadmill: new items every update. AI tools help with item variations, but keep one art direction
([art direction](../../art/assets.md#art-direction)).

## 6. MVP blueprints

| Scope | Ship | Cut |
|---|---|---|
| 1 day | One table, server rolls, reveal animation, odds panel | Saves, index |
| 3 days | Inventory and index, duplicates to shards, saves | Trading, luck |
| 7 days | 2 tables, pity, luck from gameplay, rare announcements | Trading |
| 14 days | Equip bonuses, index rewards, PolicyService-aware shop (if anything paid) | Trading |
| 30 days | Trading with full safeguards **or** none at all, events with limited items | Paid random items (avoid) |

## 7. Monetization

Recommended: cosmetic tiers sold directly, extra inventory or equip slots, auto-roll as convenience,
event passes with guaranteed (non-random) rewards. If you sell luck or rolls, they are regulated: see section 0.

## 8. Deliverables

- Modules: WeightedRandom (weights, odds table, luck, pity, seeded RNG), CurrencyLedger, DataSchema,
  FloatingNumbers, Spring (reveal motion), CameraShake.
- Test checklist:
  - [ ] Displayed odds equal `weight / total` after luck, and sum to 100% (rounding shown)
  - [ ] 1,000,000 seeded test rolls match the displayed odds within tolerance
  - [ ] Pity triggers at exactly N and resets correctly
  - [ ] Restricted-policy test player (Player Emulator) cannot see or buy paid random items, and the server rejects forced requests
  - [ ] Roll spam is rate limited, and no item is granted without its cost
