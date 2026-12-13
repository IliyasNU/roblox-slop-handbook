---
title: Luau practices
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-luau-intro, rbx-docs-luau-runtime, rbx-docs-require, rbx-docs-feature-guidance, gh-syphodev-roblox-ai-skills, gh-blissdirective-roblox-game-design]
---

# Luau practices

## Typing

- Start every file with `--!strict`. Annotate public functions and exported types. Let inference handle locals.
- Roblox's New Type Solver follows how code narrows types, so it needs fewer casts than the old solver
  [S:rbx-docs-luau-intro]. When you do need `:: any`, leave a comment explaining why.
- Share types through a `Types.luau` module (`export type Save = {...}`) required by both sides.
- Use string literal unions for closed sets: `type Rarity = "Common" | "Rare" | "Legendary"`.

```lua
-- illustrative
--!strict
export type Upgrade = { id: string, level: number }

local function nextCost(base: number, growth: number, level: number): number
	return base * growth ^ level
end
```

## Concurrency: the task library

| Use | Not |
|---|---|
| `task.wait(s)` | `wait(s)` |
| `task.spawn(fn)` (now) / `task.defer(fn)` (end of this cycle) | `spawn(fn)` |
| `task.delay(s, fn)` | `delay(s, fn)` |
| `task.cancel(thread)` to stop a delayed or spawned thread | flags checked in loops only |

Yielding functions (`*Async`, `WaitForChild`, `task.wait`) can let other code run in between. **Set guards
before the first yield**: two `PlayerAdded` paths that both check `if loaded[player]` before either sets it
will both load the profile [S:gh-syphodev-roblox-ai-skills].

## Lifetimes and cleanup

Every connection, instance, thread and tween you create belongs to a lifetime: a player, a round, a UI
screen or an effect. Give each lifetime a cleanup object and clean it when the lifetime ends
([Cleanup](../../modules/Cleanup/Cleanup.luau)).

- Disconnect connections on `PlayerRemoving`, at round end, and when a screen closes.
- `Instance:Destroy()` disconnects the instance's own events and locks its parent. Setting `Parent = nil` keeps it
  alive if referenced.
- Do not key weak tables by Instances to track live objects. Entries can disappear while the instance still
  exists. Use strong tables and remove entries on `AncestryChanged` or `Destroying` [S:gh-syphodev-roblox-ai-skills].

## Errors and logging

- Wrap every network or data call (`*Async`) in `pcall` and handle failure explicitly: retry with backoff,
  degrade gracefully, or tell the player.
- Errors that reach the player should be friendly and say nothing about internals. Log details on the server.
- Prefix logs with a module tag (`[Economy]`) and keep them quiet in production. Noisy logs hide real errors.
- Validate assumptions with `assert` only in development paths or for programmer errors, never for player input.
  Player input gets a validated rejection ([networking-security](networking-security.md)).

## Performance idioms

- Cache services and frequently used instances in locals at the top of the module.
- Do not allocate tables or closures per frame in hot loops. Reuse buffers.
- One `RenderStepped` or `Heartbeat` connection that updates many objects is cheaper than one connection per object.
- `--!native` (or `@native` per function) can speed up hot, numeric code. It only applies to server scripts
  and to client scripts on Android, so profile first [S:rbx-docs-luau-runtime].
- Parallel Luau (Actors) helps with heavy, independent computation such as pathfinding batches or procedural
  generation. Measure before adopting it, because it adds message-passing complexity.

## Modules and requires

- One responsibility per module, and an explicit public table. Keep private state local to the module.
- Instance requires (`require(script.Parent.Signal)`) and require-by-string (`require("./Signal")`, resolving from
  `script.Parent`) both work in Roblox [S:rbx-docs-require]. Pick one style per project.
- Avoid circular requires. If two services need each other, pass one into the other at start.

## Hard rules worth copying

A compact list in the style of an always-loaded agent file (adapted from an audited project's `CLAUDE.md`
[S:gh-blissdirective-roblox-game-design]):

1. The server is authoritative. Clients only send intents.
2. Every data call: `pcall`, `UpdateAsync` or a session-locked library, retry with backoff, final save on
   `PlayerRemoving` and `BindToClose`.
3. Saves carry a schema version.
4. The task library everywhere.
5. `game:GetService` for every service.
6. Clean up what you create.
7. New APIs per [platform-changes-2026.md](platform-changes-2026.md). For example, input goes through the Input
   Action System and UI branches on `PreferredInput` [S:rbx-docs-feature-guidance].
