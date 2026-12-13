---
title: Genre classification system
status: RESEARCHED
updated: 2026-12-13
sources: [rolearn-market-2026-11, bloxodes-report-2026-11, pocketgamer-sab-25m, rbx-docs-feature-guidance]
---

# Genres

## How to classify a game

A Roblox game is rarely one genre. Describe it on five independent axes. Writing them down stops the
classic mistake of copying a hit's *theme* when its *loop* is what made it work.

| Axis | Question | Examples |
|---|---|---|
| **Core activity** (genre) | What does the player do second to second? | collect, build, fight, survive, race, solve, roleplay |
| **Progression model** | Why does tomorrow's session differ from today's? | numeric upgrades, collection completion, unlocking zones, prestige, skill, cosmetics only |
| **Theme** | What is it about? | brainrot memes, weather, anime, food, animals, horror |
| **Social structure** | How do players relate? | solo with spectators, co-op, PvP, asymmetric (1 vs many), trading economy |
| **Modifiers** | What special twist does it add? | stealing from other players, ragdoll physics, throw for distance, procedural rooms, timed events |

Worked examples (classifications are ours; numbers dated):

| Game | Activity | Progression | Theme | Social | Modifier |
|---|---|---|---|---|---|
| Steal a Brainrot (record 25.4M CCU, Oct 2025 [S:pocketgamer-sab-25m]) | collect + base income | collection, income upgrades | brainrot memes | PvP | stealing other players' collectibles |
| Throw Food For Animals (220,869 avg CCU, Nov 2026 [S:rolearn-market-2026-11]) | throw, collect | distance sets rarity, upgrades | animals, food | solo-in-public | distance = luck |
| 99 Nights in the Forest (161,318 avg CCU, Nov 2026) | survive, explore | day count, crafting | horror-tinged forest | co-op | night threats |
| *Catch a Storm!* (our game) | collect weather | upgrades, passive income, islands | weather | solo-in-public | to be designed |

**Rule:** when you borrow from a hit, name which axis you borrow. Borrowing the progression model and
social structure while bringing a new activity or modifier is the healthy pattern. Borrowing only the
theme is the weakest (see [brainrot](brainrot/README.md)).

## Index

Status: **H** = detailed handbook, **T** = taxonomy entry below. Phase follows [ROADMAP.md](../reference/roadmap.md).
Market share is ROLearn's November 2026 bucket [S:rolearn-market-2026-11].

