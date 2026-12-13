---
title: Roblox video workshops
status: RESEARCHED
updated: 2026-12-14
sources: [rbx-video-rain, rbx-video-devices, rbx-video-mcp, rbx-video-replication, rbx-video-geometry, rbx-video-discovery, rbx-video-input, rbx-video-lod]
---

# Watch one chapter, then try it in Studio

Start with [Beginner Coin Loop](../examples/beginner-coin-loop/README.md) or use a copy of your own place. Pick one question below. Follow the chapter link, try the exercise, and keep a screenshot or measurement of the result.

[First game](#first-game) · [Visuals](#visuals) · [Tools and release](#tools-and-release)

These are Roblox Creators videos. We checked chapter links against Creator Hub captions on December 14, 2026. We reviewed caption excerpts only. Each exercise is our own. Check API spelling in the written reference before copying code.

## First game

### Who owns the coin count?

[Watch from 0:42](https://www.youtube.com/watch?v=ougjxNrDvQo&t=42s) · [Official captions](https://create.roblox.com/docs/videos/how-client-server-architecture-works-on-roblox) · [Client and server](getting-started/client-and-server.md) [S:rbx-video-replication]

Find CoinService and CoinHud in Explorer. Predict which one awards the coin. Stop Play, disable the HUD, and check whether the server still increments Coins on the next run.

### One action on two devices

[Watch from 2:38](https://www.youtube.com/watch?v=Fg-Ksoa7b-s&t=158s) · [Official captions](https://create.roblox.com/docs/videos/how-the-input-action-system-works-on-roblox) · [UI and controls](ui-ux/README.md) [S:rbx-video-input]

Bind one action to a keyboard key and a touch button. Trigger each once. Verify the action cannot run while a modal menu is open.

## Visuals

### Rain that reads clearly

[Watch from 1:52](https://www.youtube.com/watch?v=awH9TlwM6d4&t=112s) · [Official captions](https://create.roblox.com/docs/videos/how-to-add-rain-to-roblox-games) · [Weather and feedback](game-feel/README.md) [S:rbx-video-rain]

Walk outdoors and then under a roof. Compare the silhouette of the coin in both shots. Check that rain stops indoors.

### Reusable building pieces

[Watch from 3:27](https://www.youtube.com/watch?v=gu1iPJmyMgA&t=207s) · [Official captions](https://create.roblox.com/docs/videos/how-procedural-models-work-on-roblox) · [World building](art/world-building.md) [S:rbx-video-geometry]

Build a short and a tall building from the same pieces. Walk a character through both entrances and check for gaps at the corners.

### What can disappear at a distance?

[Watch from 1:44](https://www.youtube.com/watch?v=Wwj8EkMWFhI&t=104s) · [Official captions](https://create.roblox.com/docs/videos/manage-level-of-detail-settings-on-roblox) · [Asset budgets](art/assets.md) [S:rbx-video-lod]

Place one landmark and one decorative prop on the route. Back away until the detail changes. Check that you can still pick the right path.

## Tools and release

### Connect Studio to an assistant

[Watch from 2:31](https://www.youtube.com/watch?v=v8r1d80DxOY&t=151s) · [Official captions](https://create.roblox.com/docs/videos/how-to-start-coding-with-ai-on-roblox-mcp) · [AI workflows](engineering/ai-workflows.md) [S:rbx-video-mcp]

Open a disposable place. Ask the agent to name the place and list the scripts without editing anything. Check its answer against Explorer before asking for a change.

### A hardware frame trace

[Watch from 3:29](https://www.youtube.com/watch?v=m6zSJpk6neU&t=209s) · [Official captions](https://create.roblox.com/docs/videos/hardware-testing-guide) · [Performance on phones](engineering/performance-mobile.md) [S:rbx-video-devices]

Repeat one pickup ten times on a phone. Save the slowest frame and a quiet frame from that same device. Record model, graphics level and build.

### Read a discovery change

[Watch from 8:37](https://www.youtube.com/watch?v=B3R1ybI3yzs&t=517s) · [Official captions](https://create.roblox.com/docs/videos/recommended-for-you-algorithm-q-a) · [Publishing](publishing/README.md) [S:rbx-video-discovery]

Write down the audience, date range and qualified play rate before changing a thumbnail. Compare equivalent windows and check whether players still reach the first reward.
