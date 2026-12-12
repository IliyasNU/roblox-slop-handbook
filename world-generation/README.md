---
title: World design and procedural generation
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rbx-creator-docs, rbx-docs-feature-guidance]
---

# World design and procedural generation

Procedural generation lets agents produce many maps quickly, and the same speed produces repetitive or
unplayable maps. The fix is a pipeline that **generates an abstract layout, validates it, then builds it**, with
variation at several scales. APIs named here exist in the engine reference [S:rbx-creator-docs]. The patterns
are `EXPERIMENTAL` until they are tested in our games.

## The pipeline

```mermaid
flowchart LR
    S[Seed] --> L[Abstract layout<br/>grid or graph, no Instances]
    L --> V{Validate<br/>reachability, budgets, rules}
    V -- fail --> S2[Next seed or repair] --> L
    V -- pass --> B[Build<br/>clone prefabs, PivotTo]
    B --> D[Decorate<br/>weighted props, variation]
    D --> C[Check in engine<br/>raycasts, pathfinding, part count]
```

1. **Seed:** `local rng = Random.new(seed)`. Store the seed with the map. The same seed always gives the same map,
   so bugs reproduce, and a seed can be shared or replayed.
2. **Abstract layout first:** decide rooms, corridors and zones as data on a grid or graph. It is cheap to generate,
   cheap to validate, and easy to unit-test outside Roblox.
3. **Validate the abstract layout:** breadth-first search from spawn to every required room; minimum and maximum
   path length; no dead ends where they are not allowed; budget checks (room count, prop count).
4. **Build** from prefabs: clone room templates from ServerStorage and place them with `PVInstance:PivotTo`.
   Each template has named attachment "sockets" where doors connect.
5. **Decorate** with weighted props ([WeightedRandom](../modules/WeightedRandom/WeightedRandom.luau)).
6. **Engine checks:** spawn points have floor below them (`WorldRoot:Raycast`) and empty space around them
   (`WorldRoot:GetPartBoundsInBox`); NPC routes compute (`PathfindingService:CreatePath`, `Path:ComputeAsync`, `Path.Status`).

## Avoiding repetitive maps

Variation has to exist at three scales, or the map feels samey:

| Scale | Examples | Rule |
|---|---|---|
| Macro (layout) | branching vs linear, hub rooms, loops | Use 2 or 3 layout grammars, not one |
| Meso (rooms) | 15+ templates, each with 2 to 3 variants | Never the same template twice in a row; landmark rooms at fixed intervals |
| Micro (decor) | props, lighting color, decals, damage | Random rotation and scale within ranges; hue jitter within the palette |

Landmarks matter more than randomness: a big, unique room every N rooms gives players orientation and
gives screenshots a subject.

## Recipes

| Map type | Layout method | Notes |
|---|---|---|
| Dungeon or horror corridors | Room-and-door graph on a grid; rooms placed by random walk or by spanning tree with extra loops | Horror: mix tight corridors and open rooms; scripted scare rooms as special templates |
| Obby courses | A chain of stage modules with difficulty tags; choose by a difficulty curve, not uniformly | Validate jump distances with the character's jump metrics; checkpoint every stage |
| Islands | Noise-based height (`math.noise`) on a radial falloff; terrain fill per cell | Terrain writes are heavy, so generate once per server, not per player |
| Forests and scatter | Poisson-disk sampling (a minimum distance between trees) instead of uniform random | Uniform random clumps and leaves holes |
| Cities | A road grid with random subdivisions; buildings from modular facades | Keep street width consistent for vehicles |
| Arenas | Symmetric templates for fairness, with mirrored random decor | PvP needs fairness over variety |
| Biomes | Zone graph with biome per zone; transition pieces between biomes | One palette per biome ([assets](../assets/README.md#art-direction)) |

## Runtime concerns

- **Who generates:** the server, using the seed. Clients receive the built instances via replication. For huge maps, send the
  seed and let clients build cosmetic decor locally.
- **Streaming:** with StreamingEnabled, use `Model.ModelStreamingMode` (`Atomic` for rooms that must
  arrive whole, `Persistent` for always-needed landmarks) and size `Workspace.StreamingTargetRadius` to the
  gameplay. SLIM can show distant static models cheaply where it is available (beta) [S:rbx-docs-feature-guidance].
- **Repeatable builds** (stairs, fences, shelves) can be `ProceduralModel`s that regenerate when resized
  [S:rbx-docs-feature-guidance].
- **Memory:** destroy old maps completely between rounds ([Cleanup](../modules/Cleanup/Cleanup.luau)); pool
  repeated props; watch instance counts in the Developer Console.

## Testing procedural content

- Unit-test the abstract generator with many seeds (for example 1,000): every map must pass validation, and the
  distribution of room types must match the weights.
- Keep a list of "golden seeds" that once produced bugs, and test them on every change.
- Have an agent screenshot 10 random seeds from above and look for clumps, gaps and repetition. Use the same
  seeds every time so the screenshots can be compared.
