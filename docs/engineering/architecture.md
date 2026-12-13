---
title: Architecture for Roblox games
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-coding-harness, rbx-docs-feature-guidance, rbx-docs-messaging-service, rbx-docs-require, rbx-docs-security, gh-syphodev-roblox-ai-skills, gh-ishsharm0-roblox-gamesmith]
---

# Architecture

When a Roblox project grows past three scripts, random scripts scattered inside `Workspace` parts become hard to debug. The cleanest fix is **plain ModuleScripts with explicit dependencies**—not a heavy framework. (Knit, once the community default, is archived; see [platform changes](platform-changes-2026.md#outdated-advice-to-stop-repeating).)

A well-organized game needs four things:

- One server entry `Script` in **ServerScriptService** that starts your server `ModuleScript`s in a known order.
- One client entry `LocalScript` in **StarterPlayer → StarterPlayerScripts** that starts your UI and effects controllers.
- One `Shared` folder in **ReplicatedStorage** for configs, remote definitions, and shared types.
- Small `ModuleScript`s that each own one clear job.

You can use this exact folder structure directly inside Roblox Studio's Explorer—or sync it from disk with Rojo or Script Sync once your project grows.

## Sync: Rojo or Script Sync

Skip external syncing while building your first Studio prototypes. Once you want Git history, external editors, or CI checks, choose between Rojo and Studio's built-in Script Sync:

| | Rojo | Script Sync (Studio beta) |
|---|---|---|
| What syncs | Anything described in the project file, including models (`.rbxm`, `.model.json`) | Scripts in linked services (ServerScriptService, ReplicatedStorage, StarterPlayerScripts) [S:rbx-docs-coding-harness] |
| Setup | Rojo CLI plus Studio plugin, `default.project.json` | Built into Studio: right-click a service, then **Script Sync** |
| Headless builds and CI | yes (`rojo build`) | no |
| Best for | Teams, CI, a world kept in files | Quick solo projects with an agent and MCP |

Both work with the built-in MCP server. MCP reaches what sync cannot (StarterGui, Workspace)
[S:rbx-docs-coding-harness]. Keep the game in git either way.

## Starter layout

Whether you create these folders directly in Explorer or map them from files on disk, keep the same three destinations:

```text
my-game/
├── default.project.json          (Rojo) or Script Sync links
├── src/
│   ├── server/                   → ServerScriptService
│   │   ├── Main.server.luau      the only server entry point
│   │   └── Services/             Economy, Data, Gameplay... (ModuleScripts)
│   ├── client/                   → StarterPlayer.StarterPlayerScripts
│   │   ├── Main.client.luau      the only client entry point
│   │   └── Controllers/          Hud, Input, Effects... (ModuleScripts)
│   └── shared/                   → ReplicatedStorage.Shared
│       ├── Config/               content data: zones, items, prices
│       ├── Remotes.luau          creates or finds every remote (see below)
│       ├── Types.luau            exported types shared by both sides
│       └── Vendor/               handbook modules and third-party modules (with licenses)
└── tests/                        pure-logic specs (Lune or luau CLI)
```

```lua
-- illustrative: src/server/Main.server.luau
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("Services")

local order = { "Data", "Economy", "Gameplay" } -- explicit start order, no hidden dependencies
local started = {}
for _, name in order do
	local service = require(Services:WaitForChild(name)) :: any
	service.start(started) -- each service receives the ones started before it
	started[name] = service
end
```

Explicit start order removes a class of race conditions in which services start concurrently and
read each other's half-initialized state [S:gh-syphodev-roblox-ai-skills].

## Client and server responsibilities

| Concern | Server | Client |
|---|---|---|
| Currency, inventory, progression | Owns, computes, saves | Displays |
| Damage, rewards, drops, rolls | Decides | Predicts effects, then shows the result |
| Input | Validates intents | Captures input, sends intents ("activate tool at target 12") |
| Physics of gameplay objects | Owns (or uses Server Authority mode) | Cosmetic physics only (debris) |
| UI, camera, VFX, SFX | Sends events | Owns |
| Time | `os.time()` and `workspace:GetServerTimeNow()` for anything that matters | Never trusted |

Everything replicated to clients, including LocalScripts and ModuleScripts in ReplicatedStorage, can be
read by exploiters. Keep secrets, admin logic and server-only config in ServerScriptService or ServerStorage
[S:rbx-docs-security].

## Remotes

- **Create every remote at server start**, in one place (`Remotes.luau`). A remote first created inside a
  handler does not exist when a client waits for it, and the feature silently dies [S:gh-syphodev-roblox-ai-skills].
- One remote per intent (`PurchaseUpgrade`), not one generic "Remote" with a string command.
- `UnreliableRemoteEvent` for high-frequency cosmetic data (positions of effects). Payloads over 1,000 bytes
  are dropped ([networking-security](networking-security.md)).
- Avoid `RemoteFunction` invoked from server to client: a client that never answers can stall the server thread.

## State replication options

| Option | Use for | Notes |
|---|---|---|
| Attributes on Player or instances | Small values the client displays (coins, level) | `GetAttributeChangedSignal` on the client. Cheap and simple |
| Remote events with snapshots | Larger structured state (inventory) | Send a full snapshot on join, then diffs. Re-send a snapshot a few seconds after join in case of early misses [S:gh-syphodev-roblox-ai-skills] |
| Replicated instances | World objects | Mind streaming (instances may not exist yet on the client) |

## Configuration

- **Content as data:** zones, items, prices and drop tables live in `shared/Config` modules
  ([example](../genres/simulators/example-config.luau)).
- **Live values:** anything you may need to tune after launch (event timing, prices, rewards) reads from
  `ConfigService` with a code default ([monetization](../publishing/monetization.md#experiments)).

## Teleports, servers and parties

- Use `TeleportService:TeleportAsync` with a list of players. For match servers, use a reserved server.
- Keep parties together: `Player.PartyId` on the server, `SocialService:GetPlayersByPartyId`, one `TeleportAsync`
  for every member [S:rbx-docs-feature-guidance].
- Validate any teleport a client requests (destination allowed, player eligible) [S:rbx-docs-security].

## Cross-server communication

`MessagingService` is for low-volume signals (global announcements, event start). Limits per minute:
a game server sends 600 + 240 × its players; the entire game receives 400 + 200 × servers; messages are at most 1 kB
[S:rbx-docs-messaging-service]. Use MemoryStore for shared short-lived state (queues, matchmaking pools) and data
stores for anything permanent.

## Localization

Keep all player-facing strings in one place from the start (a `Strings` module or LocalizationTables).
Translation becomes cheap later, and India, Japan and Saudi Arabia are among the fastest-growing regions
([Market snapshot](../publishing/market-snapshot.md#1-the-platform)).
