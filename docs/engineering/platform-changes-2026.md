---
title: Roblox platform changes (2025-2026)
status: DOCUMENTED
updated: 2026-12-13
sources: [rbx-prediction, aju-rollout, rbx-docs-feature-guidance, rbx-docs-raycast-params, rbx-docs-studio-mcp, rbx-docs-coding-harness, rbx-docs-require, rbx-docs-luau-intro, rbx-docs-configs, rbx-docs-monetization-2026, rbx-docs-highlight, rbx-docs-security, rbx-docs-luau-runtime, gh-ishsharm0-roblox-gamesmith, gh-blissdirective-roblox-game-design]
---

# Roblox platform changes (2025-2026)

Roblox ships engine changes every month. Older YouTube tutorials, DevForum posts, and AI training data often recommend APIs that have since been replaced or scheduled for removal. Check this page before starting a new system—it was verified against Roblox's feature guidance (updated 2026-12-10) [S:rbx-docs-feature-guidance] and the engine reference on 2026-12-13. **Re-check monthly.**

## New or replaced engine features

| Area | Now | Replaces | Status |
|---|---|---|---|
| Characters | **Avatar Joint Upgrade:** R15 joints become `AnimationConstraint`s. **Scheduled for 2027-02-18 across R15 experiences.** [S:aju-rollout] Code that finds Motor6Ds, writes `C0`/`C1` or moves rig attachments breaks. Pose via `joint.Transform` in a client `PreSimulation` handler; use `IKControl` for look-at; ragdoll deaths via `CharacterBreakJointsOnDeath = false` | Motor6D edits, Motor6D-to-BallSocket ragdolls | stable, 2026-12-01 |
| Movement | **Character Controller Library** (Luau, on `ControllerManager`), recommended for new games; custom abilities plug in | `WalkSpeed`/`JumpPower` hacks, `ChangeState` tricks, custom sprint scripts | stable, 2026-04-08 |
| Raycasting | **`RaycastParams.ExcludeInstances` and `IncludeInstances`** allow simultaneous mixed filtering (exclusions override inclusions; `IncludeInstances = nil` includes everything while `{}` includes nothing) [S:rbx-docs-raycast-params] | `FilterDescendantsInstances`, `FilterType`, `AddToFilter` | stable, 2026-04-07 |
| Networking | For predicted simulation, review Workspace `AuthorityMode`, `NextGenerationReplication`, `PlayerScriptsUseInputActionSystem`, deferred `SignalBehavior` and `UseFixedSimulation` together [S:rbx-prediction]. Keep purchases and irreversible grants outside replayable code. | Assuming that a physics setting validates gameplay requests | Check the current Studio build |
| Input | **Input Action System** (`InputContext`, `InputAction`, `InputBinding`). Default player scripts use it, and `ContextActionService` is being sunset | `ContextActionService:BindAction`, raw `InputBegan` for gameplay, per-device code | stable, 2026-06-11 |
| Input | **`UserInputService.PreferredInput`** (keyboard and mouse, gamepad, touch), which updates when the player switches | `TouchEnabled` and `LastInputType` checks | stable, 2025-10-14 |
| Audio | **Audio API**: `AudioPlayer` → `Wire` → `AudioEmitter` (3D) or `AudioDeviceOutput` (2D), plus effects | `Sound`, `SoundGroup` (not deprecated; keep working code) | stable, 2024-09-10 |
| Animation | **Animation Graphs**: one asset blends and switches clips; scripts call `AnimationTrack:SetParameter` | `AdjustWeight` blending, script state machines choosing tracks | stable, 2026-07-15 |
| Building | **Procedural Models**: `ProceduralModel` reruns a Generator module when resized or retuned | one-off part-placing loops | stable, 2026-05-18 |
| Streaming | **SLIM**: cloud-built LODs for streamed-out models and avatars | `StreamingMesh` LOD, a huge `StreamingTargetRadius` | beta, 2026-05-12 |
| Terrain | **Custom terrain materials** via `Terrain:SetMaterialSlot` (62 slots) | `SetMaterialColor` for one area | stable, 2026-10-22 |
| Camera | **Orthographic camera** (`Camera.ProjectionType`) | FOV 1 with a far camera | Studio beta only, not in published games |
| Social | **Party API**: `Player.PartyId`, `SocialService:GetPlayersByPartyId`. Teleport a party in one `TeleportAsync` | `TeleportPartyAsync` (deprecated) | stable, 2025-06-03 |
| Social | **Platform leaderboards**: Friends and Global tabs from one registered `OrderedDataStore` | custom global board UIs | stable, 2026-09-16 |
| Data | **User-ID keys for automated right-to-be-forgotten**: key per-player data as `"User_" .. UserId` and pass user IDs to `SetAsync`/`UpdateAsync` | keys from names or GUIDs | beta, 2026-04-10 |
| Safety | **Non-chat text** (signs, pet names) is filtered with `TextService` on the server, **at most one submission per player per minute** | unfiltered player text; `Chat:FilterStringForBroadcast` | stable, 2026-11-19 |
| Monetization | **Paid random items** need a `PolicyService` check and percentage odds before purchase | rarity tiers without odds; hard-coded country lists | stable, 2026-05-26 |

