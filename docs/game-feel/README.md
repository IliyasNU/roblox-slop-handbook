---
title: Game juice, game feel, VFX and SFX
status: RESEARCHED
updated: 2026-12-14
sources: [rbx-comfort, gdc-2012-juice-it-or-lose-it, indigo-2013-art-of-screenshake, gdc-2016-eiserloh-cameras, bevy-screen-shake-example, w3c-wcag22-flashes, rbx-docs-guiservice, rbx-docs-particle-emitters, rbx-docs-highlight, rbx-docs-feature-guidance, rbx-creator-docs]
---

# Game juice, game feel, VFX and SFX

[Video exercise · Rain that reads clearly (1:52)](../videos.md#rain-that-reads-clearly)

**Juice** is feedback beyond what the rules need: motion, particles, sound, camera and UI reactions that
make an action feel strong. The classic demonstrations take a plain game and layer small effects until it feels
alive, without changing the rules [S:gdc-2012-juice-it-or-lose-it] [S:indigo-2013-art-of-screenshake].
On Roblox, where many games share similar loops, feel is often the main difference between a game players
keep and one they bounce from.

> **About "dopamine maxxing".** The community term means "make every action rewarding to see and
> hear". Treat it as audiovisual design. Claims about what an effect does to brain chemistry are
> speculation, not established fact, and this handbook makes none. The goal is clarity and delight, not
> compulsion: juice should make good actions feel good, not hide a manipulative loop.

Every Roblox API named here was checked against the engine reference [S:rbx-creator-docs]. The reward feedback chain runs in [Star Lab](../../examples/star-lab/README.md) (`EXPERIMENTAL`, single-client desktop and phone-emulator captures); audio playback, physical phone profiling, and other advanced effects remain design guidance until verified on hardware.

## Principles

1. **Every player action gets a response within one frame**, even before the server confirms it.
   Play sound and particles locally on input, then reconcile the number when the server answers.
2. **Layer the beats:** anticipation, then impact, then reaction, then aftermath. The table in
   [The reward sequence](#the-reward-sequence) shows the timing.
3. **Scale with importance.** A common pickup gets a tick, a level-up gets the works. If everything shakes,
   nothing feels big.
4. **Readability first.** Effects must never hide the game state, the UI or the next threat.
5. **Vary repeated effects.** Repeating the identical sound or puff is what makes juice tiresome. Vary
   pitch, rotation, size and color slightly ([Procedural variation](#procedural-variation)).
6. **Comfort is part of the design.** Every motion effect respects reduced motion; every flash respects
   flash limits ([Accessibility and comfort](#accessibility-and-comfort)).

## Effect ranking

Scores are our judgment for typical Roblox games, 1 (low) to 5 (high). "Perf" is the cost on a low-end phone.

| Effect | Impact | Complexity | Perf cost | Use it for | Module |
|---|---|---|---|---|---|
| Sound with pitch variation | 5 | 1 | 1 | every action | (pattern below) |
| Floating numbers | 5 | 2 | 2 | rewards, damage | [FloatingNumbers](../../modules/FloatingNumbers/FloatingNumbers.luau) |
| Animated counters | 4 | 2 | 1 | currencies | [AnimatedCounter](../../modules/AnimatedCounter/AnimatedCounter.luau) |
| Button squash and hover | 4 | 1 | 1 | all UI buttons | [ButtonFeedback](../../modules/ButtonFeedback/ButtonFeedback.luau) |
| Particle burst (`Emit`) | 5 | 2 | 3 | impacts, rewards | ObjectPool + emitters |
| Screen shake (trauma) | 4 | 2 | 1 | impacts, explosions | [CameraShake](../../modules/CameraShake/CameraShake.luau) |
| Squash and stretch on objects | 4 | 2 | 1 | pickups, landings | [Spring](../../modules/Spring/Spring.luau) |
| Camera FOV kick | 3 | 1 | 1 | speed, dashes, level-ups | tween on `Camera.FieldOfView` |
| Fly-to-counter rewards | 4 | 3 | 2 | currency gains | FloatingNumbers + ObjectPool |
| Hit stop (local freeze) | 4 | 3 | 1 | melee hits, heavy impacts | pattern below |
| Trails and beams | 3 | 1 | 2 | fast motion, links | Trail, Beam |
| Shockwave ring | 3 | 2 | 2 | landings, explosions | pooled mesh + tween |
| Screen flash and tint | 3 | 1 | 1 | damage, rare reveals | ColorCorrectionEffect (flash-limited) |
| Outline and highlight | 3 | 1 | 2 | selection, rarity | `Highlight` (255 shown at once max) |
| Bloom and glow | 2 | 1 | 3 | ambience, neon rewards | BloomEffect, Neon material |
| Speed lines | 2 | 2 | 2 | high speed | UI overlay or camera-attached particles |

## Visual techniques

### Screen shake (trauma model)

- **How:** keep a `trauma` value in [0, 1]. Events add to it, and time decays it. Shake magnitude =
  `trauma^2` (or `^3`), so small hits barely move the camera while stacked hits shake hard. Offsets and roll
  come from smooth noise (`math.noise`) instead of `math.random`, which jitters. This model comes from Squirrel
  Eiserloh's GDC 2016 talk, as implemented in engine examples that cite it [S:gdc-2016-eiserloh-cameras] [S:bevy-screen-shake-example].
- **Roblox:** apply the offset **after** Roblox's default camera script finishes each frame by binding right
  after `Enum.RenderPriority.Camera` (render priority controls which callbacks run first each frame). Multiply the
  shake into `Camera.CFrame`, and never accumulate it across frames (the default camera script resets `CFrame` each frame).
- **Mistakes:** shaking on the server (camera is client-only); shaking for UI clicks; uniform random jitter; no cap.
- **Comfort:** scale by a user setting, and cut to 0 to 20% when `GuiService.ReducedMotionEnabled` is true
  [S:rbx-docs-guiservice].
- **Module:** [CameraShake](../../modules/CameraShake/CameraShake.luau).

### Camera FOV kick

```lua
-- illustrative: brief FOV punch for a dash or level-up (client)
local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera
local base = camera.FieldOfView
local out = TweenService:Create(camera, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = base + 8 })
local back = TweenService:Create(camera, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = base })
out.Completed:Once(function()
	back:Play()
end)
out:Play()
```

Keep kicks within about +5 to +12 degrees and under 0.5 s total. Skip them under reduced motion.

### Hit stop

A few frames of freeze on impact sell weight. Roblox cannot pause the shared world, so freeze locally:

- On the attacker's and victim's clients, set the relevant `AnimationTrack:AdjustSpeed(0)` for 40 to 90 ms,
  then restore the previous speed. Add a tiny camera punch.
- Do not delay server logic for hit stop. It is presentation only.

### Squash and stretch, springs and tweens

- **Tweens** (`TweenService:Create`) suit fixed, designed motions: fades, slides, FOV kicks.
- **Springs** suit motion that gets interrupted—such as a button tapped rapidly or a bobbing pickup. A spring keeps
  its momentum between impulses, so repeated taps feel continuous. A **critically damped** spring snaps cleanly to
  its target with zero wobble; an **under-damped** spring overshoots slightly for a playful bounce
  ([Spring](../../modules/Spring/Spring.luau)).
- **On UI:** animate a `UIScale` child's `Scale`, not the `Size`. That keeps layouts stable.
- **On models:** `Model:ScaleTo(scale)` scales a whole model; for single parts, tween `Size` with the
  pivot in mind. Preserve volume: stretch Y by `s` and squash X and Z by `1/sqrt(s)`.

### Particles, trails, beams and shockwaves

- Prefer `ParticleEmitter:Emit(n)` **bursts** on impact over enabling emitters for a duration. Bursts are
  exact and cheap.
- Animate particle textures with **flipbooks** (sprite sheets played frame-by-frame via `FlipbookLayout` and
  `FlipbookMode`) for crisp smoke and sparks [S:rbx-docs-particle-emitters].
- Keep emitter instances inside pooled `Attachment`s: move the attachment to the hit point, call `Emit(n)`, and return
  it to the pool. Never call `Instance.new("ParticleEmitter")` per hit.
- **Shockwave:** a flat ring mesh (or a cylinder with a decal) tweened from small to large while its
  transparency goes from 0.2 to 1 over 0.25 to 0.4 s.
- **Trails:** keep `Lifetime` short (0.1 to 0.3 s) so motion stays readable. Long transparent trails look smeared and
  burn GPU **fill rate** (drawing overlapping transparent pixels over and over on mobile GPUs).

### Glow, bloom and outlines

- `BloomEffect` (`Intensity`, `Size`, `Threshold`) plus Neon material gives glow. Keep bloom subtle so UI text
  and the whole screen do not wash out.
- `Highlight` gives outlines and fills for selection or rarity. At most 255 slots exist per client, extra ones
  are silently ignored, and `Enabled = false` still consumes a slot [S:rbx-docs-highlight]. Destroy permanently
  disabled highlights and reserve them for focus, not for every item on the map.

### Floating numbers and reward animations

- Pop in with overshoot (scale from 0.6 to 1.15 to 1.0 in about 0.2 s), drift up 2 to 4 studs, fade out over 0.6 to 1 s.
- **Merge** rapid gains into one growing number within a short window (0.25 to 0.5 s), so a stream of
  "+1 +1 +1" becomes "+37".
- Color by meaning: currency gold, damage red-orange, crit larger and with an outline, heal green.
- **Fly-to-counter:** spawn icons at the pickup's screen position and tween them to the counter, then
  bump the counter when they arrive. Credit the true amount immediately in the data and animate only the display.
- **Modules:** [FloatingNumbers](../../modules/FloatingNumbers/FloatingNumbers.luau),
  [AnimatedCounter](../../modules/AnimatedCounter/AnimatedCounter.luau), [NumberFormat](../../modules/NumberFormat/NumberFormat.luau).

### Level-up and reveal effects

A sequence, not a single effect: freeze or slow (0.1 s), a radial burst, a ring, a camera kick, a big text
stamp with overshoot, a rising chord, then a short afterglow. Rare reveals in collection games follow the
same build-up ([rng-collection](../genres/rng-collection/README.md#the-reveal)).

### Environmental and destruction effects

- Ambient motion makes worlds feel alive: drifting particles, swaying foliage (animated meshes or bones),
  water shimmer. Keep ambient particle rates low on mobile.
- Destruction: layered dust, chunks, smoke, then a decal that lingers. Debris is client-side and pooled
  ([destruction](../genres/destruction/README.md#who-simulates-what)).

### Procedural variation

For every repeated effect, randomize within narrow ranges: rotation (any), scale (±10%), hue (±5%),
particle count (±20%), sound pitch (±6%). Use a shared `Random` object, not `math.random` in many places.

### Cartoon principles that matter most in Roblox

Anticipation (a wind-up before a big action), follow-through (things keep moving after stopping),
exaggeration (bigger than real), timing (fast impacts, slower recoveries), and secondary motion (a hat
that bounces). Apply them to UI as well as characters.

## Audio techniques

Audio is the cheapest juice with the highest impact. The silent prototype is the one that feels broken.

| Technique | How on Roblox | Notes |
|---|---|---|
| Layering | Play 2 to 3 short sounds together: transient "click", body "thump", tail "sparkle" | Layers sound richer than one long sample |
| Pitch variation | Random `PlaybackSpeed` 0.94 to 1.06 per play (both `Sound` and `AudioPlayer` have it) | Removes the machine-gun effect |
| Randomization | Pick from 3 to 5 variants, and never the same one twice in a row | |
| Combo pitch ramp | Raise pitch by a semitone per chained hit, then reset | Makes chains musical |
| UI sounds | Short (under 120 ms), soft, consistent family | Hover is quieter than click, error is lower pitched |
| Reward sounds | Bright, rising intervals; bigger rewards use longer tails | |
| Spatial audio | New projects can use the Audio API: an `AudioPlayer` wired to an `AudioEmitter` for 3D, with a listener set by `SoundService.DefaultListenerLocation` [S:rbx-docs-feature-guidance] | `Sound` is not deprecated; keep working `Sound` code |
| Environmental audio | Ambient loops per zone, crossfaded over 1 to 2 s | |
| Music transitions | Crossfade on state changes (calm, action, boss); duck music under big stingers | |
| AV sync | Fire the sound on the same frame as the visual impact, client-side | A late sound reads as lag |

Volume groups (music, effects, UI) belong in a settings menu.

## The reward sequence

A worked timeline for "player collects a rare item", in ms from the input. All of it is client-side.
The server only authorizes and sends the amount.

| t (ms) | Beat | Effect |
|---|---|---|
| 0 | input | button squash, click sound |
| 0-60 | impact | particle burst at the item, short hit stop (optional), camera punch 0.2 trauma |
| 50 | confirm | server result arrives (typical) |
| 60-250 | reveal | item card pops in with overshoot, rarity color, a chord |
| 250-900 | reward | floating number, icons fly to the counter |
| 900-1100 | aftermath | counter bump and roll-up, sparkle fade |

## Accessibility and comfort

| Need | Rule | Source |
|---|---|---|
| Reduced motion | Read `GuiService.ReducedMotionEnabled` and offer an in-game toggle. When on, disable shake and FOV kicks, shorten bounces, use fades instead of motion | [S:rbx-docs-guiservice] |
| Flashing | No more than 3 flashes in any one second unless below the general and red flash thresholds. Avoid full-screen white or saturated red flashes | [S:w3c-wcag22-flashes] |
| Shake intensity | A 0 to 100% slider. The default is moderate, never maximal | design rule |
| Text | Respect `GuiService.PreferredTextSize` where feasible. Floating numbers must stay legible on phones | [S:rbx-docs-guiservice] |
| Color | Rarity and damage types use color plus shape or label | design rule |
| Audio | Separate volume sliders. Important cues also have a visual signal | design rule |

## Performance and mobile

- **Pool everything that repeats:** floating labels, debris, emitters, sounds ([ObjectPool](../../modules/ObjectPool/ObjectPool.luau)).
- **Budget per frame:** cap simultaneous floating numbers (for example 12) and particles per burst; scale both
  by a quality tier read from the device ([performance-mobile](../engineering/performance-mobile.md)).
- **Do not tween hundreds of instances at once.** Batch with one controller loop or a spring stepped from one
  `RenderStepped` connection.
- **Effects only for what matters.** Other players' small pickups do not need full effects. Show them at
  reduced intensity or not at all.
- **Clean up connections** when effects end ([Cleanup](../../modules/Cleanup/Cleanup.luau)).

## Further watching

These three classic talks shaped most of the techniques on this page (cited via summaries and community implementations in our source registry rather than full transcripts):

- **Juice It or Lose It** (Jonasson & Purho, 2012) — step-by-step demonstration turning a plain Breakout clone into a responsive game [S:gdc-2012-juice-it-or-lose-it].
- **The Art of Screenshake** (Nijman, 2013) — ~30 concrete game-feel tweaks applied to a 2D shooter [S:indigo-2013-art-of-screenshake].
- **Juicing Your Cameras With Math** (Eiserloh, GDC 2016) — the trauma-squared camera shake and smooth noise model [S:gdc-2016-eiserloh-cameras].

## Build one confirmed reward

If you want to see these modules working together in Studio right now, open [Star Lab](../../examples/star-lab/README.md) ([client script](../../examples/star-lab/Lab.client.luau), [server script](../../examples/star-lab/Audit.server.luau)).

When the player clicks **Collect**, the server sends back one event containing both the authoritative new **total** and the **delta** (`+25`). Always display the server's total on the main counter so cosmetic popup merging can never drift away from the player's real balance:

| Moment | Full motion (Star Lab) | Low motion (`ReducedMotionEnabled` or toggle) |
|---|---|---|
| Button press | Immediate local squash via `ButtonFeedback` | Clean readable press without bounce |
| Server confirmation | Counter rolls to new total, spring impulse stretches the prop, brief camera trauma, up to 8 pooled shards | Counter jumps straight to the confirmed total; zero camera movement |
| Follow-through | Prop stretches vertically while squeezing X/Z by `1 / sqrt(stretch)` to preserve volume | Prop stays still |
| Settle | Pooled shards return by ~0.52 s; floating `+25` fades out over ~1.25 s | Floating delta still fades cleanly for clarity |

### Adding more layers safely (`EXPERIMENTAL`)

Star Lab intentionally ships without audio clips or custom particle textures so it runs with zero uploaded assets. When you expand a reward loop in your own game:

- **Audio:** start with three short layers—a quiet press click, a crisp confirm hit, and a pitched celebratory tail reserved for big milestones. Preload clips, cap simultaneous voices, and skip missing sounds instead of crashing. Fire the reward sound once on confirmation so laggy replies never double-trigger audio.
- **Camera kicks and hit stop:** test an FOV pulse by itself before combining it with camera shake, and save the camera's baseline `FieldOfView` so interrupting an animation always restores it cleanly. Keep hit stop purely visual on the client—never pause server timers or input. Always check reduced motion [S:rbx-comfort].
- **Particles and readability:** test your brightest burst against a bright sky or white surface; if the flash hides your floating `+25` number, dial back the glow before adding more effects. Reset reused `Trail` instances before teleporting them back to a pool.
- **Test on a real phone:** compare baseline, one extra effect layer, and low-motion mode on physical hardware. Cut any layer that blocks the next target, hurts tap accuracy, or drops frame pacing—a still screenshot never proves smooth motion.
