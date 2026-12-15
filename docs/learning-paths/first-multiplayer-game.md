---
title: Coin Rush — from one pickup to a multiplayer playtest
status: EXPERIMENTAL
updated: 2026-12-15
sources: [rbx-store-practice, rbx-docs-security]
---

# Your first small multiplayer game

Keep the same map, gold coin and counter for seven lessons. After each step, press
**Play**, check one thing and press **Stop** before making edits. Save a local copy
so you can go back. Stages 2–7 have build checks and still need Studio playtests.

## Open a checkpoint

[Open the latest successful main build](https://github.com/IliyasNU/roblox-slop-handbook/actions/workflows/checks.yml?query=branch%3Amain+is%3Asuccess).
Sign in to GitHub, open a run containing these lessons, and download **studio-examples**
under **Artifacts**. Unzip it, open a place in Studio and press **Play**.
Each file is a complete copy up to that step. Either follow the edits below in your own
place or open a checkpoint to compare scripts. Do not install two copies.

| Step | Place in the download | Check before moving on |
|---|---|---|
| [1](first-roblox-game.md) | `BeginnerCoinLoop.rbxlx` | One pickup, one point |
| [2](#2-collect-five-coins) | `lessons/02-CoinRush.rbxlx` | A second coin works immediately |
| [3](#3-buy-speed) | `lessons/03-CoinRush.rbxlx` | Five coins buy speed once |
| [4](#4-race-for-30-seconds) | `lessons/04-CoinRush.rbxlx` | Two players share a timer |
| [5](#5-keep-a-personal-best) | `lessons/05-CoinRush.rbxlx` | A lower score leaves your best intact |
| [6](#6-unlock-blue-coins) | `lessons/06-CoinRush.rbxlx` | Each player unlocks their own bonus |
| [7](#7-run-a-private-playtest) | `lessons/07-CoinRush.rbxlx` | Departures produce a visit summary |

Expired download? [Build the files locally](../contributing/local-setup.md#building-the-coin-rush-checkpoints).
The **first** place also has a [Studio-only tutorial](first-roblox-game.md).

## 2. Collect five coins

1. Keep `CoinHud`. Duplicate `Workspace.Coin` four times. Name the five parts `Coin1` through `Coin5` and spread them across the floor. Keep them directly under Workspace.
2. Replace the **contents** of the old `CoinService` Script in ServerScriptService with [Pickups](../../examples/beginner-coin-loop/lessons/Pickups.server.luau). Rename it `Pickups`.
3. Run through two different coins in under three seconds. Expect `Coins: 2`. Step away and watch them return separately.

Look for `local available = true` inside `connectCoin`. Each call creates a separate switch.
If one pickup hides every coin, check where you put that switch. If the HUD freezes, check
the name `Coin1` and that there is only one script creating `leaderstats`.

## 3. Buy speed

1. Insert a pink anchored Part named `SpeedShop` in Workspace. Set Size to `3, 3, 3` and put it on the floor near spawn.
2. Add a **Script** named `Shop` under ServerScriptService. Paste [Shop](../../examples/beginner-coin-loop/lessons/Shop.server.luau).
3. Add a **LocalScript** named `Status` beside `CoinHud` in StarterPlayer → StarterPlayerScripts. Paste [Status](../../examples/beginner-coin-loop/lessons/Status.client.luau).
4. Walk up to the pink block with four coins and use the prompt. The balance should stay at four. Collect one more, return and buy. Expect zero coins and `Speed ✓`. Try again with five coins. They should stay in your wallet.

The prompt asks the server to buy. The server checks distance, ownership and balance before
changing speed [S:rbx-docs-security]. Look at `offer(speed, "Speed", 5, "Speed")`.
Change the price to three and press Play again. Check the pink hint, prompt and actual debit. `Shop` shares the price with `Status` through a ReplicatedStorage attribute.
For changing prices, [compute a single quote](../game-design/economy.md#quote-and-charge-the-same-price).

## 4. Race for 30 seconds

Add [Rounds](../../examples/beginner-coin-loop/lessons/Rounds.server.luau) as a Script in
ServerScriptService. `Status` already knows how to display the timer. **You** counts
pickups this round. **Top** is the largest count among current players. Coins are a separate wallet.

1. Choose **Server & Clients** in Studio's test controls, select two clients and start the test.
2. Run both characters through the same coin. Only one should gain a point. Have one player spend five coins. Their round score must stay unchanged.
3. After 30 seconds, read **Results** for five seconds. Pickups during results can pay coins but do not count toward the next race.
4. Close one client and watch the other finish. A late joiner starts at zero with the remaining time. Stop the test from the server.

The server remembers the pickup count at the start and subtracts it from the current count.
Try changing `30` to `10` for a quicker test. If you want a waiting lobby or map vote later,
see [state transitions](../../modules/StateMachine/StateMachine.luau) and [remote checks](../engineering/networking-security.md).

## 5. Keep a personal best

Add [Best](../../examples/beginner-coin-loop/lessons/Best.server.luau) as a Script in
ServerScriptService. Score three points, then sit out a round. **Best** should still show three.
The default keeps the record only until you leave.

To test a real reload, use a **separate private test experience**. Never point this drill
at live data [S:rbx-store-practice].

1. In the test copy set `ENABLE_TEST_STORE = true` in `Best`. Publish the copy privately with the owner's permission. Join the published test server. Studio API access is unnecessary for this route.
2. Beat the previous record. Wait for the round to end and confirm `Saved best` in server Output or the server log. Leave and rejoin with the same account.
3. Check **Best** before scoring. Wallet, speed and island access intentionally reset. A failed read disables writes for the visit. A failed write can retry on the next round.

`UpdateAsync` keeps the larger score. Applying that rule to a wallet would restore spent coins.
For spendable data, study [session ownership and failed saves](../engineering/data-persistence.md).
This lesson has no shutdown retry queue. A last-second disconnect can lose an unsaved improvement.

## 6. Unlock blue coins

1. Duplicate the floor, color it blue and put it edge to edge with the first floor. Duplicate `SpeedShop` near the seam and rename the copy `IslandShop`.
2. Duplicate three coins onto the blue floor, tint them cyan and name them `BlueCoin1`, `BlueCoin2` and `BlueCoin3`. Leave them directly under Workspace.
3. Both players can walk onto the island. Try a blue coin before buying. It should stay visible. Spend eight coins at the blue block on just one client. Now only that player can collect blue coins, worth two coins and **one** round point each.

Look for `Island` in `Shop` and `Pickups`. The purchase grants permission to earn a bonus.
The floor itself stays open. If neither prompt appears, check the exact shop names and restart Play.

## 7. Run a private playtest

Add [Measure](../../examples/beginner-coin-loop/lessons/Measure.server.luau) as a Script in
ServerScriptService. Keep saves off for a fresh test. Tell a volunteer “Try to earn a blue coin.”
Avoid guiding them to the shop.

Run two clients. Close one client while the server stays open. In **server Output**, find
`CoinRush seconds`. Record visit length and first pickup, speed and island unlock times.
`missing` means the player left before that event. Keep those rows in the denominator.
The island time measures purchase, so note first blue collection by observation.

For a private test with friends, follow the [release checklist](../engineering/testing.md#release-gates)
and get the owner's approval first. The script prints one summary per exit without names or
IDs. Logs can disappear when a server closes. Use [analytics](../publishing/monetization.md)
for longer studies. Record the test build, number of visits, device and where someone got stuck.

## Next

Compare your results with the [Catch a Storm! question](../case-studies/README.md).
Then [build a simulator](simulator-prototype-to-publish.md) or run the [multiplayer checklist](../engineering/testing.md#multiplayer).
