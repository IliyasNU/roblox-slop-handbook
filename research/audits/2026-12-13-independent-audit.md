---
title: Independent technical audit and validation record
status: RESEARCHED
updated: 2026-12-13
---

# Independent technical audit

**Decision on 2026-12-13 — suitable for supervised prototyping.** Start with the
[agent routes](../../AGENTS.md#fast-routes-for-a-concrete-task), copy only the necessary modules,
and [reproduce Star Lab](../../examples/star-lab/README.md). Hold production purchases, trading and any claims
of device performance until the integration gates below pass.

[Module evidence](#module-verification-matrix) · [Commands](#reproduction-and-results) ·
[Studio](#studio-observations) · [Sources](#research-integrity) · [Scores](#before-and-after)

## Executive summary

The initial 54 Lune cases passed with 16 strict type errors still present and a save example that
could never finish initialization. The first 15 new regressions all failed against the starting code.
The current 71 cases passed separately in Luau CLI, Lune and an isolated Studio server. The four
client-facing modules also ran in a real rendered scene. This materially improves confidence in
the primitives. No test here establishes monetization reliability, market fit or multiplayer correctness.

The baseline was a clean `main` at `70a4fb5aef87c478aad8a8199b91e736271b577f`.
The initial inventory covered 110 tracked files, 11 commits, 59 Markdown pages, 58 registry entries,
17 module implementations and the test, economy, automation and CI files. I reviewed the folder
structure, authored guidance, templates and historical status, traced each public module and sampled
external support for high-impact claims. Generated indexes and repetitive data were checked structurally.
I did not re-read every external document in the registry. All changes are local. No existing game
or production data was used.

### Strengths worth keeping

- Single-file modules with explicit client or server roles make selective imports practical. Injectable clocks and RNG enable deterministic tests.
- Five classification axes prevent a theme like brainrot from silently choosing architecture. Six deeper guides include scope cuts, configuration ideas or acceptance checks.
- The source registry separates access from confidence. The prior author recorded missing execution. Preserve this history in the initial audit and changelog.
- Existing coverage includes frequency, boundary and state tests. The simulator produces a reproducible economic trace. Neither measures player behavior.

## Findings by severity

Severity reflects potential impact in a consuming game. Findings describe local code and documentation.

| Priority | Evidence and effect | Disposition |
|---|---|---|
| Critical | CurrencyLedger notified observers inside the debit loop. An exception left a multi-currency purchase half committed. A negative ID window could keep eviction running indefinitely. | Validate config and stored balances, finish all debits before notification, isolate observer errors. Nested ApplyOnce calls now respect a per-wallet reservation. No arbitrary rollback. |
| Critical | The version 2 example omitted migration 2. DataSchema rejected it at startup. A throwing migration could leave nested input modified. Older readers also ignored the future-version flag. | Added an actual upgrade step, guarded session handling, version checks and copy-on-upgrade. [Example](../../docs/engineering/data-persistence.md) still needs a real ProfileStore integration test. |
| High | A failed enter callback wedged StateMachine. Pool creation could issue the same identity twice. A failed acquisition consumed capacity. Cleanup could subscribe after disposal. | Protected queue drain with a cycle limit, duplicate rejection, failed-object disposal, and pre-connect lifetime checks. Enter failures keep the selected state. |
| High | A stiff spring diverged, reaching about −2.17e101 in the regression. Buy Max could stop making numeric progress at high counts. Approximate assertions accepted NaN. | Adaptive bounded integration, bounded integer search and a finite comparison. Restrict game config well below numeric limits. |
| High | Ordinary odds could differ from a forced pity draw. Callers could mutate weights. An invalid guarantee reset the counter prematurely. | Snapshots, validated totals and shared eligibility for preview and roll. See [collection rules](../../docs/genres/rng-collection/README.md). Still check policy and offer freshness. |
| High | The original Luau job tolerated failures. Unpinned definitions could drift. A broken path initially obscured real errors. | Fail the job on errors, validate downloads, include the lab in lint and formatting, build a disposable place. Hosted execution pending. |
| Medium | Orphaned event subscription in RemoteGuard, stale manual shake, borrowed UI scales reset to one, merge style stale, and crowded landscape buttons. | Weak player keys, explicit cleanup and scale ownership, popup cap and token checks, measured layout change. GC behavior needs a soak test. |
| Medium | A backwards clock could refill tokens twice. Tests could be omitted from the manually maintained runner. Skill paths in inline code bypassed link checks. | Monotonic refill timestamp, spec registration check, skill Load paths and six explicit routing cases. |
| Low | Stale README and roadmap, misleading blanket API conventions, video placeholders and unverified schedule estimates. | Updated navigation and evidence, corrected source access, and kept time estimates as planning hypotheses. |

### Integration boundaries

- Treat the server as the only writer of balances and ownership. Leave the client to send intent and display confirmed results. A well-typed argument does not establish eligibility. Keep rule checks in the handler.
- Serialize changes to the same profile. Validate inventory capacity and catalog version before spending. Stage the grant, debit and operation ID together, then notify observers. Disallow yielding or reentrant writers in callbacks. A bounded in-memory duplicate window cannot guarantee durable fulfillment.
- Use [the receipt procedure](../../docs/engineering/data-persistence.md#purchases-and-receipts). Rehearse stale sessions, receipt redelivery, aborted saves, missing products, future schema versions, and server shutdown in an authorized test universe. No public transactions were attempted.
- For late joins, send a current round snapshot and revision. Ignore stale updates. Keep replayable prediction separate from permanent rewards. Review third-party model scripts, dependency ownership, licenses and required permissions before integration. No downloaded repository scripts were installed into Studio.

## Module verification matrix

Every row includes static review and a successful strict module analysis. **Both** means the relevant
spec ran in both Lune and Luau CLI. **Spec** means the same test logic ran on the Studio server with
imports adapted. **Scene** means the interactive fixture exercised that path. **Candidate** means
suitable for a bounded use after project integration tests. **Pilot** means keep it behind an integration
or product gate. **Hold** applies to the named high-risk use. No blanket production certification.

| Module | Review | Types | Unit | Studio | Visual evidence | Use, known limit and readiness |
|---|---|---|---|---|---|---|
| AnimatedCounter | Done | Pass | None | Client probe + scene | Count-up and low motion | HUD totals. Disconnect on disposal. Avoid fighting another scale controller. Pilot |
| ButtonFeedback | Done | Pass | None | Client probe + scene | Hover and press action | Menu controls. Gamepad, audio jitter and physical touch remain open. Pilot |
| CameraShake | Done | Pass | None | Manual Update + zero override | Offset sampled, low state seen | Scriptable camera. Default Start binding and comfort unmeasured. Pilot |
| Cleanup | Done | Pass | Both | Spec + scene | Indirect | Scoped connections. Call Destroy and test teardown when scripts unload. Candidate |
| Cooldowns | Done | Pass | Both | Spec | N/A | Server action timers. Explicitly remove keys on exit. Candidate |
| CurrencyLedger | Done | Pass | Both | Spec + scene | Confirmed balance | Soft currency under a single writer. No durable receipts or cross-wallet atomicity. Pilot, hold purchases |
| DataSchema | Done | Pass | Both | Spec + transient migration | N/A | Acyclic data. Reconciliation alone cannot validate field types. Pilot, hold live migration |
| FloatingNumbers | Done | Pass | None | Client cap + destroy + scene | +30 in native viewport | Pooled feedback. MCP stills can omit billboards. Check occlusion and merge keys. Pilot |
| NumberFormat | Done | Pass | Both | Spec | N/A | English display strings. Precision and locale are application choices. Candidate |
| ObjectPool | Done | Pass | Both | Spec + scene | Gold shard burst | Reusable effects. Own reset and destroy callbacks, profile peak counts. Candidate |
| ProgressionCurves | Done | Pass | Both | Spec + scene | Reward step observed | Bounded levels. Extreme powers overflow, agree on price rounding. Candidate |
| RateLimiter | Done | Pass | Both | Spec | N/A | Token budgets. Call Forget for old keys. RemoteGuard has a separate bucket. Candidate |
| RemoteGuard | Done | Pass | Both, validators | Spec + RemoteEvent | Accepted action | Request shape and pacing. One client only, no proof of business authorization. Pilot |
| Signal | Done | Pass | Both | Spec | N/A | Synchronous local notifications. Listener errors propagate. Candidate |
| Spring | Done | Pass | Both | Spec + scene | Stretch and recovery | Scalar animation. Very stiff configs cost extra substeps. Candidate |
| StateMachine | Done | Pass | Both | Spec | N/A | Round sequencing. Explicitly recover after callback errors, no side-effect rollback. Pilot |
| WeightedRandom | Done | Pass | Both | Spec | N/A | Server selection and next-roll preview. Validate catalog and policy separately. Pilot, hold paid rolls |

### Changes consumers should review

Invalid wallet or version data now raises instead of being silently repaired. Catch these failures before
enabling gameplay. Assign the returned migrated data. For a spring choose frequency in (0, 240] and
damping in [0, 10]. Buy Max caps the resulting level at 2^53 − 1. The counter jumps to the target
when motion is reduced. Use an outer scale for responsive layout. Disconnect a button before removing
its GUI. `OddsWithPity` returns eligible rows only and leaves the counter untouched.

## Reproduction and results

Windows, Python 3.12.14, Luau CLI 0.750, Lune 0.11.2, StyLua 2.6.0, Selene 0.33.0,
luau-lsp 1.70.1 and Rojo 7.7.1. Portable release binaries were checked against release metadata.
The Linux Rokit 1.2.0 archive hash and entry name were checked separately. The hosted workflow
and Linux executable were not run. The checks below use the repository root. `$py` was the absolute
path to the bundled Python executable. Outputs are excerpts with local user paths omitted.

```powershell
git status -sb
git log --oneline
& $py scripts/check.py
& $py tests/algorithm_ports.py
& $py examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2
lune run tests/run.luau
& 'C:/Program Files/Git/bin/bash.exe' scripts/check-luau.sh
```

| Baseline | Observed output |
|---|---|
| Documentation | Checked 59 pages and 58 sources, 0 errors, 0 warnings |
| Formatting, lint and types | StyLua diff. Selene 0 errors, 36 warnings, 0 parse errors. Initial path failure, then 16 TypeError diagnostics across AnimatedCounter, ButtonFeedback, Cleanup, FloatingNumbers and RemoteGuard |
| Lune | `54 passed, 0 failed` then `54 passed, 15 failed` after adding the first regressions |
| Python comparison | `numberformat mismatches: {}` and `maxAffordable mismatches: []`. Independent numeric checks only |
| Two-hour model | Two target gaps flagged. Longest gap 7.4 min before net_strength level 80. No human pacing evidence |

The native checkout contains Cyrillic characters. Luau CLI failed to resolve imports and the language
server reported a nonexistent path. A temporary ASCII drive alias to the **parent** directory fixed
both. Normal ASCII checkouts can skip this. Use a free drive only, and remove only a mapping you created.

```powershell
subst H: (Resolve-Path '..').Path
Push-Location H:\roblox-slop-handbook
try {
    luau tests/run.luau
    luau-lsp analyze --platform roblox --definitions '@roblox=build/globalTypes.d.luau' modules
    & 'C:/Program Files/Git/bin/bash.exe' scripts/check-luau.sh
} finally {
    Pop-Location
    subst H: /D
}
```

The snippet combines separate local runs. On a clean checkout run the shell script first to fetch
the pinned definitions. `stylua modules tests genres playground` was repeated until the diff cleared.
The script checks formatting and lint for those four directories, then types for the modules only and
runs Lune. The scene and tests are outside the strict type gate.

```text
71 passed, 0 failed
==> stylua (format check)
    ok
==> selene (lint)
Results:
0 errors
0 warnings
0 parse errors
    ok
==> luau-lsp analyze (strict, Roblox definitions)
    ok
==> unit tests (lune)
71 passed, 0 failed
    ok
All Luau checks passed.
```

Two observer failures and a Cleanup "boom" warning are deliberate test fixtures. The separate CLI run
returned the same count. The additional two cases cover exact-level saturation and the next guaranteed
draw. The suite includes 200,000 seeded ordinary rolls. It does not implement the genre guide's
million-roll release exercise.

```powershell
& $py scripts/build_playground.py
& $py scripts/build_sources.py
& $py scripts/check.py
```

```text
Built project to HandbookLab.rbxlx
Wrote SOURCES.md with 70 sources.
Checked 6 routes, 12 skills, 42 skill paths and 14 spec registrations.
Checked 61 pages and 70 sources: 0 errors, 0 warnings.
```

## Studio observations

**`TESTED` — Test: 2026-12-13, local PlaceId 0, HandbookAuditOnly marker, Studio Play with one client and server.**
The [builder](../../scripts/build_playground.py) produces a standalone local place. The initial empty isolation
fixture was separate. Only the marked lab was used for game execution. The first runs reported 70 cases.
After adding the preview test, I updated the lab's module and spec copies and re-ran Play.
The server reported `71 passed, 0 failed`. The client reported `ChecksPassed=true`. The final
rebuilt file also includes later header-only edits. The Studio device simulator was reset to default
after stopping Play. No game was published.

| Probe | Observation | Interpretation |
|---|---|---|
| One Collect press | Stars 0 → 25 | Input, validated request, server credit and HUD converged |
| Unknown lab action then six fast collect requests | Invalid action left 25. A rate rejection was observed and the total became 75 | Two requests accepted in this run. Exact burst counts depend on the time budget |
| Reward above 100 | 100 → 103 mid-animation, then 130. A later low-motion reward reached 160 | Numeric retargeting and increased step visible |
| Client lifecycle | Borrowed scale 0.75 restored, temporary scale removed, 12 spawns limited to 2 entries, folder removed | Bounded probe. No long-duration memory profile |
| Camera | Nonzero transient offset during collection. Zero-motion probe returned identity. Low mode settled at baseline | Manual camera path only. No claim about motion sickness or default camera |
| iPhone 17 Pro simulator | Landscape HUD 750 × 323, vertical gap 5.91 before, horizontal gap 225 after. Portrait 401 × 720, vertical gap 73.4 | Layout units inside the ScreenGui. No physical DPI or real device measurement |
| Input after rotation | MCP returned Success while the portrait total stayed 0. A direct viewport click then changed it to 25 | Verify state even when an input tool reports success |
| Screenshot fidelity | An inactive window first produced a HUD-only capture. Focusing Studio restored the scene. The native viewport showed +30 even when a capture omitted BillboardGui | Inspect the actual window before diagnosing a missing effect |

[Original desktop burst](../../examples/star-lab/screens/pop.jpg) · [Low motion](../../examples/star-lab/screens/low.jpg) ·
[Landscape before](../../examples/star-lab/screens/landscape.jpg) · [After](../../examples/star-lab/screens/wide.jpg) · [Portrait](../../examples/star-lab/screens/tall.jpg)

![Star Lab at the revised landscape breakpoint](../../examples/star-lab/screens/wide.jpg)

### Visual quality and game feel

The effect communicates success. The strongest cues are the immediate local press, the server-confirmed
gold delta, and the stable balance. The prop is deliberately simple. Bright cyan faces can flatten into
one silhouette. The ring, sparks and digits compete at peak brightness. For a shipped version reduce
ring brightness first and retest delta contrast over bright and dark targets. Avoid adding a second
camera impulse to compensate for a weak silhouette. This scene does not establish parity with a polished
simulator, smoothness on low-end hardware or an increase in retention.

| Technique | Evidence | Next acceptance gate |
|---|---|---|
| Shake, spring, squash/stretch, counter, button and floating delta | Original interactive scene and spot observations | Compare with motion disabled, real touch, supported languages and gameplay HUD present |
| FOV punch, hit stop, transitions, milestone reveals | Prose and [isolated trial suggestions](../../docs/game-feel/README.md#build-one-confirmed-reward) | Interrupt halfway, restore camera and allow input. Skip motion on request |
| Particles, trails, beams, shockwaves, environment and destruction | Star field and pooled parts in the scene. Other effects remain design guidance | Test overlapping effects, trail reset and peak transparency cost in a moving scene |
| Layered SFX, pitch variation and audio synchronization | Code path and written guidance only. No sound assets were selected | Verify content rights, playback, timing and voice cap with audio captured on device |

The [UI review](../../docs/ui-ux/README.md#a-simulator-screen-review) separates destinations and currency from
shop and collection controls in two external references [S:garden-ui] [S:egg-ui]. This is a comparison
of published guides and captions. No proprietary layouts or artwork were copied. A mobile postmortem
supports testing missed taps [S:cube-up]. Shop, upgrade and inventory states have explicit rejection
criteria, but only the reward HUD exists in this demo. Frame pacing guidance [S:android-pacing] does
not establish a Roblox benchmark.

## Research integrity

I verified the four Git repositories independently through public Git, examined file trees, terms,
instructions and representative implementations. Examples of inspection commands include `git ls-remote`,
`git rev-parse HEAD`, `git ls-files` and `git show FETCH_HEAD:<path>` on the updated building skill.
The original [source audit](2026-12-initial-source-audit.md) remains historical.
No external skill bundle, game framework or vendor module was copied into the handbook.

| Independent sample | Transferable result | License and qualification |
|---|---|---|
| [SyphoDev](https://github.com/SyphoDev-yt/roblox-ai-skills/tree/cf6891a952c9dff7c6d102fc4fcedac8947bb90c) [S:gh-syphodev-roblox-ai-skills] | `skills/roblox-sfx/SKILL.md` separates load readiness and duration. Gate playback on actual asset availability. A generated scaffold is insufficient runtime evidence. | Custom LICENSE.txt permits own commercial projects, forbids resale of the skills and requires [channel credit](https://www.youtube.com/@SyphoDev) on free redistribution. Third-party terms separate |
| [jestermaxdelta](https://github.com/jestermaxdelta/roblox-building-skill/tree/5c3d8e658a1685cdd90788e308660f4914cff811) [S:gh-jestermaxdelta-roblox-building-skill] | Updated beyond a5f58ef. `scripts/check_routes.py`, `test_routes.py` and device checks suggest testing navigation and layout separately. Added independent validation for this repository | No general license located. The specific JoCoding MIT file under scripts/ui does not license the whole project |
| [BlissDirective](https://github.com/BlissDirective/Roblox-Game-Design/tree/d1b82b7401dcde98cd214230c84bc7d97fc8bce0) [S:gh-blissdirective-roblox-game-design] | `src/server/Modules/FTUE/FTUEService.luau` favors observable progression. Test onboarding through the confirmed first action. Treat genre revenue estimates as leads | MIT. No framework import or income inference |
| [Gamesmith](https://github.com/ishsharm0/roblox-gamesmith/tree/8a1412a9f25b8dceec4f063cd0074bc2f6fa8e6a) [S:gh-ishsharm0-roblox-gamesmith] | `templates/project/scenarios/smoke.luau` checks state with deadlines. Lab attributes expose server and client success independently of a screenshot | MIT plus NOTICE. Sampled source, no execution of its toolchain |

**Disagreements resolved.** Keep external frameworks optional. The handbook benefits from small
dependency-free modules for prototypes more than from another mandatory scaffold. Use the platform's
actual simulation prerequisites [S:rbx-prediction] and treat the R15 transition as scheduled [S:aju-rollout].
A generic feature summary did not justify the prior assertion that one switch eliminates movement checks.
Ordinary weight math cannot represent forced eligibility [S:rbx-effective-odds]. A finite recent-ID list
cannot prove a persisted grant [S:rbx-receipts] [S:profile-api].

**Video access.** Public page metadata and descriptions were accessible. Caption retrieval did not yield
usable transcripts. Neither the videos nor their results were independently viewed or reproduced.
The registry records metadata-only access, no verified timestamps and no inferred redistribution rights.

| Video | Public metadata | Permitted inference |
|---|---|---|
| [Sanji Nai-Chien](https://www.youtube.com/watch?v=fDZ8GX4aGzc) [S:yt-fdz8gx4agzc] | 2026-12-10, AI game earnings claim, sponsor mention | Existence and subject. No revenue or turnaround evidence |
| [tef](https://www.youtube.com/watch?v=OfObWnrucRY) [S:yt-ofobwnrucry] | 2026-10-22, process and playtests in chapter descriptions | Workflow lead only |
| [Tap](https://www.youtube.com/watch?v=KoGT6LokHBE) [S:yt-kogt6lokhbe] | 2026-11-08, large-session game and Robux claim | No concurrency, net income or causal evidence |

The registry grew from 58 to 70 entries. Creator Hub and DevForum support specific platform
claims. Blender's [UV guidance](../../docs/art/blender.md#one-reusable-mesh-check) [S:blender-uv] informs a
sample-first asset workflow. Reddit feedback discussion [S:feedback-thread] is anecdotal. Secondary guides,
third-party market estimates, publisher claims and search excerpts are insufficient evidence of commercial
viability. No fabricated API was established in the compiled modules. A clean internal link check does
not guarantee external URL availability. The remaining market figures and all external terms need
periodic primary-source review.

## Documentation and agent usability

**Routing test.** I followed the six [fast routes](../../AGENTS.md#fast-routes-for-a-concrete-task) as
hypothetical implementations and checked their targets mechanically. This tests retrieval and coverage.
It does not simulate another model independently building each game.

| Task | What a builder can do now | Gap at the next decision |
|---|---|---|
| Weather collector | Adapt the sample config and verify one earn, capacity and sale cycle | No inventory transaction fixture |
| Co-op horror | Choose a room graph and round states | No executable disconnect or shared room recovery example |
| Destruction sandbox | Separate seed and structural state from capped decorative debris | Networked rebuild and device budgets remain unmeasured |
| Multiplayer arena | Locate the taxonomy and plan round reset and late join | No two-client scoreboard or latency trace |
| Factory tycoon | Trace ownership, build order, offline balances and persistence | Concurrent plot claims need a two-client test |
| Simulator polish | Run a complete feedback and orientation example | Full menu stack, localization and sound integration missing |

All 12 skills have identifiable inputs, loading instructions, workflow, deliverable, validation and
completion sections. The checker now resolves 42 explicit paths under Load, including anchors, and
verifies one registration per spec. It deliberately ignores output filenames in target game repositories.
The Markdown can be read directly by Codex, Claude Code and Gemini CLI. No cross-agent installation
or model quality comparison was executed.

| Skill | Assessment and action |
|---|---|
| Economy balancer | Real simulator available. Replaced vague agreement with a measured wait and explicit evidence gap |
| Game designer | Useful scope contract. Still needs owner priorities and a definition of the prototype budget |
| Handbook researcher | Registry and checker make the workflow executable. Preserve partial access when playback fails |
| Market researcher | Good confidence labels. Refresh external cohorts before choosing a genre |
| Performance auditor | Require device, sample duration and frame distribution. Keep a missing hardware run visible |
| Playtester | Confirm state after actions. An input acknowledgement missed the portrait control |
| Project auditor | Severity and location are actionable. Broad first pass can consume excess context |
| Release reviewer | Evidence gate and no-publish boundary are useful. No live release drill performed |
| Security reviewer | Narrowed to authorized deterministic local checks and explicit unobserved paths |
| Simulator builder | Load a single host loop first. Trace balances and distinguish human sign-off from automation |
| UI designer | Added safe-area, rotation and observable input checks. Gamepad evidence still required |
| VFX designer | Replaced indiscriminate module copying with one cue, a mobile tier and separate audio evidence |

## Genre coverage

Keep the taxonomy. Core activity, progression, theme, social structure and modifiers answer
different implementation questions. Count brainrot as a theme on a host loop. Idle accumulation,
RNG and destruction can either define the loop or modify it. A player count alone describes no loop.

| Guide | Useful production detail | Missing evidence or revision |
|---|---|---|
| Simulator | Config and first earn/sell/upgrade sequence | Exercise full-bag and duplicate claims with persisted inventory |
| Tycoon | Plot ownership and staged build order | Scope one machine and two claimants before the proposed week of features |
| Incremental | Growth, offline income and prestige | Reconcile simulator float prices with actual wallet rounding |
| RNG and collection | Seeded distributions, duplicates and pity | Corrected next-roll odds. Paid eligibility, policy and full catalog refresh remain |
| Brainrot | Theme layer avoids a separate foundation | Verify original assets and rights. Novelty is no forecast |
| Destruction | Structural state, separate debris and rebuild budgets | Treat the three-day save milestone as a stretch until a phone and synchronization pass |

Survival and crafting, horror, FPS/TPS, adventure, RPG, sandbox, racing, obby, fighting, tower defense,
roleplay, party, sports and puzzle have taxonomy-level coverage. Shooter variants and multiplayer
formats lack independent guides. Fishing, cozy jobs, social deduction, throw-for-distance and evolution
are useful index entries. Expand a shared round and reconnect example first, then survival/crafting
and co-op horror after refreshing the dated [market snapshot](../../docs/publishing/market-snapshot.md).
A tested vertical slice has higher priority than more genre summaries. Proposed day counts are
scope choices. No development-time savings were measured.

## Before and after

Scores are reviewer judgments out of ten for a small team using this repository. A 5 indicates useful
guidance with substantial unverified work. An 8 indicates a repeatable core path with explicit gaps.
A 10 would require broad production evidence. Each row uses the same criterion before and after.

| Area | Before | After | Evidence for the change and ceiling |
|---|---:|---:|---|
| Technical correctness | 5 | 8 | Startup and partial debit defects fixed, 16 diagnostics cleared. Live persistence remains open |
| Research quality | 6 | 7 | Revisited four projects, corrected metadata and added primary support. No video transcripts or comprehensive market verification |
| Documentation quality | 7 | 8 | Good index now links scoped execution records and working examples. Several plans remain hypothetical |
| Module quality | 5 | 8 | Fixed state, timing, pool and balance contracts. Fewer guarantees for arbitrary callbacks and unusual numeric inputs |
| Testing maturity | 3 | 7 | 54 unexecuted-by-author tests became 71 exercised cases plus a Studio scene. No hosted run, multiplayer or soak |
| Game Juice coverage | 6 | 7 | Visual reward chain reproduced. Layered sound and most advanced effects remain guidance |
| UI/UX coverage | 5 | 7 | Mobile comparison, measured spacing fix and direct input evidence. No full shop or inventory implementation |
| Genre coverage | 6 | 6 | Six guides retained, one odds correction. Major genres still lack full builds |
| Agent usability | 7 | 8 | Six checked routes and sharper completion gates. No independent model trials |
| Maintainability | 6 | 8 | Source regeneration, spec registration, pinned downloads and local gates. Manual tool updates remain |
| Practical production usefulness | 5 | 7 | A developer can reproduce one integrated loop. Profiles, inventory and purchases require engineering |
| Open-source release readiness | 5 | 7 | Traceable terms and repeatable local checks. Hosted CI and clean machine installation need confirmation |

## Recommended next steps

1. Run hosted Linux CI on an authorized branch. Keep the first failing logs. Verify all tool versions from a clean machine.
2. Build one versioned inventory transaction fixture with a fake persistent store. Inject save failure, redelivery, stale sessions and rejoin. Then validate the actual provider in a private test universe.
3. Add a two-client harness for independent balances, simultaneous plot claims, disconnect and late joins. Reuse it across the next two genre slices.
4. Profile a low-end phone with a moving avatar, translated strings and audio. Measure missed taps, frame percentiles, instance recovery and cue timing. Include a human comfort pass.
5. Keep a single source registry and link to module evidence instead of repeating status prose. Replace unmeasured earnings and day estimates with dated case studies as evidence becomes available.

**Verified (at `ec801b1`)** — local commands, scoped review, server specs, client probes and rendered examples above.
**Unverified** — multi-user behavior, physical devices, gamepad, audio, live purchases, player testing, sales and productivity.
**Assumption** — a solo developer benefits most from reusable, bounded modules and a reproducible local feedback loop. Existing games were outside scope.

## Post-audit peer-review hardening (2026-12-13)

Following an independent read-only peer review of commit `ec801b1`, a follow-up engineering hardening pass resolved additional defects while keeping the historical `ec801b1` audit record above intact:

- **Security and bucket lifecycle (`RemoteGuard`)**: replaced weak-keyed `Player` tables (which can GC while a player stays connected if no strong Luau reference exists) with `player.UserId`-keyed buckets cleared on `Players.PlayerRemoving` and `:Disconnect()`; added `spec.rate` and validator option validation, backwards-clock clamping, and finite `Vector3.Magnitude` checks.
- **RNG validation at `e4e469e` (`WeightedRandom`)**: made pity eligibility checks eager on roll 1, rejected non-positive/non-finite luck multipliers and invalid `maxLuckMultiplier`, and ensured `formatPercent` never rounds positive probabilities down to `"0%"` (now `"<0.01%"`, etc.).
- **Client feedback and performance (`FloatingNumbers`, `Spring`, `ButtonFeedback`, `AnimatedCounter`, `CameraShake`)**: removed per-hit `TweenService:Create` allocations in `FloatingNumbers` (single idle-disconnecting `RenderStepped` loop, `Terrain` `Attachment` anchors, stud-scaled billboards, `_destroyed` guard, public `GetActiveCount()`); replaced `Spring`'s adaptive Euler substepping loop with O(1) closed-form analytical integration + `Step(NaN)` guard; added `InputEnded` touch drag-off and gamepad `ButtonA` handling in `ButtonFeedback`; clamped `dt` against lag spikes and added `_destroyed` guards in `AnimatedCounter` and `CameraShake`.
- **Core primitives (`StateMachine`, `DataSchema`, `NumberFormat`, `Cleanup`, `ObjectPool`, `Signal`)**: queued transitions during `initial.enter`, preserved `OnChanged` notification on `enter` errors, added `onRefused` for refused queued transitions, fixed duplicate listener unsubscribe identity, made `DataSchema:Migrate` copy consistently and `isArray` inspect keys explicitly, eliminated `"-0"` and invalid `decimals`/`duration` edge cases in `NumberFormat`, rejected plain tables and self-canceling running threads in `Cleanup`, added finite bounds and isolated `Destroy` in `ObjectPool`, and added 0/1-listener fast paths + O(N) `DisconnectAll` in `Signal`.
- **Tooling and docs**: expanded `luau-lsp analyze` in `scripts/check-luau.sh` to cover `tests/` and `genres/`, added assertions to `tests/algorithm_ports.py`, expanded the Lune unit suite to 84 passing cases, replaced hardcoded route checks in `scripts/check.py` with structural validation, documented `RaycastParams.ExcludeInstances`/`IncludeInstances` [S:rbx-docs-raycast-params] and `Highlight.Enabled = false` slot consumption [S:rbx-docs-highlight], fixed `docs/genres/incremental/README.md`, and corrected metadata in `research/sources.toml`.

The initial Linux run at `e4e469e` covered 84 cases in Lune. The subsequent Windows review
reproduced a negative pool count, false certainty in rounded labels and an 8.6 pixel overlap at peak pulse.

## PR 1 follow-up verification

**`TESTED` — Test: 2026-12-13, local Star Lab, one client and server.** The rebuilt Studio server,
Luau CLI and Lune each passed 89 cases. Tests now cover pool teardown inside callbacks, late returns,
exclusive percentage endpoints and balanced odds. The client passed its startup probes.
On the iPhone 17 Pro emulator, the first reward updated Stars from 0 to 25 with a minimum observed
gap of 66.4 pixels between Total and Motion. Low motion and Collect updated the balance to 50.
Portrait controls had a 73.4 pixel gap. Landscape spacing returned to 85 pixels at rest after rotation.
See [the revised capture](../../examples/star-lab/README.md#captured-evidence). No physical phone, purchases
or multiplayer sessions were used in this check.
