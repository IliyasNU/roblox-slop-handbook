---
title: Simulator handbook
status: RESEARCHED
updated: 2026-12-13
sources: [rolearn-market-2026-11, bloxodes-report-2026-11, rbx-docs-discovery, pecorella-math-of-idle-games, gh-profilestore, rbx-docs-feature-guidance]
---

# Simulators

"Simulator" on Roblox means a **repeatable action that earns currency, which buys upgrades and zones that
make the action pay more**. It is the platform's largest genre family. Tycoons, incremental games,
collection games and most brainrot hits are relatives. This handbook is the base the others build on.

## 1. Market analysis

| Item | Evidence | Class |
|---|---|---|
| Share of players | Simulation 41.7% of players in November 2026 (ROLearn taxonomy) [S:rolearn-market-2026-11] | fact (measured) |
| Leaders (Nov 2026 average CCU) | Steal An Egg 791,406; Throw Food For Animals 220,869; Adopt Me! 229,983 (pets) [S:rolearn-market-2026-11]. Fisch about 70K and Fish It about 66K [S:bloxodes-report-2026-11] | fact (measured) |
| Emerging | Throw-for-distance collection (+168,087 average CCU from October to November) [S:rolearn-market-2026-11] | fact (measured) |
| Churn | 40 of the November top 100 were created in October or November 2026; median breakout kept 26% of its players after 30 days [S:rolearn-market-2026-11] | fact (measured) |
| Saturation | Very high. A new simulator wins on a new **action**, not a new skin | opinion, consistent with the churn data |

**Who plays:** the broad Roblox audience, heavily mobile. *Hypothesis:* simple, readable loops suit short
phone sessions and work well in short-form video, so they get repeat views.

**Common failure patterns:** a menu where numbers go up with nothing to watch; a first zone that takes too
long to leave; walls where the next upgrade takes 30+ minutes with nothing else to do; no reason to return
tomorrow; a copied theme with nothing new to do.

## 2. Game design

### Core loop

```mermaid
flowchart LR
    A[Do the action<br/>swing, throw, catch, click] --> B[Earn currency<br/>with visible feedback]
    B --> C[Buy upgrade<br/>power, capacity, speed]
    C --> A
    B --> D[Unlock next zone<br/>new look, bigger rewards]
    D --> A
    B --> E[Rebirth<br/>reset for a multiplier]
    E --> A
```

### Secondary loops (pick two or three, not all)

