---
title: Beginner Coin Loop example
status: TESTED
updated: 2026-12-14
sources: [rbx-docs-cantouch]
---

# Beginner Coin Loop

Walk through a gold coin, step away, then collect it again. The server awards one point per pickup. Your HUD shows the balance even when the Roblox player list is hidden.

<img src="screens/start.jpg" width="48%" alt="A gold coin just left of the spawn pad and a HUD reading Coins 0">
<img src="screens/second-pickup.jpg" width="48%" alt="The same coin has respawned after two pickups and the HUD reads Coins 2">

*Studio Play, before the first pickup and after the second respawn.* [See the test record](#what-we-verified).

## Run the finished place

From the [Actions page](https://github.com/IliyasNU/roblox-slop-handbook/actions/workflows/checks.yml), open a successful run for this revision and download **studio-examples** under Artifacts. Sign in to GitHub first. Unzip it, open `BeginnerCoinLoop.rbxlx` in Studio and press **Play**. The other file, `HandbookLab.rbxlx`, runs [Star Lab](../star-lab/README.md).

If the artifact has expired, build the same place with [Rojo](../../docs/contributing/local-setup.md) from the repository root. Create a folder called `build` first.

```bash
rojo build examples/beginner-coin-loop/play.project.json -o build/BeginnerCoinLoop.rbxlx
```

## Build it yourself in Studio

1. Open a new **Baseplate**. If you finished [Your first script](../../docs/getting-started/first-script.md), reuse its coin and disable `CoinTouchDemo`.
2. Make sure **Workspace** has exactly one Part named `Coin`. Choose yellow, check **Anchored** and **CanTouch**, and clear **CanCollide**. Place the coin at waist height a few steps away from the spawn pad.
3. Under **ServerScriptService**, create a **Script** named `CoinService`. Replace its contents with [the server script](src/server/CoinService.server.luau).
4. Under **StarterPlayer → StarterPlayerScripts**, create a **LocalScript** named `CoinHud`. Replace its contents with [the client script](src/client/CoinHud.client.luau).
5. Follow the [two-pickup check](#two-pickup-check). For a walkthrough of each step, read [Your first Roblox game](../../docs/learning-paths/first-roblox-game.md).

### If you already use Rojo

On a fresh Baseplate, complete steps 1 and 2. Instead of pasting the scripts, start the server from the repository root and connect the Rojo plugin to it.

```bash
rojo serve examples/beginner-coin-loop/default.project.json
```

[default.project.json](default.project.json) maps only the scripts. [play.project.json](play.project.json) includes the floor, spawn, path and coin for a separate standalone build. Use one installation method to avoid duplicate handlers.

## Two-pickup check

| Action | Expected result |
|---|---|
| Press Play | The coin is visible. The badge reads **Coins: 0**. |
| Walk through the coin | The coin vanishes. The badge reads **Coins: 1**. |
| Step away and wait three seconds | The coin returns. The count stays at 1. |
| Walk through it again | The coin vanishes again. The count reaches 2. |

**Only the first pickup works?** Leave `CanTouch` enabled. Turning it off disconnects the handler. The `isAvailable` flag ignores extra contacts during the cooldown. [S:rbx-docs-cantouch]

**The badge never changes?** In Play, inspect `Players → your player → leaderstats → Coins`. If that value changes, check the LocalScript. If it stays at zero, inspect the server script, the part name and Output.

## What we verified

`TESTED` — Test: December 14, 2026, Studio 0.750.0.7502041 on Windows, one desktop client. In the standalone Rojo build we moved the character through the coin twice, stepping away each time. The HUD and replicated value advanced from 0 to 1 to 2. The coin hid and reappeared both times. The server reported 2 at the end.

This is a shared pickup with one cooldown for the whole server. Balances reset on leaving. We did not test simultaneous players, physical phones, manual script installation or live Rojo plugin sync. The example teaches one interaction. A production economy also needs server-side validation and persistence.

[Watch the client and server exercise](../../docs/videos.md#who-owns-the-coin-count) · [Next multiplayer lesson](../../docs/learning-paths/first-multiplayer-game.md)
