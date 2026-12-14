---
title: Client and server explained
status: EXPERIMENTAL
updated: 2026-12-14
---

# Client and server

[Video exercise · Who owns the coin count? (0:42)](../videos.md#who-owns-the-coin-count)

## Trace one pickup

```mermaid
sequenceDiagram
    participant A as Your character
    participant S as CoinService (server)
    participant H as CoinHud (client)
    A->>S: Touch the coin
    S->>S: Check player and availability
    S->>S: Lock pickup, add 1 and hide coin
    S-->>H: Coins value replicates
    H->>H: Redraw the counter
    Note over S: Wait three seconds
    S->>S: Show coin and allow another pickup
```

Follow [the example scripts](../../examples/beginner-coin-loop/README.md) from top to bottom. The server awards the coin. The client displays the new balance. A second foot touching the coin during the wait earns nothing.


Every Roblox experience runs on two kinds of machines at the same time:

- **The server** runs on Roblox's computers. There is one server per game instance, and every player in that server shares its world.
- **The client** runs on each player's own phone, tablet, console, or PC.

Understanding this split early saves you from the two most common beginner traps: UI code that cannot see the local player, and coin/shop scripts that exploiters can trivially cheat.

## Where each script type goes

| Script type | Runs on | Typical home in Explorer | Use it for |
|---|---|---|---|
| `Script` | Server | `ServerScriptService` | Coins, scores, saving data, spawning enemies, validating shop purchases |
| `LocalScript` | One player's device | `StarterPlayer → StarterPlayerScripts` or inside a `ScreenGui` | Updating HUD text, button click effects, camera shake, local sounds |
| `ModuleScript` | Wherever it is `require()`d | `ReplicatedStorage` (shared) or `ServerScriptService` (server-only) | Reusable code shared across multiple scripts |

> **Container rule of thumb:** anything inside `ServerScriptService` is invisible to players' devices. Anything inside `ReplicatedStorage` is visible to both the server and every client.

## Why the server owns important numbers

Because a `LocalScript` runs on the player's own computer, a cheater can modify values or fire events from the client.

Keep one rule in mind:

> **The client asks and displays. The server checks and decides.**

For example, when a player clicks a **Buy Upgrade** button:

1. A `LocalScript` detects the button click and sends a message to the server over a `RemoteEvent` in `ReplicatedStorage`.
2. A server `Script` checks whether the player actually has enough coins and owns the prerequisite unlock.
3. If valid, the server subtracts the cost and grants the upgrade.
4. The server replicates the updated coin total back to the client so the HUD updates.

You never let the client tell the server "set my coins to 999999."

## Try seeing both sides in Studio

While your game is running in Studio (**Play** mode), look at the **Home** or **Test** tab for the **Current: Client** button. Clicking it toggles Studio's view between **Client** and **Server** so you can inspect Explorer from either perspective—and notice that `ServerScriptService` only shows its scripts on the Server side.

## Common problems

- **My `LocalScript` does not run at all.** `LocalScript`s do not run inside `Workspace` or `ServerScriptService`. Move them to `StarterPlayer → StarterPlayerScripts` or inside `StarterGui`.
- **I changed `Coins.Value` inside a `LocalScript`, and the server still thinks I have 0 coins.** Changes made on the client do not replicate to the server. Update scores and currency from a server `Script`.

## Next

Put Studio basics, Luau, and client/server together in [Learning path: Your first Roblox game](../learning-paths/first-roblox-game.md). When you are ready for deeper security patterns, read [Networking and security](../engineering/networking-security.md).
