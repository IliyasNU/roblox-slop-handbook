---
name: roblox-performance-auditor
description: Find and fix Roblox performance and mobile problems (draw calls, part and particle budgets, physics debris, streaming, script hot paths, memory leaks, network traffic) with measurements. Use when a game lags, drops frames on phones, leaks memory, or before launch.
---

# Roblox performance and mobile auditor

All paths are relative to the roblox-slop-handbook repository.

## Inputs

A place to test, the target devices, and the busiest scene or moment in the game.

## Load

`docs/engineering/performance-mobile.md`, `docs/engineering/testing.md#performance`, and the genre handbook's
budgets (for example `docs/genres/destruction/README.md`).

## Workflow

1. Measure first: Render Stats (draw calls), the MicroProfiler (frame spikes), and InstanceCount over a
   30-minute soak. Note the device and the scene for each number.
2. Rendering: find meshes that break instancing (same model with different asset ids), shadows on small props,
   and excessive particles.
3. Physics: unanchored decoration, server-side debris, collision fidelity.
4. Scripts: per-frame allocations, one-connection-per-object loops, missing cleanup on `PlayerRemoving`.
5. Network: remote frequency and payload size; unreliable events over 1,000 bytes.
6. Introduce quality tiers if they are missing, and route effects through them.
7. Re-measure after each fix, and keep the before and after numbers.

## Deliverable

A performance report with measured numbers before and after, plus the fixes as commits.

## Validation

The low-end device checklist in `docs/engineering/performance-mobile.md` passes on a real device, or the report says it was not tested on hardware.

## Common mistakes

- Optimizing without measuring.
- Trusting the Studio device emulator for performance (it checks layout only).
- Reporting "should be faster" without numbers.

## Done when

Report scene, device, sample window and frame-time distribution against the target. Mark hardware validation pending if only Studio was available.
