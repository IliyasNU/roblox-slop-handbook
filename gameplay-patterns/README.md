---
title: Gameplay pattern library
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rolearn-market-2026-11, rbx-docs-feature-guidance, pecorella-math-of-idle-games, gh-ishsharm0-roblox-gamesmith]
---

# Gameplay pattern library

Reusable mechanics, separated from theme. A pattern is "collect items whose rarity scales with
effort", not "collect brainrots". Each entry gives what it is, where it fits, how to build it, how it fails,
how to balance it, and which modules help. Examples name real games only to illustrate. They are not claims about
those games' internals.

Status is `EXPERIMENTAL` unless a line is cited: these are design heuristics until our own games test them.

| Pattern | Genres | Modules |
|---|---|---|
| [Collecting](#collecting) | simulator, RNG, adventure | WeightedRandom, DataSchema |
| [Upgrading](#upgrading) | almost all | ProgressionCurves, CurrencyLedger |
| [Crafting](#crafting) | survival, RPG, simulator | DataSchema, CurrencyLedger |
| [Trading](#trading) | collection, roleplay | RemoteGuard, CurrencyLedger |
| [Quests and achievements](#quests-and-achievements) | all | Signal, DataSchema |
| [Inventory](#inventory) | most | DataSchema |
| [Unlocking areas](#unlocking-areas) | simulator, tycoon, adventure | ProgressionCurves |
| [Exploration](#exploration) | adventure, survival | Cleanup |
| [Construction](#construction) | tycoon, sandbox, survival | RemoteGuard, ObjectPool |
| [Destruction](#destruction) | destruction, sandbox | ObjectPool, CameraShake |
| [Cooperative challenges](#cooperative-challenges) | survival, horror, party | StateMachine |
| [Competitive rounds](#competitive-rounds) | party, shooter, fighting | StateMachine, Signal |
| [Boss encounters](#boss-encounters) | RPG, survival, simulator events | StateMachine, Cooldowns |
| [Ability systems](#ability-systems) | fighting, RPG, shooter | Cooldowns, RemoteGuard |
| [Resource management](#resource-management) | tycoon, survival, strategy | CurrencyLedger |
| [Progression trees](#progression-trees) | RPG, incremental | DataSchema |
| [Prestige](#prestige) | incremental, simulator, tycoon | ProgressionCurves |
| [NPC interactions](#npc-interactions) | adventure, RPG, roleplay | StateMachine |
| [Environmental events](#environmental-events) | survival, horror, simulator | StateMachine, WeightedRandom |
| [Procedural generation](#procedural-generation) | horror, obby, survival | WeightedRandom |
| [Distance equals luck](#distance-equals-luck) | throw, fishing, simulator | WeightedRandom, ProgressionCurves |

### Collecting

- **What:** acquire items from a finite set, with visible completion.
- **Build:** item definitions as data, an owned-count map in the save, an index UI with silhouettes for missing items.
- **Strengths:** long goals, social display, easy content updates.
- **Fails when:** duplicates are worthless; the last 10% are near-impossible; the index is hidden in a menu.
- **Balance:** the time to complete each tier should grow smoothly. Pity on rare tiers ([rng-collection](../genres/rng-collection/README.md)).
- **Example:** pet collections in Adopt Me! (229,983 average CCU in November 2026 [S:rolearn-market-2026-11]).

### Upgrading

- **What:** spend currency to raise a stat with diminishing efficiency.
- **Build:** level per upgrade id; cost from a curve; effect as a multiplier; server-side purchase validation.
- **Fails when:** effects are invisible (+2% that nobody notices) or costs wall without alternatives.
- **Balance:** exponential cost against polynomial benefit creates planned walls [S:pecorella-math-of-idle-games].
  Every upgrade should be *felt*, so pair each level with a visible change at milestones.

### Crafting

- **What:** combine resources into items with recipes.
- **Build:** recipes as data `{inputs = {id = count}, output, time}`; validate and consume atomically on the server.
- **Fails when:** recipes are unknown or the inventory fills with junk.
- **Balance:** each recipe should replace at least one older option; show recipes before they are craftable.

### Trading

- **What:** players exchange items or currency.
- **Build:** a server-owned trade session (both offers locked, a confirm countdown, re-validation at swap,
  an atomic swap across session-locked profiles, a log). For paid items, check `IsPaidItemTradingAllowed`
  [S:rbx-docs-feature-guidance]. Details: [networking-security](../engineering/networking-security.md#trading).
- **Fails when:** duplication bugs inflate the economy, or scams thrive because the UI is unclear.
- **Balance:** sinks for duplicates; trade cooldowns; value hints in the UI.

### Quests and achievements

- **What:** explicit goals with rewards: daily, weekly and milestone.
- **Build:** quest definitions as data `{id, event, target, reward}`; a progress map per player; game events
  routed through one signal so quests do not need hooks everywhere.
- **Fails when:** quests restate the core loop ("collect 100 coins") without new direction.
- **Balance:** dailies take 5 to 15 minutes of normal play; rewards help but are never mandatory.

### Inventory

- **What:** bounded storage of items, with stacking and equipping.
- **Build:** store `{itemId = count}` for stackables and a list of unique instances with GUIDs for unique items; validate equip on the server; cap sizes.
- **Fails when:** UI scales badly on phones, or there is no sorting or filtering past 30 items.

### Unlocking areas

- **What:** new zones behind a price or requirement.
- **Build:** zone gates with server-checked prices; streaming-friendly zone models.
- **Balance:** each new zone should be visibly different, and its reward multiplier should beat the unlock time.

### Exploration

- **What:** reward curiosity with secrets, collectibles and vistas.
- **Build:** hidden collectibles tracked in the save; landmarks for navigation; map markers optional.
- **Fails when:** the map is big but empty; mobile cameras cannot see the clues.

### Construction

- **What:** players place objects.
- **Build:** grid snapping on the client for preview; server validation of position, overlap, ownership
  and budget; serialization as `{assetId, cframe}` lists.
- **Fails when:** a player exceeds the part budget and the server lags.

### Destruction

See [destruction](../genres/destruction/README.md): server decides, clients render seeded debris from pools.

### Cooperative challenges

- **What:** goals that need several players: carry an object, hold points, revive.
- **Build:** shared objective state on the server; contribution tracking for rewards; scaling by player count.
- **Strength:** official discovery values intentional co-play days [S:rbx-docs-discovery].

### Competitive rounds

- **What:** lobby, then round, then results, then repeat.
- **Build:** a round [StateMachine](../modules/StateMachine/StateMachine.luau) on the server; late joiners
  spectate; minimum player count with bots or a solo mode.
- **Fails when:** waits in the lobby take longer than rounds; snowballing winners.

### Boss encounters

- **What:** a big enemy with readable phases.
- **Build:** a server state machine per boss (idle, telegraph, attack, recover, enraged); telegraphs on the
  client; damage validated on the server.
- **Balance:** scale health with participant count; reward by contribution with a minimum.

### Ability systems

- **What:** active skills with cooldowns, costs and effects.
- **Build:** abilities as data plus small effect handlers; [Cooldowns](../modules/Cooldowns/Cooldowns.luau)
  on the server (authoritative) mirrored on the client for UI; hit validation on the server.
- **Fails when:** client-side damage, or abilities that cannot be read visually.

### Resource management

- **What:** several currencies and materials with conversion.
- **Build:** a ledger per currency with sources and sinks logged ([economy](../economy/README.md)).
- **Fails when:** a currency has no sink, which leads to inflation.

### Progression trees

- **What:** branching unlocks (skill trees, tech trees).
- **Build:** nodes as data with prerequisites; validate prerequisites on the server; allow respec (with a cost) to avoid regret.

### Prestige

- **What:** reset progress for a permanent multiplier. See [economy](../economy/README.md#prestige-and-rebirth).

### NPC interactions

- **What:** dialogue, shops, quest givers.
- **Build:** dialogue trees as data; ProximityPrompt-driven interactions; filtered player names in text.

### Environmental events

- **What:** server-wide temporary changes: storms, meteor showers, night, double-luck hours.
- **Build:** an event scheduler with weighted picks; announce in advance; drive live values with ConfigService
  [S:rbx-docs-feature-guidance].
- **Strength:** spikes and comebacks. Live events drive the platform's biggest peaks ([market-analysis](../market-analysis/README.md#4-churn-and-trend-lifecycles)).

### Procedural generation

See [world-generation](../world-generation/README.md): seeded generation, validation, budgets.

### Distance equals luck

- **What:** how far you throw, cast or travel sets the reward tier.
- **Build:** server-computed distance (from validated physics or a server-side simulation), tiers by distance
  bands, a weighted table per band.
- **Example:** Throw Food For Animals went from 52,782 to 220,869 average CCU from October to November 2026
  [S:rolearn-market-2026-11].
- **Why it may work (hypothesis):** the action is visible, the reward is legible, and each attempt is a short clip.