| Genre | Status | Phase | Market share bucket | Core loop in one line |
|---|---|---|---|---|
| [Simulators](simulators/README.md) | H | 2 | simulation 41.7% | do an action, earn, upgrade, unlock the next zone |
| [Tycoons](tycoons/README.md) | H | 2 | simulation | buy producers on your plot, earn passively, expand, rebirth |
| [Incremental / idle](incremental/README.md) | H | 2 | simulation | numbers grow, buy generators, prestige for multipliers |
| [RNG / collection](rng-collection/README.md) | H | 2 | simulation | roll or hatch, reveal rarity, complete the index |
| [Brainrot / meme](brainrot/README.md) | H | 2 | theme across genres | a host loop wearing a viral theme |
| [Destruction / physics](destruction/README.md) | H | 2 (pulled forward) | simulation / sandbox | break things, earn, upgrade the breaker |
| [Survival and crafting](#survival-and-crafting) | T | 3 | survival 13.5% | gather, craft, defend, last another night |
| [Horror](#horror) | T | 3 | survival / action | explore, hide, escape a threat |
| [Social and roleplay](#social-and-roleplay) | T | 3 | roleplay 9.2% | build an identity, play pretend with others |
| [Fighting and battlegrounds](#fighting-and-battlegrounds) | T | 3 | action 7.9% | abilities, combos, knockouts |
| [RPG and action RPG](#rpg-and-action-rpg) | T | 3 | RPG 4.5% | quests, levels, loot, bosses |
| [Obby and platformers](#obby-and-platformers) | T | 3 | obby 4.4% | traverse obstacles, reach checkpoints |
| [Shooters](#shooters) | T | 3 | shooter 3.8% | aim, shoot, win rounds |
| [Racing and vehicles](#racing-and-vehicles) | T | 3 | sports & racing 3.4% | drive, race, upgrade vehicles |
| [Sports](#sports) | T | 3 | sports & racing | play a stylized sport |
| [Party games and minigames](#party-games-and-minigames) | T | 3 | party 3.3% | short rounds, vote, play again |
| [Tower defense and strategy](#tower-defense-and-strategy) | T | 3 | strategy 3.1% | place units, survive waves, upgrade |
| [Adventure and exploration](#adventure-and-exploration) | T | 3 | n/a | explore, discover, follow quests |
| [Sandbox and building](#sandbox-and-building) | T | 3 | n/a | build freely, share creations |
| [Puzzle and escape](#puzzle-and-escape) | T | 3 | n/a | solve, escape, use hints |
| [Fishing](#fishing) | T | discovered | simulation | cast, wait, reel, collect fish |
| [Throw for distance](#throw-for-distance) | T | discovered | simulation | throw farther, distance sets rarity |
| [Plus-one and evolution](#plus-one-and-evolution) | T | discovered | simulation | a stat goes up by 1 constantly, escape or grow |
| [Social deduction](#social-deduction) | T | discovered | party | find the hidden role before it finds you |
| [Cozy and job management](#cozy-and-job-management) | T | discovered | simulation | run a small business with a hands-on verb |
| Rhythm, educational, narrative, extraction | not yet researched | 3+ | n/a | add when market evidence appears |

## Taxonomy entries

Each entry is a starting point, not a handbook. Status `EXPERIMENTAL` unless a claim is cited.

### Survival and crafting

- **Loop:** gather, craft tools, build shelter, survive a timed threat (night, hunger, monsters), repeat with better gear.
- **Evidence:** survival is the second-largest genre by players, 13.5% in November 2026 [S:rolearn-market-2026-11].
  99 Nights in the Forest averaged 161,318 CCU that month.
- **Key systems:** inventory, crafting recipes (data-driven), day/night state machine, enemy spawner with
  budgets, co-op revive, base persistence (or none, for session-based runs).
- **Risks:** content volume, AI enemy performance on phones, griefing in shared bases.
- **Patterns and modules:** crafting, inventory, environmental events. StateMachine, WeightedRandom, ObjectPool.
- **Next:** first candidate for a full handbook in Phase 3, because of its market share.

### Horror

- **Loop:** explore a space, gather clues or items, avoid or escape a threat, survive to the end.
- **Evidence:** Dandy's World (co-op horror) averaged 97,175 CCU in November 2026 [S:rolearn-market-2026-11].
- **Key systems:** monster AI as a state machine (patrol, investigate, chase, search), sound-driven
  detection, scripted scares on triggers, procedural or hand-built rooms, lighting budgets, spectating.
- **Risks:** a scare that only works once (no replay), lights and shadows that cost too much on phones,
  maturity rating questions (gore and fear intensity must match the content rating).
- **Patterns and modules:** environmental events, procedural generation ([world-generation](../art/world-building.md)).
  StateMachine, WeightedRandom, Cleanup.

### Social and roleplay

- **Loop:** pick an identity (job, house, outfit), act out scenes with others, customize and show off.
- **Evidence:** Brookhaven RP averaged 355,697 CCU in November 2026 [S:rolearn-market-2026-11].
- **Key systems:** avatar customization, houses and vehicles, emotes, safe text features (filtered signs
  and names, at most one submission per player per minute [S:rbx-docs-feature-guidance]), moderation tools.
- **Risks:** the hardest genre to bootstrap, because a social game is empty until it is full. Safety obligations are heavy.

### Fighting and battlegrounds

- **Loop:** pick a character or kit, chain abilities, knock out opponents, unlock more kits.
- **Key systems:** ability system with cooldowns, server-validated hitboxes, animation state machines,
  combat VFX, knockback physics, matchmaking or free-for-all arenas.
- **Risks:** feel depends on latency handling; exploiters target damage remotes.
- **Modules:** Cooldowns, StateMachine, RemoteGuard, CameraShake.

### RPG and action RPG

- **Loop:** take quests, fight enemies, level up, get loot, beat bosses, unlock new islands.
- **Evidence:** Blox Fruits averaged 275,839 CCU in November 2026, up from 175,021 in October [S:rolearn-market-2026-11].
- **Key systems:** data-driven abilities and items, quest state, NPC dialogue, enemy spawners, loot tables.
- **Risks:** content production cost. RPGs need large amounts of content.

### Obby and platformers

- **Loop:** traverse obstacle stages, save at checkpoints, reach the end; tower variants add vertical timers.
- **Key systems:** checkpoint persistence, stage data, kill bricks, moving platforms, skip-stage products.
- **Risks:** low barrier means high saturation; precision jumps feel unfair on touch screens.
- **Modules:** DataSchema (stage saves), Cleanup.

### Shooters

- **Loop:** spawn, aim, shoot, score, round ends, unlock cosmetics or loadouts.
- **Evidence:** RIVALS averaged 145,829 CCU in November 2026 [S:rolearn-market-2026-11].
- **Key systems:** camera and viewmodel, server-authoritative hit validation, lag compensation, spawn
  logic, matchmaking, spectating. Consider Server Authority mode for movement anti-cheat [S:rbx-docs-feature-guidance].
- **Scope:** fictional game mechanics only ([STANDARDS.md](../reference/standards.md#8-safety-scope)).

### Racing and vehicles

- **Loop:** race or drive, earn, upgrade or customize the vehicle.
- **Key systems:** vehicle controller (physics constraints), checkpoint validation on the server,
  camera follow with FOV kick, mobile steering input.

### Sports

- **Loop:** play a stylized sport in short matches, rank up.
- **Evidence:** Practical Basketball gained about 38K average players from October to November 2026 [S:bloxodes-report-2026-11].
- **Key systems:** ball physics with server ownership, team assignment, score state machine, match flow.

### Party games and minigames

- **Loop:** join a lobby, vote, play a short round, see results, repeat.
- **Key systems:** round state machine (lobby, intermission, round, results), voting, spectating,
  late-join handling, minigame registry so new games are data.
- **Modules:** StateMachine, Signal.

### Tower defense and strategy

- **Loop:** place towers or units on a path, survive waves, earn, upgrade, unlock units.
- **Evidence:** Anime Crusaders X averaged 101,525 CCU in November 2026, a return driven by an update [S:rolearn-market-2026-11];
  Toilet Tower Defense gained about 18K [S:bloxodes-report-2026-11].
- **Key systems:** wave definitions as data, pathing (fixed paths are cheaper than pathfinding), targeting
  priorities, placement validation on the server, unit collection (often an RNG layer).
- **Modules:** StateMachine, ObjectPool, Cooldowns, WeightedRandom.

### Adventure and exploration

- **Loop:** explore a world, find secrets and collectibles, follow quests.
- **Key systems:** quest graph, NPC dialogue, collectible tracking, map streaming.

### Sandbox and building

- **Loop:** place parts or props, build, share or show off.
- **Key systems:** grid placement with server validation, serialization of creations, ownership,
  moderation of player-made content, part budgets.

### Puzzle and escape

- **Loop:** observe, combine clues, solve, escape. Hints prevent hard stops.
- **Key systems:** puzzle state per room, hint ladders, co-op synchronization.

### Fishing

- **Loop:** cast, wait for a bite, reel with a timing minigame, collect and sell fish, upgrade rods, travel.
- **Evidence:** Fisch averaged 70K and Fish It 66K average players in November 2026 [S:bloxodes-report-2026-11].
- **Note:** a simulator with a skill-timing verb. Use the [simulator handbook](simulators/README.md) plus RNG tables.

### Throw for distance

- **Loop:** throw an object (or yourself) as far as possible, distance decides the zone and rarity of the
  reward, upgrade throwing power.
- **Evidence:** Throw Food For Animals went from 52,782 to 220,869 average CCU between October and November 2026
  [S:rolearn-market-2026-11].
- **Note:** a simulator whose action is visible and physical. A good fit for physics juice and short-video clips.

### Plus-one and evolution

- **Loop:** a stat (speed, size, jump) rises by 1 every second or step. Use it to escape a course or grow a body.
- **Evidence:** "+1 Speed Keyboard Escape" lost about 86K average players from October to November 2026 [S:bloxodes-report-2026-11].
  The format's leaders are cooling.
- **Note:** an incremental loop in a 3D obby. See [incremental](incremental/README.md).

### Social deduction

- **Loop:** hidden roles (murderer, sheriff, innocents). Deduce, hide, survive the round.
- **Evidence:** Murder Mystery 2 (created 2014) averaged 202,416 CCU in November 2026 [S:rolearn-market-2026-11].
- **Key systems:** role assignment on the server, round state machine, cosmetic collection as progression.

### Cozy and job management

- **Loop:** run a small shop or job with a hands-on action (cut hair, bake, clean), expand, decorate.
- **Note:** this overlaps tycoons. The difference is a hands-on verb instead of only buying droppers.
  See [tycoons](tycoons/README.md).