All rows: [S:rbx-docs-feature-guidance] unless cited otherwise.

## Tooling and workflow changes

| Change | Detail | Source |
|---|---|---|
| Built-in Studio MCP server | Tools to read, edit and search scripts, run Luau in Edit, Server or Client, play and stop, capture the screen, simulate input, generate meshes, materials, avatars and animations, insert assets, and manage places | [S:rbx-docs-studio-mcp] |
| Script Sync (beta) | Native folder sync between disk and Studio services, an alternative to Rojo for simple projects | [S:rbx-docs-coding-harness] |
| Ephemeral APIs | Engine methods for plugins and MCP tools that can change any release, are absent from the reference, and are uncallable from game scripts | [S:rbx-docs-luau-runtime] |
| Require by string | `require("./Module")` resolves from `script.Parent`; instance requires still work | [S:rbx-docs-require] |
| New Type Solver | Luau's rebuilt type inference, which needs fewer casts | [S:rbx-docs-luau-intro] |
| ConfigService | Live config values and A/B experiments without republishing | [S:rbx-docs-configs] |
| Native code generation | `--!native` and `@native`, server scripts and Android clients only | [S:rbx-docs-luau-runtime] |
| Asset sandboxing (beta) | `Sandboxed` models with explicit `Capabilities` contain third-party scripts | [S:rbx-docs-security] |
| Device Trust | `IntegrityService` trust levels to restrict or route players by device | [S:rbx-docs-security] |
| Creator Rewards | Replaced engagement-based (Premium) payouts on 2025-07-24 | [S:rbx-docs-monetization-2026] |

## Outdated advice to stop repeating

| Old advice | Status | Instead |
|---|---|---|
| `wait()`, `spawn()`, `delay()` | `OUTDATED` | `task.wait`, `task.spawn`, `task.defer`, `task.delay` |
| "Highlights are limited to 31" | `OUTDATED` | The engine reference states 255 slots per client (disabled `Highlight` instances still consume a slot) [S:rbx-docs-highlight] |
| `RaycastParams.FilterDescendantsInstances` / `AddToFilter` for new code | `OUTDATED` | `ExcludeInstances` and `IncludeInstances` [S:rbx-docs-raycast-params] |
| Knit as the default framework | `OUTDATED` | Knit is archived (reported 2026-11 [S:gh-ishsharm0-roblox-gamesmith]). Use plain modules ([architecture](architecture.md)) |
| Aftman as the toolchain manager | `OUTDATED` | Rokit (`rokit.toml`); Aftman projects still work [S:gh-blissdirective-roblox-game-design] |
| `Roblox/studio-rust-mcp-server` | `OUTDATED` | The built-in Studio MCP (the repository is reported archived [S:gh-ishsharm0-roblox-gamesmith]) |
| Engagement-based payouts | `OUTDATED` | Creator Rewards [S:rbx-docs-monetization-2026] |
| ContextActionService for new code | `OUTDATED` | Input Action System [S:rbx-docs-feature-guidance] |
| Choosing UI by `TouchEnabled` | `OUTDATED` | `PreferredInput` [S:rbx-docs-feature-guidance] |

## How to verify current engine APIs

1. Check this page first, then confirm against Roblox's official engine reference: browse `https://create.roblox.com/docs/reference/engine/llms.txt` (which indexes every class and maps deprecated APIs to replacements [S:rbx-docs-engine-llms-txt]) or append `.md` to any Creator Hub docs URL.
2. When Studio's built-in MCP server is connected, its `skill` tool serves Roblox-authored `rbx-*` skills, including docs search ([AI workflows](ai-workflows.md#roblox-authored-skills)).
3. When two sources disagree, the official engine reference wins. Update this page and log the change in [CHANGELOG.md](../../CHANGELOG.md).
