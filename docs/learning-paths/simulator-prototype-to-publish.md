---
title: Learning path — Build a simulator from prototype to publish
status: EXPERIMENTAL
updated: 2026-12-13
---

# Build a simulator from prototype to publish

Simulators are one of the clearest ways to learn end-to-end Roblox game engineering: they combine a tight core action, upgrade math, persistent player saves, mobile-first UI, game feel, and policy-safe monetization.

This path connects the handbook's guides, runnable tools, and reusable modules into one practical build order.

## Prerequisites

- Completed [Your first small multiplayer game](first-multiplayer-game.md) (comfortable with server authority, `RemoteEvent` validation, and 2-client Studio testing).

## Stage 1: Lock the scope and core loop

Before opening Blender or designing 20 pets, write down one tight playable slice:

```text
Collect resource → Fill bag → Sell at pad → Buy power/bag upgrade → Unlock Zone 2
```

- Read the [Simulator handbook](../genres/simulators/README.md) for the full loop breakdown and scope cuts.
- Study [`docs/genres/simulators/example-config.luau`](../genres/simulators/example-config.luau) to see how zones, upgrades, and caps can be defined as clean data tables rather than hardcoded `if/else` chains.

**Exit check:** One player can earn, hit bag capacity (blocked until they sell), sell for coins, buy one upgrade, and earn noticeably faster.

## Stage 2: Balance the economy before tuning by guesswork

Bad upgrade curves create 15-minute dead walls where players quit. Model your numbers first:

1. Read [Economy design](../game-design/economy.md) to understand faucets, sinks, exponential cost curves, and rebirth timing.
2. Copy [`examples/economy-simulator/sim-config.example.json`](../../examples/economy-simulator/sim-config.example.json), plug in your own zones and upgrade formulas, and run the [Economy simulator](../../examples/economy-simulator/README.md):

```bash
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2
```

3. Use [`modules/ProgressionCurves/ProgressionCurves.luau`](../../modules/ProgressionCurves/ProgressionCurves.luau), [`modules/CurrencyLedger/CurrencyLedger.luau`](../../modules/CurrencyLedger/CurrencyLedger.luau), and [`modules/NumberFormat/NumberFormat.luau`](../../modules/NumberFormat/NumberFormat.luau) for server math and readable `1.25K` / `4.5M` display strings.

## Stage 3: Add safe, versioned data saving

Players will leave permanently if they lose progress once.

1. Read [Data persistence](../engineering/data-persistence.md) to learn why raw `SetAsync` corrupts data under server hops and why session locking (such as ProfileStore) matters.
2. Define a strict schema version and migration path with [`modules/DataSchema/DataSchema.luau`](../../modules/DataSchema/DataSchema.luau).
3. Test saving in a private published test place: join, earn coins, buy an upgrade, leave, rejoin, and confirm your inventory and balance load cleanly without doubling income.

## Stage 4: Make actions feel responsive on mobile

Most Roblox players are on phones. Build your HUD and feedback with small screens first:

1. Read [UI and UX](../ui-ux/README.md) for thumb zones, safe-area insets, and readable contrast.
2. Read [Game feel](../game-feel/README.md) and inspect [Star Lab](../../examples/star-lab/README.md) to see a working Studio example combining `Spring`, `AnimatedCounter`, `ButtonFeedback`, `FloatingNumbers`, `CameraShake`, and `GuiService.ReducedMotionEnabled`.
3. Test in Studio's **Device Emulator** in both portrait and landscape orientations—and if you can, test on a real phone with touch controls visible.

## Stage 5: Monetization, analytics, and release gates

If you add game passes, boosts, or eggs/crates:

1. Read [Monetization and analytics](../publishing/monetization.md) first. Never sell paid random items without checking `PolicyService:GetPolicyInfoForPlayerAsync()` (`ArePaidRandomItemsRestricted`) and displaying accurate odds ([`modules/WeightedRandom/WeightedRandom.luau`](../../modules/WeightedRandom/WeightedRandom.luau)).
2. Log onboarding funnel steps and economy sources/sinks so you can see where real players drop off.
3. Run through the security and performance checks in [Networking and security](../engineering/networking-security.md), [Performance and mobile](../engineering/performance-mobile.md), and [Testing](../engineering/testing.md#release-gates) before making the experience public.

## Next

Planning a different genre? Jump to the [Genre catalogue](../../README.md#genre-catalogue) or [Choosing a genre](../game-design/choosing-a-genre.md).
