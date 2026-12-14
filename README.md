---
title: Roblox Slop Handbook
status: NAVIGATION
updated: 2026-12-14
---

# Roblox Slop Handbook

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/banner-light.svg">
  <img alt="Roblox Slop Handbook — Three platforms leading to a gold coin. Studio, Luau and game design." src="docs/assets/banner-light.svg" width="960">
</picture>

**[Run a playable example](examples/beginner-coin-loop/README.md#run-the-finished-place)** · [See what we tested](docs/reference/verification.md) · [Check recent changes](CHANGELOG.md)

If you are opening Roblox Studio for the first time, we will help you build something small and understand how it works—without needing Git, Rojo, or external tools. If you have already built a few games, you can skip the basics and jump straight to engineering guides, reusable Luau modules, runnable examples, and genre handbooks.

You do not need to adopt every tool or pattern in this repository. Take what helps you build your game.

[Start learning](docs/getting-started/README.md) ·
[Learning paths](docs/learning-paths/README.md) ·
[Working examples](examples/README.md) ·
[Video workshops](docs/videos.md) ·
[Browse topics](docs/README.md) ·
[Reusable modules](modules/README.md) ·
[Contribute](.github/CONTRIBUTING.md) ·
[Complete genre catalogue](#genre-catalogue)

---

## Start here

### I am opening Roblox Studio for the first time

Start with **[Getting started](docs/getting-started/README.md)**, then build **[Your first Roblox game](docs/learning-paths/first-roblox-game.md)**.

<img src="examples/beginner-coin-loop/screens/start.jpg" width="540" alt="Beginner Coin Loop in Studio. Follow the mint tiles to collect a gold coin.">

*Your first goal is to make the coin disappear, return, and count twice. [Follow the lesson](docs/learning-paths/first-roblox-game.md) or [watch the client and server chapter](docs/videos.md#who-owns-the-coin-count).*

### I can script, but I want to ship a real multiplayer or progression game

Pick a guided route in **[Learning paths](docs/learning-paths/README.md)**:

- **[Your first small multiplayer game](docs/learning-paths/first-multiplayer-game.md)** — server authority, rounds, remotes, disconnects, and 2-client Studio tests.
- **[Build a simulator from prototype to publish](docs/learning-paths/simulator-prototype-to-publish.md)** — core loop, economy balancing, versioned saves, mobile UI, and release checks.

### I already build Roblox games

Skip the onboarding lessons and jump straight to reference material:

- **[2026 platform changes](docs/engineering/platform-changes-2026.md)** — recent API replacements and deprecations.
- **[Engineering guides](docs/engineering/README.md)** — architecture, data persistence, security, performance, and testing.
- **[Reusable Luau modules](modules/README.md)** — 17 standalone, `--!strict` ModuleScripts with explicit verification status.
- **[Genre catalogue](#genre-catalogue)** — browse all game directions at the bottom of this page.

### I am using an AI coding agent

Agents should start at [`AGENTS.md`](AGENTS.md) (or [`CLAUDE.md`](CLAUDE.md) for Claude Code), which routes tasks to the few files needed instead of reading the whole repository. Portable skills live in [`agent-skills/`](agent-skills/README.md).

---

## What you can learn

- **Studio and Luau basics:** placing parts, writing scripts, reading Output, and separating client vs. server.
- **Game design and economy:** core loops, choosing a realistic scope, upgrade curves, currency sinks, and prestige math.
- **UI, game feel, and art:** mobile-first HUD layouts, button/camera/VFX feedback with reduced-motion support, legal assets, Blender export, and world building.
- **Core Roblox engineering:** project structure, session-locked saving and migrations, remote validation, mobile performance budgets, and testing.
- **Publishing responsibly:** policy-compliant monetization (`PolicyService`), analytics funnels, and dated market snapshots.
- **Genre playbooks:** five-axis classification plus handbooks and outlines across major Roblox game directions.

---

## Learning paths

1. **[Your first Roblox game](docs/learning-paths/first-roblox-game.md)** — Complete beginner. Build a collectible coin loop with `leaderstats` and a live HUD inside Studio.
2. **[Your first small multiplayer game](docs/learning-paths/first-multiplayer-game.md)** — Beginner-to-intermediate. Build a server-authoritative round loop and verify it with two clients in Studio.
3. **[Build a simulator from prototype to publish](docs/learning-paths/simulator-prototype-to-publish.md)** — Intermediate. Balance an economy curve, add versioned saves, polish mobile UI, and run pre-release checks.

---

## Working examples and screenshots

Runnable projects live in [`examples/`](examples/README.md) so you can open, tweak, and break working code without untangling the rest of the repository:

- **[Beginner Coin Loop](examples/beginner-coin-loop/README.md)** — walk through a coin twice and compare the server balance with the HUD. [See the Studio test](examples/beginner-coin-loop/README.md#what-we-verified).
- **[Star Lab](examples/star-lab/README.md)** — disposable Studio place that runs all 89 module unit specs plus an interactive reward HUD and feedback scene (`EXPERIMENTAL`, two-client balance check and phone emulator captures).
- **[Economy Simulator](examples/economy-simulator/README.md)** — zero-dependency Python CLI that simulates upgrade progression and flags dead walls (`EXPERIMENTAL`, CLI smoke-tested).

Below is a real Roblox Studio phone-emulator capture from **Star Lab** (`examples/star-lab/`) showing the reward HUD after a server-confirmed collection with safe spacing between the counter and motion toggle:

![Star Lab running in Roblox Studio on an emulated landscape phone showing the Stars counter, Collect button, Motion toggle, and reward burst](examples/star-lab/screens/wide-pulse-safe.jpg)

See the desktop, portrait, landscape, and reduced-motion screenshots in [`examples/star-lab/README.md`](examples/star-lab/README.md#captured-evidence).

---

## Browse by topic

### Learn and build

- **[Getting started](docs/getting-started/README.md)** — Studio basics, first script, client and server
- **[Game design](docs/game-design/README.md)** — choosing a genre, gameplay patterns, economy design
- **[UI and UX](docs/ui-ux/README.md)** — mobile touch zones, HUDs, shops, accessibility
- **[Game feel](docs/game-feel/README.md)** — juice, VFX, SFX, camera feedback, reduced motion
- **[Art and worlds](docs/art/README.md)** — legal assets, Blender workflow, world building

### Engineer and ship

- **[Engineering](docs/engineering/README.md)** — 2026 platform changes, architecture, Luau, data saving, networking and security, performance, testing, AI workflows
- **[Publishing and market](docs/publishing/README.md)** — monetization, analytics, dated market snapshot
- **[Case studies](docs/case-studies/README.md)** — build write-ups (first planned study: *Catch a Storm!*)
- **[Reference](docs/README.md#reference-and-contributing)** — [Glossary](docs/reference/glossary.md), [Verification policy](docs/reference/verification.md), [Standards](docs/reference/standards.md), [Licensing](docs/reference/licensing.md), [Roadmap](docs/reference/roadmap.md)

---

## Reusable Luau modules

[`modules/`](modules/README.md) holds **17 standalone, `--!strict` Luau ModuleScripts** with zero dependencies on each other so you can copy only what you need:

- **Core primitives:** `Signal`, `Cleanup`, `StateMachine`, `ObjectPool`
- **Networking and timing:** `RemoteGuard`, `RateLimiter`, `Cooldowns`
- **Economy and progression:** `CurrencyLedger`, `DataSchema`, `ProgressionCurves`, `NumberFormat`, `WeightedRandom`
- **Client UI and game feel:** `Spring`, `AnimatedCounter`, `ButtonFeedback`, `FloatingNumbers`, `CameraShake`

Every module documents its API, client/server side, limitations, and verification status directly in its header comment. Modules are marked `EXPERIMENTAL`—review the evidence table in [`modules/README.md`](modules/README.md) before using one in a live game.

---

## Verification and project status

This handbook is actively developed and tries never to hide uncertainty. Passing a formatter, linter, or unit test does not mean a system has been tested in a multiplayer Roblox game on a physical phone.

| Area | Status | What has been checked | Still unverified |
|---|---|---|---|
| Platform APIs and limits | `DOCUMENTED` | Checked against `Roblox/creator-docs` (`f1ece7c`, 2026-12-12) | Ongoing monthly Roblox changes |
| Market snapshot | `RESEARCHED` | Dated Nov–Dec 2026 tracker and press reports | Needs refresh before new commercial bets |
| 17 Luau modules | `EXPERIMENTAL` | StyLua, Selene, strict `luau-lsp`, 89 unit tests (Lune, Luau CLI, Studio server), single-client Star Lab probes | Multiplayer contention, live DataStore failure drills, physical phones, audio, gamepads |
| Star Lab (`examples/star-lab/`) | `EXPERIMENTAL` | [Two wallets](examples/star-lab/README.md#two-client-check), phone rotation and low motion | Physical devices, character controls, reconnects |
| Beginner Coin Loop | `TESTED` | Test: [shared pickup](examples/beginner-coin-loop/README.md#two-players-one-coin) with two Studio clients and a separate phone emulator run, 2026-12-14 | Physical phones, manual setup, live sync |

Read the full policy in [Verification and evidence](docs/reference/verification.md), inspect the canonical record in [`research/verification.toml`](research/verification.toml), or read the historical technical audit in [`research/audits/2026-12-13-independent-audit.md`](research/audits/2026-12-13-independent-audit.md).

---

## Contributing

You do not need to be an expert—or know Git—to help. Fixing a typo, pointing out a confusing beginner step, reproducing a Studio bug, checking an outdated API, or adding a unit test are all valuable contributions.

- **New to open source?** Start with [Your first contribution](docs/contributing/first-contribution.md).
- **Ready to contribute?** Read [Contributing guidelines](.github/CONTRIBUTING.md), [Local setup](docs/contributing/local-setup.md), and the [Writing style guide](docs/contributing/style-guide.md).
- **Community norms:** [Code of Conduct](.github/CODE_OF_CONDUCT.md).
- **Looking for a task?** Check issues labeled `good first issue`, `documentation`, `help wanted`, or `beginner-friendly`.

AI tools are welcome when you disclose them, verify technical claims and tests yourself, and understand everything you submit.

---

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
