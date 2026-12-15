---
title: Verification and evidence policy
status: NAVIGATION
updated: 2026-12-15
---

# Verification and evidence

Documentation and code in this repository are honest about what has actually been checked. A passing formatter or linter does not mean a system works in a multiplayer Roblox game on a phone.

## Verification labels

| Label | Meaning | Minimum evidence required |
|---|---|---|
| `DOCUMENTED` | Explanation, API names, or platform rules checked against official documentation | Primary source cited (`[S:id]`), links valid, terminology checked |
| `RESEARCHED` | Supported by credible external evidence (source code, dated data report, reputable press, multiple independent developers) | Dated `[S:id]` citation; numbers labeled as measured/reported snapshots, not permanent facts |
| `EXPERIMENTAL` | Useful code, tutorial, or design guidance that has not met the full verification bar | Static checks pass where code exists; known limitations stated plainly |
| `TESTED` | Behavior was actually executed in the claimed Roblox Studio environment | Exact test scope, environment, date, and observations recorded beside the claim (`Test: ...`) |
| `OUTDATED` | Known to conflict with current Roblox platform or tooling behavior | Reason noted and replacement linked |

> Note: `DOCUMENTED`, `EXPERIMENTAL`, `TESTED`, and `OUTDATED` are the core four verification states. `RESEARCHED` is retained for dated market and community evidence so external reports are never confused with official Roblox documentation (`DOCUMENTED`) or our own Studio tests (`TESTED`).

## Documentation maturity vs. code verification

Genre catalogue entries use separate **documentation maturity** labels (`Guide`, `Outline`, `Planned`). Those describe how complete the written guide is—**not** whether code or gameplay has been tested in Studio.

## Separating test evidence for modules and examples

A single badge hides too much. For every reusable module (`modules/`) and runnable example (`examples/`), we track evidence separately in the canonical machine-readable record [`research/verification.toml`](../../research/verification.toml) and in the historical audit [`research/audits/2026-12-13-independent-audit.md`](../../research/audits/2026-12-13-independent-audit.md#module-verification-matrix):

- **Formatting:** StyLua (`stylua --check`)
- **Linting:** Selene (`selene`)
- **Static types:** strict `luau-lsp analyze` against pinned Roblox engine definitions
- **Unit tests:** Lune / Luau CLI pure-logic specs (`tests/run.luau`)
- **Roblox Studio runtime:** single-client Play test in a disposable Studio place (`examples/star-lab/`)
- **Multiplayer testing:** two or more clients sharing a Studio server. The two runnable places have focused checks. Module-wide coverage remains open.
- **Physical mobile / gamepad / audio:** real device testing (currently **not verified**; Star Lab captures used Studio's phone emulator)

## Current repository snapshot (2026-12-14)

| Area | Status | What was actually checked | Still open |
|---|---|---|---|
| Platform APIs & limits | `DOCUMENTED` | Checked against Roblox/creator-docs (`f1ece7c`, 2026-12-12) | Monthly Roblox releases require ongoing re-checks |
| Market snapshot | `RESEARCHED` | Dated Nov–Dec 2026 third-party trackers & press coverage | Needs fresh cohort snapshot before choosing a commercial project |
| Reusable Luau modules (17) | `EXPERIMENTAL` | StyLua, Selene, strict `luau-lsp`, 93 tests in Lune and Luau CLI on 2026-12-15. The previous 89 ran in Studio | Multi-client contention, live DataStore/ProfileStore failure drills, physical phones, audio, gamepads |
| Star Lab (`examples/star-lab/`) | `EXPERIMENTAL` | Strict analysis with Rojo sourcemap on 2026-12-15. Earlier [two-client wallet check](../../examples/star-lab/README.md#two-client-check), Galaxy A06 and iPhone 17 Pro touch input | Physical hardware, live character controls, reconnects |
| Coin Rush lessons 2–7 | `EXPERIMENTAL` | Strict analysis and [Rojo build checks](../../scripts/build_lessons.py) on 2026-12-15 | Studio sessions, storage, rendering, device tests |
| Economy simulator | `EXPERIMENTAL` | [Python tests](../../examples/economy-simulator/test_progression.py) including cutoff waits and CSV parity | Real player paths |
| Beginner Coin Loop (`examples/beginner-coin-loop/`) | `TESTED` | Test: [two clients sharing a coin](../../examples/beginner-coin-loop/README.md#two-players-one-coin) and separate Galaxy A06 and iPhone 17 Pro emulator checks, 2026-12-14 | Physical phones, thumbstick input, manual paste, plugin sync |

## Recording a Studio result

Start `studio_single_client` in `research/verification.toml` with an ISO date, a space and the test details. Include the Studio version, device, action, expected result and observation. Keep multiplayer and device evidence separate. See the `beginner-coin-loop` entry for an example.

## Rules we enforce

- Never upgrade a module's status just because its README or comments improved.
- Never call a module "production-ready" because CI is green.
- Keep historical audits clearly labeled with their original commit SHA and date (see [`research/audits/`](../../research/audits/2026-12-13-independent-audit.md)).
- Full metadata, citation, and safety rules live in [Knowledge quality standards](standards.md).
