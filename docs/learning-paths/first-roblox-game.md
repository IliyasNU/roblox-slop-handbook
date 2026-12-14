---
title: Learning path — Your first Roblox game
status: EXPERIMENTAL
updated: 2026-12-14
---

# Your first Roblox game

This path takes you from an empty Baseplate to a tiny, playable coin collection game with a live HUD counter—entirely inside Roblox Studio. You do **not** need Git, Rojo, Rokit, or any external plugins.

A complete runnable copy of the code from this path lives in [`examples/beginner-coin-loop/`](../../examples/beginner-coin-loop/README.md).

![The finished pickup with the HUD reading Coins 2 after two passes](../../examples/beginner-coin-loop/screens/second-pickup.jpg)

*Aim for two separate pickups. Your baseplate can look different.*

## Before you start

Finish the three short pages in [Getting started](../getting-started/README.md):

1. [Studio basics](../getting-started/studio-basics.md) — Baseplate, Explorer, Properties, Output, and placing a `Coin` Part.
2. [Your first Luau script](../getting-started/first-script.md) — `print()`, variables, functions, and `Touched` with debounce.
3. [Client and server](../getting-started/client-and-server.md) — why `Script` goes in `ServerScriptService` and `LocalScript` goes in `StarterPlayerScripts`.

## Step 1: Set up the coin in Workspace

1. Open your Baseplate in Studio.
2. Reuse `Workspace.Coin` from the last lesson and disable `CoinTouchDemo`. If you are starting fresh, add one **Part** named `Coin` to **Workspace**.
3. In **Properties**, set:
   - **Anchored** = `true`
   - **CanCollide** = `false`
   - **CanTouch** = `true`
   - **Color** = bright yellow
4. Move `Coin` a few studs away from the SpawnLocation so you have to walk to reach it.

Your Explorer tree should include:

```text
Workspace
└── Coin
```

## Step 2: Track coins on the server with `leaderstats`

Roblox has a built-in convention: if the server creates a `Folder` named `leaderstats` (all lowercase) inside a `Player`, Roblox automatically shows any `IntValue` inside it on the top-right player list and replicates changes to clients.

1. In **Explorer**, add a **Script** inside **ServerScriptService** and name it `CoinService`.
2. Paste [`examples/beginner-coin-loop/src/server/CoinService.server.luau`](../../examples/beginner-coin-loop/src/server/CoinService.server.luau) into `CoinService`.

What that script does:

- Runs `setupLeaderstats` for every player who joins (and anyone already in the server if Studio loaded fast).
- Waits for `workspace.Coin` and connects to `coin.Touched`.
- Uses a debounce (`isAvailable`) so one footstep awards exactly `1` coin.
- Hides `Coin` for three seconds and ignores new touches during that time. The [touch connection](../getting-started/first-script.md#step-3-make-your-coin-react-when-touched) stays active.

### Try it

Press **Play** and walk through `Coin`. You should see the coin disappear, **Coins** on the top-right leaderboard jump from `0` to `1`, and the coin come back three seconds later.

## Step 3: Show a HUD counter on the client

The leaderboard is small on phones. Let's add a clear HUD counter that reads the server-owned `leaderstats.Coins` value without letting the client modify it.

1. Stop **Play**.
2. In **Explorer**, expand **StarterPlayer**, hover over **StarterPlayerScripts**, click `+`, and add a **LocalScript**.
3. Rename the `LocalScript` to `CoinHud`.
4. Paste [`examples/beginner-coin-loop/src/client/CoinHud.client.luau`](../../examples/beginner-coin-loop/src/client/CoinHud.client.luau) into `CoinHud`.

Your script layout now looks like this:

```text
ServerScriptService
└── CoinService (Script)

StarterPlayer
└── StarterPlayerScripts
    └── CoinHud (LocalScript)
```

### Try it

Press **Play**. A dark badge reading **Coins: 0** should appear near the top center of the screen. Walk into `Coin`—the badge should update to **Coins: 1** immediately, matching the leaderboard.

## Common mistakes and how to spot them

- **The HUD stays stuck at `Coins: 0` or never appears.** Check that `CoinHud` is a **LocalScript** inside `StarterPlayer → StarterPlayerScripts`, not a `Script` and not inside `ServerScriptService`. Check **Output** for any `Infinite yield possible` warning on `leaderstats` or `Coins`.
- **Walking through the coin gives 5–10 coins at once.** Your debounce flag (`isAvailable = false`) must be set *before* `task.wait(3)`.
- **I edited `Coin` while Play was running and my changes vanished.** Stop **Play** (`Shift + F5`) before moving parts or editing scripts.

## Step 4: Test on a phone screen and publish privately

1. In Studio's **Test** tab, click **Device** (Device Emulator) and switch to a phone preset.
2. Press **Play** and check that your `CoinHud` label does not overlap Roblox's top-left menu buttons or touch controls.
3. Click **File → Publish to Roblox...**, give your place a name, and keep it **Private** while you experiment.

## Small exercises to make it yours

1. Duplicate `Coin` in Workspace and place five coins inside a `Folder` named `Coins`. Update `CoinService` to loop over `coinsFolder:GetChildren()` and connect `Touched` to every coin independently (give each coin its own `isAvailable` local variable inside the loop!).
2. Add a `Sound` object inside `Coin` and call `sound:Play()` on collection.
3. Add a simple speed upgrade button on screen that sends a `RemoteEvent` to the server to spend 5 coins for faster `Humanoid.WalkSpeed`—making sure the **server** checks `coinsValue.Value >= 5`.

## Next

Ready to handle multiple players, shared rounds, and remotes safely? Move on to [Your first small multiplayer game](first-multiplayer-game.md).
