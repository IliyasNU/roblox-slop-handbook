---
title: World design and procedural generation
status: EXPERIMENTAL
updated: 2026-12-14
sources: [rbx-creator-docs, rbx-docs-feature-guidance]
---

# World design and procedural generation

[Video exercise · Reusable building pieces (3:27)](../videos.md#reusable-building-pieces)

Generating maps in code lets a small team create replayable dungeons, islands, or obstacle courses quickly—but naive randomness creates two frustrating bugs: rooms that overlap or trap the player, and levels that feel identical after three runs.

The clean fix is a three-stage pipeline: **plan the layout in plain Luau data first, check that it is playable, and only then spawn 3D models into `Workspace`.**

All Roblox APIs named below were checked against the engine reference [S:rbx-creator-docs]. The generation patterns themselves are `EXPERIMENTAL` until verified in a live experience.

> **When you do not need procedural generation:** If your game has one static hub or 3–5 simulator islands, build them by hand in Studio. Hand-built maps are faster to polish, easier to light, and avoid entire classes of reachability bugs.

## The generation pipeline

```mermaid
flowchart LR
    S[Seed] --> L[Plan layout<br/>grid or graph in plain tables]
    L --> V{Validate<br/>reachable? within budget?}
    V -- fail --> S2[Try next seed or repair] --> L
    V -- pass --> B[Build 3D rooms<br/>clone templates, PivotTo]
    B --> D[Decorate<br/>weighted props, small variation]
    D --> C[Engine checks<br/>floor raycasts, bounds, pathing]
```

1. **Start from a seed (`Random.new(seed)`).** Always store the numeric seed used to build the map. Passing the same seed into `Random.new` produces the exact same map every time, which means you can reproduce a player's bug report instead of guessing.
2. **Build an abstract layout first.** Represent rooms, doors, or tiles as plain Luau tables (for example a 2D grid or a list of connected rooms) before creating a single Roblox `Instance`. Plain tables generate in microseconds and are easy to unit-test outside Studio.
3. **Validate the layout before building.** Walk from the spawn room to every required goal room using a simple queue search (breadth-first search, or BFS) to prove nothing is walled off. Check minimum/maximum path lengths and cap total room and prop counts so phones stay within memory budgets.
4. **Spawn room templates from `ServerStorage`.** Keep modular room models inside `ServerStorage` with named `Attachment` points marking where doors connect. Clone each model and move it cleanly as a whole with `model:PivotTo(targetCFrame)`.
5. **Decorate with weighted tables.** Pick props using [`WeightedRandom`](../../modules/WeightedRandom/WeightedRandom.luau) so common crates appear often and landmarks appear sparingly.
6. **Run quick engine sanity checks.** Confirm spawn pads have solid floor underneath (`workspace:Raycast`) and clear headroom (`workspace:GetPartBoundsInBox`), and verify that NPCs can actually route between key rooms with `PathfindingService:CreatePath`.

### Smallest useful example: seeded grid layout + reachability check

This short server snippet shows why planning in plain tables first is so clean. Before touching `Workspace`, it generates a connected chain of rooms and confirms the exit is reachable:

```luau
-- illustrative: seeded room walk + breadth-first reachability check (pure Luau)
local function generateRoomGrid(seed: number, targetCount: number)
	local rng = Random.new(seed)
	local rooms: { [string]: { x: number, y: number } } = {}
	local function key(x: number, y: number): string
		return string.format("%d,%d", x, y)
	end

	local cx, cy = 0, 0
	rooms[key(cx, cy)] = { x = cx, y = cy }
	local dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

	local placed = 1
	local attempts = 0
	while placed < targetCount and attempts < targetCount * 10 do
		attempts += 1
		local step = dirs[rng:NextInteger(1, #dirs)]
		cx += step[1]
		cy += step[2]
		local k = key(cx, cy)
		if not rooms[k] then
			rooms[k] = { x = cx, y = cy }
			placed += 1
		end
	end

	-- Verify every room is reachable from (0, 0) via BFS before spawning any 3D parts.
	local visited: { [string]: boolean } = { ["0,0"] = true }
	local queue = { rooms["0,0"] }
	local head = 1
	while head <= #queue do
		local cur = queue[head]
		head += 1
		for _, d in dirs do
			local nk = key(cur.x + d[1], cur.y + d[2])
			if rooms[nk] and not visited[nk] then
				visited[nk] = true
				table.insert(queue, rooms[nk])
			end
		end
	end

	return rooms, (#queue == placed)
end
```

Once `isValid` is `true`, loop over `rooms`, clone a prefab from `ServerStorage`, and position it at `CFrame.new(room.x * ROOM_SIZE, 0, room.y * ROOM_SIZE)` with `PivotTo`.

## How to stop procedural maps from feeling repetitive

Pure randomness quickly looks like "same room, slightly different order." Add variation at three scales:

| Scale | What changes | Practical rule |
|---|---|---|
| **Macro (overall shape)** | Branching paths, central hubs, shortcuts, loops | Mix 2–3 layout rules instead of always generating one straight corridor |
| **Meso (individual rooms)** | 15+ room templates, each with 2–3 visual variants | Never place the same template twice in a row; drop a distinct landmark room every 5–6 rooms |
| **Micro (props and dressing)** | Crates, lights, decals, slight wear | Rotate props slightly, vary scale within ±10%, and nudge colors within one palette |

One memorable landmark room (a courtyard, flooded bridge, or glowing generator hall) gives players better navigation and stronger screenshots than 50 slightly shuffled hallways.

## Common map recipes

| Map type | How to generate it | Practical notes |
|---|---|---|
| **Dungeons and horror corridors** | Grid of connected rooms built by a **random walk** (wandering step by step) or a **spanning tree** (every room connected with optional loops added) | Mix tight hallways with open rooms; reserve special rooms for scripted events |
| **Obby courses** | Chain of stage modules tagged by difficulty, picked along a rising difficulty curve | Validate jump gaps against your character's actual jump height; place a checkpoint on every stage |
| **Islands** | Smooth height values from `math.noise(x, z)` multiplied by a **radial falloff** (high in the center, dropping smoothly to zero at the edges so it forms an island) | Terrain edits are expensive—generate the island once on server startup, not per player |
| **Forests and tree scatter** | **Poisson-disk sampling** (picking points that stay at least *R* studs away from every other tree) | Plain `math.random` creates ugly clumps next to empty patches |
| **Cities** | Street grid divided into city blocks filled with modular building fronts | Keep road widths consistent if players drive vehicles |
| **PvP arenas** | Symmetric room templates with mirrored cover | Fairness matters more than surprise in competitive matches |
| **Multi-biome worlds** | Zone graph with a biome assigned per zone and explicit transition pieces between them | Keep one cohesive color palette per biome ([Assets](assets.md#art-direction)) |

## Runtime performance and streaming

- **Generate on the server, replicate what matters.** Let the server build gameplay geometry from the seed so every client sees the same walls and doors. For huge decorative details (grass tufts, small rocks), send the seed to clients and let them spawn cosmetic props locally.
- **Work with StreamingEnabled.** If your map streams in chunks, configure `Model.ModelStreamingMode` (`Atomic` for rooms that must arrive complete, `Persistent` for key landmarks) and match `Workspace.StreamingTargetRadius` to gameplay sightlines. See [Performance and mobile](../engineering/performance-mobile.md#streaming-and-large-maps) for full streaming and SLIM details [S:rbx-docs-feature-guidance].
- **Use `ProceduralModel` for repeatable architecture** (stairs, fences, shelves) that regenerate cleanly when resized [S:rbx-docs-feature-guidance].
- **Clean up between rounds.** Destroy old map instances completely using [`Cleanup`](../../modules/Cleanup/Cleanup.luau), reuse repeated props with [`ObjectPool`](../../modules/ObjectPool/ObjectPool.luau), and check memory in the Developer Console (`F9`) after several map regenerations.

## Testing procedural maps

- **Fuzz-test 1,000 seeds outside Studio.** Run your abstract generator across 1,000 seeds in a unit test and assert that every single seed passes reachability and budget checks.
- **Keep a list of "golden seeds."** Whenever a specific seed causes overlapping rooms or an impossible jump, save that seed number in your test suite so the bug can never sneak back in.
- **Inspect 10 seeds from above.** Take top-down Studio screenshots of 10 fixed seeds before and after generator tweaks so you can spot clumping, dead gaps, or obvious repetition with your own eyes.
