---
title: Monetization, analytics and experiments
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-monetization-2026, rbx-docs-feature-guidance, rbx-docs-policyservice, rbx-docs-managed-pricing, rbx-docs-subscriptions, rbx-docs-rewarded-ads, rbx-docs-analytics-events, rbx-docs-configs, rbx-docs-discovery, gh-profilestore]
---

# Monetization, analytics and experiments

This handbook favors **light, fair monetization** that players feel good about rather than pushy paywalls. Below, platform features and mandatory rules reflect official Roblox documentation, separated clearly from our design recommendations.

## What Roblox offers (December 2026)

| Product | What it is | Notes |
|---|---|---|
| Passes | One-time purchase, permanent benefit | With price optimization, show prices from a client script so players see personalized prices [S:rbx-docs-managed-pricing] |
| Developer products | Repeatable purchases (currency, consumables) | Grant in `ProcessReceipt`. Return `PurchaseGranted` only after the grant is saved [S:rbx-docs-monetization-2026] |
| Subscriptions | Monthly recurring benefits | Benefit lasts while paying [S:rbx-docs-subscriptions]. Regionalized automatically, excluded from price optimization tests [S:rbx-docs-managed-pricing] |
| Private servers | Paid or free private instances | Roblox Plus subscribers get paid private servers free, and creators are still compensated [S:rbx-docs-monetization-2026] |
| Managed pricing | Regional pricing plus price optimization in one system | Regional pricing does not change the revenue-share percentage [S:rbx-docs-managed-pricing] |
| Shop | Roblox-ranked, personalized storefront for passes and eligible products | Manage it in Creator Hub [S:rbx-docs-monetization-2026] |
| Rewarded video ads | Players opt in to watch an ad for a reward (`AdReward`) | Check eligibility in the official guide [S:rbx-docs-rewarded-ads] |
| Immersive ads | Billboard video and image ad units in the world | [S:rbx-docs-monetization-2026] |
| Creator Rewards | Robux for driving daily engagement and audience expansion. Replaced engagement-based payouts on 2025-07-24 | [S:rbx-docs-monetization-2026] |
| U.S. 18+ DevEx rate | A higher Robux-to-USD cashout rate (`$0.0054` per Robux vs. the standard rate) for qualifying Robux from age-verified U.S. adult players in eligible games | Eligibility emphasizes expressive character articulation and creative direction [S:rbx-docs-monetization-2026] |
| Paid access, commerce products | Robux entry fee; real-world goods via Shopify | Niche for our games [S:rbx-docs-monetization-2026] |

## Rules that are not optional

| Rule | Detail | Source |
|---|---|---|
| Paid random items | Eggs, crates, spins and luck boosts bought with Robux (or with currency bought with Robux) need a `PolicyService` check (`ArePaidRandomItemsRestricted`), an alternative for restricted players enforced on the server, and percentage odds shown before purchase | [S:rbx-docs-feature-guidance] [S:rbx-docs-policyservice] |
| Trading paid items | Only where `IsPaidItemTradingAllowed` is true | [S:rbx-docs-policyservice] |
| Receipts | **Idempotent** grants (safe if delivered more than once): record `PurchaseId` inside saved data and return `PurchaseGranted` only after the save succeeds | [S:rbx-docs-monetization-2026] [S:gh-profilestore] |
| Maturity questionnaire | Declare monetization features (including paid random items) and content honestly | [S:rbx-docs-feature-guidance] |

Receipt handling code: [engineering/data-persistence.md](../engineering/data-persistence.md#purchases-and-receipts).
Before shipping any developer product, run the Studio MCP's receipt audit skill (`rbx-process-receipt-misuse`)
if it is available in your Studio ([ai-workflows](../engineering/ai-workflows.md)).

## Recommended patterns

| Pattern | Why it is fair |
|---|---|
| One-time passes for permanent convenience (2x currency, auto-collect, extra slots) | Clear value, paid once |
| Cosmetics (trails, auras, skins, emotes, plot themes) | Social value without power |
| Starter pack shown once in the first session, then only in the shop | Good value for new players without nagging |
| Event passes with guaranteed (non-random) rewards | Transparent value |
| Small currency packs at honest prices | Lets fans speed up. Never the only way past a wall |
| Rewarded video ads as a free alternative to small boosts | Players who do not pay can still opt in |
| Free private servers for small groups (where the genre suits it) | Supports co-play days, a discovery signal [S:rbx-docs-discovery] |

## Patterns to avoid

These are common in the industry. We do not recommend them.

| Pattern | Why we avoid it |
|---|---|
| Purchase prompts that interrupt play, or appear on a timer | Aggressive. Prompts appear only when the player taps a shop element |
| Walls designed to sell skips ("wait 4 hours or pay") | Manufactured frustration hurts retention and trust |
| Fake urgency (countdowns that reset, "only 2 left!" for digital items) | Manipulative |
| Hidden or obfuscated prices, confusing premium currencies with odd pack sizes | Prices are shown in Robux before tapping |
| Paid randomness for anyone, especially young players | Regulated, and exploitative for minors. Prefer direct sales |
| Pay-to-win in PvP | Splits the community, and free players leave |
| Selling the fix for a problem the game created (inventory too small by design) | Same as manufactured frustration |

## Pricing

- Use Roblox's managed pricing tools rather than guessing "optimal" price points [S:rbx-docs-managed-pricing].
- Anchor value: a ladder of 3 price points with one clear best value is easier to read than 8 packs.
- Never quote revenue expectations without your own data. Record results in [case studies](../case-studies/README.md).

## Analytics and experiments

### Instrument from day one

| Signal | Event | How |
|---|---|---|
| Onboarding | `LogOnboardingFunnelStepEvent` | One step per first-session milestone: spawned, first action, first upgrade, first zone |
| Progression | `LogFunnelStepEvent` | Zones, rebirths, index milestones |
| Economy | `LogEconomyEvent` | Every source and sink, with the item or reason as a field |
| Custom | `LogCustomEvent` | Put variants in **custom fields**, not inside event names (Roblox caps how many distinct event names you can create—known as a **cardinality limit**). Batch high-frequency counts (`"10 kills"`, not ten separate events) |

Source: [S:rbx-docs-analytics-events]. Wrap these calls in a small module so names stay consistent.

### Metrics to watch

| Metric | Definition | Linked discovery signal [S:rbx-docs-discovery] |
|---|---|---|
| Click-through (play-through) | Plays per impression | play-through rate |
| First-session bounce | Share leaving in the first minutes | first-play bounce rate |
| D1, D7, D30 retention | Share of new players returning on day 1, 7, 30 | play days per user |
| Session length | Minutes per session (Roblox counts at most 60 per user per day for ranking) | playtime per user |
| Co-play | Sessions with friends | intentional co-play days |
| Conversion | Share of players who purchase at least once | spend days, Robux per user |
| Performance drop-off | Bounce by device tier or frame rate | (indirect) |

### Experiments

Use `ConfigService` values for numbers you might tune after launch, and Roblox Experiments for A/B tests [S:rbx-docs-configs]. Write each experiment down first using the [experiment template](../contributing/templates/experiment.md): hypothesis, change, target metric, **guardrail metrics** (safety checks like retention, bounce rate, and error spikes that must not degrade while chasing another goal), sample size, and duration.

- Correlation is not causation. Only a randomized experiment shows that a change *caused* a metric to move.
- Test changes that improve the player's experience (a clearer onboarding, a better reward). Do not test how
  hard you can push players before they quit.
- Record failed experiments. They are as valuable as wins.
