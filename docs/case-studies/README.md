---
title: Case studies
status: EXPERIMENTAL
updated: 2026-12-15
---

# Case studies

## Catch a Storm! — can you afford an upgrade after one catch?

**Build v5, 2026-12-15 · in development.** The first decision after a catch is whether
to upgrade the catcher or keep collecting. We checked the reward calculation before
designing a test with new players.

### What the build does

We inspected `StormServer` in a local archive and ran the extracted `Atlas` and
`FieldRules` modules in Lune with the Studio import replaced by a local binding.
A fresh save starts at level 1 with zero cash. The first upgrade costs 45.
These runs exclude passive ticks, paid modifiers, variants and collection milestones.

| First catch | Income value | Ordinary reward | Perfect reward | Cash left after upgrading on an ordinary catch |
|---|---:|---:|---:|---:|
| Whirlwind | 2 | 48 | 52 | 3 |
| Sunshower | 4 | 56 | 64 | 11 |

To reproduce the calculation, start with empty slots and no discoveries.
The ordinary reward is `40 + 4 × income` and a perfect catch pays `40 + 6 × income`.
Repeat Whirlwind with the returned slots and discovery flags. The ordinary reward
falls to **8**. The extra 40 is once per fresh profile. The base capture timer
in both first-catch cases is 1.78 seconds. That timer excludes finding a target and
starting the interaction. The private place and player data are outside this repository.

### Next playtest

Give a new player the objective “Unlock a stronger storm.” Stay silent until they
upgrade or stop. Record the first action after the reward and whether they can name
the upgrade price. If players have enough cash but miss the shop, test a clearer
upgrade cue before raising rewards. Compare against the same starting state.
The [economy simulator](../../examples/economy-simulator/README.md) uses a different economy.

| Evidence still missing | How to collect it |
|---|---|
| Development time and costs | Log hours, cash expenses and Robux separately for each build |
| Time to first reward and first upgrade | Measure from join to each server confirmation. Include exits before either step |
| Onboarding completion | Count first upgrades divided by fresh joins. Report the counts, build and date range |
| Session length and D1 | Report mean session duration and next-day return for a dated cohort once eligible |
| Mobile performance | Record device, orientation, graphics level and frame times during a capture |
| Failed experiments and useful handbook advice | Log each before/after build, observed failure, change and decision |

No retention, revenue or live playtest result is available here.
For another project, start with the [case study template](../contributing/templates/case-study.md).
