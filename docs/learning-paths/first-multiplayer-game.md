---
title: Learning path — Your first small multiplayer game
status: EXPERIMENTAL
updated: 2026-12-13
---

# Your first small multiplayer game

A single-player prototype is forgiving. The moment two players join the same server, new bugs show up immediately: race conditions on shared pickups, players joining mid-round, players disconnecting while holding an item, and clients sending invalid remote requests.

This path walks you through building a small, server-authoritative round-based game (such as a 30-second coin rush or survival arena) and testing it with **two live clients** inside Roblox Studio.

## Prerequisites

- Completed [Your first Roblox game](first-roblox-game.md) (or already comfortable with `Script`, `LocalScript`, `Workspace`, and `leaderstats`).

## Step 1: Separate shared state from per-player display

Before writing code, decide who owns every piece of state:

- **Server owns:** current round phase (`Lobby`, `Intermission`, `Playing`, `Results`), remaining timer, active players list, scores, and win detection.
- **Clients own:** rendering the round banner, countdown text, sound effects, and local button animations.

Read [Architecture](../engineering/architecture.md) for a clean folder structure in `ServerScriptService`, `ReplicatedStorage`, and `StarterPlayerScripts`.

## Step 2: Model the round loop as a state machine

Nested `while true` loops with `task.wait()` get messy fast when someone disconnects mid-round. Instead, track explicit states:

```text
Lobby (wait for >= 2 players)
  → Intermission (5s countdown, pick map/spawn coins)
  → Playing (30s round, track scores, end early if < 2 active players)
  → Results (5s winner announcement, reset map)
  → Lobby
```

- Study [`modules/StateMachine/StateMachine.luau`](../../modules/StateMachine/StateMachine.luau) to see how explicit transitions prevent invalid jumps (like jumping from `Lobby` straight to `Results`).
- Store the current phase and timer in ReplicatedStorage attributes (for example `ReplicatedStorage:SetAttribute("RoundPhase", "Playing")`) or send a snapshot when a player joins. Attributes automatically replicate to **late joiners** without extra code.

## Step 3: Validate every client request on the server

Whenever a player presses a button (for example "Vote for Map A" or "Use Dash"), send the intent through a `RemoteEvent` in `ReplicatedStorage`:

1. Create all `RemoteEvent` instances during server startup before clients wait on them.
2. Check types (`typeof(mapId) == "string"`), check whether the action is allowed in the current state (`phase == "Intermission"`), and rate-limit per player so spam cannot stall the server.
3. Read [Networking and security](../engineering/networking-security.md) for the full insecure-vs-safe checklist. You can also inspect [`modules/RemoteGuard/RemoteGuard.luau`](../../modules/RemoteGuard/RemoteGuard.luau) and [`modules/Cooldowns/Cooldowns.luau`](../../modules/Cooldowns/Cooldowns.luau).

## Step 4: Handle disconnects and late joins cleanly

Two cases break most first multiplayer games:

- **Late join:** a player enters while `RoundPhase == "Playing"`. Keep them in the lobby (or as a spectator) until the next `Intermission`, and make sure their HUD immediately reads the current `RoundPhase` attribute on startup instead of waiting for the next change event.
- **Disconnect:** listen to `Players.PlayerRemoving`. Remove the player from your active-round table, clear any cooldown or rate-limit entries for their `UserId`, and check whether the round should end early.

Use [`modules/Cleanup/Cleanup.luau`](../../modules/Cleanup/Cleanup.luau) (or a per-round connection list) so temporary round listeners do not leak across rounds.

## Step 5: Test with two clients in Roblox Studio

Never assume multiplayer works after testing solo.

1. In Studio's **Test** tab, set **Clients and Servers** to **Local Server** and **2 Players**.
2. Click **Start**. Studio opens one Server window and two Client windows.
3. Run these four checks manually:
   - Both clients see the exact same countdown and phase transition (`Lobby → Intermission → Playing → Results`).
   - Both clients walk into the same pickup at once—confirm only **one** player receives credit.
   - Close Client 2 mid-round—confirm Client 1 does not freeze and the round finishes cleanly.
   - Start a 3rd client (or rejoin) mid-round—confirm the new client sees the live timer and stays safely in the lobby until the next round.

See [Testing](../engineering/testing.md#multiplayer) for the full multiplayer checklist.

## Small exercise

Add a **Map Vote** during `Intermission` where each player can cast (and change) one vote over a `RemoteEvent`. Verify with two Studio clients that spamming the vote button only counts one vote per `UserId` and that the winning map loads when `Playing` starts.

## Next

Ready to build a persistent progression game with saving, upgrades, and mobile UI? Continue to [Build a simulator from prototype to publish](simulator-prototype-to-publish.md).
