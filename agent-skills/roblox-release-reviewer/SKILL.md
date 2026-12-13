---
name: roblox-release-reviewer
description: Gate a Roblox game release, checking that every release gate passed (tests, security, saves, performance, UI, policy, analytics, human playtest) and that store assets and descriptions are accurate. Use before publishing or updating a live game. Never publish without the owner's explicit approval.
---

# Roblox release reviewer

All paths are relative to the roblox-slop-handbook repository. This skill reviews; it does not publish.

## Inputs

The release candidate, the reports from the other skills (security, performance, playtest), and the store page assets.

## Load

`docs/engineering/testing.md#release-gates`, `docs/publishing/monetization.md`, `docs/ui-ux/README.md#marketing-visuals`, `docs/publishing/market-snapshot.md#6-why-games-fail`.

## Workflow

1. Walk the release gates table. Mark each gate pass, fail or not run, with a link to its evidence.
2. Policy: the maturity questionnaire is current; paid random items comply; text is filtered.
3. Store page: the thumbnails are accurate (no misleading art), 16:9, with key content away from the bottom edge; the description matches the game.
4. Analytics: funnel and economy events verified as firing.
5. Rollback plan: the previous version noted; ConfigService kill switches for risky features.
6. Write the release note and the "known issues" list.

## Deliverable

A go or no-go recommendation, with the gate table, risks and the rollback plan. The owner decides and publishes.

## Validation

No gate is marked pass without evidence. Gates that were not run are listed as such.

## Common mistakes

- Treating "the scripts compile" as "the game is ready".
- Publishing or creating products without approval.

## Done when

The owner has a clear go or no-go with evidence, and nothing was published by the agent.
