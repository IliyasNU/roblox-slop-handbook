---
title: Roadmap
status: NAVIGATION
updated: 2026-12-13
---

# Roadmap

Priorities follow market evidence ([market-analysis](market-analysis/README.md)) and the owner's plans
(*Catch a Storm!*, a possible drone or destruction arcade game, and a portfolio of about five small games).

## Status by phase

| Phase | Done in iteration 1 | Missing or unverified |
|---|---|---|
| 1. Foundation | Standards, source registry (58 sources), source audit, agent navigation, genre taxonomy, checks and CI | Video sources unread (3 of 3); CI never run |
| 2. Rapid production | Handbooks: simulators, tycoons, incremental, RNG/collection, brainrot, destruction. Game juice, UI/UX, assets, Blender, economy (with a working simulator), AI workflows | No Studio-tested examples, GIFs or screenshots; third-party AI asset tools not evaluated |
| 3. Broader genres | Taxonomy entries for 19 more genres and formats | Full handbooks: survival (next; 13.5% of players), horror, tower defense, obby, fighting, shooters, RPG, sandbox, racing |
| 4. Infrastructure | 17 modules, 13 specs, 12 skills, templates | **Luau toolchain never run** (format, lint, type check, unit tests); no Studio tests |
| 5. Commercial | Market snapshot, monetization policy and patterns, analytics and experiment guidance | Our own analytics; thumbnail experiments; the first case study |

## Next iteration, in priority order

1. **Run the Luau checks** (`rokit install`, then `./scripts/check-luau.sh`). Fix every failure. Record the results in
   [modules/README.md](modules/README.md). Remove `continue-on-error` from CI after the first green run.
2. **Studio test pass** for CameraShake, FloatingNumbers, AnimatedCounter, ButtonFeedback and `RemoteGuard.connect`, with
   GIF captures for [game-juice](game-juice/README.md). Promote modules to `TESTED` only with a written test.
3. **Read the three starting videos** (transcripts from a signed-in browser) and re-audit them
   ([research/queue.md](research/queue.md)).
4. **Survival and crafting handbook.** It is the second-largest genre by players.
5. **Catch a Storm! case study**, started from the [template](templates/case-study.md) as soon as a build is playable.
6. **Modules:** Inventory, QuestTracker, AudioManager (Audio API), PerformanceSettings (quality tiers), AnalyticsEvents
   (consistent event names), GridLayoutGenerator (seeded rooms with reachability checks), DestructionGrid (chunk
   destruction with seeded client debris).
7. **Skills:** roblox-horror-designer, roblox-world-builder, roblox-blender-artist, roblox-thumbnail-designer,
   roblox-tycoon-builder (if the simulator builder proves too broad).
8. **Evaluate** jest-roblox, Trove and Signal from RbxUtil against our runner and modules.
9. **Third-party AI asset tools:** verify current terms and output quality with the checklist in [assets](assets/README.md).
10. **Market refresh** in early January 2027, compared with December 2025 because of holiday seasonality.

## Open questions for the owner

- Confirm the MIT license for docs and code ([LICENSING.md](LICENSING.md)).
- Which game comes after *Catch a Storm!*? Its genre decides which Phase 3 handbook comes next.
- Should the handbook be public from the start, or private until the first case study?
