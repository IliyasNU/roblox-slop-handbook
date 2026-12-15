---
title: Roblox Slop Handbook
status: NAVIGATION
updated: 2026-12-15
---

# Roblox Slop Handbook

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/banner-light.svg">
  <img alt="Roblox Slop Handbook — Three platforms leading to a gold coin. Studio, Luau and game design." src="docs/assets/banner-light.svg" width="960">
</picture>

Build a small Roblox game, then test it with another player. Follow the lessons yourself
or use a coding agent to change one feature at a time. The starting project needs only Roblox Studio.

## Start here

**[Make your first coin](docs/learning-paths/first-roblox-game.md)** ·
[Download playable checkpoints](docs/learning-paths/first-multiplayer-game.md#open-a-checkpoint) ·
[Browse all topics](docs/README.md) · [Watch the workshops](docs/videos.md)

<img src="examples/beginner-coin-loop/screens/start.jpg" width="48%" alt="Follow the mint tiles to collect a gold coin.">
<img src="examples/beginner-coin-loop/screens/second-pickup.jpg" width="48%" alt="The counter shows two coins after a second pickup.">

Start with one coin. [Continue in the same project](docs/learning-paths/first-multiplayer-game.md)
to build five independent pickups, buy speed, race for 30 seconds, keep a personal best,
unlock a second zone and observe a private playtest. The first place has
[two-client and emulator evidence](examples/beginner-coin-loop/README.md#what-we-verified).
The six follow-ups are experimental builds awaiting Studio playtests.

## Already building a game?

| Question | Try this |
|---|---|
| What should I prototype? | [Compare genres](docs/game-design/choosing-a-genre.md) and [design a simulator](docs/learning-paths/simulator-prototype-to-publish.md) |
| Why is the next zone taking so long? | [Compare four purchase strategies](examples/economy-simulator/README.md) and [check integer prices](docs/game-design/economy.md#quote-and-charge-the-same-price) |
| Can the client and server disagree? | Check [server validation](docs/engineering/networking-security.md), [saving](docs/engineering/data-persistence.md) and [17 Luau modules](modules/README.md) |
| How does a reward feel on a small screen? | Open [Star Lab](examples/star-lab/README.md) and inspect [UI](docs/ui-ux/README.md) and [game feel](docs/game-feel/README.md) |
| What evidence do we have? | Read the [Catch a Storm! build study](docs/case-studies/README.md), [verification notes](docs/reference/verification.md) and [source registry](research/SOURCES.md) |

![Star Lab on an emulated landscape phone with the Stars counter, Collect button, Motion toggle and reward burst](examples/star-lab/screens/wide-pulse-safe.jpg)

## Use a coding agent

Point Codex, Claude Code or another assistant at [AGENTS.md](AGENTS.md).
Try this in a copy of the project.

> Read the Coin Rush lesson and its pickup script. Change one blue coin to award
> three coins while keeping round scoring at one. Explain the server check.
> Show the diff and a two-client test. Distinguish checks you ran from checks still pending.

## Contributing

A short reproduction, correction or failed playtest is useful. Start with
[your first contribution](docs/contributing/first-contribution.md), the [contribution guide](.github/CONTRIBUTING.md)
and [local checks](docs/contributing/local-setup.md). Disclose AI assistance.
See the [code of conduct](.github/CODE_OF_CONDUCT.md) and [changes](CHANGELOG.md).

## License

Original documentation and Luau code are released under the **MIT License** ([`LICENSE`](LICENSE)). Third-party references and recommended libraries keep their own licenses ([Licensing](docs/reference/licensing.md)).

Roblox and Roblox Studio are trademarks of Roblox Corporation. This project is not affiliated with or endorsed by Roblox.

---

## Genre catalogue

A Roblox game is rarely just one label. We classify games across five axes—**core activity**, **progression model**, **theme**, **social structure**, and **modifiers**—so a presentation theme like *brainrot* is not mistaken for a complete game loop ([How to classify a game](docs/genres/README.md#how-to-classify-a-game)).

Maturity labels below describe **documentation completeness**, not code verification:

- **Guide** — full genre handbook with architecture, loop design, failure modes, and checklists.
- **Outline** — canonical taxonomy entry in [`docs/genres/README.md`](docs/genres/README.md) with core loop, key systems, and risks.
- **Planned** — tracked direction without a dedicated guide yet.

### Progression, collection, and building loops

| Genre | Maturity | What you build or learn | Start here |
|---|---|---|---|
| Simulators | Guide | Core action → earn → upgrade → unlock new zones with balanced curves | [Simulators handbook](docs/genres/simulators/README.md) |
| Tycoons | Guide | Plot ownership, automated producers, staged build order, and rebirths | [Tycoons handbook](docs/genres/tycoons/README.md) |
| Incremental and idle | Guide | Scaling generators, big numbers, offline progress, and prestige resets | [Incremental handbook](docs/genres/incremental/README.md) |
| RNG and collection | Guide | Weighted drop tables, policy-safe odds display, pity guarantees, and indexes | [RNG & collection handbook](docs/genres/rng-collection/README.md) |
| Fishing | Outline | Cast-and-reel timing loop layered over collection and rod upgrades | [Fishing outline](docs/genres/README.md#fishing) |
| Throw for distance | Outline | Physics launch loop where distance drives zone unlocks and rarity | [Throw for distance outline](docs/genres/README.md#throw-for-distance) |
| Plus-one and evolution | Outline | Constant stat growth paired with obstacle runs or growth milestones | [Plus-one outline](docs/genres/README.md#plus-one-and-evolution) |
| Cozy and job management | Outline | Hands-on shop or job verb combined with expansion and decoration | [Cozy & jobs outline](docs/genres/README.md#cozy-and-job-management) |
| Farming and gardening | Planned | Plant, grow, harvest, and upgrade production cycles (builds on simulators & cozy loops) | [Simulators handbook](docs/genres/simulators/README.md) |
| Creature collection | Planned | Acquire, raise, equip, and trade creatures (combines simulator progression + RNG tables) | [RNG & collection handbook](docs/genres/rng-collection/README.md) |
| Sandbox and building | Outline | Server-validated placement, serialized creations, ownership, and part budgets | [Sandbox & building outline](docs/genres/README.md#sandbox-and-building) |
| Destruction and physics | Guide | Breakable structures, capped client debris pools, and upgrade loops | [Destruction handbook](docs/genres/destruction/README.md) |

### Survival, horror, and cooperative play

| Genre | Maturity | What you build or learn | Start here |
|---|---|---|---|
| Survival and crafting | Outline | Gathering, data-driven crafting, day/night threats, and shared bases | [Survival & crafting outline](docs/genres/README.md#survival-and-crafting) |
| Horror | Outline | Patrol/chase AI state machines, audio cues, lighting budgets, and scares | [Horror outline](docs/genres/README.md#horror) |
| Cooperative games | Planned | Shared objectives, revives, scaling difficulty, and disconnect recovery | [Multiplayer path](docs/learning-paths/first-multiplayer-game.md) |
| Asymmetric multiplayer | Planned | One-vs-many roles, visibility/information rules, and balanced win conditions | [Genre taxonomy](docs/genres/README.md#how-to-classify-a-game) |

### Action, combat, and RPG

| Genre | Maturity | What you build or learn | Start here |
|---|---|---|---|
| FPS and TPS shooters | Outline | Viewmodels, server-authoritative hit validation, rounds, and spawn logic | [Shooters outline](docs/genres/README.md#shooters) |
| Battlegrounds and fighting | Outline | Ability kits, cooldowns, server hitboxes, knockback, and arena flow | [Fighting & battlegrounds outline](docs/genres/README.md#fighting-and-battlegrounds) |
| RPG and action RPG | Outline | Quests, leveling, data-driven abilities, enemy spawners, loot, and bosses | [RPG outline](docs/genres/README.md#rpg-and-action-rpg) |
| Adventure and exploration | Outline | World exploration, collectible tracking, NPC dialogue, and map streaming | [Adventure outline](docs/genres/README.md#adventure-and-exploration) |

### Strategy, movement, racing, and sports

| Genre | Maturity | What you build or learn | Start here |
|---|---|---|---|
| Tower defense and strategy | Outline | Wave data, fixed paths, targeting priorities, placement checks, and unit upgrades | [Tower defense outline](docs/genres/README.md#tower-defense-and-strategy) |
| Obbies and platformers | Outline | Obstacle stages, checkpoint saving, moving platforms, and mobile jump fairness | [Obby & platformers outline](docs/genres/README.md#obby-and-platformers) |
| Racing and vehicles | Outline | Constraint-based vehicles, server checkpoint validation, and mobile steering | [Racing & vehicles outline](docs/genres/README.md#racing-and-vehicles) |
| Sports | Outline | Server-owned ball physics, teams, scoring state machines, and short matches | [Sports outline](docs/genres/README.md#sports) |

### Party, social, puzzle, rhythm, and narrative

| Genre | Maturity | What you build or learn | Start here |
|---|---|---|---|
| Party games and minigames | Outline | Lobby/intermission/round state machines, map voting, and late-join handling | [Party & minigames outline](docs/genres/README.md#party-games-and-minigames) |
| Social deduction | Outline | Hidden roles assigned on the server, deduction rounds, and cosmetic progression | [Social deduction outline](docs/genres/README.md#social-deduction) |
| Social games and roleplay | Outline | Avatar/house customization, emotes, filtered text safety, and social spaces | [Social & roleplay outline](docs/genres/README.md#social-and-roleplay) |
| Puzzle and escape | Outline | Room puzzle state, clue chains, co-op sync, and hint ladders | [Puzzle & escape outline](docs/genres/README.md#puzzle-and-escape) |
| Rhythm games | Planned | Audio-synced note charts, input timing windows, and latency calibration | [Genre taxonomy](docs/genres/README.md#index) |
| Narrative games | Planned | Scripted sequences, branching dialogue, checkpoints, and pacing | [Genre taxonomy](docs/genres/README.md#index) |

### Themes and presentation styles (layered onto a host genre)

| Theme / presentation | Maturity | How it fits | Start here |
|---|---|---|---|
| Brainrot and meme games | Guide | A viral theme layered over a simulator, collection, or PvP host loop—not a standalone core loop | [Brainrot guide](docs/genres/brainrot/README.md) |
