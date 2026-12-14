---
title: Luau practices
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-luau-intro, rbx-docs-luau-runtime, rbx-docs-require, rbx-docs-feature-guidance, gh-syphodev-roblox-ai-skills, gh-blissdirective-roblox-game-design]
---

# Luau practices

Luau is Roblox's typed dialect of Lua. These practical habits catch bugs before you press Play, stop memory leaks in long servers, and keep your scripts readable six months later.

## Typing

- Start every file with `--!strict`. Annotate function parameters, return types, and exported types; let Luau infer ordinary local variables.
- Roblox's New Type Solver understands **type narrowing** (for example, once you write `if value ~= nil then`, Luau knows `value` is no longer `nil` inside the block), so you need far fewer casts than before [S:rbx-docs-luau-intro]. Whenever you still need `:: any`, add a short comment explaining why.
- Put shared data shapes in one `Types.luau` module (`export type Save = { ... }`) required by both server and client.
- Use string literal unions for closed sets so typos fail at edit time: `type Rarity = "Common" | "Rare" | "Legendary"`.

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

A **yielding function** (anything ending in `*Async`, `WaitForChild`, or `task.wait`) pauses your current script and lets other code run in the meantime. **Always set your lock or guard flag before the first yield:** if two `PlayerAdded` handlers both check `if loaded[player]` before yielding to load data, both will run and overwrite each other [S:gh-syphodev-roblox-ai-skills].

## Lifetimes and cleanup

Every connection, instance, thread, and tween belongs to a lifetime: a player session, a match round, an open menu, or a short VFX burst. Track them with a cleanup helper and destroy them when that lifetime ends ([Cleanup](../../modules/Cleanup/Cleanup.luau)).

- Disconnect connections on `PlayerRemoving`, at round end, and when a screen closes.
- `Instance:Destroy()` disconnects the instance's events and locks its parent. Simply setting `Parent = nil` leaves the instance in memory if any script still holds a reference to it.
- Avoid **weak tables** (`setmetatable({}, { __mode = "k" })`) keyed by Roblox `Instance`s to track live objects—garbage collection can drop entries while the instance still exists in the world. Use ordinary tables and remove keys on `Destroying` or `AncestryChanged` [S:gh-syphodev-roblox-ai-skills].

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
- **Parallel Luau** (running scripts inside `Actor` instances with `task.desynchronize()`) lets heavy, independent math—like procedural terrain chunks or large pathfinding batches—run across multiple CPU cores. Skip it for ordinary gameplay code; measure first, because passing data between Actors adds complexity.

## Modules and requires

- Keep one responsibility per module and return a clear public table while keeping internal state `local`.
- Both instance requires (`require(script.Parent.Signal)`) and string-path requires (`require("./Signal")`) work in Roblox [S:rbx-docs-require]. Pick one style per project and stick to it.
- Avoid circular requires (Module A requiring Module B while Module B requires Module A). If two services need each other, pass one into the other inside your startup script.

## Seven habits worth adopting in every project

A short checklist adapted from real Roblox engineering guidelines [S:gh-blissdirective-roblox-game-design]:

1. Keep the server authoritative—clients send requests, never final results.
2. Wrap every DataStore call in `pcall`, use `UpdateAsync` or ProfileStore, retry with backoff, and save on `PlayerRemoving` and `BindToClose`.
3. Version every save schema so future updates migrate cleanly.
4. Use the `task` library (`task.wait`, `task.spawn`, `task.delay`) instead of legacy globals.
5. Access Roblox services with `game:GetService("...")`.
6. Clean up every connection, instance, and thread when its player, round, or menu ends.
7. Check [2026 platform changes](platform-changes-2026.md) for current APIs (such as the Input Action System and `UserInputService.PreferredInput` [S:rbx-docs-feature-guidance]).