| Loop | Purpose | Notes |
|---|---|---|
| Collection (pets, items, creatures) | Long-term goals; multipliers | Add an index with completion rewards. RNG rules in [rng-collection](../rng-collection/README.md) |
| Zones | Visible progress, new scenery | Each zone multiplies rewards by about 3 to 10 times and costs about 10 to 30 minutes of play (tune with data) |
| Rebirth / prestige | Renews the early game with a multiplier | Introduce it after 2–3 zones—usually session 2 for simulators (see [Economy design](../../game-design/economy.md#prestige-and-rebirth)) |
| Daily rewards and timers | D1 and D2-7 return days | Small, guaranteed, not punishing if missed |
| Events | Spikes and comebacks | Weekly cadence. Events drove the platform's biggest peaks |
| Social | Co-play days | Trading, co-op bosses, server-wide goals, leaderboards |

### Progression

- **Time-to-next-thing (TTNT)** is your pacing compass—how long a player waits before unlocking something new. As a starting design heuristic (validate with your funnel data), aim for a new unlock every 1–3 minutes in the first 10 minutes, every 5–10 minutes in the first hour, and every session after that.
- Upgrade costs grow exponentially while income grows polynomially, so each zone eventually "walls" and
  pushes the player to the next zone or a rebirth. This is the idle-game standard [S:pecorella-math-of-idle-games].
  Curves and formulas: [economy](../../game-design/economy.md).
- Multipliers stack multiplicatively between categories (rebirth × pet × zone × pass) and additively within
  a category. This keeps growth readable.

### The first 60 seconds (the bounce-rate budget)

The first-play bounce rate is one of the most important discovery signals [S:rbx-docs-discovery].

| Second | What happens |
|---|---|
| 0-5 | Spawn facing the action, one button glowing. No menus open |
| 5-15 | First action → a big, juicy reward (floating number, sound, counter pop) |
| 15-40 | First upgrade affordable. Buy it with one tap. The action is visibly stronger |
| 40-60 | A second goal appears: the zone gate with its price, or the first collectible |

### Original variations (examples, not recommendations)

- *Catch a Storm!* (our game): catch weather phenomena; the catch is the visible action, and rarity scales
  with storm intensity zones. Steal the **distance = rarity** idea from throw games: farther into the storm, rarer catch.
- A paper-boat simulator where water speed is the upgrade and rarity rises with each harbor you reach.
- Cleaning simulator: a satisfying wipe action, dirtier zones pay more, tools are the upgrades.

## 3. Engineering

### Architecture

```mermaid
flowchart TB
    subgraph Client
      I[Input] --> P[Predicted juice:<br/>animation, sound, particles]
      I --> R[Request: RemoteEvent ActionRequest]
      UI[HUD counters] -->|reads| AT[Player attributes / replicated state]
    end
    subgraph Server
      R --> V[RemoteGuard:<br/>type, rate, distance, cooldown]
      V --> G[Gameplay service:<br/>compute reward]
      G --> L[CurrencyLedger]
      L --> S[Profile data<br/>ProfileStore]
      L --> AT
    end
```

- The **client never says how much it earned.** It says "I swung at node 17". The server checks distance,
  cooldown and that node 17 exists, then computes the reward. See
  [networking-security](../../engineering/networking-security.md).
- **Feedback is predicted on the client** (sound and particles fire at once), and the authoritative number
  arrives a moment later. If the server rejects the request, it shows nothing.
- **Replicate state cheaply:** the currency total as an attribute on the Player (or a small replicated
  state module); per-action results through one RemoteEvent with a compact payload.

### Data schema (illustrative)

```lua
-- illustrative: version the save so later changes can migrate it
export type SimulatorSave = {
	version: number,
	coins: number,
	rebirths: number,
	upgrades: { [string]: number }, -- upgradeId -> level
	zones: { [string]: boolean }, -- unlocked zone ids
	collection: { [string]: number }, -- itemId -> count
	stats: { totalEarned: number, playSeconds: number },
	purchaseIds: { string }, -- processed receipt ids (see data-persistence)
}
```

Default values, migrations and reconciliation: [modules/DataSchema](../../../modules/DataSchema/DataSchema.luau).
Saving: use ProfileStore's session locking [S:gh-profilestore]
([data-persistence](../../engineering/data-persistence.md)).

### Content as data

Zones, upgrades and collectibles live in tables, not scripts. See [example-config.luau](example-config.luau).
Agents can then add content without touching logic, and balance can be simulated offline.

### Remotes (minimum set)

| Remote | Direction | Payload | Server checks |
|---|---|---|---|
| `ActionRequest` | client → server | target id (number) | rate limit, cooldown, distance to target, target valid |
| `PurchaseUpgrade` | client → server | upgrade id (string) | id exists, level below max, price affordable (server-computed) |
| `UnlockZone` | client → server | zone id | previous zone owned, price affordable |
| `RewardBurst` | server → client | amount, position | n/a (cosmetic) |

### Performance requirements

- Pickups, coins, and floating numbers should come from an **[`ObjectPool`](../../../modules/ObjectPool/ObjectPool.luau)** (reusing inactive objects instead of calling `Instance.new` on every pickup).
- Cap simultaneous particles per player and scale emission by device quality ([Performance and mobile](../../engineering/performance-mobile.md)).
- Let distant zones stream out with `StreamingEnabled`; use SLIM cloud LODs where available for far-away static scenery ([Streaming and large maps](../../engineering/performance-mobile.md#streaming-and-large-maps)) [S:rbx-docs-feature-guidance].

### Testing strategy

Unit-test the pure maths (costs, multipliers, rebirth formula). Simulate a 2-hour progression offline to
find walls ([economy](../../game-design/economy.md#simulate-before-you-ship)). Test save and load with forced
failures. Run a multi-client test of `ActionRequest` spam ([testing](../../engineering/testing.md)).

## 4. Visual direction

- **Readable zones:** each zone has one dominant hue and a skyline silhouette that you recognize from a
  thumbnail. Grass to desert to ice to lava is the cliché. Choose a sequence that fits your theme.
- **Lighting:** bright and saturated, soft shadows. Use Atmosphere for depth. Keep bloom subtle so UI text stays readable.
- **Action feedback** is the art budget's best investment: hit effect, number pop, sound with pitch
  variation, counter tick. See [game-juice](../../game-feel/README.md).
- **UI conventions:** currencies top-left, menu buttons on the left or right edge, the main action button
  bottom-right on mobile, rebirth and shop as large colorful buttons. See [ui-ux](../../ui-ux/README.md).
- **Assets:** 1 hero tool or creature per zone, a modular prop kit, particle textures. A CC0 kit plus
  color variation covers most props ([assets](../../art/assets.md)).
- **Marketing:** the thumbnail shows the action plus the reward, with a huge number or rare item
  ([ui-ux](../../ui-ux/README.md#marketing-visuals)).

## 5. Production profile

| Dimension | Rating (opinion) | Why |
|---|---|---|
| Development complexity | low to medium | Systems are well understood. Feel and balance are the hard part |
| Required skills | Luau, UI, VFX, economy tuning | Art can be kit-based |
| Asset cost | low | Kits, recolors, particles |
| Solo workload to a decent launch | 2 to 4 weeks (AI-assisted) | estimate from scope below, not measured |
| Multiplayer complexity | Low (**solo-in-public**—players progress independently in a shared server) | Medium if trading or PvP is added |
| AI automation fit | high | Data-driven content, standard systems |
| Maintenance | weekly events and content | The game dies without updates |

## 6. MVP blueprints

These are planning scenarios, not promises.

| Scope | Ship | Cut or defer |
|---|---|---|
| **1 day prototype** | One action, one currency, one upgrade, counter with juice. No saving | Zones, pets, rebirth, shop, art polish |
| **3 day MVP** | Action, 3 upgrades, 2 zones, ProfileStore saves, HUD, mobile button | Collection, rebirth, monetization, events |
| **7 day MVP** | 3 zones, collection with an index (10 items), rebirth, daily reward, 2 game passes, analytics funnel | Trading, events, leaderboards, settings menu |
| **14 day polished prototype** | 5 zones, 25 collectibles, settings (reduced motion, quality), icon and thumbnails, first event | Trading, PvP, more than 1 currency |
| **30 day production** | 6 to 8 zones, 40+ collectibles, weekly event system with ConfigService flags, leaderboards, playtested economy, launch ads | Anything without data behind it |

## 7. Monetization

| Offer | Fair version | Avoid |
|---|---|---|
| 2x currency pass | One-time, clearly priced, shown in the shop | Popups every 30 seconds |
| Auto-action or auto-collect pass | Convenience for idle players | Designing the action to be tedious so the pass sells |
| Extra slots (equip, storage) | Optional capacity | Free capacity so small it hurts |
| Currency packs (developer products) | Small, priced honestly, server-granted idempotently | Selling the only way past a wall |
| Cosmetics (trails, auras, skins) | Visible, social, no power | n/a |
| Paid eggs or rolls | Only with `PolicyService` checks and displayed odds | Paid randomness for restricted players |

Policy and patterns: [monetization](../../publishing/monetization.md).

## 8. Practical deliverables

- **Starter architecture:** [engineering/architecture.md](../../engineering/architecture.md#starter-layout).
- **Modules:** ProgressionCurves, NumberFormat, CurrencyLedger, DataSchema, RemoteGuard, ObjectPool,
  FloatingNumbers, AnimatedCounter, ButtonFeedback, CameraShake ([modules](../../../modules/README.md)).
- **Sample data:** [example-config.luau](example-config.luau).
- **Skills:** [roblox-simulator-builder](../../../agent-skills/roblox-simulator-builder/SKILL.md),
  [roblox-economy-balancer](../../../agent-skills/roblox-economy-balancer/SKILL.md).

### Prompt starter

```text
Build the core loop of a Roblox simulator in this repository, following
docs/genres/simulators/README.md sections 2-3. Action: <verb>.
Use the handbook modules ProgressionCurves, CurrencyLedger, RemoteGuard, FloatingNumbers.
Content goes in a config ModuleScript. The server computes all rewards.
Stop after the 1-day prototype scope and report what you verified and what you did not.
```

### Development checklist

- [ ] Action, reward and upgrade work end to end on the server
- [ ] All content in config tables; adding a zone touches no logic
- [ ] Rewards computed on the server; remotes validated and rate limited
- [ ] ProfileStore saves, versioned schema, receipts idempotent
- [ ] Juice on the action, reward and purchase (sound, particles, number, counter)
- [ ] Mobile layout: action button reachable with the thumb, HUD inside safe areas
- [ ] Settings: reduced motion and effects quality
- [ ] Analytics: onboarding funnel, economy sources and sinks

### Testing checklist

- [ ] Offline progression simulation: no wall longer than the target in the first 2 hours
- [ ] Spam `ActionRequest` from a test client: rejected beyond the rate limit, no extra currency
- [ ] Rejoin after earning: data present; two servers cannot both own the profile
- [ ] Phone emulator: the first 60 seconds work with touch only
- [ ] Low graphics quality: effects reduced, frame rate stable
