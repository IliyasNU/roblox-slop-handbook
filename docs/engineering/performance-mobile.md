---
title: Performance and mobile optimization
status: RESEARCHED
updated: 2026-12-13
sources: [android-pacing, rbx-docs-performance, rbx-docs-feature-guidance, rbx-docs-highlight, rbx-docs-mesh-specs, rbx-docs-luau-runtime, rbx-docs-unreliable-remote, rbx-creator-docs]
---

# Performance and mobile optimization

Treat mobile as the primary target from the first prototype. Studio runs on a powerful machine. The device
emulator checks layout and controls but **not** memory or frame rate, so test on real low-end hardware
[S:rbx-docs-performance].

## Quality tiers

Define three tiers and route every effect through them. The client picks a tier from the player's graphics
quality (`UserGameSettings.SavedQualityLevel` or `GraphicsQualityLevel`, read through `UserSettings()`
[S:rbx-creator-docs]) and from an in-game setting, which always wins.

| Budget (starting points, `EXPERIMENTAL`) | Low | Medium | High |
|---|---|---|---|
| Particle burst multiplier | 0.3 | 0.6 | 1.0 |
| Max simultaneous floating numbers | 6 | 10 | 16 |
| Cosmetic debris pieces alive | 60 | 120 | 200 |
| Ambient particle emitters near the camera | 2 | 5 | 10 |
| Shadows on small props | off | off | on |
| Post-processing (bloom, depth of field) | off | bloom only | all |

Measure on your own devices and replace these numbers. Record the measurements in a case study.

## Rendering

- **Draw calls** dominate. The engine instances identical meshes (same `MeshContent`, with identical
  `SurfaceAppearance` or texture, or the same material) into one draw call. Importing a whole scene as one file
  often breaks this, so import single assets and duplicate them in Studio [S:rbx-docs-performance].
- Decals, textures and particles batch poorly. Changing `ParticleEmitter` properties at runtime can be very expensive
  [S:rbx-docs-performance]. Prefer `Emit` bursts on pre-configured emitters.
- Keep meshes under 20,000 triangles each [S:rbx-docs-mesh-specs], and much lower for repeated props.
- Turn off `CastShadow` on small props, and turn off `CanTouch` and `CanQuery` on decoration.
- `Highlight`: at most 255 slots per client, and instances with `Enabled = false` still consume a slot [S:rbx-docs-highlight]. Destroy unused highlights instead of permanently disabling them, and reserve them for focus only.
- Check with **Render Stats** (Shift+F2) for draw calls, and the MicroProfiler for frame time [S:rbx-docs-performance].

## Streaming and large maps

- `StreamingEnabled` is on by default for new places and cannot be set by scripts [S:rbx-docs-performance].
  Code must tolerate instances that are not loaded yet: use `WaitForChild` with timeouts, or event-driven loading.
- `Model.ModelStreamingMode`: `Atomic` for models that must arrive whole, `Persistent` for always-needed
  landmarks. Models default to `Nonatomic` [S:rbx-docs-performance].
- SLIM (beta) renders cheap stand-ins for distant static models and avatars, which avoids raising the streaming radius
  [S:rbx-docs-feature-guidance].

## Physics and debris

- Anchor everything that does not need to move. Unanchored parts cost physics time even when resting.
- Use simple collision (`CollisionFidelity` Box or Hull) for props. Precise collision only where players walk.
- **Cosmetic debris is client-side**, pooled and time-limited. The server sends one compact "break" event and
  each client simulates its own debris within its tier budget
  ([destruction](../genres/destruction/README.md#who-simulates-what)).
- Server-side loose parts need a hard cap, deliberate network ownership, and despawn timers.
- Server Authority mode changes where gameplay physics runs. Read its guidance before mixing it with custom
  physics [S:rbx-docs-feature-guidance].

## Scripts

- Profile before optimizing: MicroProfiler for frame spikes, the Script Profiler for hot functions.
- No per-frame `Instance.new`, `table.create` or closure creation in hot loops. Pool and reuse.
- One update loop for many objects beats many loops.
- `--!native` helps numeric-heavy server code and Android clients [S:rbx-docs-luau-runtime].
- Spread expensive work over frames (budget N items per `Heartbeat`) instead of doing it all at once.

## Memory and leaks

- **Players and characters are not destroyed automatically when a user leaves.** Connections to `Player`,
  `CharacterAdded` and character descendants leak unless you disconnect them [S:rbx-docs-performance].
- Remove per-player table entries on `PlayerRemoving`.
- A steadily growing **InstanceCount** in the Developer Console points to a leak [S:rbx-docs-performance].
- Use one [Cleanup](../../modules/Cleanup/Cleanup.luau) object per lifetime (player, round, screen, effect).

## Network

- Fewer, smaller events. Send ids instead of instances, numbers instead of strings, and diffs after the first snapshot.
- `UnreliableRemoteEvent` for frequent cosmetic updates, under 1,000 bytes [S:rbx-docs-unreliable-remote].
- Avoid replicating per-frame state of many moving parts. Send seeds and events, and simulate on clients.

## NPCs

- Simulate NPC brains at a low tick rate (2 to 10 Hz), and animate at full rate on clients.
- Pathfinding is expensive. Cache paths, recompute only when the target moves far, and stagger requests.
- Disable or simplify NPCs far from every player. Pool NPC models.

## Low-end device checklist

- [ ] 30+ FPS sustained on the weakest supported phone in the busiest scene
- [ ] No frame spike above about 50 ms during the main action
- [ ] Memory stable over a 30-minute session (no InstanceCount climb)
- [ ] Low quality tier visibly reduces effects
- [ ] Loading to playable in under about 10 s on a mid-range phone on mobile data

## Frame consistency trial

Use [the lab](../../examples/star-lab/README.md) as a controlled input case. Reproduce the same sequence on the
weakest supported device and separately in the busy game map. Warm up first. Log the device, graphics tier,
duration, p50/p95/p99 frame intervals, longest stall, peak live objects and idle count after cleanup.
Compare paired runs with effects on and off. Averages can hide uneven presentation [S:android-pacing].
The Android reference explains the principle. Luau does not install the native pacing library.
