---
title: Gameplay pattern library
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rolearn-market-2026-11, rbx-docs-feature-guidance, pecorella-math-of-idle-games, gh-ishsharm0-roblox-gamesmith, rbx-docs-discovery]
---

# Gameplay pattern library

Most Roblox games are combinations of a few reusable mechanics wearing different themes. Separating the **mechanic** ("collect items whose rarity scales with effort") from the **theme** ("collect brainrot memes") lets you reuse proven engineering patterns across completely different games.

Real games are mentioned only as familiar examples of a pattern—not as claims about how their private code is written. Design advice here is `EXPERIMENTAL` unless a specific fact is cited.

## Quick map

| Pattern | Common genres | Helpful modules |
|---|---|---|
| [Collecting](#collecting) | Simulator, RNG, adventure | `WeightedRandom`, `DataSchema` |
| [Upgrading](#upgrading) | Almost all | `ProgressionCurves`, `CurrencyLedger` |
| [Crafting](#crafting) | Survival, RPG, simulator | `DataSchema`, `CurrencyLedger` |
| [Trading](#trading) | Collection, roleplay | `RemoteGuard`, `CurrencyLedger` |
| [Quests and achievements](#quests-and-achievements) | All | `Signal`, `DataSchema` |
| [Inventory](#inventory) | Most | `DataSchema` |
| [Unlocking areas](#unlocking-areas) | Simulator, tycoon, adventure | `ProgressionCurves` |
| [Exploration](#exploration) | Adventure, survival | `Cleanup` |
| [Construction](#construction) | Tycoon, sandbox, survival | `RemoteGuard`, `ObjectPool` |
| [Destruction](#destruction) | Destruction, sandbox | `ObjectPool`, `CameraShake` |
| [Cooperative challenges](#cooperative-challenges) | Survival, horror, party | `StateMachine` |
| [Competitive rounds](#competitive-rounds) | Party, shooter, fighting | `StateMachine`, `Signal` |
| [Boss encounters](#boss-encounters) | RPG, survival, events | `StateMachine`, `Cooldowns` |
| [Ability systems](#ability-systems) | Fighting, RPG, shooter | `Cooldowns`, `RemoteGuard` |
| [Resource management](#resource-management) | Tycoon, survival, strategy | `CurrencyLedger` |
| [Progression trees](#progression-trees) | RPG, incremental | `DataSchema` |
| [Prestige](#prestige) | Incremental, simulator, tycoon | `ProgressionCurves` |
| [NPC interactions](#npc-interactions) | Adventure, RPG, roleplay | `StateMachine` |
| [Environmental events](#environmental-events) | Survival, horror, simulator | `StateMachine`, `WeightedRandom` |
| [Procedural generation](#procedural-generation) | Horror, obby, survival | `WeightedRandom` |
| [Distance equals luck](#distance-equals-luck) | Throw, fishing, simulator | `WeightedRandom`, `ProgressionCurves` |

---

## Core progression and economy patterns

### Collecting

Players gather items from a finite catalog with visible completion progress—like pet collections in Adopt Me! (229,983 average CCU in November 2026 [S:rolearn-market-2026-11]).

Store item definitions in a shared data table, save an owned-count map on the server, and show a visible collection index with silhouettes for unowned items. Collecting stalls when duplicates feel worthless or the last 10% of the index feels mathematically unreachable, so pair rare drops with bad-luck protection ([RNG and collection](../genres/rng-collection/README.md)).

### Upgrading

Players spend currency to improve a stat such as tool power, backpack capacity, or walk speed.

Store each upgrade's level on the server, calculate prices from a curve, and validate every purchase server-side. Exponential cost curves paired with linear or polynomial stat gains naturally create pacing milestones [S:pecorella-math-of-idle-games]. Make upgrades **felt**—a tiny "+2%" change is invisible, so pair milestone levels with a new visual, sound, or faster animation. For the full math, see [Economy design](economy.md).

### Inventory

Bounded storage for items a player owns, equips, or consumes.

Use two shapes in your save table depending on what the item needs:

- **Stackable items** (wood, potions, basic coins): a simple count map `{ wood = 24, iron = 5 }`.
- **Unique items** (pets with custom stats or levels): a list of entries, each with a unique ID string (a **GUID** via `HttpService:GenerateGUID(false)`) so equipping or deleting never hits the wrong row after sorting.

Always validate equip requests on the server, cap inventory sizes, and add sorting or filtering once players routinely hold more than 30 items—especially on phone screens.

### Crafting

Players combine gathered materials into better gear using recipes stored as data (`{ inputs = { wood = 5 }, output = "IronPickaxe", craftTime = 2 }`).

Validate and subtract all input materials **together on the server** before granting the output so two rapid clicks cannot craft twice with the same materials. Show locked recipes ahead of time so players know what they are working toward, and make sure each craft noticeably improves on older gear.

### Resource management

Games with multiple currencies or materials (for example Coins + Gems + Energy) need every currency to have both a **source** (how players earn it) and a **sink** (why players spend it). Keep a server ledger per currency and log sources and sinks ([Economy design](economy.md)); any currency without a sink inflates into a meaningless number.

### Progression trees

Branching unlocks such as skill trees or research webs. Store each node as data with its prerequisites (`requires = { "Mining1" }`), verify prerequisites on the server before unlocking, and consider allowing players to reset their choices ("respec") for a small fee so early mistakes do not feel permanent.

### Unlocking areas

New zones gated behind a currency price or milestone. Validate unlocks on the server, use streaming-friendly zone models for large maps, and make each new zone look unmistakably different while rewarding faster earnings than the previous zone.

### Prestige

Resetting part of a player's progress in exchange for a permanent multiplier or new tier of content. See the canonical design and timing guide in [Economy design](economy.md#prestige-and-rebirth).

### Trading

Letting players swap items or currency adds major social pull, but it is one of the easiest places to introduce duplication exploits or scam complaints. Always build trading as a server-owned session (both offers locked, a confirmation countdown, re-validation at swap, atomic transfer across session-locked profiles, and `IsPaidItemTradingAllowed` checks for paid items [S:rbx-docs-feature-guidance]).

Do not rewrite trading security from scratch—follow the canonical checklist in [Networking and security](../engineering/networking-security.md#trading).

---

## World, building, and physics patterns

### Exploration

Reward players for looking around with hidden collectibles, shortcuts, and memorable landmarks. Track found secrets in the player's save, place tall landmarks so players can orient themselves without opening a map, and test clues on mobile cameras where narrower fields of view hide overhead details.

### Construction

Players place props, machines, or walls in the world.

Preview the placement smoothly on the client with grid snapping, then send only the target item ID and grid coordinates to the server. The server validates ownership, bounds, overlap, and part budgets before placing it. Save placed structures as compact lists of `{ assetId, cframe }` data (converting CFrames into plain number arrays for DataStores) so loading a base stays fast and within size limits.

### Destruction

Let the server decide which structures break and what rewards drop, while clients simulate pooled cosmetic debris locally. See the full [Destruction handbook](../genres/destruction/README.md).

### Procedural generation

Generate an abstract layout from a numeric seed, validate reachability and part budgets, and then build the 3D prefabs. See [World design and procedural generation](../art/world-building.md).

### Distance equals luck

How far you throw, launch, or cast determines the reward zone and rarity table—a visible, clip-friendly twist on simulators (for example, *Throw Food For Animals* climbed from 52,782 to 220,869 average CCU between October and November 2026 [S:rolearn-market-2026-11]).

Compute the winning distance on the server (or validate physics inputs server-side), map distance bands to weighted drop tables, and let clients render the dramatic flight and landing feedback.

---

## Multiplayer, combat, and live-world patterns

### Competitive rounds

Short repeating matches: `Lobby → Intermission → Playing → Results → Lobby`.

Run a server [`StateMachine`](../../modules/StateMachine/StateMachine.luau) to drive transitions, replicate the current phase and timer so late joiners immediately know what is happening, let late joiners spectate instead of spawning mid-match, and keep lobby waits shorter than the rounds themselves. For a hands-on walkthrough, see [Your first small multiplayer game](../learning-paths/first-multiplayer-game.md).

### Cooperative challenges

Shared goals that require teamwork: reviving teammates, holding capture zones, or carrying heavy objects together. Track shared objective state on the server, scale difficulty by player count, and reward contribution fairly. Intentional co-play days are also a strong discovery signal on Roblox [S:rbx-docs-discovery].

### Boss encounters

Large enemies that feel fair because players can read what is coming next. Drive the boss with a server state machine (`Idle → Telegraph → Attack → Recover → Enraged`). A **telegraph** is a clear visual or audio warning (like a red floor ring or wind-up pose) played on clients before damage lands; the server validates who got hit. Scale boss health with the number of active fighters and reward participants by contribution with a fair minimum floor.

### Ability systems

Active skills with cooldowns, resource costs, and combat effects. Define each ability as data paired with a small handler, enforce [`Cooldowns`](../../modules/Cooldowns/Cooldowns.luau) authoritatively on the server (mirroring the timer on the client for HUD countdowns), and validate all hits and damage server-side. Never let a client script apply damage directly.

### Quests and achievements

Explicit short- and long-term goals (daily tasks, milestones, onboarding steps). Store definitions as data (`{ id, event, target, reward }`) and route gameplay events through one central [`Signal`](../../modules/Signal/Signal.luau) so quest tracking does not tangle into every other script. Aim for 5–15 minutes of normal play for daily quests, and make quests point players toward something new rather than merely restating the main button.

### NPC interactions

Shopkeepers, quest givers, and story characters. Store dialogue trees as data, trigger conversations with `ProximityPrompt` (which handles keyboard, touch, and gamepad automatically), and filter any player-supplied text shown in signs or bubbles.

### Environmental events

Timed server-wide changes such as storms, meteor showers, blood moons, or double-luck windows. Drive the scheduler on the server with weighted picks, announce upcoming events so players stay for them, and use `ConfigService` when you want to tune live event timing without republishing [S:rbx-docs-feature-guidance]. Timed events are a reliable driver of player spikes and comebacks ([Market snapshot](../publishing/market-snapshot.md#4-churn-and-trend-lifecycles)).
