---
title: Star Lab visual and runtime checks
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rbx-comfort]
---

# Star Lab

Build a disposable place from this checkout. Use Python 3.12 and Rojo 7.7.1 on PATH.
Run `python scripts/build_playground.py` from the root, open `build/HandbookLab.rbxlx` in Studio and press Play.
The build replaces that local output. Keep edits in the source files. Never sync this DataModel into an experience.
No HTTP, DataStore, published ID, player character or uploaded assets are needed. The lab intentionally replicates
its library for test convenience. Keep the ledger, authorization and profile code server-side in a game.

[Server fixture](Audit.server.luau) · [Client scene](Lab.client.luau) · [Evidence and limitations](../../research/audits/2026-12-13-independent-audit.md)

## Reproduce the checks

1. Check the server output for `89 passed, 0 failed`. Two observer warnings, one cleanup warning and one pool
   destroy warning are deliberate. The [builder](../../scripts/build_playground.py) maps the CLI imports into
   temporary Studio copies. Inspect `workspace:GetAttribute("SpecsPassed")` and
   `LocalPlayer.PlayerGui.LabHUD:GetAttribute("ChecksPassed")` in their respective contexts. Both must be true.
   The server fixture also verifies `RemoteGuard.t.vector3()` rejects infinite-magnitude `Vector3` inputs, and
   the client probes scale ownership, instant reduced updates, `FloatingNumbers:GetActiveCount()` (12-spawn cap
   and post-destroy safety), and `CameraShake:Start()`/`:Stop()` + disabled shake.
2. Select Collect once. Expect 0 → 25. Let the spring settle. The next three spaced presses reach 100.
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
