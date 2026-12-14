---
title: Plain-English Roblox and Luau glossary
status: NAVIGATION
updated: 2026-12-13
---

# Glossary

Plain-English definitions of Roblox Studio, Luau, and game-development terms used across this handbook. If you hit an unfamiliar word in a lesson, look it up here.

## Roblox Studio basics

- **Baseplate:** The default starter map in Roblox Studio—a flat grey floor with a SpawnLocation so you can test ideas immediately.
- **Explorer:** The tree panel in Studio showing every object in your game (parts, folders, scripts, UI, services).
- **Properties:** The panel showing the settings of whatever object you selected in Explorer (position, color, size, anchored state, transparency).
- **Output:** The console panel where `print()`, `warn()`, and script errors appear while your game runs. Keep it open whenever you test.
- **Part:** A basic 3D block, sphere, cylinder, or wedge in the 3D world (`Workspace`).
- **Anchored:** A Part property. When checked (`true`), gravity and collisions will not move the part.
- **CanCollide:** A Part property. When unchecked (`false`), players can walk straight through the part (useful for coins and trigger zones).

## Scripts and where they live

- **Luau:** Roblox's scripting language (based on Lua, with optional static types like `--!strict`).
- **Script (Server Script):** Runs on Roblox's server. Everyone shares what it does. Usually placed in **ServerScriptService**.
- **LocalScript:** Runs on one player's device (phone, PC, console). Used for UI, camera effects, sound, and reading button clicks. Usually placed in **StarterPlayer → StarterPlayerScripts** or inside a **ScreenGui**.
- **ModuleScript:** Reusable code that does not run on its own until another Script or LocalScript calls `require()` on it.
- **ServerScriptService:** A container for server-only scripts. Clients cannot see its contents.
- **ReplicatedStorage:** A shared container that both the server and every client can read. Good for `RemoteEvent`s, shared config, and reusable modules.
- **StarterGui:** Any `ScreenGui` you put here is copied into each player's `PlayerGui` when they join.
- **StarterPlayerScripts:** Any `LocalScript` you put here runs automatically for each player when they join.

## Client, server, and networking

- **Client:** The player's own device running Roblox. Because the player controls their device, never trust values sent by the client without checking them on the server.
- **Server:** Roblox's machine running the authoritative copy of your game world and player data.
- **Server-authoritative:** Design rule where the server decides whether an action is valid (for example, granting coins or approving a purchase), while the client requests actions and displays results.
- **Replication:** Roblox automatically copying changes made by the server (like moving a Part or changing a leaderstats value) out to all connected clients.
- **RemoteEvent:** A one-way message channel between client and server (usually placed in `ReplicatedStorage`). Think of it as a request envelope, not proof that the player earned something.
- **RemoteFunction:** A two-way request-and-reply channel. Prefer `RemoteEvent` for most gameplay actions so a slow or disconnected client cannot stall the server.
- **Rate limiting:** Capping how many requests one player can send per second so spam or exploiters cannot overload the server.

## Common game-dev patterns

- **Core loop:** The short, repeatable cycle players do over and over (for example: collect coin → sell → buy upgrade → collect faster).
- **Debounce:** A short cooldown flag (`if busy then return end`) that prevents an event like `Touched` from firing 20 times in half a second.
- **DataStore (`DataStoreService`):** Roblox's cloud storage for saving player progress between sessions. Real games usually wrap it with a session-locking library like ProfileStore.
- **Game feel (juice):** Visual, audio, and motion feedback—like button squash, floating "+10" numbers, particles, or sound pitch variation—that makes actions feel responsive.
- **Object pool:** Keeping unused objects (like coins, debris, or popups) in a table and reusing them instead of constantly calling `Instance.new()` and `Destroy()`.
- **Pity system:** A guarantee in random-drop games that ensures a player gets a rare item after a set number of unlucky rolls.
- **Rebirth / Prestige:** Resetting part of a player's progress in exchange for a permanent multiplier or new content so numbers stay meaningful.
- **State machine:** A pattern where an object (like a round timer or enemy AI) can only be in one named state at a time (`Lobby`, `Playing`, `Results`) with clear rules for switching.
- **TweenService:** Roblox's built-in service for smoothly animating properties (like button size, color, or transparency) over time.

## External tooling (optional—skip as a beginner)

- **Rojo:** A tool that syncs `.luau` files on your computer into Roblox Studio so teams can use Git and external editors.
- **Rokit:** A toolchain manager (`rokit.toml`) that installs pinned versions of Rojo, StyLua, Selene, `luau-lsp`, and Lune.
- **Lune:** A standalone Luau runtime that lets contributors run pure-logic unit tests from the terminal without opening Studio.
- **StyLua / Selene / luau-lsp:** Formatter, linter, and static type checker for Luau code.
