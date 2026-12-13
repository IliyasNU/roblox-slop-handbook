---
title: Beginner Coin Loop example
status: EXPERIMENTAL
updated: 2026-12-13
---

# Beginner Coin Loop

The smallest complete playable loop in this repository: a floating coin in `Workspace`, a server script that tracks `leaderstats.Coins` with debounce and respawn, and a client `LocalScript` that displays a live coin counter on screen.

> **Verification status:** `EXPERIMENTAL` — written statically as part of the Studio-first onboarding path. Not yet run in Roblox Studio or `./scripts/check-luau.sh`. Follow the verification steps below and open an issue if anything behaves unexpectedly in your Studio version.

## Option A: Copy straight into Roblox Studio (no tools required)

1. Open a new **Baseplate** in Roblox Studio.
2. In **Workspace**, add a **Part**, rename it `Coin`, set **Anchored** = `true`, **CanCollide** = `false`, and color it yellow.
3. In **ServerScriptService**, add a **Script**, rename it `CoinService`, and paste [`src/server/CoinService.server.luau`](src/server/CoinService.server.luau).
4. In **StarterPlayer → StarterPlayerScripts**, add a **LocalScript**, rename it `CoinHud`, and paste [`src/client/CoinHud.client.luau`](src/client/CoinHud.client.luau).
5. Press **Play**, walk into `Coin`, and check three things:
   - The coin vanishes and reappears after 3 seconds.
   - Your leaderboard shows **Coins: 1** (and increases by 1 each pickup).
   - The top-center HUD displays **Coins: 1**.

## Option B: Sync into an open Baseplate with Rojo

If you already have Rojo installed (`rokit install`), the cleanest way is to sync the scripts directly into an open Studio **Baseplate** (which already provides a floor and `SpawnLocation`):

1. Open a new **Baseplate** in Roblox Studio and add the `Coin` Part described in Option A.
2. From the repository root, start Rojo and connect from Studio's Rojo plugin:

```bash
rojo serve examples/beginner-coin-loop/default.project.json
```

3. Press **Play** in Studio.

If you prefer building a standalone `.rbxlx` file instead:

```bash
mkdir -p build
rojo build examples/beginner-coin-loop/default.project.json -o build/BeginnerCoinLoop.rbxlx
```

Because `default.project.json` only maps the scripts, add an anchored floor Part (plus a `SpawnLocation`) and the `Coin` Part in `Workspace` after opening `build/BeginnerCoinLoop.rbxlx`, then press **Play**.

## Files

- [`src/server/CoinService.server.luau`](src/server/CoinService.server.luau) — creates `leaderstats.Coins` per player and awards coins on the server when a player touches `workspace.Coin`
- [`src/client/CoinHud.client.luau`](src/client/CoinHud.client.luau) — builds a simple `ScreenGui` coin display that updates whenever the server changes `leaderstats.Coins`
- [`default.project.json`](default.project.json) — minimal Rojo mapping for this example only

## Related lesson

Walk through why every line works in [Learning path: Your first Roblox game](../../docs/learning-paths/first-roblox-game.md).
