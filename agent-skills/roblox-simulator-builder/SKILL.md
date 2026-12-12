---
name: roblox-simulator-builder
description: Build simulator-family Roblox games (simulator, tycoon, incremental, collection) from the handbook's architecture, config-driven content and standard modules, with server authority and juice. Use when implementing or extending a simulator, tycoon, idle or collection game.
---

# Roblox simulator builder

All paths are relative to the roblox-slop-handbook repository.

## Inputs

`DESIGN.md` (or a clear brief), the target scope (1, 3, 7, 14 or 30 days), and a game repository with Studio connected.

## Load

`genres/simulators/README.md` (and `tycoons`, `incremental` or `rng-collection` if relevant),
`engineering/architecture.md`, `engineering/networking-security.md`, `engineering/data-persistence.md`,
`game-juice/README.md`, `ui-ux/README.md`. Copy modules from `modules/`.

## Workflow

1. Set up the starter layout (`engineering/architecture.md#starter-layout`) and `Remotes.luau` (every remote created at start).
2. Put all content in config modules. Use `genres/simulators/example-config.luau` as the shape.
3. Server: CurrencyLedger (single writer) + DataSchema + ProfileStore; RemoteGuard on every remote;
   rewards computed on the server from validated intents.
4. Client: input → predicted juice (sound, particles) → request → server result → FloatingNumbers and AnimatedCounter.
5. Run the economy simulator on the config (`economy/README.md#simulate-before-you-ship`). Fix walls.
6. Add analytics: an onboarding funnel, and economy sources and sinks.
7. Test: MCP integration tests, a spam test, and a save and rejoin test, then screenshots on desktop and a phone view.

## Deliverable

A playable build at the agreed scope, committed in verified steps, plus a report that lists what was verified and what was not.

## Validation

The genre handbook's development and testing checklists, ticked with evidence.

## Common mistakes

- The client sends amounts. The server must compute them.
- Hard-coded prices in scripts.
- Effects created with `Instance.new` per reward instead of pools.
- Skipping the first-60-seconds plan.

## Done when

The checklists for the chosen scope pass, and the owner has played it.
