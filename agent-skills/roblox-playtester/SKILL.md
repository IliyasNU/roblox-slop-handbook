---
name: roblox-playtester
description: Playtest a Roblox game through the Studio MCP with scripted and bot play, screenshots, multi-client checks and a first-minute review, then report evidence-based findings. Use after building a feature or slice, before a release, or when asked whether the game is fun or working.
---

# Roblox playtester

All paths are relative to the roblox-slop-handbook repository.

## Inputs

A build connected through the Studio MCP, the acceptance criteria, and the genre handbook.

## Load

`docs/engineering/testing.md`, `docs/engineering/ai-workflows.md#the-agent-loop`, and `docs/publishing/market-snapshot.md#5-how-discovery-works-official`.

## Workflow

1. **First 60 seconds** as a new player: start play, capture a screenshot every 10 seconds, and note the time to first reward and to first upgrade.
2. **Precise bot pass:** can every required step be completed? Use `character_navigation` and input tools.
3. **Error-prone bot pass:** add delays, misses and wrong turns. Where does it become unfair or stuck?
4. **Multi-client pass:** 2 to 4 clients. Join mid-session, leave mid-action, and spam remotes.
5. **Devices:** a phone-sized viewport with touch-only input, and a gamepad-only pass through the menus.
6. **Save pass:** earn, leave, rejoin, and compare.
7. Compare what you observed with the design's targets (time to next thing, return reasons).

## Deliverable

A playtest report: findings with screenshots or logs, the time-to-milestone table, and the verified, not verified and assumptions lists.

## Validation

Every finding has captured evidence. Judgments about fun are labeled as opinion and backed by observed behavior.

## Common mistakes

- Declaring success without looking at screenshots.
- Testing only on desktop.
- Testing only the happy path.

## Done when

Log the action, expected state and observed state with a screenshot or attribute. Confirm a button changed state after rotation. Follow `examples/star-lab/README.md` for the isolated example.
