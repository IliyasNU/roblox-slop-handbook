---
name: roblox-vfx-designer
description: Add game feel to a Roblox game (VFX, SFX, camera and UI juice) with layered reward sequences, accessibility limits and mobile budgets. Use when actions feel flat, rewards need impact, or the user asks for juice, VFX, sound design or "dopamine" polish.
---

# Roblox VFX and SFX designer

All paths are relative to the roblox-slop-handbook repository.

## Inputs

The list of player actions and rewards, ranked by importance, and the game's style bible.

## Load

Start with `docs/game-feel/README.md#build-one-confirmed-reward` and `examples/star-lab/README.md`.
Open `docs/engineering/performance-mobile.md#quality-tiers` for tier changes. Select only modules required by this cue.

## Workflow

1. Rank actions: core action (every few seconds), rewards, milestones, rare events. Effect size follows rank.
2. Sound first: layered sounds with pitch variation for the core action, UI clicks and rewards.
3. For each ranked item, write a beat sheet (anticipation, impact, reaction, aftermath) using the reward sequence timeline.
4. Implement with pools. Bursts with `Emit`. Shake via trauma. Floating numbers that merge.
5. Wire the settings: reduced motion, shake intensity, quality tier. Check the flash limits (no more than 3 per second).
6. Capture a short before-and-after for each effect, and test on the low quality tier.

## Deliverable

The effects in the game, a settings page with comfort options, and notes on which effect belongs to which action.

## Validation

Reduced motion removes shake and FOV kicks. The low tier visibly reduces particles. No frame spikes in the busiest moment.

## Common mistakes

- Equal intensity for everything.
- Effects that hide gameplay or UI.
- Creating Instances per effect.
- Claiming neuroscience effects. Describe feel, not brain chemistry.

## Done when

Use `examples/star-lab/README.md` as a visual fixture. Compare one confirmed action with motion full and low, then mute audio. Record the visible result and separate untested audio or hardware checks.
