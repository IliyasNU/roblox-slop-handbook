---
title: Testing and quality assurance
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-studio-mcp, rbx-docs-feature-guidance, rbx-docs-performance, gh-ishsharm0-roblox-gamesmith, gh-syphodev-roblox-ai-skills]
---

# Testing and quality assurance

A game is not ready just because scripts compile or look right during a 30-second solo Play test. Good testing tells you what actually worked—and makes clear what you have **not** checked yet.

## Where to open Studio's built-in test tools

You do not need external scripts to catch most bugs in Roblox Studio:

- **Solo Play (`Home → Play` or `F5`):** quick sanity check for your own character and Output errors.
- **Local Server multiplayer (`Test → Clients and Servers → Local Server`, choose `2 Players`, click `Start`):** launches one Server window and two live Client windows side by side so you can test shared pickups, round joins, and disconnects.
- **Phone / tablet layouts (`Test → Device`):** previews screen sizes and notches (remember: the emulator checks layout and touch placement, **not** real phone FPS or memory [S:rbx-docs-performance]).
- **Regional policy states (`Test → Player Emulator`):** lets you test `PolicyService` flags such as paid random item restrictions without changing your real account.

## Testing layers

| Layer | What it catches | Tools |
|---|---|---|
| Unit | Pure logic bugs: curves, drop odds, state machines, validators, migrations | Minimal runner ([tests/](../../tests/README.md)) under the Luau CLI or **Lune** (a standalone terminal Luau runtime); `jest-roblox` is in the [research queue](../../research/queue.md) |
| Integration (in Studio) | Services working together in a live DataModel | Manual Play checks or Studio MCP (`start_stop_play`, `execute_luau`, `get_console_output`) [S:rbx-docs-studio-mcp] |
| Multiplayer | Ownership bugs, race conditions, late joins, remote spam | Studio's **Local Server** with 2–4 clients |
| Playtest (bots) | Impossible jumps, hidden difficulty walls, timing bugs | Scripted precise + mistake-making bots (found difficulty walls and timing bugs in a real Roblox project [S:gh-ishsharm0-roblox-gamesmith]) |
| Playtest (humans) | Confusing tutorials, dull pacing, unclear UI | 5 fresh testers with zero hints; watch their first 10 minutes |
| Device | Real FPS, frame spikes, memory leaks, thumb ergonomics | Physical phones (low-end Android/iOS) |
| Policy | Paid random items, trading, regional compliance | Studio's **Player Emulator** [S:rbx-docs-feature-guidance] |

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

- MicroProfiler captures (`Ctrl+Alt+F6`) of your busiest scene on your weakest target device. Record frame time and worst spikes.
- **30-minute soak test** (leaving the game running under steady activity for 30 minutes): watch `InstanceCount` and memory in the Developer Console (`F9`) for steady upward drift [S:rbx-docs-performance].
- Test each quality tier, and verify that Low actually lowers draw calls and particles.

## UI and accessibility

- Every screen on phone (portrait and landscape where supported), tablet, desktop and console.
- Gamepad-only and touch-only passes through every screen.
- Reduced motion on: no shake, no FOV kicks, fades instead of motion.
- Largest text size: no clipped labels on primary screens.

## Regression

- Keep a short smoke-test routine (join, perform the main action, buy one upgrade, save, rejoin) and run it before every publish.
- Keep **"golden seeds"**—saved random seed numbers that once triggered a procedural map or drop-table bug—and re-run them on every change.

## Release gates

Publish an update only when every applicable gate is green and your notes list anything you could not verify:

| Gate | Pass condition |
|---|---|
| Unit tests | All pure-logic specs pass (for example via Lune, Luau CLI, or your project's check script) |
| Smoke test | Join, core loop, purchase, save, rejoin: all pass in a multi-client local server |
| Security | [Security checklist](networking-security.md#release-security-checklist) complete |
| Saves | Save and load checklist complete |
| Performance | Low-end device checklist ([performance-mobile](performance-mobile.md#low-end-device-checklist)) complete |
| UI | Phone, tablet, desktop, gamepad and touch passes done |
| Policy | PolicyService paths tested in Player Emulator; maturity questionnaire up to date |
| Analytics | Onboarding funnel and economy events fire (verified in the console or dashboard) |
| Human playtest | At least 5 people played the first 10 minutes. Notes recorded |
| Report | Verified, not verified, and assumptions listed ([AGENTS.md](../../AGENTS.md#report-uncertainty)) |
