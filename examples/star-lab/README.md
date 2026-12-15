---
title: Star Lab visual and runtime checks
status: EXPERIMENTAL
updated: 2026-12-15
sources: [rbx-comfort]
---

# Star Lab

Build a disposable place from this checkout. Use Python 3.12 and Rojo 7.7.1 on PATH.
Run `python scripts/build_playground.py` from the root, open `build/HandbookLab.rbxlx` in Studio and press Play.
The build replaces that local output. Keep edits in the source files. Never sync this DataModel into an experience.
No HTTP, DataStore, published ID, player character or uploaded assets are needed. The lab intentionally replicates
its library for test convenience. Keep the ledger, authorization and profile code server-side in a game.

[Server fixture](Audit.server.luau) · [Client scene](Lab.client.luau) · [Evidence and limitations](../../research/audits/2026-12-13-independent-audit.md)

The current [Luau check](../../scripts/check-luau.sh) analyzes both scripts with a Rojo sourcemap.
The four new pricing cases ran in Lune and Luau CLI. The earlier Studio observations below used the prior suite and HUD.

## Reproduce the checks

1. Check the server output for `93 passed, 0 failed`. Two observer warnings, one cleanup warning and one pool
   destroy warning are deliberate. The [builder](../../scripts/build_playground.py) maps the CLI imports into
   temporary Studio copies. Inspect `workspace:GetAttribute("SpecsPassed")` and
   `LocalPlayer.PlayerGui.LabHUD:GetAttribute("ChecksPassed")` in their respective contexts. Both must be true.
   The server fixture also verifies `RemoteGuard.t.vector3()` rejects infinite-magnitude `Vector3` inputs, and
   the client probes scale ownership, instant reduced updates, `FloatingNumbers:GetActiveCount()` (12-spawn cap
   and post-destroy safety), and `CameraShake:Start()`/`:Stop()` + disabled shake.
2. Select Collect once. Expect 0 → 25. Let the counter settle. The next three spaced presses reach 100.
   The fifth earns 30. Inspect `Balance` on LabHUD and wait for Total to converge. Look for a single pop per
   confirmation, a short radial burst and a legible delta. If a capture omits BillboardGui, inspect the Studio viewport.
3. Switch to low motion, collect again and observe the committed value immediately. No new travel, roll, spring
   impulse or burst should start. Wait for previous fades to finish. System reduced motion wins [S:rbx-comfort].
   Restart Play to reset the transient wallet. This fixture provides no durable purchases.
4. Rotate the phone emulator both ways. Read the balance and confirm the action still works, including after rotation.
   Check the attribute after pressing. A tool acknowledgement alone missed a portrait tap in this audit.
5. Repeat on actual hardware with a moving character before shipping. Measure frame times and live instance
   counts over repeated bursts and after idle. Compare with effects disabled. The lab disables `CharacterAutoLoads`
   so Roblox's default touch thumbstick and jump controls do not render in these captures; verify with a live
   character, audio mix, server contention and a production map.

## Two-client check

Use **Server & Clients** with two players. Wait for both HUDs to load and allow each counter to settle before comparing it with the `Balance` attribute. The first four collections per player each earn 25.

| Who collects | A | B |
|---|---:|---:|
| Neither | 0 | 0 |
| A | 25 | 0 |
| Both | 50 | 25 |
| B | 50 | 50 |

Test: December 14, 2026, Windows Studio 0.750.0.7502041. Two local clients sent the normal `Harvest` collection requests from a temporary test script. The server reported `SpecsPassed`. In the first run, one counter still displayed 24 when its confirmed balance was 25 at a 1.7-second sample. A repeat with six seconds between actions matched the table on both HUDs at every checkpoint. This tests separate wallets within one session. Disconnect recovery and sustained load remain open.

## Touch and rotation

<img src="screens/a06-collect.jpg" width="72%" alt="Galaxy A06 in landscape showing 25 stars after collecting with full motion">
<img src="screens/iphone-low-motion.jpg" width="22%" alt="iPhone 17 Pro in portrait showing 50 stars after collecting with low motion">

Test: December 14, 2026, Windows Studio 0.750.0.7502041. In one Play session, **Collect** on the Galaxy A06 landscape preset took the balance to 25. On the iPhone 17 Pro portrait preset, switch **Motion** to low and collect again. We saw 50. Back in iPhone landscape, the next collection reached 75 and low motion stayed on. The labels fit in all three layouts. These are emulated inputs and screen sizes. Hardware performance remains unknown.

**If an automated tap appears to do nothing**, read `LabHUD.Balance` (the attribute) or `Motion.Text` before retrying. A successful input command only means the tool sent the event. On this Studio build, some taps landed outside the button after rotation. Compare the touch position from `InputBegan` with the button bounds, allow for screen insets, then target the center again. Recalculate after each rotation. The corrected taps registered as processed touch events.

## Captured evidence

On a 750 × 323 landscape HUD, the counter and Motion button now have 85 pixels between them
at rest and a minimum observed gap of 66.4 during a reward. Start Play in landscape to exercise
the client check for simultaneous pulse and hover. Rotate to portrait, then back to landscape.

![Updated landscape HUD after one reward](screens/wide-pulse-safe.jpg)

The older images below were captured at `ec801b1`.
The desktop frames show separate runs of the action with different balances.

![Desktop reward during count-up and spark expansion](screens/pop.jpg)

[Reduced motion after settling](screens/low.jpg) · [Portrait after rotation](screens/tall.jpg)

The first landscape layout left 5.91 layout pixels between the controls, before strokes and hover animation.

![Original cramped layout](screens/landscape.jpg)

The `ec801b1` layout separated the buttons horizontally and left the object visible; the current `Lab.client.luau`
moves them out of the bottom-left thumbstick and bottom-right jump zones for live-character play.

![Wide phone layout captured at ec801b1](screens/wide.jpg)
