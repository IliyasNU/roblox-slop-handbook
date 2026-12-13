---
title: Testing and quality assurance
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-studio-mcp, rbx-docs-feature-guidance, rbx-docs-performance, gh-ishsharm0-roblox-gamesmith, gh-syphodev-roblox-ai-skills]
---

# Testing and quality assurance

A game is not ready because an agent generated its scripts. It is ready when the checks below have been run and
their results written down, including what was **not** tested.

## Layers

| Layer | What | Tools |
|---|---|---|
| Unit | Pure logic: curves, odds, state machines, validators, migrations | Our minimal runner ([tests/](../../tests/README.md)) under the luau CLI or Lune; jest-roblox is in the [research queue](../../research/queue.md) |
| Integration (in Studio) | Services working together in a running server | Studio MCP: `start_stop_play`, `execute_luau` in the Server data model, `get_console_output` [S:rbx-docs-studio-mcp] |
| Multiplayer | Several clients, ownership, replication, spam | Studio's local server with multiple clients; scripted test clients |
| Playtest (bots) | Can it be finished? Where is it unfair? | A precise bot and a human-like bot that makes mistakes found a difficulty wall, a luck-only hazard and a timing bug in one audited project [S:gh-ishsharm0-roblox-gamesmith] |
| Playtest (humans) | Is it fun? Do they come back? | 5 people, no instructions, record the first 10 minutes |
| Device | Frame rate, memory, touch, layouts | Real phones. The device emulator checks layout only [S:rbx-docs-performance] |
| Policy | Paid random items, trading, regional rules | Studio's Player Emulator for policy states [S:rbx-docs-feature-guidance] |

## Unit testing

- Keep game logic in pure modules (no Instances) so it can run outside Roblox. Every module in
  [modules/](../../modules/README.md) with logic has a spec in [tests/](../../tests/README.md).
- Test edge cases agents miss: NaN and infinity inputs, empty tables, max levels, exact suffix boundaries,
  seeded randomness that matches the displayed odds.

## Integration testing through the Studio MCP

A repeatable agent loop [S:rbx-docs-studio-mcp]:

1. `start_stop_play` to start a play session.
2. `execute_luau` in the Server data model: call the service under test, assert the results, print `PASS` or `FAIL` lines.
3. `get_console_output` and parse the `PASS`/`FAIL` lines. Any error output fails the run.
4. `screen_capture` for visual checks, which the agent must actually look at.
5. `start_stop_play` to stop.

The MCP also offers a `subagent` tool with a `playtest` type, and simulated keyboard, mouse and character
navigation for scripted play [S:rbx-docs-studio-mcp].

## Multiplayer

- Run a local server with 2 to 4 clients for every networked feature.
- Spam test: one client fires each remote at 10× the expected rate. Expect rejections and no gains.
- Join-order test: a client joins mid-round, mid-trade or mid-event. Expect correct state.
- Leave tests: a player leaves during a trade, a purchase or a save. Expect no duplication and no loss.
- Network conditions: test under simulated latency and packet loss if your Studio provides a network simulator skill
  (listed among Roblox-authored MCP skills in December 2026 [S:gh-syphodev-roblox-ai-skills]).

## Save and load

- [ ] Fresh player: defaults present.
- [ ] Returning player with **old-version data**: migration produces a valid current save (keep fixtures of old saves).
- [ ] Session lock: the same player joining a second server cannot load the profile twice.
- [ ] Server shutdown mid-session (`BindToClose`): data saved.
- [ ] Data store failures: with API access disabled or calls failing, the game informs the player and does not wipe data.
- [ ] Purchases: a receipt processed twice grants once.

## Economy

- Run the [progression simulator](../game-design/economy.md#simulate-before-you-ship) on every balance change.
- Unit-test the formulas against brute force (bulk-buy cost equals the sum of single purchases).
- After launch, compare funnel data with the simulation, and fix whichever is wrong.

## Performance

- MicroProfiler captures of the busiest scene on the weakest target device. Record frame time and its spikes.
- 30-minute soak: watch InstanceCount and memory for growth [S:rbx-docs-performance].
- Test each quality tier, and check that low actually reduces load.

## UI and accessibility

- Every screen on phone (portrait and landscape where supported), tablet, desktop and console.
- Gamepad-only and touch-only passes through every screen.
- Reduced motion on: no shake, no FOV kicks, fades instead of motion.
- Largest text size: no clipped labels on primary screens.

## Regression

- Keep a smoke-test script (join, do the core action, buy, save, rejoin) and run it before every publish.
- Keep "golden seeds" for procedural generation and saves that once broke something.

## Release gates

A build may be published only when every gate is green and the report lists anything not covered.

| Gate | Pass condition |
|---|---|
| Unit tests | All pass (`./scripts/check-luau.sh` in the game repository) |
| Smoke test | Join, core loop, purchase, save, rejoin: all pass in a multi-client local server |
| Security | [Security checklist](networking-security.md#release-security-checklist) complete |
| Saves | Save and load checklist complete |
| Performance | Low-end device checklist ([performance-mobile](performance-mobile.md#low-end-device-checklist)) complete |
| UI | Phone, tablet, desktop, gamepad and touch passes done |
| Policy | PolicyService paths tested in Player Emulator; maturity questionnaire up to date |
| Analytics | Onboarding funnel and economy events fire (verified in the console or dashboard) |
| Human playtest | At least 5 people played the first 10 minutes. Notes recorded |
| Report | Verified, not verified, and assumptions listed ([AGENTS.md](../../AGENTS.md#report-uncertainty)) |
